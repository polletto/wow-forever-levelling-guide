-- LevelGuide - Ricerca del primo passo da fare (stile RestedXP)
-- Al login legge il livello del personaggio, le quest gia' completate e il registro missioni,
-- poi percorre tutto il percorso (guida dopo guida) e si ferma al primo passo non ancora fatto.

local ADDON, ns = ...

local GREY_MARGIN = 4      -- passi con livello massimo < livello pg - 4 sono "grigi" e si saltano
local pendingLoads = 0
local waitingSilent
local retries = 0

------------------------------------------------------------------------
-- Quest completate: ID -> titolo (con cache tra le sessioni)
------------------------------------------------------------------------
local function CompletedIDs()
  if C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs then
    return C_QuestLog.GetAllCompletedQuestIDs() or {}
  end
  local ids = {}
  if GetQuestsCompleted then
    local t = GetQuestsCompleted() or {}
    for id in pairs(t) do table.insert(ids, id) end
  end
  return ids
end

local function TitleFor(id)
  LevelGuideDB.titleCache = LevelGuideDB.titleCache or {}
  local cached = LevelGuideDB.titleCache[id]
  if cached then return cached end
  local get = C_QuestLog and (C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo)
  local title = get and get(id)
  if title and title ~= "" then
    LevelGuideDB.titleCache[id] = title
    return title
  end
  -- titolo non ancora in memoria: chiedilo al server
  if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
    C_QuestLog.RequestLoadQuestByID(id)
    pendingLoads = pendingLoads + 1
  end
end

-- quante volte e' stata completata una quest con quel nome (alcune hanno lo stesso nome)
local function CompletedCounts()
  local counts, byId = {}, {}
  for _, id in ipairs(CompletedIDs()) do
    byId[id] = true
    local title = TitleFor(id)
    if title then
      local k = ns.norm(title)
      counts[k] = (counts[k] or 0) + 1
    end
  end
  return counts, byId
end

------------------------------------------------------------------------
-- Percorso completo: tutte le guide della catena per razza/classe
------------------------------------------------------------------------
function ns.PickStartGuide()
  local _, race = UnitRace("player")
  local _, class = UnitClass("player")
  for _, id in ipairs(ns.guideOrder) do
    local g = ns.guides[id]
    if g.start and (not g.race or g.race == race) and (not g.class or g.class == class) then return id end
  end
  return ns.guideOrder[1]
end

-- livelli minimo e massimo di una guida, calcolati dai range dei passi
function ns.GuideLevels(g)
  if g._lo then return g._lo, g._hi end
  local lo, hi
  for _, step in ipairs(g.steps) do
    if step.range then
      local a, b = tostring(step.range):match("(%d+)%D*(%d*)")
      a, b = tonumber(a), tonumber(b ~= "" and b or a)
      if a then lo = math.min(lo or a, a); hi = math.max(hi or b, b) end
    end
  end
  g._lo, g._hi = lo, hi
  return lo, hi
end

local function Chain()
  local list, seen = {}, {}
  local id = ns.PickStartGuide()
  while id and ns.guides[id] and not seen[id] do
    seen[id] = true
    table.insert(list, id)
    id = ns.guides[id].next
  end
  return list
end

-- quest consegnata? (per ID)
function ns.IsFlagged(id)
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return C_QuestLog.IsQuestFlaggedCompleted(id) end
  if IsQuestFlaggedCompleted then return IsQuestFlaggedCompleted(id) end
  return false
end

-- zona in cui si trova il personaggio (risale dalla sottozona alla zona)
function ns.PlayerZone()
  if not (C_Map and C_Map.GetBestMapForUnit) then return end
  local id = C_Map.GetBestMapForUnit("player")
  local guard = 0
  while id and guard < 6 do
    local info = C_Map.GetMapInfo and C_Map.GetMapInfo(id)
    if not info or info.mapType == nil or info.mapType <= 3 then return id end -- 3 = zona
    id = info.parentMapID
    guard = guard + 1
  end
  return id
end

local function MaxLevel(range)
  if not range then return nil end
  local a, b = tostring(range):match("(%d+)%D*(%d*)")
  return tonumber(b ~= "" and b or a)
end

------------------------------------------------------------------------
-- Ricerca
------------------------------------------------------------------------
-- silent = true al login (messaggio breve), false da /lg trova
function ns.Locate(silent)
  if not LevelGuideCharDB then return end
  pendingLoads = 0
  ns.ScanQuestLog()
  local counts, byId = CompletedCounts()
  if pendingLoads > 0 and waitingSilent == nil and retries < 2 then
    retries = retries + 1
    -- alcuni titoli arrivano dal server tra poco: riprova appena caricati (max 3 secondi)
    waitingSilent = silent
    C_Timer.After(3, function()
      if waitingSilent ~= nil then local s = waitingSilent; waitingSilent = nil; ns.Locate(s) end
    end)
    return
  end
  waitingSilent = nil
  retries = 0

  local level = UnitLevel("player")
  local log = ns.questLog
  local used = {}           -- consegne "consumate" finora per ogni nome
  local function key(q) return ns.key(q) end
  -- quante volte e' stata consegnata una quest con questo nome:
  -- prima per ID (C_QuestLog.IsQuestFlaggedCompleted), altrimenti per titolo
  local function doneCount(k)
    if type(k) == "number" then return byId[k] and 1 or 0 end
    local ids = ns.QuestIDs and ns.QuestIDs[k]
    if ids then
      local n = 0
      for _, id in ipairs(ids) do if ns.IsFlagged(id) then n = n + 1 end end
      return math.max(n, counts[k] or 0)
    end
    return counts[k] or 0
  end
  local function doneBefore(q)    -- questa occorrenza della quest e' gia' stata consegnata?
    local k = key(q)
    return doneCount(k) > (used[k] or 0)
  end

  LevelGuideCharDB.progress = {}
  local chain = Chain()
  local results = {}        -- per ogni guida: lista di "done" | "grey" | "note" | "todo"

  for _, gid in ipairs(chain) do
    local g = ns.guides[gid]
    local res = {}
    results[gid] = res
    local curMax
    for i, step in ipairs(g.steps) do
      -- i passi prima del primo "range" usano il livello minimo della guida
      curMax = MaxLevel(step.range) or curMax or (ns.GuideLevels(g))
      local checks, ok = 0, true
      if ns.OptionalSkip(step) then
        res[i] = "done"
      else
      for _, q in ipairs(step.t or {}) do
        checks = checks + 1
        if doneBefore(q) then
          ns.MarkTurnedIn(gid, i, q)
          local k = key(q); used[k] = (used[k] or 0) + 1
        else
          ok = false
        end
      end
      for _, q in ipairs(step.c or {}) do
        checks = checks + 1
        local e = log[key(q)]
        if not ((e and e.complete) or doneBefore(q)) then ok = false end
      end
      for _, q in ipairs(step.a or {}) do
        checks = checks + 1
        if not (log[key(q)] or doneBefore(q)) then ok = false end
      end
      if step.lvl then
        checks = checks + 1
        if level < step.lvl then ok = false end
      end
      local grey = curMax and curMax < level - GREY_MARGIN
      res[i] = (checks == 0 and (grey and "grey" or "note")) or ((ok and "done") or (grey and "grey") or "todo")
      end
    end
  end

  -- primo passo da fare in una guida (se prima c'e' una nota di viaggio, parti da quella)
  local function FirstTodo(gid)
    local res, note = results[gid], nil
    for i, r in ipairs(res) do
      if r == "note" then note = note or i
      elseif r == "todo" then return note or i
      else note = nil end
    end
  end

  local foundGuide, foundStep
  -- 1) se sei in una zona del percorso adatta al tuo livello, parti da li'
  local here = ns.PlayerZone()
  for _, gid in ipairs(chain) do
    local g = ns.guides[gid]
    local lo, hi = ns.GuideLevels(g)
    if here and g.map == here and lo and level >= lo - 2 and level <= hi + 2 then
      local i = FirstTodo(gid)
      if i then foundGuide, foundStep = gid, i end
      break
    end
  end
  -- 2) altrimenti il primo passo da fare del percorso, saltando quelli grigi
  if not foundGuide then
    for _, gid in ipairs(chain) do
      local i = FirstTodo(gid)
      if i then foundGuide, foundStep = gid, i; break end
    end
  end

  if not foundGuide then
    local chain = Chain()
    foundGuide = chain[#chain]
    foundStep = #ns.guides[foundGuide].steps
  end

  local changed = LevelGuideCharDB.guide ~= foundGuide or LevelGuideCharDB.step ~= foundStep
  LevelGuideCharDB.guide, LevelGuideCharDB.step = foundGuide, foundStep
  ns.Refresh()
  if changed or not silent then
    local g = ns.guides[foundGuide]
    print(string.format("|cff33ccffLevelGuide|r: livello %d, riparti da |cffffd34d%s|r, passo %d/%d.",
      level, g.title, foundStep, #g.steps))
  end
  if ns.UI and changed then ns.UI.Flash() end
end

function ns.OnQuestDataLoaded()
  if waitingSilent ~= nil then
    pendingLoads = pendingLoads - 1
    if pendingLoads <= 0 then
      local s = waitingSilent
      waitingSilent = nil
      C_Timer.After(0.2, function() ns.Locate(s) end)
    end
  end
end

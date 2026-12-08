-- LevelGuide - Core
-- Registro delle guide, stato del personaggio e avanzamento automatico dei passi.

local ADDON, ns = ...
LevelGuide = ns
ns.guides = {}
ns.guideOrder = {}


------------------------------------------------------------------------
-- Registrazione guide
------------------------------------------------------------------------
-- guide = { id, title, race = "Scourge", class = "PALADIN", start = true, next = "idGuida", steps = {...} }
-- step  = { zone = "Zona", map = uiMapID, x = 30.2, y = 71.6, npc = "NPC",
--           a = { quest da accettare }, c = { quest da completare }, t = { quest da consegnare },
--           lvl = livello da raggiungere, text = "nota libera" }
-- Le quest si indicano per nome (inglese, come nel client EN) oppure per ID numerico.
-- Un passo si completa da solo quando tutte le condizioni sono soddisfatte;
-- i passi senza condizioni (solo testo o viaggio) si avanzano col pulsante "Avanti"
-- oppure da soli quando arrivi alle coordinate.
function ns.RegisterGuide(guide)
  ns.guides[guide.id] = guide
  table.insert(ns.guideOrder, guide.id)
end

------------------------------------------------------------------------
-- Quest log
------------------------------------------------------------------------
local function norm(s) return type(s) == "string" and s:lower():gsub("[%p%s]", "") or s end
ns.norm = norm

local questLog = {}   -- chiave (nome normalizzato e ID) -> { complete = bool, id, title }
local idToTitle = {}

-- Forever usa le API "moderne" (C_QuestLog.GetInfo); Classic Era usa GetQuestLogTitle.
local function QuestEntry(i)
  if C_QuestLog and C_QuestLog.GetInfo then
    local info = C_QuestLog.GetInfo(i)
    if not info then return nil end
    local done = info.questID and C_QuestLog.IsComplete and C_QuestLog.IsComplete(info.questID)
    return info.title, info.isHeader, done, info.questID
  elseif GetQuestLogTitle then
    local title, _, _, isHeader, _, isComplete, _, id = GetQuestLogTitle(i)
    return title, isHeader, (isComplete == 1 or isComplete == true), id
  end
end

local function NumEntries()
  if C_QuestLog and C_QuestLog.GetNumQuestLogEntries then
    return (C_QuestLog.GetNumQuestLogEntries())
  elseif GetNumQuestLogEntries then
    return (GetNumQuestLogEntries())
  end
  return 0
end

local function ScanQuestLog()
  wipe(questLog)
  for i = 1, NumEntries() do
    local title, isHeader, complete, id = QuestEntry(i)
    if title and not isHeader then
      local e = { complete = complete and true or false, id = id, title = title }
      questLog[norm(title)] = e
      if id then
        questLog[id] = e; idToTitle[id] = title
        if ns.LearnQuestID then ns.LearnQuestID(title, id) end
      end
    end
  end
end
ns.ScanQuestLog = ScanQuestLog
ns.questLog = questLog

local function key(q) return type(q) == "number" and q or norm(q) end
ns.key = key

-- progressi del passo: consegne registrate mentre il passo era attivo
local function Progress(i)
  LevelGuideCharDB.progress = LevelGuideCharDB.progress or {}
  local k = LevelGuideCharDB.guide .. ":" .. i
  LevelGuideCharDB.progress[k] = LevelGuideCharDB.progress[k] or {}
  return LevelGuideCharDB.progress[k]
end

-- consegnata: registrata su questo passo, oppure (se la quest ha un solo ID) segnata completata dal server
local function TurnedInHere(i, q)
  if Progress(i)[key(q)] then return true end
  local ids = type(q) == "number" and { q } or (ns.QuestIDs and ns.QuestIDs[key(q)])
  if ids and #ids == 1 and ns.IsFlagged then return ns.IsFlagged(ids[1]) end
  return false
end

-- usato dalla ricerca al login per segnare le consegne gia' fatte in passato
function ns.MarkTurnedIn(guideId, i, q)
  LevelGuideCharDB.progress = LevelGuideCharDB.progress or {}
  local k = guideId .. ":" .. i
  LevelGuideCharDB.progress[k] = LevelGuideCharDB.progress[k] or {}
  LevelGuideCharDB.progress[k][key(q)] = true
end

function ns.QuestState(i, q)
  local k = key(q)
  if TurnedInHere(i, q) then return "done" end
  local e = questLog[k]
  if not e then return nil end
  return e.complete and "complete" or "active"
end

-- Ritorna: true (fatto), false (da fare), nil (non verificabile -> manuale)
-- nome da mostrare (le quest possono essere indicate per ID)
function ns.QuestName(q)
  if type(q) ~= "number" then return q end
  local t = idToTitle[q]
  if not t and C_QuestLog then
    local get = C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo
    t = get and get(q)
  end
  return t or ("Quest #" .. q)
end

-- passo facoltativo: si salta se non hai nel registro nessuna delle sue quest
function ns.OptionalSkip(step)
  if not step.optional then return false end
  for _, list in ipairs({ step.a or {}, step.c or {}, step.t or {} }) do
    for _, q in ipairs(list) do
      if questLog[key(q)] then return false end
    end
  end
  return true
end

function ns.IsStepDone(step, i)
  if not step then return false end
  i = i or LevelGuideCharDB.step
  if ns.OptionalSkip(step) then return true end
  local checks = 0
  for _, q in ipairs(step.a or {}) do
    checks = checks + 1
    if not ns.QuestState(i, q) then return false end
  end
  for _, q in ipairs(step.c or {}) do
    checks = checks + 1
    local s = ns.QuestState(i, q)
    if s ~= "complete" and s ~= "done" then return false end
  end
  for _, q in ipairs(step.t or {}) do
    checks = checks + 1
    if not TurnedInHere(i, q) then return false end
  end
  if step.lvl then
    checks = checks + 1
    if UnitLevel("player") < step.lvl then return false end
  end
  if checks == 0 then
    if step.map and step.x and not step.manual and ns.Arrow and ns.Arrow.IsArrived(step) then return true end
    return nil
  end
  return true
end

-- Registra una consegna sul passo corrente (o sui prossimi che la contengono)
local function RecordTurnIn(questID)
  local g = ns.GetGuide()
  if not g then return end
  local title = idToTitle[questID]
  if not title and C_QuestLog then
    local get = C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo
    if get then title = get(questID) end
  end
  local nt = norm(title)
  for i = LevelGuideCharDB.step, math.min(#g.steps, LevelGuideCharDB.step + 6) do
    for _, q in ipairs(g.steps[i].t or {}) do
      local k = key(q)
      if (k == questID or (nt and k == nt)) and not Progress(i)[k] then
        Progress(i)[k] = true
        return
      end
    end
  end
end

------------------------------------------------------------------------
-- Stato
------------------------------------------------------------------------
function ns.GetGuide()
  return ns.guides[LevelGuideCharDB.guide]
end

function ns.GetStep(i)
  local g = ns.GetGuide()
  if not g then return nil end
  return g.steps[i or LevelGuideCharDB.step]
end

function ns.SetStep(i, silent)
  local g = ns.GetGuide()
  if not g then return end
  if i < 1 then i = 1 end
  if i > #g.steps then
    -- guida finita: passa alla successiva se c'e'
    if g.next and ns.guides[g.next] then
      LevelGuideCharDB.guide = g.next
      LevelGuideCharDB.step = 1
      print("|cff33ccffLevelGuide|r: guida completata! Passo a: " .. ns.guides[g.next].title)
      ns.Refresh()
      return
    end
    i = #g.steps
  end
  LevelGuideCharDB.step = i
  if not silent and ns.UI then ns.UI.Flash() end
  ns.Refresh()
end

function ns.Next() ns.SetStep(LevelGuideCharDB.step + 1) end
function ns.Prev() ns.SetStep(LevelGuideCharDB.step - 1, true) end

-- Salta automaticamente tutti i passi gia' completati
function ns.AutoAdvance()
  local g = ns.GetGuide()
  if not g then return end
  local i, moved = LevelGuideCharDB.step, false
  while i <= #g.steps and ns.IsStepDone(g.steps[i], i) == true do
    i = i + 1
    moved = true
  end
  if moved then ns.SetStep(i) end
end

-- Quest mancante: il passo chiede di completare/consegnare una quest che non hai nel registro.
-- Ritorna il nome della quest e il passo del percorso dove si prende (anche in una guida precedente).
function ns.MissingPickup(i)
  local g = ns.GetGuide()
  i = i or LevelGuideCharDB.step
  local step = g and g.steps[i]
  if not step then return end
  local here = {}
  for _, q in ipairs(step.a or {}) do here[key(q)] = true end
  for _, list in ipairs({ step.c or {}, step.t or {} }) do
    for _, q in ipairs(list) do
      local k = key(q)
      if not here[k] and not questLog[k] and not TurnedInHere(i, q) then
        -- cerca all'indietro il passo in cui la quest si accetta
        local found = false
        for gi = #ns.guideOrder, 1, -1 do
          local gid = ns.guideOrder[gi]
          if gid == LevelGuideCharDB.guide then found = true end
          if found then
            local steps = ns.guides[gid].steps
            local from = gid == LevelGuideCharDB.guide and i - 1 or #steps
            for j = from, 1, -1 do
              for _, a in ipairs(steps[j].a or {}) do
                if key(a) == k then return q, steps[j] end
              end
            end
          end
        end
        return q, nil
      end
    end
  end
end

function ns.Refresh()
  local _, pickup = ns.MissingPickup()
  local dest = pickup or ns.GetStep()
  -- meta lontana: prima il maestro di volo piu' vicino
  ns.flight = ns.Flight and ns.Flight.Route(dest) or nil
  if ns.UI then ns.UI.Update() end
  if ns.Arrow then
    ns.Arrow.SetTarget(ns.flight and ns.flight.step or dest)
  end
end

------------------------------------------------------------------------
-- Scelta automatica della guida in base a razza/classe
------------------------------------------------------------------------
local function PickGuide()
  if ns.PickStartGuide then return ns.PickStartGuide() end
  local _, race = UnitRace("player")
  local _, class = UnitClass("player")
  for _, id in ipairs(ns.guideOrder) do
    local g = ns.guides[id]
    if g.start and (not g.race or g.race == race) and (not g.class or g.class == class) then
      return id
    end
  end
  return ns.guideOrder[1]
end

------------------------------------------------------------------------
-- Eventi
------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:RegisterEvent("QUEST_TURNED_IN")
f:RegisterEvent("QUEST_ACCEPTED")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:RegisterEvent("QUEST_DATA_LOAD_RESULT")

local pending = false
local function ScheduleCheck()
  if pending then return end
  pending = true
  C_Timer.After(0.3, function()
    pending = false
    ScanQuestLog()
    ns.AutoAdvance()
    ns.Refresh()
  end)
end
ns.ScheduleCheck = ScheduleCheck

f:SetScript("OnEvent", function(_, event, a1, a2)
  if event == "ADDON_LOADED" and a1 == ADDON then
    LevelGuideDB = LevelGuideDB or { arrow = true, scale = 1 }
    LevelGuideCharDB = LevelGuideCharDB or {}
    if ns.LoadLearnedIDs then ns.LoadLearnedIDs() end
  elseif event == "PLAYER_LOGIN" then
    if not LevelGuideCharDB.guide or not ns.guides[LevelGuideCharDB.guide] then
      LevelGuideCharDB.guide = PickGuide()
      LevelGuideCharDB.step = 1
    end
    LevelGuideCharDB.step = LevelGuideCharDB.step or 1
    if ns.UI then ns.UI.Create() end
    if ns.Arrow then ns.Arrow.Create() end
    ns.Refresh()
    -- trova il primo passo da fare in base a livello e quest gia' completate
    if ns.Locate and LevelGuideDB.autoLocate ~= false then
      C_Timer.After(2, function() ns.Locate(true) end)
    else
      ScheduleCheck()
    end
  elseif event == "QUEST_DATA_LOAD_RESULT" then
    if ns.OnQuestDataLoaded then ns.OnQuestDataLoaded(a1) end
  elseif event == "QUEST_TURNED_IN" then
    if a1 then RecordTurnIn(a1) end
    ScheduleCheck()
  else
    ScheduleCheck()
  end
end)

------------------------------------------------------------------------
-- Comandi: /lg oppure /levelguide
------------------------------------------------------------------------
SLASH_LEVELGUIDE1 = "/lg"
SLASH_LEVELGUIDE2 = "/levelguide"
SlashCmdList.LEVELGUIDE = function(msg)
  msg = (msg or ""):lower()
  local cmd, arg = msg:match("^(%S*)%s*(.-)$")
  if cmd == "" or cmd == "mostra" or cmd == "nascondi" then
    ns.UI.Toggle()
  elseif cmd == "avanti" or cmd == "next" then
    ns.Next()
  elseif cmd == "indietro" or cmd == "prev" then
    ns.Prev()
  elseif cmd == "passo" and tonumber(arg) then
    ns.SetStep(tonumber(arg), true)
  elseif cmd == "freccia" then
    LevelGuideDB.arrow = not LevelGuideDB.arrow
    ns.Arrow.SetEnabled(LevelGuideDB.arrow)
    print("|cff33ccffLevelGuide|r: freccia " .. (LevelGuideDB.arrow and "attiva" or "disattivata"))
  elseif cmd == "segnalino" then
    LevelGuideDB.nativePin = LevelGuideDB.nativePin == false
    print("|cff33ccffLevelGuide|r: segnalino nativo " .. (LevelGuideDB.nativePin and "attivo" or "disattivato (uso la freccia)"))
    ns.Refresh()
  elseif cmd == "talenti" then
    local T = ns.Talents
    if arg == "pannello" then
      if ns.TalentPanel then ns.TalentPanel.Toggle() end
      return
    end
    if T and arg and arg ~= "" and arg ~= "on" and arg ~= "off" then
      local b = T.Set(arg:lower())
      if b then
        LevelGuideDB.talents = true
        print("|cff33ccffLevelGuide|r: build talenti " .. b.label)
      else
        local ids = {}
        for _, x in ipairs(T.List()) do table.insert(ids, x.id .. " = " .. x.label) end
        print("|cff33ccffLevelGuide|r: build sconosciuta. Scegli tra: " .. table.concat(ids, ", "))
      end
    else
      LevelGuideDB.talents = LevelGuideDB.talents == false
      print("|cff33ccffLevelGuide|r: consigli sui talenti " .. (LevelGuideDB.talents and "attivi" or "disattivati"))
    end
    if T and LevelGuideDB.talents ~= false then
      local cur = T.Current()
      if cur then local ids = {}
        for _, x in ipairs(T.List()) do table.insert(ids, x.id) end
        print("  build: " .. cur.label .. "  (cambia con /lg talenti " .. table.concat(ids, " | ") .. ")") end
      for _, e in ipairs((T.Next(5))) do print("  " .. e.name .. " " .. e.rank .. " (" .. e.tree .. ")") end
    end
    ns.Refresh()
  elseif cmd == "volo" then
    LevelGuideDB.flight = LevelGuideDB.flight == false
    print("|cff33ccffLevelGuide|r: suggerimento dei voli " .. (LevelGuideDB.flight and "attivo" or "disattivato"))
    ns.Refresh()
  elseif cmd == "scia" then
    LevelGuideDB.trail = LevelGuideDB.trail == false
    print("|cff33ccffLevelGuide|r: scia di puntini " .. (LevelGuideDB.trail and "attiva" or "disattivata"))
  elseif cmd == "autoquest" then
    LevelGuideDB.autoQuest = LevelGuideDB.autoQuest == false
    print("|cff33ccffLevelGuide|r: accetta/consegna automatica " .. (LevelGuideDB.autoQuest and "attiva" or "disattivata"))
  elseif cmd == "guide" then
    for _, id in ipairs(ns.guideOrder) do print("  " .. id .. " - " .. ns.guides[id].title) end
  elseif cmd == "guida" and ns.guides[arg] then
    LevelGuideCharDB.guide = arg
    LevelGuideCharDB.step = 1
    ns.Refresh(); ScheduleCheck()
  elseif cmd == "trova" then
    ns.Locate(false)
  elseif cmd == "auto" then
    LevelGuideDB.autoLocate = LevelGuideDB.autoLocate == false
    print("|cff33ccffLevelGuide|r: ricerca automatica al login " .. (LevelGuideDB.autoLocate and "attiva" or "disattivata"))
  elseif cmd == "reset" then
    LevelGuideCharDB.guide = PickGuide()
    LevelGuideCharDB.step = 1
    LevelGuideCharDB.progress = {}
    ns.Refresh(); ScheduleCheck()
  else
    print("|cff33ccffLevelGuide|r comandi:")
    print("  /lg - mostra/nascondi la guida")
    print("  /lg avanti | indietro | passo N")
    print("  /lg freccia - attiva/disattiva la freccia GPS")
    print("  /lg segnalino - segnalino nativo nel mondo on/off")
    print("  /lg scia - scia di puntini verso il segnalino on/off")
    print("  /lg talenti - consigli sui talenti on/off; /lg talenti <build> sceglie la build; /lg talenti pannello mostra il percorso")
    print("  /lg volo - se la meta e' lontana ti manda prima al maestro di volo on/off")
    print("  /lg autoquest - accetta/consegna automatica on/off (tieni Shift per saltarla)")
    print("  /lg guide - elenco guide  |  /lg guida <id> - cambia guida")
    print("  /lg trova - cerca il primo passo da fare (livello + quest completate)")
    print("  /lg auto - attiva/disattiva la ricerca automatica al login")
    print("  /lg reset - ricomincia dalla guida adatta al personaggio")
  end
end

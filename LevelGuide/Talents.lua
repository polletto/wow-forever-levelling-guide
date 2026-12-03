-- LevelGuide - Consigli sui talenti
-- Ordine dei punti per il levelling, uno per livello dal 10.
-- Quando hai punti talento da spendere, la guida ti dice dove metterli.
-- Fonte Paladino: mobalytics.gg/wow-forever/classes/paladin-leveling-guide (Leveling Path 10-60).

local ADDON, ns = ...
local Talents = {}
ns.Talents = Talents

-- percorso: un talento per livello, dal 10 al 60 (colonna "Leveling Path" di Mobalytics)
-- { talento, quanti punti di fila, albero }
local PATHS = {
  PALADIN = {
    source = "Mobalytics, Leveling Path 10-60 (12/8/31)",
    { "Deflection", 5, "Retribution" },
    { "Conviction", 3, "Retribution" },
    { "Improved Judgement", 2, "Retribution" },
    { "Pursuit of Justice", 2, "Retribution" },
    { "Seal of Command", 1, "Retribution" },
    { "Sanctified Judgement", 2, "Retribution" },
    { "Two-Handed Weapon Specialization", 3, "Retribution" },
    { "Sacred Arbiter", 1, "Retribution" },
    { "Sanctified Judgement", 1, "Retribution" },
    { "Vengeance", 3, "Retribution" },
    { "Repentance", 1, "Retribution" },
    { "Benediction", 1, "Retribution" },
    { "Champion of the Light", 5, "Retribution" },
    { "Unsealed Wrath", 1, "Retribution" },
    { "Divine Strength", 5, "Holy" },
    { "Reverence", 2, "Holy" },
    { "Improved Seals", 5, "Holy" },
    { "Divine Intellect", 5, "Protection" },
    { "Precision", 3, "Protection" },
  },
}

-- motivi brevi (dalla guida Mobalytics)
local WHY = {
  ["Conviction"] = "+critico, serve ai talenti successivi",
  ["Pursuit of Justice"] = "+velocita' di corsa e cavalcatura",
  ["Seal of Command"] = "con armi lente e Hammer of Justice fa molto danno",
  ["Sanctified Judgement"] = "Judgement piu' economica; serve per Vengeance",
  ["Sacred Arbiter"] = "danno in piu' e Judgement sempre attiva",
  ["Vengeance"] = "buff di danno che si accumula con i critici",
  ["Benediction"] = "meno mana per Judgement, Seal, Consecration, Exorcism, Holy Strike",
}

-- espande il percorso in { talento, rango da raggiungere, albero, motivo }, un elemento per livello
local BUILDS = {}
for class, path in pairs(PATHS) do
  local b, count = { source = path.source }, {}
  for _, e in ipairs(path) do
    for _ = 1, e[2] do
      count[e[1]] = (count[e[1]] or 0) + 1
      table.insert(b, { e[1], count[e[1]], e[3], WHY[e[1]] })
    end
  end
  BUILDS[class] = b
end

local function Build()
  local _, class = UnitClass("player")
  return BUILDS[class]
end

-- ranghi attuali per nome talento (nil se l'API non c'e')
local maxRanks = {}
local function CurrentRanks()
  if not (GetNumTalentTabs and GetNumTalents and GetTalentInfo) then return end
  local ranks = {}
  local ok = pcall(function()
    for tab = 1, GetNumTalentTabs() do
      for i = 1, GetNumTalents(tab) do
        local name, _, _, _, rank, maxRank = GetTalentInfo(tab, i)
        if name then
          ranks[name] = rank or 0
          if type(maxRank) == "number" then maxRanks[name] = maxRank end
        end
      end
    end
  end)
  if ok and next(ranks) then return ranks end
end

local function Unspent()
  if UnitCharacterPoints then
    local ok, n = pcall(UnitCharacterPoints, "player")
    if ok and type(n) == "number" then return n end
  end
  if GetUnspentTalentPoints then
    local ok, n = pcall(GetUnspentTalentPoints)
    if ok and type(n) == "number" then return n end
  end
end

-- prossimi consigli: lista di { name, rank, tree, why }, al massimo "count", e i punti liberi
function Talents.Next(count)
  local b = Build()
  if not b then return {}, 0 end
  count = count or 1
  local unspent = Unspent()
  local ranks = CurrentRanks()
  local out = {}
  if ranks then
    for _, e in ipairs(b) do
      if (ranks[e[1]] or 0) < e[2] then
        table.insert(out, { name = e[1], rank = e[2], tree = e[3], why = e[4] })
        if #out >= count then break end
      end
    end
  else
    -- senza API dei talenti: un punto per livello dal 10
    local lvl = UnitLevel("player") or 1
    local idx = lvl - 9
    if b[idx] then
      local e = b[idx]
      table.insert(out, { name = e[1], rank = e[2], tree = e[3], why = e[4] })
    end
  end
  if unspent == nil then unspent = 0 end
  return out, unspent, b.source
end

-- max rango di un talento nella build (per mostrare "2/5")
function Talents.MaxRank(name)
  if maxRanks[name] then return maxRanks[name] end
  local b = Build()
  local m = 0
  for _, e in ipairs(b or {}) do
    if e[1] == name and e[2] > m then m = e[2] end
  end
  return m
end

-- motivo del talento (scritto sul primo rango)
local function Why(name)
  for _, e in ipairs(Build() or {}) do
    if e[1] == name and e[4] then return e[4] end
  end
end

-- testo per la finestra della guida (nil se non ci sono punti da spendere)
function Talents.Line()
  if LevelGuideDB and LevelGuideDB.talents == false then return end
  local list, unspent = Talents.Next(3)
  if unspent <= 0 or #list == 0 then return end
  -- raggruppa i punti nello stesso talento: "3 in Conviction (3/5)"
  local groups = {}
  for i = 1, math.min(unspent, #list) do
    local e = list[i]
    local last = groups[#groups]
    if last and last.name == e.name then
      last.n, last.rank = last.n + 1, e.rank
    else
      table.insert(groups, { name = e.name, n = 1, rank = e.rank })
    end
  end
  local parts = {}
  for _, g in ipairs(groups) do
    table.insert(parts, (g.n > 1 and (g.n .. " in ") or "") .. g.name .. " (" .. g.rank .. "/" .. Talents.MaxRank(g.name) .. ")")
  end
  local why = Why(groups[1].name)
  return "Talento (" .. unspent .. (unspent == 1 and " punto" or " punti") .. "): " .. table.concat(parts, ", "),
    why and (groups[1].name .. ": " .. why) or nil
end

local announced = 0
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:RegisterEvent("CHARACTER_POINTS_CHANGED")
f:RegisterEvent("PLAYER_TALENT_UPDATE")
f:SetScript("OnEvent", function(_, event, lvl)
  if not LevelGuideDB then return end
  if event == "PLAYER_LEVEL_UP" and LevelGuideDB.talents ~= false then
    C_Timer.After(1, function()
      local list, unspent = Talents.Next(1)
      if list[1] and unspent > 0 and announced ~= lvl then
        announced = lvl
        print("|cff33ccffLevelGuide|r: nuovo punto talento, mettilo in |cffffd100" .. list[1].name
          .. "|r (" .. list[1].rank .. "/" .. Talents.MaxRank(list[1].name) .. ", " .. list[1].tree .. ")")
      end
    end)
  end
  if ns.Refresh then ns.Refresh() end
end)

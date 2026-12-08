-- LevelGuide - Consigli sui talenti
-- Ordine dei punti per il levelling, uno per livello dal 10.
-- Quando hai punti talento da spendere, la guida ti dice dove metterli.
-- Fonti: guide Mobalytics (Paladino: Retribution consigliata, Protection, Shockadin; Mago: Arcane).

local ADDON, ns = ...
local Talents = {}
ns.Talents = Talents

-- albero di ogni talento usato nei percorsi (per classe: lo stesso nome puo' stare in classi diverse)
local TREE = { PALADIN = {}, MAGE = {} }
local function trees(class, tree, list) for _, n in ipairs(list) do TREE[class][n] = tree end end
trees("PALADIN", "Holy", { "Divine Strength", "Reverence", "Improved Seals", "Illumination", "Holy Conduit", "Oath of Light",
  "Divine Favor", "Divine Precision", "Holy Shock", "Consecrated Ground", "Boundless Light", "Holy Power", "Light's Vigil" })
trees("PALADIN", "Protection", { "Divine Intellect", "Precision", "Redoubt", "Sacred Duty", "Shield Specialization", "Templar's Bulwark" })
trees("MAGE", "Arcane", { "Improved Channeling", "Missile Barrage", "Arcane Concentration", "Arcane Blast", "Arcane Subtlety",
  "Arcane Wrath", "Arcane Impact", "Arcane Meditation", "Presence of Mind", "Arcane Mind", "Arcane Instability", "Arcane Power" })
trees("MAGE", "Fire", { "Accelerant", "Ignite", "Pyroblast", "Improved Fire Blast", "Incineration", "Heating Up" })
trees("MAGE", "Frost", { "Precision" })
local DEFAULT_TREE = { PALADIN = "Retribution", MAGE = "Arcane" }

-- percorsi: un talento per livello dal 10 (colonna "Leveling Path" delle guide Mobalytics)
-- { talento, quanti punti di fila }; il primo di ogni classe e' quello consigliato
local PATHS = {
  PALADIN = {
    { id = "ret", label = "Retribution (consigliata)", short = "Retribution",
      source = "mobalytics.gg/wow-forever/classes/paladin-leveling-guide (10-60)",
      { "Deflection", 5 }, { "Conviction", 3 }, { "Improved Judgement", 2 }, { "Pursuit of Justice", 2 },
      { "Seal of Command", 1 }, { "Sanctified Judgement", 2 }, { "Two-Handed Weapon Specialization", 3 },
      { "Sacred Arbiter", 1 }, { "Sanctified Judgement", 1 }, { "Vengeance", 3 }, { "Repentance", 1 },
      { "Benediction", 1 }, { "Champion of the Light", 5 }, { "Unsealed Wrath", 1 },
      { "Divine Strength", 5 }, { "Reverence", 2 }, { "Improved Seals", 5 },
      { "Divine Intellect", 5 }, { "Precision", 3 } },
    { id = "prot", label = "Protection (tank, fino al 40)", short = "Protection",
      source = "mobalytics.gg/wow-forever/classes/protection-paladin-leveling-guide-subtle (10-40)",
      { "Benediction", 5 }, { "Sanctified Judgement", 3 }, { "Improved Judgement", 2 }, { "Pursuit of Justice", 2 },
      { "Redoubt", 5 }, { "Precision", 3 }, { "Sacred Duty", 2 }, { "Shield Specialization", 2 },
      { "Templar's Bulwark", 1 }, { "Conviction", 3 }, { "Sacred Arbiter", 1 }, { "Deflection", 2 } },
    { id = "holy", label = "Shockadin (Holy ibrido)", short = "Shockadin",
      source = "mobalytics.gg/wow-forever/classes/shockadin-paladin-leveling-guide-level-1-60-hybrid-whiter (10-60)",
      { "Benediction", 5 }, { "Sanctified Judgement", 3 }, { "Improved Judgement", 2 }, { "Pursuit of Justice", 2 },
      { "Seal of Command", 1 }, { "Divine Strength", 5 }, { "Reverence", 2 }, { "Improved Seals", 3 },
      { "Illumination", 5 }, { "Holy Conduit", 2 }, { "Oath of Light", 1 }, { "Divine Favor", 1 },
      { "Conviction", 3 }, { "Sacred Arbiter", 1 }, { "Divine Precision", 1 }, { "Holy Shock", 1 },
      { "Consecrated Ground", 2 }, { "Boundless Light", 2 }, { "Holy Power", 5 }, { "Light's Vigil", 1 },
      { "Two-Handed Weapon Specialization", 3 } },
  },
  MAGE = {
    { id = "arcane", label = "Arcane (consigliata)", short = "Arcane",
      source = "mobalytics.gg/wow-forever/classes/mage-leveling-guide (10-60)",
      { "Improved Channeling", 5 }, { "Missile Barrage", 2 }, { "Arcane Concentration", 3 }, { "Arcane Blast", 1 },
      { "Arcane Concentration", 2 }, { "Arcane Subtlety", 2 }, { "Arcane Wrath", 1 }, { "Arcane Impact", 3 },
      { "Arcane Meditation", 1 }, { "Presence of Mind", 1 }, { "Arcane Mind", 4 }, { "Arcane Instability", 3 },
      { "Arcane Mind", 1 }, { "Arcane Meditation", 1 }, { "Arcane Power", 1 }, { "Precision", 3 },
      { "Arcane Meditation", 1 }, { "Accelerant", 5 }, { "Ignite", 5 }, { "Pyroblast", 1 },
      { "Improved Fire Blast", 2 }, { "Incineration", 2 }, { "Heating Up", 1 } },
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

-- espande ogni percorso in { talento, rango da raggiungere, albero, motivo }, un elemento per livello
local BUILDS = {}
for class, list in pairs(PATHS) do
  BUILDS[class] = {}
  for _, path in ipairs(list) do
    local b, count = { id = path.id, label = path.label, short = path.short, source = path.source }, {}
    for _, e in ipairs(path) do
      for _ = 1, e[2] do
        count[e[1]] = (count[e[1]] or 0) + 1
        table.insert(b, { e[1], count[e[1]], TREE[class][e[1]] or DEFAULT_TREE[class], WHY[e[1]] })
      end
    end
    table.insert(BUILDS[class], b)
  end
end

-- build disponibili per la classe del personaggio
function Talents.List()
  local _, class = UnitClass("player")
  return BUILDS[class] or {}
end

-- build scelta (LevelGuideDB.talentBuild), altrimenti la prima (consigliata)
local function Build()
  local list = Talents.List()
  local want = LevelGuideDB and LevelGuideDB.talentBuild
  for _, b in ipairs(list) do
    if b.id == want then return b end
  end
  return list[1]
end
Talents.Current = Build

function Talents.Set(id)
  for _, b in ipairs(Talents.List()) do
    if b.id == id then
      LevelGuideDB.talentBuild = id
      return b
    end
  end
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

-- percorso completo della build scelta, con lo stato di ogni punto:
-- { { level, name, rank, max, tree, done }, ... }, build
function Talents.Path()
  local b = Build()
  if not b then return {}, nil end
  local ranks = CurrentRanks() or {}
  local out = {}
  for i, e in ipairs(b) do
    table.insert(out, { level = i + 9, name = e[1], rank = e[2], tree = e[3],
      done = (ranks[e[1]] or 0) >= e[2], max = Talents.MaxRank and Talents.MaxRank(e[1]) or e[2] })
  end
  return out, b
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
  local b = Build()
  return "Talento " .. (b and b.short or "") .. " (" .. unspent .. (unspent == 1 and " punto" or " punti") .. "): " .. table.concat(parts, ", "),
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

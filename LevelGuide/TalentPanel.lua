-- LevelGuide - Pannello "Percorso talenti" accanto alla finestra dei talenti
-- Quando apri i talenti (la finestra del gioco o quella vestita da Daylight UI) compare a destra
-- un pannello con il percorso della build scelta: livello, talento, rango, spuntato se gia' preso.
-- Non tocca la finestra del gioco: e' un frame nostro, agganciato al suo bordo destro.

local ADDON, ns = ...
local Panel = {}
ns.TalentPanel = Panel

local ROWS = 16
local ROW_H = 16
local GAME_FRAMES = { "PlayerTalentFrame", "TalentFrame", "ClassTalentFrame", "PlayerSpellsFrame" }

local frame, host
local offset, auto -- scorrimento (nil = automatico sul prossimo talento)
local HEX = { done = "d4af37", next = "ffffff", later = "8a8f99", tree = "6f7480" }
local function col(hex, s) return "|cff" .. hex .. s .. "|r" end

local function Enabled()
  return LevelGuideDB and LevelGuideDB.talents ~= false and LevelGuideDB.talentPanel ~= false
end

local function Create()
  if frame then return frame end
  frame = CreateFrame("Frame", "LevelGuideTalentPanel", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  frame:SetSize(250, 46 + ROWS * ROW_H)
  frame:SetFrameStrata("HIGH")
  frame:EnableMouse(true)
  if frame.SetBackdrop then
    frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    frame:SetBackdropColor(0.078, 0.078, 0.090, 0.94)
    frame:SetBackdropBorderColor(0.2, 0.2, 0.23, 1)
  end

  frame.accent = frame:CreateTexture(nil, "ARTWORK")
  frame.accent:SetTexture("Interface\\Buttons\\WHITE8X8")
  frame.accent:SetPoint("TOPLEFT", 1, -1)
  frame.accent:SetPoint("TOPRIGHT", -1, -1)
  frame.accent:SetHeight(2)
  local c = (ns.Arrow and ns.Arrow.color) or { 0.96, 0.55, 0.73 }
  frame.accent:SetVertexColor(c[1], c[2], c[3])

  frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.title:SetPoint("TOPLEFT", 10, -9)
  frame.title:SetTextColor(1, 1, 1)

  frame.sub = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  frame.sub:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -2)
  frame.sub:SetTextColor(0.55, 0.58, 0.65)

  frame.rows = {}
  for i = 1, ROWS do
    local r = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r:SetPoint("TOPLEFT", 10, -40 - (i - 1) * ROW_H)
    r:SetPoint("RIGHT", -8, 0)
    r:SetJustifyH("LEFT")
    r:SetWordWrap(false)
    frame.rows[i] = r
  end

  -- rotella: scorre il percorso
  frame:EnableMouseWheel(true)
  frame:SetScript("OnMouseWheel", function(self, delta)
    offset = (offset or auto or 0) - delta * 3
    Panel.Update()
  end)

  -- skin di Daylight, se c'e'
  local D = ns.Daylight
  if D and D.API and D.API.Skin then pcall(D.API.Skin, frame, { window = true }) end
  if D and D.API and D.API.Font then
    local ok, font = pcall(D.API.Font)
    if ok and type(font) == "string" then
      frame.title:SetFont(font, 13, "")
      for _, r in ipairs(frame.rows) do r:SetFont(font, 11, "") end
    end
  end
  frame:Hide()
  return frame
end

function Panel.Update()
  if not frame or not frame:IsShown() or not ns.Talents then return end
  local path, build = ns.Talents.Path()
  frame.title:SetText("Percorso talenti")
  frame.sub:SetText(build and (build.label .. "  -  /lg talenti per cambiarla") or "nessuna build per questa classe")
  -- primo punto non preso
  local first = #path + 1
  for i, e in ipairs(path) do
    if not e.done then first = i; break end
  end
  auto = math.max(0, first - 4)
  local maxOff = math.max(0, #path - ROWS)
  local off = math.min(math.max(offset or auto, 0), maxOff)
  if offset then offset = off end
  local lvl = UnitLevel("player") or 1
  for i = 1, ROWS do
    local e = path[off + i]
    local r = frame.rows[i]
    if e then
      local txt = e.level .. "  " .. e.name .. " " .. e.rank .. "/" .. e.max
      local mark
      if e.done then
        mark = col(HEX.done, "|TInterface\\RaidFrame\\ReadyCheck-Ready:11:11:0:0|t " .. txt)
      elseif off + i == first then
        mark = col(HEX.next, "> " .. txt) .. (e.level <= lvl and col(HEX.done, "  (ora)") or "")
      else
        mark = col(HEX.later, "   " .. txt)
      end
      r:SetText(mark .. "  " .. col(HEX.tree, e.tree))
    else
      r:SetText("")
    end
  end
end

-- aggancia il pannello alla finestra dei talenti aperta
local function Show(target)
  if not Enabled() then return end
  Create()
  host = target
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT", target, "TOPRIGHT", 4, 0)
  frame:SetScale(1)
  offset = nil
  frame:Show()
  Panel.Update()
end

local function Hide()
  host = nil
  if frame then frame:Hide() end
end

local function FindHost()
  for _, name in ipairs(GAME_FRAMES) do
    local f = _G[name]
    if f and f.IsShown and f:IsShown() then return f end
  end
  return Panel.daylightHost and Panel.daylightHost:IsShown() and Panel.daylightHost or nil
end

-- Daylight UI: la sua finestra dei talenti arriva come "window" in Paint; la riconosciamo dal nome
function Panel.WatchDaylight(my)
  if not (my and my.Paint) then return end
  pcall(my.Paint, "window", function(win, parts, info)
    local name = info and info.name
    if type(name) == "string" and name:lower():find("talent") then Panel.daylightHost = win end
  end)
end

-- controllo leggero: compare/sparisce insieme alla finestra dei talenti
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, e)
  acc = acc + e
  if acc < 0.25 or not LevelGuideDB then return end
  acc = 0
  if host == UIParent then return end -- aperto a mano con /lg talenti pannello
  local h = Enabled() and FindHost() or nil
  if h and h ~= host then Show(h)
  elseif not h and host then Hide() end
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("CHARACTER_POINTS_CHANGED")
ev:RegisterEvent("PLAYER_TALENT_UPDATE")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:SetScript("OnEvent", function() Panel.Update() end)

-- /lg talenti pannello: lo mostra da solo (anche senza la finestra dei talenti)
function Panel.Toggle()
  Create()
  if frame:IsShown() then Hide()
  else
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 260, 0)
    host = UIParent
    frame:Show()
    Panel.Update()
  end
end

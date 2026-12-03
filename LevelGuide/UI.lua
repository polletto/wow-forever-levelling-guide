-- LevelGuide - Finestra della guida (stile moderno: flat, scuro, bordi sottili)

local ADDON, ns = ...
local UI = {}
ns.UI = UI

local WHITE = "Interface\\Buttons\\WHITE8X8"
local FONT = "Fonts\\ARIALN.TTF"
local FONT_TITLE = "Fonts\\FRIZQT__.TTF"
local WIDTH = 330

-- palette
-- stile ispirato a Daylight UI: scuro morbido (#141417), niente bordi duri,
-- accento nel colore della classe, obiettivi completati che diventano oro.
local C = {
  bg      = { 0.078, 0.078, 0.090, 0.82 },   -- #141417
  header  = { 0.105, 0.105, 0.122, 0.90 },
  border  = { 1, 1, 1, 0.05 },
  accent  = { 0.96, 0.55, 0.73 },              -- sovrascritto col colore di classe
  muted   = { 0.55, 0.58, 0.65 },
  barBg   = { 0.12, 0.13, 0.16, 1 },
}
local HEX = {
  a    = "ffd34d", -- accetta
  c    = "ff8a3d", -- completa
  t    = "4cd964", -- consegna
  done = "f2c14e", -- oro: obiettivo fatto
  text = "e6e8ee",
  info = "8f96a3",
  lvl  = "c58bff",
}
local function col(hex, s) return "|cff" .. hex .. s .. "|r" end
-- quadratino colorato (texture, cosi' non dipende dai glifi del font)
local function dot(hex)
  local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
  return string.format("|T%s:7:7:0:0:8:8:0:8:0:8:%d:%d:%d|t", "Interface\\Buttons\\WHITE8X8", r, g, b)
end

local frame

------------------------------------------------------------------------
-- Helper grafici
------------------------------------------------------------------------
local function Fill(parent, layer, c)
  local t = parent:CreateTexture(nil, layer or "BACKGROUND")
  t:SetTexture(WHITE)
  t:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
  return t
end

-- bordo da 1 pixel
local chrome = {}   -- sfondo/ombra/bordi propri: nascosti se la skin la fa Daylight UI
local texts = {}    -- { fontstring, size, flags } per poter cambiare font

local function Border(f, c)
  c = c or C.border
  local function edge() local e = Fill(f, "BORDER", c); table.insert(chrome, e); return e end
  local t, b, l, r = edge(), edge(), edge(), edge()
  t:SetPoint("TOPLEFT", -1, 1);    t:SetPoint("TOPRIGHT", 1, 1);       t:SetHeight(1)
  b:SetPoint("BOTTOMLEFT", -1, -1); b:SetPoint("BOTTOMRIGHT", 1, -1);  b:SetHeight(1)
  l:SetPoint("TOPLEFT", -1, 1);    l:SetPoint("BOTTOMLEFT", -1, -1);   l:SetWidth(1)
  r:SetPoint("TOPRIGHT", 1, 1);    r:SetPoint("BOTTOMRIGHT", 1, -1);   r:SetWidth(1)
end

local function Text(parent, size, font, flags)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(font or FONT, size, flags or "")
  table.insert(texts, { fs, size, flags or "" })
  fs:SetShadowOffset(1, -1)
  fs:SetShadowColor(0, 0, 0, 0.8)
  fs:SetJustifyH("LEFT")
  return fs
end

-- pulsante flat con icona testuale
local function FlatButton(parent, label, tip, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(22, 18)
  b.bg = Fill(b, "BACKGROUND", { 1, 1, 1, 0.06 })
  b.bg:SetAllPoints()
  b.txt = Text(b, 12, FONT, "")
  b.txt:SetPoint("CENTER", 0, 0)
  b.txt:SetText(label)
  b.txt:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
  b:SetScript("OnEnter", function(self)
    self.bg:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 0.35)
    self.txt:SetTextColor(1, 1, 1)
    GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(tip, 1, 1, 1); GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function(self)
    self.bg:SetVertexColor(1, 1, 1, 0.06)
    self.txt:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
    GameTooltip:Hide()
  end)
  b:SetScript("OnClick", onClick)
  return b
end

------------------------------------------------------------------------
-- Testo del passo
------------------------------------------------------------------------
local ICON_OK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12:0:0|t"

local function QuestLines(lines, label, hex, quests, stepIndex, kind)
  if not quests or #quests == 0 then return end
  for _, q in ipairs(quests) do
    local name = ns.QuestName(q)
    local st = ns.QuestState(stepIndex, q)
    local ok = (kind == "a" and st) or (kind == "c" and (st == "complete" or st == "done")) or (kind == "t" and st == "done")
    if ok then
      table.insert(lines, ICON_OK .. " " .. col(HEX.done, label .. "  " .. name))
    else
      table.insert(lines, dot(hex) .. " " .. col(hex, label) .. "  " .. col(HEX.text, name)) -- ■
      -- obiettivi dal registro missioni (es. "Cloven Hoof: 0/1")
      if kind ~= "a" then
        local e = ns.questLog and ns.questLog[ns.key(q)]
        local objs = e and e.id and C_QuestLog and C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(e.id)
        for _, o in ipairs(objs or {}) do
          if o.text and o.text ~= "" then
            table.insert(lines, "      " .. col(o.finished and HEX.done or HEX.info, o.text))
          end
        end
      end
    end
  end
end

local function StepLines(step, i)
  local lines = {}
  QuestLines(lines, "Fai gli obiettivi di", HEX.c, step.c, i, "c")
  QuestLines(lines, "Consegna", HEX.t, step.t, i, "t")
  QuestLines(lines, "Accetta", HEX.a, step.a, i, "a")
  if step.lvl then table.insert(lines, dot(HEX.lvl) .. " " .. col(HEX.lvl, "Livello") .. "  " .. col(HEX.text, "raggiungi il " .. step.lvl)) end
  return table.concat(lines, "\n")
end

local function Summary(step)
  local n = 0
  for _, k in ipairs({ "a", "c", "t" }) do n = n + (step[k] and #step[k] or 0) end
  local first = (step.t and step.t[1] and ("Consegna " .. ns.QuestName(step.t[1])))
    or (step.c and step.c[1] and ("Completa " .. ns.QuestName(step.c[1])))
    or (step.a and step.a[1] and ("Accetta " .. ns.QuestName(step.a[1])))
    or step.text or step.npc or ""
  if n > 1 then first = first .. "  (+" .. (n - 1) .. ")" end
  return first
end

------------------------------------------------------------------------
-- Creazione finestra
------------------------------------------------------------------------
function UI.Create()
  if frame then return end
  frame = CreateFrame("Frame", "LevelGuideFrame", UIParent)
  frame:SetSize(WIDTH, 160)
  frame:SetPoint("RIGHT", UIParent, "RIGHT", -60, 120)
  frame:SetFrameStrata("MEDIUM")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    LevelGuideDB.pos = { p, rp, x, y }
  end)
  if LevelGuideDB.pos then
    local a = LevelGuideDB.pos
    frame:ClearAllPoints()
    frame:SetPoint(a[1], UIParent, a[2], a[3], a[4])
  end
  frame:SetScale(LevelGuideDB.scale or 1)

  -- colore di classe come accento
  local _, class = UnitClass("player")
  local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if cc then C.accent = { cc.r, cc.g, cc.b } end

  -- ombra morbida attorno alla finestra
  for i = 1, 4 do
    local sh = Fill(frame, "BACKGROUND", { 0, 0, 0, 0.10 })
    sh:SetPoint("TOPLEFT", -i * 2, i * 2)
    sh:SetPoint("BOTTOMRIGHT", i * 2, -i * 2)
    sh:SetDrawLayer("BACKGROUND", -8)
    table.insert(chrome, sh)
  end
  local bg = Fill(frame, "BACKGROUND", C.bg); bg:SetAllPoints()
  table.insert(chrome, bg)
  Border(frame)

  -- barra laterale colorata
  frame.accent = Fill(frame, "ARTWORK", { C.accent[1], C.accent[2], C.accent[3], 0.9 })
  frame.accent:SetPoint("TOPLEFT"); frame.accent:SetPoint("BOTTOMLEFT"); frame.accent:SetWidth(2)

  -- header
  local header = CreateFrame("Frame", nil, frame)
  header:SetPoint("TOPLEFT"); header:SetPoint("TOPRIGHT"); header:SetHeight(24)
  local hbg = Fill(header, "BACKGROUND", C.header); hbg:SetAllPoints()
  frame.hbg = hbg
  frame.header = header

  frame.title = Text(header, 12, FONT_TITLE, "")
  frame.title:SetPoint("LEFT", 10, 0)
  frame.title:SetTextColor(1, 1, 1)

  frame.counter = Text(header, 11, FONT)
  frame.counter:SetTextColor(C.muted[1], C.muted[2], C.muted[3])

  frame.closeBtn = FlatButton(header, "x", "Nascondi (/lg per riaprire)", function() UI.Toggle() end)
  frame.closeBtn:SetPoint("RIGHT", -4, 0)
  frame.nextBtn = FlatButton(header, ">", "Passo successivo", ns.Next)
  frame.nextBtn:SetPoint("RIGHT", frame.closeBtn, "LEFT", -3, 0)
  frame.prevBtn = FlatButton(header, "<", "Passo precedente", ns.Prev)
  frame.prevBtn:SetPoint("RIGHT", frame.nextBtn, "LEFT", -2, 0)
  frame.counter:SetPoint("RIGHT", frame.prevBtn, "LEFT", -8, 0)

  -- barra di avanzamento della guida
  local bar = CreateFrame("StatusBar", nil, frame)
  bar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
  bar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
  bar:SetHeight(2)
  bar:SetStatusBarTexture(WHITE)
  bar:SetStatusBarColor(C.accent[1], C.accent[2], C.accent[3])
  local barBg = Fill(bar, "BACKGROUND", C.barBg); barBg:SetAllPoints()
  frame.bar = bar

  -- zona / range livelli
  frame.zone = Text(frame, 11, FONT)
  frame.zone:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 12, -8)
  frame.zone:SetTextColor(C.accent[1], C.accent[2], C.accent[3])

  frame.range = Text(frame, 11, FONT)
  frame.range:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", -10, -8)
  frame.range:SetJustifyH("RIGHT")
  frame.range:SetTextColor(C.muted[1], C.muted[2], C.muted[3])

  -- obiettivi
  frame.body = Text(frame, 13, FONT)
  frame.body:SetPoint("TOPLEFT", frame.zone, "BOTTOMLEFT", 0, -6)
  frame.body:SetWidth(WIDTH - 24)
  frame.body:SetSpacing(3)

  -- nota
  frame.note = Text(frame, 12, FONT)
  frame.note:SetPoint("TOPLEFT", frame.body, "BOTTOMLEFT", 0, -6)
  frame.note:SetWidth(WIDTH - 24)
  frame.note:SetTextColor(0.85, 0.87, 0.92)
  frame.note:SetSpacing(2)

  -- NPC + coordinate
  frame.where = Text(frame, 11, FONT)
  frame.where:SetPoint("TOPLEFT", frame.note, "BOTTOMLEFT", 0, -6)
  frame.where:SetWidth(WIDTH - 24)
  frame.where:SetTextColor(C.muted[1], C.muted[2], C.muted[3])

  -- separatore + passo successivo
  frame.sep = Fill(frame, "ARTWORK", { 1, 1, 1, 0.07 })
  frame.sep:SetHeight(1)
  frame.sep:SetPoint("TOPLEFT", frame.where, "BOTTOMLEFT", 0, -8)
  frame.sep:SetPoint("RIGHT", frame, "RIGHT", -10, 0)

  frame.nextText = Text(frame, 11, FONT)
  frame.nextText:SetPoint("TOPLEFT", frame.sep, "BOTTOMLEFT", 0, -6)
  frame.nextText:SetWidth(WIDTH - 24)
  frame.nextText:SetWordWrap(false)
  frame.nextText:SetSpacing(3)
  frame.nextText:SetTextColor(0.45, 0.48, 0.54)

  -- lampeggio sul cambio passo
  frame.flash = Fill(frame, "ARTWORK", { C.accent[1], C.accent[2], C.accent[3], 0 })
  frame.flash:SetAllPoints()
  frame.flash:SetBlendMode("ADD")

  -- in combattimento la guida si dissolve (come Daylight), poi riappare
  local fader = CreateFrame("Frame")
  fader:RegisterEvent("PLAYER_REGEN_DISABLED")
  fader:RegisterEvent("PLAYER_REGEN_ENABLED")
  fader:SetScript("OnEvent", function(_, ev)
    if not frame:IsShown() then return end
    if ns.Daylight and ns.Daylight.fades then return end -- ci pensa Daylight UI
    if ev == "PLAYER_REGEN_DISABLED" then
      UIFrameFadeOut(frame, 0.4, frame:GetAlpha(), 0.15)
      if ns.Arrow and ns.Arrow.Fade then ns.Arrow.Fade(0.35) end
    else
      UIFrameFadeIn(frame, 0.6, frame:GetAlpha(), 1)
      if ns.Arrow and ns.Arrow.Fade then ns.Arrow.Fade(1) end
    end
  end)

  if LevelGuideDB.hidden then frame:Hide() end
end

function UI.Flash()
  if not frame then return end
  -- il contenuto del nuovo passo appare in dissolvenza
  if not InCombatLockdown() then
    for _, fs in ipairs({ frame.body, frame.note, frame.where }) do UIFrameFadeIn(fs, 0.35, 0, 1) end
  end
  local t = 0
  frame:SetScript("OnUpdate", function(self, e)
    t = t + e
    local a = math.max(0, 0.18 - t * 0.4)
    self.flash:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], a)
    if a <= 0 then self:SetScript("OnUpdate", nil) end
  end)
  PlaySound(SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_SELECT or 875)
end

function UI.Update()
  if not frame then return end
  local g = ns.GetGuide()
  if not g then
    frame.title:SetText("LevelGuide")
    frame.body:SetText("Nessuna guida per questo personaggio.\nScrivi /lg guide per l'elenco.")
    return
  end
  local i = LevelGuideCharDB.step
  local step = g.steps[i]

  frame.title:SetText(g.title)
  frame.counter:SetText(i .. " / " .. #g.steps)
  frame.bar:SetMinMaxValues(0, #g.steps)
  frame.bar:SetValue(i - 1)
  frame.zone:SetText((step.zone or g.zone or ""):upper())
  frame.range:SetText(step.range and ("Lv " .. step.range) or ("Lv " .. UnitLevel("player")))

  local body = StepLines(step, i)
  -- quest mancante: indica dove prenderla (come RestedXP)
  local missing, pickup = ns.MissingPickup(i)
  if missing then
    local where = pickup and (pickup.npc and pickup.npc:gsub(" / .*", "") or pickup.zone) or nil
    local line = "|cffff5a5aTi manca:|r " .. col(HEX.text, missing)
    if pickup then
      line = line .. "\n|cffff5a5a   > |r" .. col(HEX.info, "prendila da " .. (where or "?")
        .. (pickup.zone and (" (" .. pickup.zone .. ")") or "") .. ": il segnalino ti porta li'")
    else
      line = line .. "\n" .. col(HEX.info, "   non e' nel percorso: cercala nel registro o salta il passo")
    end
    body = line .. "\n" .. body
  end
  -- punti talento da spendere
  if ns.Talents then
    local tl, why = ns.Talents.Line()
    if tl then
      body = "|cffffd100" .. tl .. "|r" .. (why and ("\n" .. col(HEX.info, "   " .. why)) or "") .. "\n" .. body
    end
  end
  -- meta lontana: prendi il volo
  local fl = ns.flight
  if fl then
    body = "|cff66ccff" .. "Volo:|r " .. col(HEX.text, "vai da " .. fl.from.npc .. " a " .. fl.from.name
      .. " e vola a " .. fl.to.name .. " (" .. fl.to.zone .. ")")
      .. "\n" .. col(HEX.info, "   il segnalino ti porta al maestro di volo; quando atterri ti porta alla meta") .. "\n" .. body
  end
  frame.body:SetText(body)
  frame.body:SetShown(body ~= "")

  frame.note:SetText(step.text or "")

  local where = {}
  if step.npc then table.insert(where, step.npc) end
  if step.x then table.insert(where, string.format("%.1f, %.1f", step.x, step.y)) end
  frame.where:SetText(#where > 0 and table.concat(where, "  \194\183  ") or "") -- ⌖

  -- prossimi passi (come la lista di RestedXP)
  local upcoming = {}
  for j = i + 1, math.min(#g.steps, i + 3) do
    local alpha = j == i + 1 and "9aa0ab" or "6b7079"
    table.insert(upcoming, "|cff" .. alpha .. (j - i == 1 and "POI  " or "        ") .. "\194\183  " .. Summary(g.steps[j]) .. "|r")
  end
  frame.nextText:SetText(#upcoming > 0 and table.concat(upcoming, "\n") or "Ultimo passo della guida")

  local h = 24 + 2 + 8
    + frame.zone:GetStringHeight() + 6
    + (body ~= "" and frame.body:GetStringHeight() or 0) + 6
    + frame.note:GetStringHeight() + 6
    + frame.where:GetStringHeight() + 8 + 1 + 6
    + frame.nextText:GetStringHeight() + 10
  frame:SetHeight(math.max(100, h))
end

-- Integrazione Daylight UI: font, colore d'accento e skin della finestra
function UI.ApplyDaylight(opts)
  if not frame then return end
  if opts.font then
    for _, t in ipairs(texts) do pcall(t[1].SetFont, t[1], opts.font, t[2], t[3]) end
  end
  if opts.accent then
    C.accent = { opts.accent[1], opts.accent[2], opts.accent[3] }
    frame.accent:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 0.9)
    frame.bar:SetStatusBarColor(C.accent[1], C.accent[2], C.accent[3])
    frame.zone:SetTextColor(C.accent[1], C.accent[2], C.accent[3])
  end
  if opts.skinned then
    for _, t in ipairs(chrome) do t:Hide() end
    frame.hbg:SetVertexColor(1, 1, 1, 0.03)
  end
  UI.Update()
end

function UI.Toggle()
  if not frame then return end
  if frame:IsShown() then frame:Hide() else frame:Show() end
  LevelGuideDB.hidden = not frame:IsShown()
end

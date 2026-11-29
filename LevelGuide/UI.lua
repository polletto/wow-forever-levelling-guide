-- LevelGuide - Finestra della guida

local ADDON, ns = ...
local UI = {}
ns.UI = UI

local frame
local WIDTH = 340

local COLORS = {
  a    = "|cffffd100",  -- accetta
  c    = "|cffff8040",  -- completa
  t    = "|cff40ff40",  -- consegna
  done = "|cff808080",
  info = "|cffbbbbbb",
}

local function Line(label, color, quests, stepIndex, kind)
  if not quests or #quests == 0 then return nil end
  local parts = {}
  for _, q in ipairs(quests) do
    local name = type(q) == "number" and ("Quest #" .. q) or q
    local st = ns.QuestState(stepIndex, q)
    local ok = (kind == "a" and st) or (kind == "c" and (st == "complete" or st == "done")) or (kind == "t" and st == "done")
    if ok then
      table.insert(parts, COLORS.done .. "|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t " .. name .. "|r")
    else
      table.insert(parts, "|cffffffff" .. name .. "|r")
    end
  end
  return color .. label .. "|r " .. table.concat(parts, ", ")
end

local function StepText(step, i)
  local lines = {}
  local function add(l) if l then table.insert(lines, l) end end
  add(Line("Accetta:", COLORS.a, step.a, i, "a"))
  add(Line("Completa:", COLORS.c, step.c, i, "c"))
  add(Line("Consegna:", COLORS.t, step.t, i, "t"))
  if step.lvl then add(COLORS.c .. "Livella fino al " .. step.lvl .. "|r") end
  if step.text then add("|cffffffff" .. step.text .. "|r") end
  local where = {}
  if step.npc then table.insert(where, step.npc) end
  if step.x then table.insert(where, string.format("(%.1f, %.1f)", step.x, step.y)) end
  if #where > 0 then add(COLORS.info .. table.concat(where, " ") .. "|r") end
  return table.concat(lines, "\n")
end

function UI.Create()
  if frame then return end
  frame = CreateFrame("Frame", "LevelGuideFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  frame:SetSize(WIDTH, 150)
  frame:SetPoint("RIGHT", UIParent, "RIGHT", -60, 120)
  frame:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
  })
  frame:SetBackdropColor(0, 0, 0, 0.75)
  frame:SetBackdropBorderColor(0.2, 0.8, 1, 0.9)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:SetClampedToScreen(true)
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

  frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.title:SetPoint("TOPLEFT", 10, -9)
  frame.title:SetPoint("RIGHT", -70, 0)
  frame.title:SetJustifyH("LEFT")

  frame.counter = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  frame.counter:SetPoint("TOPRIGHT", -10, -10)

  frame.zone = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  frame.zone:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -3)
  frame.zone:SetTextColor(0.6, 0.85, 1)

  frame.body = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  frame.body:SetPoint("TOPLEFT", frame.zone, "BOTTOMLEFT", 0, -6)
  frame.body:SetWidth(WIDTH - 20)
  frame.body:SetJustifyH("LEFT")
  frame.body:SetSpacing(2)

  frame.nextText = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.nextText:SetPoint("TOPLEFT", frame.body, "BOTTOMLEFT", 0, -8)
  frame.nextText:SetWidth(WIDTH - 80)
  frame.nextText:SetJustifyH("LEFT")

  local function Btn(label, onClick, tip)
    local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    b:SetSize(28, 20)
    b:SetText(label)
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(tip); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    return b
  end
  frame.nextBtn = Btn(">", ns.Next, "Passo successivo")
  frame.nextBtn:SetPoint("BOTTOMRIGHT", -8, 8)
  frame.prevBtn = Btn("<", ns.Prev, "Passo precedente")
  frame.prevBtn:SetPoint("RIGHT", frame.nextBtn, "LEFT", -2, 0)

  -- lampeggio quando il passo cambia
  frame.flash = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
  frame.flash:SetAllPoints()
  frame.flash:SetColorTexture(0.2, 0.8, 1, 0)

  if LevelGuideDB.hidden then frame:Hide() end
end

function UI.Flash()
  if not frame then return end
  local t = 0
  frame.flash:SetAlpha(1)
  frame:SetScript("OnUpdate", function(self, e)
    t = t + e
    local a = math.max(0, 0.35 - t)
    self.flash:SetColorTexture(0.2, 0.8, 1, a)
    if a <= 0 then self:SetScript("OnUpdate", nil) end
  end)
  PlaySound(SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_SELECT or 875)
end

function UI.Update()
  if not frame then return end
  local g = ns.GetGuide()
  if not g then
    frame.title:SetText("LevelGuide")
    frame.body:SetText("Nessuna guida per questo personaggio.\n/lg guide per l'elenco.")
    return
  end
  local i = LevelGuideCharDB.step
  local step = g.steps[i]
  frame.title:SetText(g.title)
  frame.counter:SetText(i .. "/" .. #g.steps)
  frame.zone:SetText((step.zone or g.zone or "") .. (step.range and ("  |cffaaaaaa[" .. step.range .. "]|r") or ""))
  frame.body:SetText(StepText(step, i))
  local nxt = g.steps[i + 1]
  if nxt then
    local s = StepText(nxt, i + 1):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("\n", " - ")
    frame.nextText:SetText("Poi: " .. s)
  else
    frame.nextText:SetText("")
  end
  local h = 40 + frame.zone:GetStringHeight() + frame.body:GetStringHeight() + frame.nextText:GetStringHeight() + 20
  frame:SetHeight(math.max(110, h))
end

function UI.Toggle()
  if not frame then return end
  if frame:IsShown() then frame:Hide() else frame:Show() end
  LevelGuideDB.hidden = not frame:IsShown()
end

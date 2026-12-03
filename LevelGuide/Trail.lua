-- LevelGuide - Scia di puntini verso il segnalino (stile Daylight UI)
-- Gli addon non possono disegnare sul terreno: la scia si disegna sullo schermo, dai piedi del personaggio
-- fino alla posizione del segnalino nativo (C_Navigation), con puntini che rimpiccioliscono in lontananza
-- e scorrono verso la meta.

local ADDON, ns = ...

local DOTS = 16
local SPEED = 0.35          -- velocita' dello scorrimento
local FOOT_Y = 0.36         -- altezza dei piedi del personaggio (frazione dello schermo dal basso)

local trail = CreateFrame("Frame", "LevelGuideTrail", UIParent)
trail:SetAllPoints(UIParent)
trail:SetFrameStrata("BACKGROUND")
trail:EnableMouse(false)

local dots = {}
for i = 1, DOTS do
  local t = trail:CreateTexture(nil, "ARTWORK")
  t:SetTexture("Interface\\Buttons\\WHITE8X8")
  t:SetRotation(math.rad(45))          -- quadratino ruotato = rombo
  t:SetBlendMode("ADD")
  t:Hide()
  dots[i] = t
end

local color = { 0.96, 0.55, 0.73 }
local phase = 0
local combatAlpha = 1

local function NavFrame()
  if not (C_Navigation and C_Navigation.GetFrame) then return end
  local f = C_Navigation.GetFrame()
  if f and f:IsVisible() then return f end
end

local function HideAll() for i = 1, DOTS do dots[i]:Hide() end end

trail:SetScript("OnUpdate", function(_, e)
  -- con Daylight UI la scia la disegna gia' Daylight verso il segnalino: la nostra si spegne
  if not LevelGuideDB or LevelGuideDB.trail == false or ns.Daylight then HideAll(); return end
  local nav = NavFrame()
  if not nav then HideAll(); return end
  local tx, ty = nav:GetCenter()
  if not tx then HideAll(); return end
  local scale = nav:GetEffectiveScale() / UIParent:GetEffectiveScale()
  tx, ty = tx * scale, ty * scale

  local w, h = UIParent:GetWidth(), UIParent:GetHeight()
  local sx, sy = w / 2, h * FOOT_Y
  local dx, dy = tx - sx, ty - sy
  local len = math.sqrt(dx * dx + dy * dy)
  if len < 40 then HideAll(); return end

  phase = (phase + e * SPEED) % 1
  for i = 1, DOTS do
    local p = ((i - 1) + phase) / DOTS          -- 0 = piedi, 1 = segnalino
    local d = dots[i]
    if p < 0.06 or p > 0.94 then
      d:Hide()
    else
      -- prospettiva: piu' lontano = piu' piccolo e trasparente
      local size = 9 - 5 * p
      local fadeIn = math.min(1, (p - 0.06) / 0.12)
      local fadeOut = math.min(1, (0.94 - p) / 0.12)
      d:SetSize(size, size)
      d:ClearAllPoints()
      d:SetPoint("CENTER", UIParent, "BOTTOMLEFT", sx + dx * p, sy + dy * p)
      d:SetVertexColor(color[1], color[2], color[3], 0.75 * fadeIn * fadeOut * combatAlpha)
      d:Show()
    end
  end
end)

trail:RegisterEvent("PLAYER_LOGIN")
trail:RegisterEvent("PLAYER_REGEN_DISABLED")
trail:RegisterEvent("PLAYER_REGEN_ENABLED")
trail:SetScript("OnEvent", function(_, ev)
  if ev == "PLAYER_LOGIN" then
    local _, class = UnitClass("player")
    local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if cc then color = { cc.r, cc.g, cc.b } end
  elseif ev == "PLAYER_REGEN_DISABLED" then
    combatAlpha = 0.2
  else
    combatAlpha = 1
  end
end)

-- LevelGuide - Navigazione
-- 1) Segnalino nativo del gioco (rombo nel mondo con la distanza), se il client lo supporta.
-- 2) Freccia propria come riserva: quando il segnalino nativo non c'e' o la meta e' su un altro continente.

local ADDON, ns = ...
local Arrow = {}
ns.Arrow = Arrow

local ARRIVE_YARDS = 12
local frame, target
local targetWorld, targetContinent

local function WorldPos(mapID, x, y)
  if not (C_Map and C_Map.GetWorldPosFromMapPos and mapID and x and y) then return end
  local cont, pos = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x / 100, y / 100))
  if cont and pos then return cont, pos.x, pos.y end
end

local function ZoneName(mapID)
  local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
  return info and info.name or "?"
end

-- segnalino nativo (come il pin "Traccia" sulla mappa del mondo)
local function HasNative()
  return LevelGuideDB.nativePin ~= false and C_Map and C_Map.SetUserWaypoint and C_SuperTrack
    and C_SuperTrack.SetSuperTrackedUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
end

local nativeSet = false
local function SetNative(step)
  if not HasNative() then return false end
  if step and step.map and step.x then
    if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(step.map) then return false end
    local ok = pcall(function()
      C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(step.map, step.x / 100, step.y / 100))
      C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end)
    nativeSet = ok
    return ok
  elseif nativeSet then
    if C_Map.ClearUserWaypoint then C_Map.ClearUserWaypoint() end
    nativeSet = false
  end
  return false
end

local function PlayerWorldPos()
  local mapID = C_Map.GetBestMapForUnit("player")
  if not mapID then return end
  local p = C_Map.GetPlayerMapPosition(mapID, "player")
  if not p then return end -- in istanza la posizione non e' disponibile
  local px, py = p:GetXY()
  local cont, wx, wy = WorldPos(mapID, px * 100, py * 100)
  return cont, wx, wy
end

-- ritorna distanza in yard e angolo relativo alla direzione del personaggio
local function Compute()
  if not targetWorld then return end
  local cont, px, py = PlayerWorldPos()
  if not cont then return end
  if cont ~= targetContinent then return nil, nil, true end
  local dx, dy = targetWorld[1] - px, targetWorld[2] - py -- x = nord, y = ovest
  local dist = math.sqrt(dx * dx + dy * dy)
  local angle = math.atan2(dy, dx)                         -- radianti in senso antiorario dal nord
  local facing = GetPlayerFacing and GetPlayerFacing()
  if not facing then return dist end
  return dist, angle - facing
end

function Arrow.IsArrived(step)
  if not (step and step.map and step.x) then return false end
  local cont, tx, ty = WorldPos(step.map, step.x, step.y)
  local pc, px, py = PlayerWorldPos()
  if not (cont and pc) or cont ~= pc then return false end
  local dx, dy = tx - px, ty - py
  return math.sqrt(dx * dx + dy * dy) <= ARRIVE_YARDS
end

function Arrow.Create()
  if frame then return end
  local _, class = UnitClass("player")
  local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  Arrow.color = cc and { cc.r, cc.g, cc.b } or { 0.96, 0.55, 0.73 }
  frame = CreateFrame("Button", "LevelGuideArrow", UIParent)
  frame:SetSize(60, 90)
  frame:SetPoint("CENTER", UIParent, "CENTER", 0, 180)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    LevelGuideDB.arrowPos = { p, rp, x, y }
  end)
  if LevelGuideDB.arrowPos then
    local a = LevelGuideDB.arrowPos
    frame:ClearAllPoints()
    frame:SetPoint(a[1], UIParent, a[2], a[3], a[4])
  end

  -- alone scuro dietro la freccia
  frame.glow = frame:CreateTexture(nil, "BACKGROUND")
  frame.glow:SetTexture("Interface\\Buttons\\WHITE8X8")
  frame.glow:SetVertexColor(0.078, 0.078, 0.090, 0.55)
  frame.glow:SetSize(46, 46)
  frame.glow:SetPoint("TOP", 0, -4)
  if frame.glow.SetMask then frame.glow:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask") end

  frame.tex = frame:CreateTexture(nil, "ARTWORK")
  frame.tex:SetTexture("Interface\\Minimap\\MinimapArrow")
  frame.tex:SetSize(54, 54)
  frame.tex:SetPoint("CENTER", frame.glow, "CENTER")

  frame.dist = frame:CreateFontString(nil, "OVERLAY")
  frame.dist:SetFont("Fonts\\ARIALN.TTF", 15, "OUTLINE")
  frame.dist:SetPoint("TOP", frame.glow, "BOTTOM", 0, -3)

  frame.label = frame:CreateFontString(nil, "OVERLAY")
  frame.label:SetFont("Fonts\\ARIALN.TTF", 11, "OUTLINE")
  frame.label:SetPoint("TOP", frame.dist, "BOTTOM", 0, -1)
  frame.label:SetTextColor(0.55, 0.58, 0.65)
  frame.label:SetWidth(180)
  frame.label:SetWordWrap(false)

  local elapsed = 0
  frame:SetScript("OnUpdate", function(self, e)
    elapsed = elapsed + e
    if elapsed < 0.05 then return end
    elapsed = 0
    local dist, rel, otherCont = Compute()
    if otherCont then
      self.tex:SetVertexColor(0.6, 0.6, 0.6)
      self.tex:SetRotation(0)
      self.dist:SetText("Vai a " .. ZoneName(target.map))
      return
    end
    if not dist then self.dist:SetText("?"); return end
    if dist <= ARRIVE_YARDS then
      self.tex:SetVertexColor(0.95, 0.76, 0.30) -- oro: arrivato
      self.tex:SetRotation(0)
      self.dist:SetText("Arrivato!")
      ns.ScheduleCheck()
      return
    end
    if rel then self.tex:SetRotation(rel) end
    -- colore: verde se davanti, rosso se dietro
    local a = rel and math.abs(((rel + math.pi) % (2 * math.pi)) - math.pi) or 0
    -- davanti = colore di classe, dietro = oro caldo
    local k = a / math.pi
    local c = Arrow.color
    self.tex:SetVertexColor(c[1] + (0.95 - c[1]) * k, c[2] + (0.76 - c[2]) * k, c[3] + (0.30 - c[3]) * k)
    self.dist:SetText(string.format("%d m", dist * 0.9144)) -- yard -> metri
  end)

  -- click destro: nasconde la freccia
  frame:RegisterForClicks("RightButtonUp")
  frame:SetScript("OnClick", function()
    LevelGuideDB.arrow = false
    Arrow.SetEnabled(false)
    print("|cff33ccffLevelGuide|r: freccia nascosta. Riattivala con /lg freccia")
  end)
  frame:Hide()
end

function Arrow.Fade(alpha)
  if frame and frame:IsShown() then UIFrameFadeIn(frame, 0.4, frame:GetAlpha(), alpha) end
end

-- la freccia propria serve solo se manca il segnalino nativo o la meta e' su un altro continente
local function NeedOwnArrow()
  if not targetWorld then return false end
  if not nativeSet then return true end
  local pc = PlayerWorldPos()
  return pc and pc ~= targetContinent
end

function Arrow.SetEnabled(on)
  if not frame then return end
  if on and NeedOwnArrow() then frame:Show() else frame:Hide() end
end

-- controllo "arrivato" e cambio continente, anche quando la freccia e' nascosta
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, e)
  acc = acc + e
  if acc < 0.5 or not LevelGuideDB then return end
  acc = 0
  if target and Arrow.IsArrived(target) then ns.ScheduleCheck() end
  Arrow.SetEnabled(LevelGuideDB.arrow ~= false)
end)

function Arrow.SetTarget(step)
  if step == target and step ~= nil then Arrow.SetEnabled(LevelGuideDB.arrow ~= false); return end
  target = step
  if frame then
    local name = step and (step.npc or step.zone) or ""
    frame.label:SetText((name:gsub(" / .*", "")))
  end
  targetWorld, targetContinent = nil, nil
  SetNative(step)
  if step and step.map and step.x then
    local cont, x, y = WorldPos(step.map, step.x, step.y)
    if cont then
      targetContinent, targetWorld = cont, { x, y }
    end
    -- integrazione opzionale con TomTom
    if TomTom and TomTom.AddWaypoint then
      if Arrow.tomtomUid then TomTom:RemoveWaypoint(Arrow.tomtomUid) end
      Arrow.tomtomUid = TomTom:AddWaypoint(step.map, step.x / 100, step.y / 100,
        { title = step.npc or step.name or "LevelGuide", persistent = false, minimap = true, world = true })
    end
  end
  Arrow.SetEnabled(LevelGuideDB.arrow ~= false)
end

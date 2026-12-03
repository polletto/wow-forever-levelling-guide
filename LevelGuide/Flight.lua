-- LevelGuide - Voli
-- Se la meta e' lontana (in un'altra zona dello stesso continente), il segnalino porta prima
-- al maestro di volo dell'Orda piu' vicino e la guida dice dove volare.
-- Quando atterri (o sei gia' nella zona giusta) il segnalino torna sulla meta vera.
-- I punti di volo che hai gia' scoperto vengono letti quando apri la mappa dei voli.

local ADDON, ns = ...
local Flight = {}
ns.Flight = Flight

-- name = nome come lo mostra la mappa dei voli (prima della virgola)
-- coordinate indicative, prese dalla versione Classic
local NODES = {
  -- Kalimdor
  { name = "Orgrimmar", zone = "Orgrimmar", map = 1454, x = 45.1, y = 63.9, npc = "Doras" },
  { name = "Crossroads", zone = "The Barrens", map = 1413, x = 51.5, y = 30.3, npc = "Devrak" },
  { name = "Camp Taurajo", zone = "The Barrens", map = 1413, x = 44.4, y = 59.2, npc = "Omusa Thunderhorn" },
  { name = "Ratchet", zone = "The Barrens", map = 1413, x = 63.1, y = 37.2, npc = "Bragok" },
  { name = "Thunder Bluff", zone = "Thunder Bluff", map = 1456, x = 47.0, y = 49.8, npc = "Tal" },
  { name = "Sun Rock Retreat", zone = "Stonetalon Mountains", map = 1442, x = 45.1, y = 59.8, npc = "Tharm" },
  { name = "Splintertree Post", zone = "Ashenvale", map = 1440, x = 73.2, y = 61.6, npc = "Vhulgra" },
  { name = "Zoram'gar Outpost", zone = "Ashenvale", map = 1440, x = 12.2, y = 33.8, npc = "Andruk" },
  { name = "Freewind Post", zone = "Thousand Needles", map = 1441, x = 45.1, y = 49.1, npc = "Nyse" },
  { name = "Shadowprey Village", zone = "Desolace", map = 1443, x = 21.6, y = 74.1, npc = "Thalon" },
  { name = "Brackenwall Village", zone = "Dustwallow Marsh", map = 1445, x = 35.6, y = 31.8, npc = "Shardi" },
  { name = "Camp Mojache", zone = "Feralas", map = 1444, x = 75.4, y = 44.4, npc = "Shyn" },
  { name = "Gadgetzan", zone = "Tanaris", map = 1446, x = 51.6, y = 25.4, npc = "Bulkrek Ragefist" },
  { name = "Valormok", zone = "Azshara", map = 1447, x = 22.0, y = 49.6, npc = "Kroum" },
  { name = "Bloodvenom Post", zone = "Felwood", map = 1448, x = 34.4, y = 53.9, npc = "Brakkar" },
  { name = "Marshal's Refuge", zone = "Un'Goro Crater", map = 1449, x = 45.2, y = 5.8, npc = "Gryfe" },
  { name = "Cenarion Hold", zone = "Silithus", map = 1451, x = 48.7, y = 36.7, npc = "Runk Windtamer" },
  { name = "Everlook", zone = "Winterspring", map = 1452, x = 60.5, y = 36.3, npc = "Yugrek" },
  { name = "Moonglade", zone = "Moonglade", map = 1450, x = 32.2, y = 66.6, npc = "Faustron" },
  -- Regni Orientali
  { name = "Undercity", zone = "Undercity", map = 1458, x = 63.3, y = 48.6, npc = "Michael Garrett" },
  { name = "The Sepulcher", zone = "Silverpine Forest", map = 1421, x = 45.6, y = 42.6, npc = "Karos Razok" },
  { name = "Tarren Mill", zone = "Hillsbrad Foothills", map = 1424, x = 60.1, y = 18.6, npc = "Zarise" },
  { name = "Hammerfall", zone = "Arathi Highlands", map = 1417, x = 73.1, y = 32.7, npc = "Urda" },
  { name = "Revantusk Village", zone = "The Hinterlands", map = 1425, x = 81.7, y = 81.8, npc = "Gorkas" },
  { name = "Kargath", zone = "Badlands", map = 1418, x = 4.0, y = 44.8, npc = "Gorrik" },
  { name = "Thorium Point", zone = "Searing Gorge", map = 1427, x = 34.8, y = 30.8, npc = "Grisha" },
  { name = "Flame Crest", zone = "Burning Steppes", map = 1428, x = 65.6, y = 24.2, npc = "Vahgruk" },
  { name = "Stonard", zone = "Swamp of Sorrows", map = 1435, x = 46.1, y = 54.8, npc = "Breyk" },
  { name = "Grom'gol", zone = "Stranglethorn Vale", map = 1434, x = 32.5, y = 29.3, npc = "Thysta" },
  { name = "Booty Bay", zone = "Stranglethorn Vale", map = 1434, x = 26.9, y = 77.1, npc = "Gringer" },
  { name = "Light's Hope Chapel", zone = "Eastern Plaguelands", map = 1423, x = 80.2, y = 57.0, npc = "Georgia" },
}
Flight.NODES = NODES

local MIN_YARDS = 900     -- sotto questa distanza si va a piedi
local SAVE_RATIO = 0.6    -- il volo conviene se la strada a piedi fino al volo + dall'atterraggio e' < 60% del diretto

local function World(map, x, y)
  if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D and map and x and y) then return end
  local ok, cont, pos = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x / 100, y / 100))
  if ok and cont and pos then return cont, pos.x, pos.y end
end

local function PlayerWorld()
  if not (C_Map and C_Map.GetBestMapForUnit) then return end
  local m = C_Map.GetBestMapForUnit("player")
  local p = m and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(m, "player")
  if not p then return end
  local px, py = p:GetXY()
  return World(m, px * 100, py * 100)
end

local function Dist(ax, ay, bx, by)
  local dx, dy = ax - bx, ay - by
  return math.sqrt(dx * dx + dy * dy)
end

local function NodeWorld(n)
  if n.cont == nil then
    n.cont, n.wx, n.wy = World(n.map, n.x, n.y)
    if n.cont == nil then n.cont = false end
  end
  return n.cont, n.wx, n.wy
end

-- punti di volo conosciuti dal personaggio (nil = non ancora letti: li consideriamo tutti)
local function Known(n)
  local k = LevelGuideCharDB and LevelGuideCharDB.knownFlights
  if not k or next(k) == nil then return true end
  return k[n.name] == true
end

local function Nearest(cont, x, y, onlyKnown)
  local best, bd
  for _, n in ipairs(NODES) do
    local c, nx, ny = NodeWorld(n)
    if c and c == cont and (not onlyKnown or Known(n)) then
      local d = Dist(x, y, nx, ny)
      if not bd or d < bd then best, bd = n, d end
    end
  end
  return best, bd
end

local cache = {}
-- dest: un passo con map/x/y. Ritorna { step = passo verso il maestro di volo, from = nodo, to = nodo } o nil
function Flight.Route(dest)
  if not (dest and dest.map and dest.x) then return end
  if LevelGuideDB and LevelGuideDB.flight == false then return end
  if UnitOnTaxi and UnitOnTaxi("player") then return end
  local here = ns.PlayerZone and ns.PlayerZone()
  if here and here == dest.map then return end
  local pc, px, py = PlayerWorld()
  local dc, dx, dy = World(dest.map, dest.x, dest.y)
  if not (pc and dc) or pc ~= dc then return end -- altro continente: ci pensa la freccia
  local direct = Dist(px, py, dx, dy)
  if direct < MIN_YARDS then return end
  local from, d1 = Nearest(pc, px, py, true)
  local to, d2 = Nearest(dc, dx, dy, true)
  if not (from and to) or from == to then return end
  if d1 + d2 > direct * SAVE_RATIO then return end
  local k = from.name .. ">" .. to.name
  local r = cache[k]
  if not r then
    r = { from = from, to = to, step = {
      zone = from.zone, map = from.map, x = from.x, y = from.y,
      npc = from.npc .. " (maestro di volo, " .. from.name .. ")", flight = true,
    } }
    cache[k] = r
  end
  return r
end

-- legge i punti di volo scoperti quando apri la mappa dei voli
local function ReadTaxi()
  LevelGuideCharDB.knownFlights = LevelGuideCharDB.knownFlights or {}
  local known = LevelGuideCharDB.knownFlights
  local function add(name)
    if name then known[(name:gsub(",.*", ""))] = true end
  end
  if C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and GetTaxiMapID then
    local ok, nodes = pcall(C_TaxiMap.GetAllTaxiNodes, GetTaxiMapID())
    if ok and type(nodes) == "table" then
      for _, n in ipairs(nodes) do
        -- state: 0 = qui, 1 = raggiungibile, 2 = non scoperto
        if n.state == nil or n.state ~= 2 then add(n.name) end
      end
    end
  end
  if NumTaxiNodes and TaxiNodeName then
    for i = 1, NumTaxiNodes() do
      local t = TaxiNodeGetType and TaxiNodeGetType(i)
      if t == "CURRENT" or t == "REACHABLE" then add(TaxiNodeName(i)) end
    end
  end
end

local f = CreateFrame("Frame")
f:RegisterEvent("TAXIMAP_OPENED")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("PLAYER_CONTROL_GAINED") -- atterraggio
f:SetScript("OnEvent", function(_, event)
  if not LevelGuideCharDB then return end
  if event == "TAXIMAP_OPENED" then pcall(ReadTaxi) end
  if ns.Refresh then ns.Refresh() end
end)

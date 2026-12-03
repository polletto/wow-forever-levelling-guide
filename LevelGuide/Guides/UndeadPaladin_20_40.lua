-- LevelGuide - Paladino Non Morto 20-40 (WoW Forever)
-- Percorso ispirato a https://www.taverne-eternelle.fr/en/leveling-guide/undead/paladin/
-- Ordine delle zone come nella guida originale. Le quest con livello richiesto oltre il 40 sono escluse.
-- (G) = quest di gruppo. DA VERIFICARE IN GIOCO.

local ADDON, ns = ...

local ASHENVALE, HILLSBRAD, NEEDLES, ALTERAC, DESOLACE, ARATHI =
      1440, 1424, 1441, 1416, 1443, 1417

local function hub(map, x, y, npc) return { map = map, x = x, y = y, npc = npc } end
local function at(place, s)
  s.map, s.x, s.y, s.npc = place.map, place.x, place.y, s.npc or place.npc
  return s
end
local function zoneFn(map, zone)
  return function(x, y, s) s.map, s.x, s.y, s.zone = map, x, y, s.zone or zone; return s end
end
-- consegna fuori zona: niente freccia, si completa quando consegni
local function away(zone, npc, quests, text)
  return { zone = zone, npc = npc, t = quests, text = text or ("Consegna fuori zona: " .. npc .. " (" .. zone .. ").") }
end

------------------------------------------------------------------------
-- Ashenvale 20-27
------------------------------------------------------------------------
local A = zoneFn(ASHENVALE, "Ashenvale")
local ZORAM  = hub(ASHENVALE, 11.9, 34.5, "Zoram'gar: Karang Amakkar / Je'neu Sancrea / Marukai")
local SPLINT = hub(ASHENVALE, 73.7, 60.0, "Splintertree Post: Mastok Wrilehiss / Senani Thunderheart / Pixel")
local WARSONG = hub(ASHENVALE, 71.1, 68.1, "Warsong Lumber Camp: Kuray'bin / Gurda Ragescar / Locke Okarr")

ns.RegisterGuide({
  id = "undeadpaladin_ashenvale", title = "Paladino Non Morto 20-27", zone = "Ashenvale", map = 1440,
  race = "Scourge", class = "PALADIN", next = "undeadpaladin_hillsbrad",
  steps = {
    { zone = "Viaggio", range = "20", text = "Prendi lo zeppelin per Orgrimmar (torre fuori Undercity), poi vai a sud nelle Barrens e a ovest/nord verso Ashenvale. Prendi i punti di volo lungo la strada." },
    at(ZORAM, { zone = "Ashenvale", range = "20-23", a = { "Naga at the Zoram Strand", "Troll Charm", "Vorsha the Lasher" } }),
    at(ZORAM, { zone = "Ashenvale", t = { "Vorsha the Lasher" }, a = { "Between a Rock and a Thistlefur" },
      text = "Vorsha the Lasher e' di gruppo (G): saltala se sei da solo e premi >." }),
    A(13.2, 23.3, { c = { "Naga at the Zoram Strand" }, text = "20 Wrathtail Head dai naga sulla costa." }),
    at(ZORAM, { zone = "Ashenvale", t = { "Naga at the Zoram Strand" } }),
    A(34.1, 38.7, { c = { "Between a Rock and a Thistlefur" }, text = "8 Thistlefur Avenger e 8 Thistlefur Shaman." }),
    A(41.5, 34.5, { npc = "Ruul Snowhoof", a = { "Freedom to Ruul" }, text = "Scorta Ruul fuori dalla grotta." }),
    A(41.1, 33.4, { c = { "Troll Charm" }, text = "8 Troll Charm nella grotta dei Thistlefur." }),
    A(40.46, 61.42, { npc = "Va'xug Firefure", a = { "Never Coming Back" } }),
    A(41.8, 65.3, { c = { "Never Coming Back" }, text = "Bersaglia Shadowhorn Stag e Ashenvale Bear." }),
    A(40.46, 61.42, { npc = "Va'xug Firefure", t = { "Never Coming Back" }, a = { "A Void Path" } }),
    A(40.46, 61.42, { npc = "Va'xug Firefure", t = { "A Void Path" } }),
    A(68.3, 75.3, { range = "23-25", npc = "Torek", a = { "Torek's Assault" } }),
    at(WARSONG, { zone = "Ashenvale", a = { "Ashenvale Outrunners", "Warsong Supplies" } }),
    A(73.5, 73.0, { c = { "Ashenvale Outrunners" }, text = "9 Ashenvale Outrunner (sono furtivi, guardati intorno)." }),
    at(WARSONG, { zone = "Ashenvale", t = { "Ashenvale Outrunners" } }),
    at(SPLINT, { zone = "Ashenvale", t = { "Freedom to Ruul", "Torek's Assault" },
      a = { "The Ashenvale Hunt", "Satyr Horns", "Stonetalon Standstill", "Je'neu of the Earthen Ring" },
      text = "Prendi il punto di volo di Splintertree." }),
    A(80.2, 48.1, { c = { "Satyr Horns" }, text = "16 Satyr Horns dai satiri." }),
    at(SPLINT, { zone = "Ashenvale", t = { "Satyr Horns" } }),
    A(62.99, 71.56, { npc = "Gleaming Crescent Pendant", a = { "Gleaming Crescent Necklace" } }),
    -- The Sacred Flame (1195): solo se ce l'hai gia' nel registro (si prende a Freewind Post)
    A(62.0, 49.0, { optional = true, c = { 1195 }, text = "The Sacred Flame: uccidi le Laughing Sister vicino a Raynewood Retreat finche' droppa l'Etched Phial." }),
    A(60.2, 72.9, { optional = true, c = { 1195 }, text = "Riempi la fiala al pozzo lunare: entra nell'acqua e clic destro sull'Etched Phial." }),
    A(48.9, 70.0, { range = "25-27", c = { "Stonetalon Standstill", "Je'neu of the Earthen Ring" },
      text = "12 Befouled Water Elemental; Befouled Water Globe." }),
    A(36.6, 50.0, { npc = "Maliynn", t = { "Gleaming Crescent Necklace" } }),
    A(36.7, 36.2, { c = { "Warsong Supplies" }, text = "Warsong Saw Blades, Axe Shipment, Oil e Logging Rope." }),
    at(ZORAM, { zone = "Ashenvale", t = { "Troll Charm", "Between a Rock and a Thistlefur", "Je'neu of the Earthen Ring" },
      a = { "Seeking the Kor Gem" } }),
    A(14.7, 10.8, { c = { "Seeking the Kor Gem" }, text = "Corrupted Kor Gem." }),
    at(ZORAM, { zone = "Ashenvale", t = { "Seeking the Kor Gem" } }),
    at(SPLINT, { zone = "Ashenvale", t = { "Stonetalon Standstill" } }),
    at(WARSONG, { zone = "Ashenvale", t = { "Warsong Supplies" },
      text = "Ashenvale finita. Torna a Undercity e prosegui verso Hillsbrad (a sud di Silverpine)." }),
  },
})

------------------------------------------------------------------------
-- Hillsbrad Foothills 23-32
------------------------------------------------------------------------
local H = zoneFn(HILLSBRAD, "Hillsbrad Foothills")
local TARREN = hub(HILLSBRAD, 62.3, 20.5, "Tarren Mill: High Executor Darthalia / Apothecary Lydon / Krusk")

ns.RegisterGuide({
  id = "undeadpaladin_hillsbrad", title = "Paladino Non Morto 23-32", zone = "Hillsbrad Foothills", map = 1424,
  race = "Scourge", class = "PALADIN", next = "undeadpaladin_needles",
  steps = {
    at(TARREN, { zone = "Tarren Mill", range = "23-25",
      a = { "Blood of Innocents", "The Rescue", "WANTED: Syndicate Personnel", "Elixir of Suffering",
            "Battle of Hillsbrad", "Dangerous!", "Elixir of Pain" },
      t = { "Journey to Hillsbrad Foothills" },
      text = "Prendi il punto di volo di Tarren Mill." }),
    H(60.4, 26.2, { npc = "Ott", a = { "Ott's Masterwork", "The Moonsilver Blade" }, t = { "Ott's Masterwork" } }),
    at(TARREN, { zone = "Tarren Mill", a = { "Elixir of Agony", "Humbert's Sword" },
      text = "Elixir of Agony: 6 Mudsnout Blossoms. Humbert's Sword e' di gruppo (G)." }),
    H(64.8, 33.8, { c = { "Elixir of Suffering" }, text = "10 Gray Bear Tongue e Creeper Ichor." }),
    H(52.8, 36.2, { c = { "Elixir of Pain" }, text = "10 Mountain Lion Blood." }),
    H(46.43, 50.2, { npc = "Captain McManus", a = { "Hillsbrad's Hoard" }, t = { "Hillsbrad's Hoard" } }),
    H(32.7, 42.9, { range = "25-27", c = { "Battle of Hillsbrad", "Dangerous!" },
      text = "Fattorie: 6 Farmer, 6 Farmhand, Farmer Ray, Farmer Getz; Whitesteed, Wilkes, Hackett, Kalaba." }),
    H(20.8, 47.4, { npc = "Deathstalker Lesh", a = { "Time To Strike" } }),
    at(TARREN, { zone = "Tarren Mill",
      t = { "Time To Strike", "Elixir of Suffering", "Battle of Hillsbrad", "Dangerous!", "Elixir of Pain" },
      a = { "Battle of Hillsbrad", "Souvenirs of Death" } }),
    H(77.6, 40.6, { c = { "Blood of Innocents", "The Rescue", "WANTED: Syndicate Personnel" },
      text = "Durnholde: 5 Vial of Innocent Blood; apri i Locked ball and chain (x2); 10 Syndicate Rogue e 10 Watchman." }),
    at(TARREN, { zone = "Tarren Mill", t = { "Blood of Innocents", "The Rescue", "WANTED: Syndicate Personnel" },
      a = { "Return to Thunder Bluff" } }),
    H(32.7, 35.3, { npc = "Stanley", t = { "Elixir of Pain" } }),
    H(32.9, 44.3, { range = "27-29", c = { "Battle of Hillsbrad" }, text = "15 Hillsbrad Peasant." }),
    at(TARREN, { zone = "Tarren Mill", t = { "Battle of Hillsbrad" }, a = { "Battle of Hillsbrad", "Scout Support" } }),
    H(63.58, 53.11, { npc = "Deathstalker Masoj", t = { "Scout Support" }, a = { "Valuable Vantages" } }),
    H(63.58, 53.11, { npc = "Deathstalker Masoj", t = { "Valuable Vantages" } }),
    H(71.1, 77.9, { c = { "Elixir of Agony", "Humbert's Sword" }, text = "Keg of Shindigger Stout; Humbert's Sword (G)." }),
    H(31.6, 45.6, { c = { "Battle of Hillsbrad" }, text = "Shipment of Iron, Blacksmith Verringtan, 4 Apprentice Blacksmith." }),
    at(TARREN, { zone = "Tarren Mill", range = "29-31", t = { "Battle of Hillsbrad", "Elixir of Agony", "Humbert's Sword" },
      a = { "Battle of Hillsbrad", "Soothing Turtle Bisque", "Helcular's Revenge" } }),
    H(66.7, 34.8, { c = { "Soothing Turtle Bisque" }, text = "10 Turtle Meat; Soothing Spices dal vendor." }),
    at(TARREN, { zone = "Tarren Mill", t = { "Soothing Turtle Bisque" } }),
    H(45.7, 31.7, { c = { "Helcular's Revenge" }, text = "Helcular's Rod dagli yeti." }),
    H(30.8, 42.7, { c = { "Battle of Hillsbrad" },
      text = "Hillsbrad: Town Registry, Magistrate Burnside, 4 Councilman, usa Hillsbrad Proclamation." }),
    at(TARREN, { zone = "Tarren Mill", t = { "Battle of Hillsbrad", "Helcular's Revenge" },
      a = { "Battle of Hillsbrad", "Helcular's Revenge" },
      text = "Accendi le fiamme di Azel, Veraz e Uzel nelle grotte di Alterac." }),
    H(52.8, 53.4, { npc = "Helcular's Grave", t = { "Helcular's Revenge" } }),
    H(29.6, 55.2, { range = "31-32", c = { "Battle of Hillsbrad" }, text = "Miniera: Foreman Bonds e 10 Hillsbrad Miner." }),
    at(TARREN, { zone = "Tarren Mill", t = { "Battle of Hillsbrad" }, a = { "Battle of Hillsbrad" } }),
    H(70.7, 77.3, { c = { "Battle of Hillsbrad" }, text = "(G) Dun Garok: 8 Mountaineer, 4 Rifleman, 2 Priest, Captain Ironhill." }),
    at(TARREN, { zone = "Tarren Mill", t = { "Battle of Hillsbrad" }, a = { "Battle of Hillsbrad" } }),
    away("Undercity", "Varimathras", { "Battle of Hillsbrad" },
      "Consegna a Varimathras nel Royal Quarter di Undercity. Poi vai a Thousand Needles (zeppelin per Orgrimmar, poi a sud)."),
  },
})

------------------------------------------------------------------------
-- Thousand Needles 26-35
------------------------------------------------------------------------
local N = zoneFn(NEEDLES, "Thousand Needles")
local FREEWIND = hub(NEEDLES, 46.1, 51.7, "Freewind Post: Rau Cliffrunner / Cliffwatcher Longhorn / Elu")
local DORN     = hub(NEEDLES, 53.9, 41.5, "Dorn Plainstalker / Prate Cloudseer")
local MOTEGA   = hub(NEEDLES, 21.5, 32.3, "Motega Firemane / Kanati Greycloud / Wizlo Bearingshiner")
local MIRAGE   = hub(NEEDLES, 78.1, 77.1, "Mirage Raceway: Fizzle Brassbolts / Wizzle Brassbolts / Kravel Koalbeard")
local MOKTAR   = hub(NEEDLES, 67.6, 63.9, "Moktar Krin")

ns.RegisterGuide({
  id = "undeadpaladin_needles", title = "Paladino Non Morto 26-35", zone = "Thousand Needles", map = 1441,
  race = "Scourge", class = "PALADIN", next = "undeadpaladin_alterac",
  steps = {
    { zone = "Viaggio", text = "Da Orgrimmar scendi nelle Barrens fino a Camp Taurajo, poi a sud fino a Freewind Post (prendi il volo). Facoltativo: a Crossroads Korran (51, 29) da' The Swarm Grows; consegnala a Belgrom Rockmaul a Orgrimmar (75, 34) e lui ti manda da Moktar Krin a Shimmering Flats." },
    at(FREEWIND, { zone = "Freewind Post", range = "29-30",
      a = { 1195, "Alien Egg", "Wind Rider", "Wanted - Arnak Grimtotem" },
      text = "The Sacred Flame (parte 1) si completa in Ashenvale: la guida ti ci porta piu' avanti." }),
    N(54.4, 52.8, { c = { "Alien Egg" }, text = "Trova l'Alien Egg." }),
    at(FREEWIND, { zone = "Freewind Post", t = { "Alien Egg" }, a = { "Serpent Wild" } }),
    at(DORN, { a = { "Test of Faith", "Test of Endurance", "Test of Strength" },
      text = "Test of Faith: buttati dal bordo. Endurance e Strength sono di gruppo (G)." }),
    at(FREEWIND, { zone = "Freewind Post", a = { "Stolen Freewind Supplies", "Stop the Screeching" } }),
    N(27.2, 51.6, { c = { "Stop the Screeching" }, text = "Arpie: Screeching Harpy, Roguefeather, Windcaller." }),
    N(25.8, 42.1, { c = { "Test of Strength" }, text = "(G) Fragments of Rok'Alim." }),
    N(17.9, 40.6, { npc = "Pao'ka Swiftmountain", a = { "Homeward Bound" } }),
    N(14.4, 39.0, { c = { "Wind Rider" }, text = "10 Highperch Wyvern Egg." }),
    at(MOTEGA, { t = { "Serpent Wild", "Homeward Bound" },
      a = { "Protect Kanati Greycloud", "Sacred Fire", "Hypercapacitor Gizmo" } }),
    at(MOTEGA, { c = { "Protect Kanati Greycloud" }, t = { "Protect Kanati Greycloud" } }),
    N(22.8, 24.6, { c = { "Hypercapacitor Gizmo" }, text = "(G) Panther Cage Key e Hypercapacitor Gizmo." }),
    at(MOTEGA, { t = { "Hypercapacitor Gizmo" } }),
    N(35.4, 35.1, { range = "30-31", c = { "Sacred Fire" }, text = "10 Incendia Agave." }),
    N(42.0, 31.5, { c = { "Wanted - Arnak Grimtotem" }, text = "Arnak's Hoof (Splithoof Hold)." }),
    N(37.9, 26.4, { npc = "Lakota Windsong", a = { "Free at Last" }, text = "Scorta Lakota." }),
    N(32.2, 22.2, { npc = "Brave Moonhorn", a = { "Message to Freewind Post" } }),
    at(DORN, { t = { "Test of Strength" }, a = { "Test of Lore" } }),
    at(FREEWIND, { zone = "Freewind Post",
      t = { "Message to Freewind Post", "Wind Rider", "Free at Last", "Wanted - Arnak Grimtotem", "Stop the Screeching" },
      a = { "Pacify the Centaur" } }),
    -- catena The Sacred Flame: 1195 fiala in Ashenvale -> Zangen (Thunder Bluff), 1196 -> Rau, 1197 Cloven Hoof
    A(62.0, 49.0, { optional = true, c = { 1195 }, text = "The Sacred Flame: in Ashenvale uccidi le Laughing Sister (Raynewood Retreat) per l'Etched Phial." }),
    A(60.2, 72.9, { optional = true, c = { 1195 }, text = "Riempi la fiala al pozzo lunare: entra nell'acqua e clic destro sull'Etched Phial." }),
    { zone = "Thunder Bluff", map = 1456, x = 54.4, y = 51.8, npc = "Zangen Stonehoof", optional = true,
      t = { 1195 }, a = { 1196 }, text = "High Rise, al centro." },
    at(FREEWIND, { zone = "Freewind Post", optional = true, t = { 1196 }, a = { 1197 } }),
    N(42.0, 31.5, { optional = true, c = { 1197 }, text = "Cloven Hoof dai centauri di Splithoof Hold." }),
    at(FREEWIND, { zone = "Freewind Post", optional = true, t = { 1197 } }),
    N(35.0, 38.0, { c = { "Pacify the Centaur" }, text = "12 Galak Scout, 10 Galak Wrangler, 6 Galak Windchaser." }),
    at(FREEWIND, { zone = "Freewind Post", t = { "Pacify the Centaur" }, a = { "Grimtotem Spying" } }),
    N(35.0, 38.0, { c = { "Grimtotem Spying" }, text = "Secret Note #1, #2 e #3." }),
    at(FREEWIND, { zone = "Freewind Post", t = { "Grimtotem Spying" } }),
    -- The Swarm Grows: Moktar Krin non la da' subito. La catena parte da Korran (Crossroads, 1145),
    -- passa da Belgrom Rockmaul a Orgrimmar (1146) e solo dopo Moktar da' la 1147. Passi solo se hai la catena.
    at(MOKTAR, { zone = "Shimmering Flats", range = "31-33", optional = true, t = { 1146 }, a = { 1147 },
      text = "Solo se hai fatto la catena di Korran (Crossroads) e Belgrom Rockmaul (Orgrimmar)." }),
    at(MIRAGE, { zone = "Shimmering Flats",
      a = { "Salt Flat Venom", "Hardened Shells", "Rocket Car Parts", "A Bump in the Road", "Load Lightening" } }),
    -- The Eighteenth Pilot (1186): su Forever Pozzik la da' solo dopo la catena Goblin Sponsorship (Ratchet/Booty Bay)
    at(MIRAGE, { zone = "Shimmering Flats", optional = true, t = { 1186 }, text = "Solo se ce l'hai: consegnala a Razzeric." }),
    N(70.9, 74.5, { c = { "Load Lightening" }, text = "10 Hollow Vulture Bone." }),
    at(MIRAGE, { zone = "Shimmering Flats", t = { "Load Lightening" }, a = { "Goblin Sponsorship" } }),
    N(68.7, 85.1, { optional = true, c = { 1147 }, text = "5 Silithid Searcher, 5 Hive Drone, 5 Invader." }),
    N(72.2, 65.1, { c = { "Rocket Car Parts" }, text = "30 Rocket Car Parts sparsi a terra." }),
    at(MOKTAR, { zone = "Shimmering Flats", optional = true, t = { 1147 } }),
    N(75.2, 57.1, { c = { "Salt Flat Venom", "Hardened Shells" }, text = "6 Salty Scorpid Venom; 9 Hardened Tortoise Shell." }),
    N(80.3, 64.3, { range = "33-35", c = { "A Bump in the Road" }, text = "10 Saltstone Basilisk, 10 Crystalhide, 6 Gazer." }),
    at(MIRAGE, { zone = "Shimmering Flats", t = { "Salt Flat Venom", "Hardened Shells", "Rocket Car Parts", "A Bump in the Road" } }),
    at(FREEWIND, { zone = "Freewind Post", a = { "Family Tree" } }),
    at(DORN, { a = { "Elemental Aid" } }),
    at(FREEWIND, { zone = "Freewind Post", t = { "Elemental Aid" }, a = { "Eyes on the Sky" } }),
    at(DORN, { t = { "Eyes on the Sky" }, text = "Thousand Needles finita: vai verso Hillsbrad/Alterac." }),
  },
})

------------------------------------------------------------------------
-- Alterac Mountains 33-40
------------------------------------------------------------------------
local AL = zoneFn(ALTERAC, "Alterac Mountains")
local KIRIN = hub(ALTERAC, 14.3, 59.57, "Image of Archmage Modera / Archmage Celindra")
local FAHRAD = hub(ALTERAC, 84.4, 80.3, "Fahrad / Myrokos Silentform")

ns.RegisterGuide({
  id = "undeadpaladin_alterac", title = "Paladino Non Morto 33-40 (Alterac)", zone = "Alterac Mountains", map = 1416,
  race = "Scourge", class = "PALADIN", next = "undeadpaladin_desolace",
  steps = {
    AL(57.2, 69.5, { range = "34", npc = "Henchman Valik", a = { "Valik" } }),
    AL(59.0, 68.5, { c = { "Valik" }, text = "Southshore Stout." }),
    AL(57.2, 69.5, { npc = "Henchman Valik", t = { "Valik" } }),
    AL(60.0, 43.7, { range = "36", npc = "Gol'dir", a = { "Blackmoore's Legacy" }, t = { "Gol'dir" } }),
    at(KIRIN, { range = "33-35", a = { "Starving Arcane", "Heart of Disruption" },
      t = { "Shrewd Negotiations", "Blood in the Streets" } }),
    at(KIRIN, { c = { "Starving Arcane", "Heart of Disruption" }, t = { "Starving Arcane" },
      text = "Arcane Mote." }),
    AL(9.51, 62.25, { npc = "Magus Olvek", a = { "Past Due" } }),
    AL(9.51, 62.25, { npc = "Magus Olvek", c = { "Past Due" }, t = { "Past Due" }, text = "The Lost Magic of the Runemasters." }),
    AL(15.3, 73.93, { range = "40", npc = "Archmage Lan'dalock / Archmage Timear", a = { "Ancient Gurubashi Secrets" } }),
    AL(15.3, 73.93, { npc = "Archmage Lan'dalock / Archmage Timear", c = { "Ancient Gurubashi Secrets" }, t = { "Ancient Gurubashi Secrets" } }),
    AL(80.5, 66.9, { npc = "Bath'rah the Windwatcher", a = { "With Wind Beneath Your Wings" }, t = { "The Tempest's Weapons" } }),
    at(FAHRAD, { range = "36", a = { "What's the Big Idea?", "A Way In" } }),
    AL(62.5, 45.8, { c = { "What's the Big Idea?" }, text = "Barton's Scouting Report." }),
    at(FAHRAD, { t = { "What's the Big Idea?" }, a = { "Covert Extraction" } }),
    at(FAHRAD, { c = { "Covert Extraction" }, t = { "Covert Extraction" },
      text = "Blade of House Perenolde e Royal Aegis of Perenolde." }),
  },
})

------------------------------------------------------------------------
-- Desolace 33-40
------------------------------------------------------------------------
local D = zoneFn(DESOLACE, "Desolace")
local TAKATA = hub(DESOLACE, 52.6, 54.4, "Takata Steelblade / Maurin Bonesplitter")
local FELGUR = hub(DESOLACE, 56.2, 59.6, "Ghost Walker Post: Felgur Twocuts / Gurda Wildmane / Nataka Longhorn")
local SMEED  = hub(DESOLACE, 60.9, 61.9, "Smeed Scrabblescrew")
local HORNIZZ = hub(DESOLACE, 47.8, 61.8, "Hornizz Brimbuzzle")
local WARUG  = hub(DESOLACE, 75.0, 68.2, "Warug")
local CARAVAN = hub(DESOLACE, 62.3, 39.0, "Bibbly F'utzbuckle / Cork Gizelton / Rigger Gizelton")
local UTHEK  = hub(DESOLACE, 36.2, 79.2, "Uthek the Wise")
local ROON   = hub(DESOLACE, 25.0, 72.3, "Shadowprey Village: Roon Wildmane / Mai'Lahii / Drulzegar Skraghook")
local TAIGA  = hub(DESOLACE, 25.8, 68.2, "Taiga Wisemane / Aka'rai")
local AZORE  = hub(DESOLACE, 38.9, 27.2, "Azore Aldamort")
local ORGRUL = hub(DESOLACE, 65.4, 84.23, "Orgrul")

ns.RegisterGuide({
  id = "undeadpaladin_desolace", title = "Paladino Non Morto 33-40 (Desolace)", zone = "Desolace", map = 1443,
  race = "Scourge", class = "PALADIN", next = "undeadpaladin_arathi",
  steps = {
    { zone = "Viaggio", text = "Da Thousand Needles/Barrens vai verso Stonetalon e poi a sud in Desolace." },
    at(TAKATA, { zone = "Desolace", range = "33-35",
      a = { "Befouled by Satyr", "The Corrupter", "The Burning of Spirits" } }),
    at(TAKATA, { zone = "Desolace", c = { "The Burning of Spirits" }, t = { "The Burning of Spirits" },
      text = "Burning Gem e 15 Infused Burning Gem." }),
    at(FELGUR, { zone = "Desolace", a = { "Magram Alliance", "Gelkis Alliance", "Khan Dez'hepah", "Catch of the Day" },
      t = { "Family Tree" } }),
    at(FELGUR, { zone = "Desolace", c = { "Catch of the Day" }, t = { "Catch of the Day" }, text = "2 Bloodbelly Fish." }),
    at(SMEED, { zone = "Desolace", a = { "Kodo Roundup" } }),
    at(SMEED, { zone = "Desolace", c = { "Kodo Roundup" }, t = { "Kodo Roundup" },
      text = "Usa il Kodo Kombobulator su 5 kodo e riportali." }),
    at(HORNIZZ, { zone = "Desolace", a = { "Ghost-o-plasm Round Up" } }),
    at(HORNIZZ, { zone = "Desolace", c = { "Ghost-o-plasm Round Up" }, t = { "Ghost-o-plasm Round Up" },
      text = "Usa la Crate of Ghost Magnets: 8 Ghost-o-plasm." }),
    D(47.52, 54.61, { npc = "Extinguished Campfire", a = { "Highway Robbery" } }),
    at(FELGUR, { zone = "Desolace", a = { "Carved Centaur Totems" } }),
    at(FELGUR, { zone = "Desolace", c = { "Carved Centaur Totems" }, t = { "Carved Centaur Totems" } }),
    at(WARUG, { zone = "Desolace", t = { "Magram Alliance" }, a = { "Broken Tears" } }),
    D(73.4, 41.6, { c = { "Khan Dez'hepah" }, text = "Testa di Khan Dez'hepah." }),
    at(CARAVAN, { zone = "Desolace", t = { "Highway Robbery" },
      a = { "Bodyguard for Hire", "Gizelton Caravan", "Bone Collector" } }),
    at(FELGUR, { zone = "Desolace", range = "35-37", t = { "Khan Dez'hepah" }, a = { "Centaur Bounty" } }),
    at(FELGUR, { zone = "Desolace", c = { "Centaur Bounty" }, t = { "Centaur Bounty" }, text = "15 Centaur Ear." }),
    at(SMEED, { zone = "Desolace", t = { "Bodyguard for Hire", "Gizelton Caravan" },
      text = "Scorta la carovana Gizelton." }),
    D(50.9, 59.4, { c = { "Bone Collector" }, text = "10 Kodo Bone al Kodo Graveyard." }),
    D(33.9, 53.5, { npc = "Melizza Brimbuzzle", a = { "Get Me Out of Here!" } }),
    at(HORNIZZ, { zone = "Desolace", t = { "Get Me Out of Here!" } }),
    at(UTHEK, { zone = "Desolace", t = { "Gelkis Alliance" }, a = { "Stealing Supplies", "A Cleansing Cry" } }),
    at(UTHEK, { zone = "Desolace", t = { "A Cleansing Cry" } }),
    at(ROON, { zone = "Desolace", range = "37-38", a = { "Clam Bait", "Other Fish to Fry" },
      text = "Prendi il punto di volo di Shadowprey Village." }),
    at(TAIGA, { zone = "Desolace", a = { "Hand of Iruxos", "Hate the Hatefury" } }),
    at(TAIGA, { zone = "Desolace", c = { "Hand of Iruxos" }, t = { "Hand of Iruxos" }, a = { "Portals of the Legion" },
      text = "Demon Box e Demon Pick." }),
    at(TAIGA, { zone = "Desolace", c = { "Portals of the Legion" }, t = { "Portals of the Legion" },
      text = "Usa la Hand of Iruxos sui portali: 6 Demon Portal Guardian." }),
    D(21.4, 78.2, { c = { "Clam Bait" }, text = "10 Soft-shelled Clam Meat." }),
    at(ROON, { zone = "Desolace", t = { "Clam Bait" } }),
    D(39.9, 93.4, { c = { "Broken Tears" }, text = "3 Broken Tears." }),
    D(71.1, 76.8, { c = { "Stealing Supplies" }, text = "6 Crudely Dried Meat." }),
    at(WARUG, { zone = "Desolace", t = { "Broken Tears" }, a = { "Gizmo for Warug", "A Conqueror's Crown" } }),
    at(WARUG, { zone = "Desolace", c = { "Gizmo for Warug", "A Conqueror's Crown" }, t = { "Gizmo for Warug", "A Conqueror's Crown" } }),
    at(WARUG, { zone = "Desolace", a = { "Khan Shaka", "Valley of Bones" } }),
    D(70.48, 70.4, { npc = "Mirda", a = { "A New Need for Shadow Protection" }, t = { "A New Need for Shadow Protection" } }),
    D(69.83, 77.96, { npc = "Halea / Grolkar / Gorhak", a = { "Big, No, MASSIVE Iron Axes", "Mysterious Mysticism" },
      t = { "Big, No, MASSIVE Iron Axes", "Mysterious Mysticism" } }),
    at(ORGRUL, { zone = "Desolace", range = "38-40", t = { "Valley of Bones" }, a = { "Outcast Necromancers" } }),
    at(ORGRUL, { zone = "Desolace", c = { "Outcast Necromancers" }, t = { "Outcast Necromancers" } }),
    D(40.5, 95.5, { c = { "Khan Shaka" }, text = "Testa di Khan Shaka." }),
    at(UTHEK, { zone = "Desolace", t = { "Stealing Supplies" }, a = { "Ongeku" } }),
    at(UTHEK, { zone = "Desolace", c = { "Ongeku" }, t = { "Ongeku" }, a = { "Khan Jehn" }, text = "Draenethyst Shard." }),
    D(34.46, 86.93, { npc = "Talra", a = { "Leather Technique" }, t = { "Leather Technique" } }),
    D(35.68, 92.23, { npc = "Molkar", a = { "I Need a Tailor" }, t = { "I Need a Tailor" } }),
    D(65.9, 80.4, { c = { "Khan Jehn" }, text = "Testa di Khan Jehn." }),
    at(WARUG, { zone = "Desolace", t = { "Khan Shaka" } }),
    at(UTHEK, { zone = "Desolace", t = { "Khan Jehn" } }),
    at(CARAVAN, { zone = "Desolace", t = { "Bone Collector" } }),
    D(75.6, 20.1, { c = { "Befouled by Satyr", "Hate the Hatefury" },
      text = "Satiri Hatefury: 7 Rogue, 7 Felsworn, 7 Betrayer, 7 Hellcaller. Prendi lo Shadowstalker Scalp per The Corrupter." }),
    D(38.9, 27.2, { npc = "Azore Aldamort", a = { "Sceptre of Light", "Notes on Draenethyst" } }),
    D(36.1, 30.4, { npc = "Rackmore's Log", a = { "Claim Rackmore's Treasure!" } }),
    D(35.3, 20.7, { c = { "Other Fish to Fry" }, text = "7 Slitherblade Myrmidon, 7 Naga, 5 Sorceress." }),
    D(55.2, 30.1, { c = { "Sceptre of Light" }, text = "Sceptre of Light in cima alla torre." }),
    at(AZORE, { zone = "Desolace", t = { "Sceptre of Light" }, a = { "Book of the Ancients" } }),
    at(AZORE, { zone = "Desolace", c = { "Book of the Ancients" }, t = { "Book of the Ancients" } }),
    at(TAKATA, { zone = "Desolace", t = { "Befouled by Satyr", "The Corrupter" }, a = { "The Corrupter" } }),
    at(TAIGA, { zone = "Desolace", t = { "Hate the Hatefury" } }),
    at(ROON, { zone = "Desolace", t = { "Other Fish to Fry" } }),
    D(21.4, 78.2, { c = { "Claim Rackmore's Treasure!" }, text = "Rackmore's Silver Key e Golden Key." }),
    D(79.1, 76.8, { c = { "Notes on Draenethyst" }, text = "Gimashi's Findings." }),
    at(AZORE, { zone = "Desolace", t = { "Notes on Draenethyst" } }),
    D(31.4, 10.8, { c = { "The Corrupter" }, text = "Oracle Crystal." }),
    D(30.0, 8.7, { npc = "Rackmore's Chest", t = { "Claim Rackmore's Treasure!" } }),
    at(TAKATA, { zone = "Desolace", t = { "The Corrupter" }, a = { "The Corrupter" } }),
    at(TAKATA, { zone = "Desolace", t = { "The Corrupter" }, a = { "The Corrupter" },
      text = "L'ultima parte (G, livello 40): Lord Azrethoc e Jugkar Grim'rod a 56.4, 76.8." }),
    D(56.4, 76.8, { c = { "The Corrupter" }, text = "(G) Lord Azrethoc e Jugkar Grim'rod." }),
    at(TAKATA, { zone = "Desolace", t = { "The Corrupter" }, text = "Desolace finita!" }),
  },
})

------------------------------------------------------------------------
-- Arathi Highlands 34-40
------------------------------------------------------------------------
local R = zoneFn(ARATHI, "Arathi Highlands")
local HAMMER = hub(ARATHI, 73.8, 34.0, "Hammerfall: Zengu / Tor'gan / Gor'mul")
local SHARDS = hub(ARATHI, 62.5, 33.7, "Shards of Myzrael")
local NILZLIX = hub(ARATHI, 32.8, 81.5, "Faldir's Cove: First Mate Nilzlix / Lolo the Lookout / Shakes O'Breen")
local BINDING = hub(ARATHI, 36.2, 57.4, "Stone of Inner Binding")

ns.RegisterGuide({
  id = "undeadpaladin_arathi", title = "Paladino Non Morto 34-40 (Arathi)", zone = "Arathi Highlands", map = 1417,
  race = "Scourge", class = "PALADIN",
  steps = {
    { zone = "Viaggio", text = "Torna a Tarren Mill (Hillsbrad) e vai a est fino a Hammerfall in Arathi. Prendi il volo." },
    at(HAMMER, { zone = "Hammerfall", range = "34-36", t = { "The Hammer May Fall" },
      a = { "Hammerfall", "Call to Arms", "Foul Magics", "Dragonmaw Rumors", "Sigil of Strom", "Silky Sutures" } }),
    at(HAMMER, { zone = "Hammerfall", t = { "Hammerfall", "Dragonmaw Rumors" }, a = { "Raising Spirits" } }),
    at(SHARDS, { a = { "The Princess Trapped" } }),
    R(81.0, 35.7, { c = { "The Princess Trapped" }, text = "12 Mote of Myzrael." }),
    R(84.3, 31.0, { npc = "Iridescent Shards", t = { "The Princess Trapped" }, a = { "Stones of Binding" } }),
    R(66.1, 71.1, { c = { "Call to Arms" }, text = "10 Witherbark Axe Thrower, 10 Headhunter, 8 Witch Doctor." }),
    R(57.68, 74.65, { npc = "Skonk", a = { "A Quick Grocery Run" } }),
    R(41.4, 67.0, { c = { "Silky Sutures" }, text = "Surgical Spidersilk." }),
    R(27.6, 63.0, { c = { "Sigil of Strom" }, text = "(G) Sigil of Strom a Stromgarde." }),
    at(NILZLIX, { range = "36-38", a = { "Land Ho!", "Drowned Sorrows", "Sunken Treasure" } }),
    at(NILZLIX, { t = { "Land Ho!", "Sunken Treasure" }, a = { "Deep Sea Salvage", "Sunken Treasure" } }),
    R(21.8, 85.1, { c = { "Deep Sea Salvage", "Drowned Sorrows", "Sunken Treasure" }, text = "Relitti sott'acqua: respiri a lungo da Non Morto." }),
    at(NILZLIX, { t = { "Deep Sea Salvage", "Drowned Sorrows", "Sunken Treasure" } }),
    R(41.9, 45.2, { c = { "Raising Spirits" }, text = "Raising Spirits." }),
    R(31.6, 28.3, { c = { "Foul Magics", "Stones of Binding" },
      text = "Bloodstone Amulet; Burning Key, Cresting Key, Thundering Key." }),
    R(32.29, 26.57, { npc = "Syndicate Footlocker", a = { "Master of Disguise" }, t = { "A Way In" } }),
    R(22.47, 24.19, { npc = "Messenger Bag", a = { "This Must Be The Place" }, t = { "This Must Be The Place" } }),
    R(23.9, 14.8, { c = { "A Quick Grocery Run" }, text = "Hybrid Haunch e Smuggler's Spice Blend." }),
    at(BINDING, { t = { "Stones of Binding" } }),
    R(26.81, 64.44, { npc = "Anastasia Miller", t = { "Master of Disguise" }, a = { "Ain't No Telling" } }),
    R(26.81, 64.44, { npc = "Anastasia Miller", t = { "Ain't No Telling" }, a = { "The Syndicate Sting" } }),
    R(57.68, 74.65, { npc = "Skonk", t = { "A Quick Grocery Run" }, a = { "Taste Testing" } }),
    R(57.68, 74.65, { npc = "Skonk", t = { "Taste Testing" } }),
    at(HAMMER, { zone = "Hammerfall", range = "38-40",
      t = { "Raising Spirits", "Call to Arms", "Foul Magics", "Sigil of Strom", "Silky Sutures" },
      a = { "Call to Arms", "Ward Restocking", "Guile of the Raptor" } }),
    R(51.6, 67.7, { c = { "Guile of the Raptor" }, text = "12 Raptor Heart." }),
    R(53.0, 76.0, { c = { "Call to Arms" }, text = "10 Boulderfist Brute e 4 Boulderfist Magus." }),
    at(HAMMER, { zone = "Hammerfall", t = { "Call to Arms", "Guile of the Raptor", "Ward Restocking" },
      a = { "Call to Arms", "The Real Threat", "Sigil of Thoradin" } }),
    R(19.6, 66.6, { c = { "Call to Arms", "The Real Threat" },
      text = "(G) 7 Boulderfist Shaman, 3 Boulderfist Lord; testa di Or'Kalar." }),
    at(HAMMER, { zone = "Hammerfall", t = { "Call to Arms", "The Real Threat" },
      text = "Hai raggiunto le quest per il 40! Prossimo: Stranglethorn Vale e Badlands (in arrivo)." }),
  },
})

-- collega Silverpine -> Ashenvale
if ns.guides.undeadpaladin_silverpine then ns.guides.undeadpaladin_silverpine.next = "undeadpaladin_ashenvale" end

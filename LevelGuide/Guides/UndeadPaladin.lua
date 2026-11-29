-- LevelGuide - Paladino Non Morto (WoW Forever)
-- Percorso ispirato alla guida di Taverne Eternelle:
--   https://www.taverne-eternelle.fr/en/leveling-guide/undead/paladin/
-- Nomi delle quest in inglese (come nel client EN): servono per il completamento automatico.
-- Coordinate = mappa della zona. DA VERIFICARE IN GIOCO: WoW Forever puo' aver cambiato NPC o passi.

local ADDON, ns = ...

local TIRISFAL, SILVERPINE, UNDERCITY = 1420, 1421, 1458

-- NPC ricorrenti
local SARVIS  = { map = TIRISFAL, x = 30.8, y = 66.2, npc = "Shadow Priest Sarvis / Novice Elreth / Executor Arren" }
local BRILL   = { map = TIRISFAL, x = 61.7, y = 52.0, npc = "Brill: Innkeeper Renee / Coleman Farthing / Magistrate Sevren" }
local LINNEA  = { map = TIRISFAL, x = 65.5, y = 60.3, npc = "Deathguard Linnea / Hadric Harlson / Shelene Rhobart" }
local HOLLAND = { map = TIRISFAL, x = 57.4, y = 48.8, npc = "Junior Apothecary Holland" }
local KEEP    = { map = TIRISFAL, x = 21.85, y = 45.23, npc = "Bandarion Keep: Breton Samuels / Danitha Morr / Jorin Croge" }
local HADREC  = { map = SILVERPINE, x = 44.2, y = 39.8, npc = "Il Sepolcro: High Executor Hadrec / Dalar Dawnweaver / Apothecary Renferrel" }
local YORICK  = { map = SILVERPINE, x = 53.5, y = 13.4, npc = "Rane Yorick / Quinn Yorick" }
local LUMINA  = { map = SILVERPINE, x = 67.9, y = 24.9, npc = "Fenris Isle: tomba / scaffale / Lumina Windsinger" }

-- costruisce un passo partendo da un NPC/luogo ricorrente
local function at(place, s)
  s.map, s.x, s.y, s.npc = place.map, place.x, place.y, s.npc or place.npc
  return s
end
local function obj(map, x, y, s) s.map, s.x, s.y = map, x, y; return s end
local function T(x, y, s) return obj(TIRISFAL, x, y, s) end
local function S(x, y, s) return obj(SILVERPINE, x, y, s) end

------------------------------------------------------------------------
-- 1) Tirisfal Glades 1-12
------------------------------------------------------------------------
ns.RegisterGuide({
  id = "undeadpaladin_tirisfal",
  title = "Paladino Non Morto 1-12",
  zone = "Tirisfal Glades",
  race = "Scourge", class = "PALADIN", start = true,
  next = "undeadpaladin_silverpine",
  steps = {
    -- Deathknell
    T(30.2, 71.7, { zone = "Deathknell", range = "1-2", npc = "Undertaker Mordo",
      a = { "Rude Awakening" }, text = "Sei appena risorto: parla con il becchino davanti alla cripta." }),
    at(SARVIS, { zone = "Deathknell", t = { "Rude Awakening" }, a = { "The Mindless Ones", "A Difficult Path" },
      text = "Nella cappella. 'A Difficult Path' e' la prima quest da Paladino." }),
    at(SARVIS, { zone = "Deathknell", t = { "A Difficult Path" }, a = { "Rediscovering the Light" } }),
    obj(TIRISFAL, 31.7, 64.4, { zone = "Deathknell", c = { "Rediscovering the Light" },
      text = "Usa la tua luce sui Deathguard feriti qui vicino." }),
    T(32.8, 63.0, { zone = "Deathknell", c = { "The Mindless Ones" },
      text = "Uccidi 8 Mindless Zombie e 8 Wretched Zombie attorno alle case." }),
    at(SARVIS, { zone = "Deathknell", t = { "The Mindless Ones", "Rediscovering the Light" },
      a = { "Rattling the Rattlecages", "The Damned" } }),
    T(32.8, 64.9, { zone = "Deathknell", range = "2-4", c = { "The Damned" },
      text = "6 Scavenger Paw (lupi) e 6 Duskbat Wing (pipistrelli)." }),
    T(33.3, 62.2, { zone = "Deathknell", c = { "Rattling the Rattlecages" }, text = "Uccidi 12 Rattlecage Skeleton." }),
    at(SARVIS, { zone = "Deathknell", t = { "The Damned", "Rattling the Rattlecages" },
      a = { "Marla's Last Wish", "A Light in the Darkness", "Night Web's Hollow", "Scavenging Deathknell",
            "Coming to Terms", "Continue Your Training" } }),
    at(SARVIS, { zone = "Deathknell", t = { "Coming to Terms" }, a = { "Vital Intelligence" },
      text = "Quest di classe: consegna subito 'Coming to Terms'." }),
    T(32.1, 63.5, { zone = "Deathknell", range = "4-5", c = { "Scavenging Deathknell" },
      text = "Raccogli 6 Scavenged Goods (casse/barili tra le case)." }),
    T(27.2, 58.4, { zone = "Deathknell", c = { "Night Web's Hollow" },
      text = "Nella grotta: 10 Young Night Web Spider e 8 Night Web Spider." }),
    T(25.8, 58.9, { zone = "Deathknell", c = { "A Light in the Darkness" }, text = "Bersaglia i Webbed Forsaken nella grotta." }),
    at(SARVIS, { zone = "Deathknell", t = { "Scavenging Deathknell", "A Light in the Darkness", "Night Web's Hollow" },
      a = { "The Scarlet Crusade" } }),
    T(37.4, 66.5, { zone = "Deathknell", c = { "The Scarlet Crusade" }, text = "12 Scarlet Armband dai Crociati Scarlatti." }),
    T(36.6, 68.5, { zone = "Deathknell", c = { "Vital Intelligence" },
      text = "Prendi i Scarlet Crusade Documents nella casa sulla collina." }),
    T(31.2, 65.1, { zone = "Deathknell", c = { "Marla's Last Wish" },
      text = "Usa 'Bury Samuel's Remains' sulla tomba di Marla (cimitero)." }),
    at(SARVIS, { zone = "Deathknell", range = "5-6", t = { "Marla's Last Wish", "The Scarlet Crusade", "Vital Intelligence" },
      a = { "The Red Messenger" } }),
    T(36.6, 68.5, { zone = "Deathknell", c = { "The Red Messenger" }, text = "Altri Scarlet Crusade Documents nella stessa casa." }),
    at(SARVIS, { zone = "Deathknell", t = { "The Red Messenger" }, a = { "The Adventurer" },
      text = "Finito Deathknell! Ora si va verso Brill." }),

    -- Strada per Brill
    T(38.2, 56.8, { zone = "Tirisfal Glades", range = "6-7", npc = "Calvin Montague / Deathguard Simmer",
      a = { "Fields of Grief", "A Rogue's Deal" } }),
    T(38.2, 56.8, { zone = "Tirisfal Glades", npc = "Calvin Montague", c = { "A Rogue's Deal" },
      text = "Recupera la Nondescript Letter." }),
    T(43.1, 54.7, { zone = "Tirisfal Glades", npc = "Gordo", a = { "Gordo's Task" },
      text = "Il gigante di carne che cammina sulla strada." }),
    T(57.28, 55.49, { zone = "Brill", npc = "Eleanor Shackleton", t = { "The Adventurer" },
      a = { "Camping 101: Cooking", "Camping 101: Herbalism", "The Great Outdoors" },
      text = "Prendi anche le altre 'Camping 101' delle professioni che ti interessano." }),
    at(BRILL, { zone = "Brill", t = { "Camping 101: Cooking", "A Rogue's Deal", "Continue Your Training" },
      a = { "A Putrid Task", "A New Plague", "Patience", "Discipline" },
      text = "Imposta qui la pietra del ritorno (Innkeeper Renee) e passa dal trainer per le nuove abilita'." }),
    T(40.1, 44.1, { zone = "Tirisfal Glades", range = "7-8", c = { "A New Plague" }, text = "5 Darkhound Blood dai cani." }),
    at(BRILL, { zone = "Brill", c = { "Patience" },
      text = "Raccogli i rapporti di Dillinger, Kristof e Gordo (vedi testo della quest)." }),
    at(LINNEA, { zone = "Tirisfal Glades", a = { "Hides for the Forsaken" } }),
    at(BRILL, { zone = "Brill", t = { "Discipline", "A New Plague" }, a = { "A New Plague", "The Chill of Death" } }),
    T(46.6, 56.7, { zone = "Tirisfal Glades", range = "8-9", c = { "Gordo's Task" }, text = "3 Gloom Weed lungo il campo." }),
    T(53.3, 52.3, { zone = "Tirisfal Glades", c = { "A Putrid Task" }, text = "7 Putrid Claw dagli zombie." }),
    T(63.3, 40.7, { zone = "Tirisfal Glades", c = { "The Chill of Death", "Hides for the Forsaken" },
      text = "Duskbat Pelt, Darkhound Hide, Vile Fin Murloc Skin e Coarse Thread." }),
    T(31.96, 46.35, { zone = "Tirisfal Glades", npc = "Bareth Dawnstone", a = { "Seeking Refuge" } }),
    T(35.1, 50.0, { zone = "Tirisfal Glades", c = { "Fields of Grief" }, text = "10 Tirisfal Pumpkin nel campo." }),
    at(BRILL, { zone = "Brill", range = "9-10", t = { "Patience", "Seeking Refuge", "Fields of Grief", "A Putrid Task", "The Chill of Death" },
      a = { "Deaths in the Family", "The Haunted Mills", "Graverobbers", "Wanted: Maggot Eye", "The Mills Overrun",
            "Fields of Grief", "At War With The Scarlet Crusade", "Sticks and Bones" } }),
    at(HOLLAND, { zone = "Brill", t = { "Gordo's Task" }, a = { "Doom Weed" } }),
    T(46.5, 35.2, { zone = "Agamand Mills", c = { "The Mills Overrun" }, text = "5 Notched Rib e 3 Blackened Skull." }),
    T(47.3, 40.8, { zone = "Agamand Mills", c = { "The Haunted Mills" }, text = "Devlin's Remains." }),
    T(46.8, 33.1, { zone = "Agamand Mills", c = { "Deaths in the Family" }, text = "Resti di Gregor, Nissa e Thurman." }),
    T(57.3, 39.5, { zone = "Tirisfal Glades", range = "10-11", c = { "Graverobbers" },
      text = "8 Embalming Ichor; 8 Rot Hide Graverobber e 5 Rot Hide Mongrel." }),
    T(58.7, 30.8, { zone = "Tirisfal Glades", c = { "Wanted: Maggot Eye" }, text = "Uccidi Maggot Eye nella sua capanna." }),
    T(56.9, 39.4, { zone = "Tirisfal Glades", c = { "Doom Weed" }, text = "10 Doom Weed attorno al campo." }),
    T(35.0, 40.7, { zone = "Tirisfal Glades", c = { "A New Plague" }, text = "5 Vile Fin Scale dai murloc sul lago." }),
    T(35.1, 50.0, { zone = "Tirisfal Glades", c = { "Fields of Grief", "Sticks and Bones" },
      text = "Laced Pumpkin e Dry Branch (se non li hai gia')." }),
    at(HOLLAND, { zone = "Brill", t = { "Doom Weed" }, a = { "Tomb Weed" } }),
    at(BRILL, { zone = "Brill", t = { "The Mills Overrun", "A New Plague", "Wanted: Maggot Eye", "Graverobbers",
            "Deaths in the Family", "The Haunted Mills", "Fields of Grief" },
      a = { "A New Plague", "Forsaken Duties", "The Prodigal Lich", "Speak with Sevren" } }),
    T(63.5, 56.6, { zone = "Tirisfal Glades", npc = "Deathguard Terrence", a = { "The Argent Emissary" } }),
    at(LINNEA, { zone = "Tirisfal Glades", t = { "Hides for the Forsaken", "Forsaken Duties", "The Argent Emissary" },
      a = { "Return to the Magistrate", "Rear Guard Patrol" } }),
    T(86.8, 52.4, { zone = "Tirisfal Glades", range = "11-12", c = { "A New Plague" }, text = "4 Vicious Night Web Spider Venom." }),
    T(76.0, 61.2, { zone = "Tirisfal Glades", c = { "Rear Guard Patrol" }, text = "8 Bleeding Horror e 8 Wandering Spirit." }),
    T(57.4, 48.8, { zone = "Tirisfal Glades", c = { "Tomb Weed" }, text = "Tomb Weed nei cimiteri." }),
    at(LINNEA, { zone = "Tirisfal Glades", t = { "Rear Guard Patrol" }, a = { "The Cult of the Damned", "Remnants of War" } }),
    T(67.7, 62.7, { zone = "Tirisfal Glades", c = { "The Cult of the Damned", "Remnants of War" },
      text = "Dark Neophyte / Dark Enforcer; Necrotic Crystal Fragment." }),
    at(LINNEA, { zone = "Tirisfal Glades", t = { "The Cult of the Damned", "Remnants of War" }, a = { "Bandarion Keep" },
      text = "Bandarion Keep e' il nuovo rifugio dei Paladini Reietti in Whispering Wood." }),
    at(BRILL, { zone = "Brill", t = { "Speak with Sevren", "Return to the Magistrate", "A New Plague" },
      a = { "That Shadowvale Green Elixir" } }),
    at(HOLLAND, { zone = "Brill", t = { "Tomb Weed" } }),
    T(68.2, 41.9, { zone = "Tirisfal Glades", npc = "Gunther Arcanus", a = { "Proving Allegiance" } }),
    T(68.2, 41.9, { zone = "Tirisfal Glades", npc = "Gunther Arcanus", c = { "Proving Allegiance" },
      text = "Uccidi Lillith Nefara." }),
    T(68.2, 41.9, { zone = "Tirisfal Glades", npc = "Gunther Arcanus", t = { "Proving Allegiance" },
      a = { "The Prodigal Lich Returns" } }),
    T(68.2, 41.9, { zone = "Tirisfal Glades", c = { "The Prodigal Lich Returns" }, text = "Recupera la Nether Gem." }),
    at(BRILL, { zone = "Brill", c = { "The Prodigal Lich" },
      a = { "Delivery to Silverpine Forest", "Raleigh and the Undercity", "A Second Home" },
      text = "Sevren's Orders, Johaan's Findings, Bottle of Whispering Elixir, Deliah's Ring (vedi testo quest)." }),
    at(BRILL, { zone = "Brill", t = { "That Shadowvale Green Elixir", "Sticks and Bones" } }),

    -- Undercity
    obj(UNDERCITY, 84.0, 17.0, { zone = "Undercity", npc = "Bethor Iceshard / Raleigh Andrean",
      t = { "The Prodigal Lich", "The Prodigal Lich Returns", "Raleigh and the Undercity" },
      text = "Coordinate indicative. Bethor e' nel Magic Quarter; Raleigh nella Trade Quarter. Consegna qui anche le Camping 101 di Blacksmithing/Engineering/Mining.",
      manual = true }),

    -- Est di Tirisfal
    at(LINNEA, { zone = "Tirisfal Glades", a = { "Rear Guard Patrol" },
      text = "Consegna anche le Camping 101 di Leatherworking/Skinning se le hai." }),
    T(80.7, 45.8, { zone = "Tirisfal Glades", c = { "Rear Guard Patrol" }, text = "Uccidi Riptear e prendi il suo cuore." }),
    T(86.73, 47.72, { zone = "Scarlet Watch Post", npc = "Deathguard Falgan", a = { "A Lesson in Divinity" } }),
    T(79.5, 55.2, { zone = "Scarlet Watch Post", c = { "A Lesson in Divinity" }, text = "Scarlet Crusade Attack Plans." }),
    at(LINNEA, { zone = "Tirisfal Glades", t = { "Rear Guard Patrol" } }),

    -- Bandarion Keep
    T(33.0, 48.5, { zone = "Tirisfal Glades", c = { "At War With The Scarlet Crusade" }, text = "10 Scarlet Warrior." }),
    at(KEEP, { zone = "Bandarion Keep", range = "12", t = { "A Second Home", "A Lesson in Divinity", "Bandarion Keep" },
      a = { "Murlocs at the Gates", "Touring the Grounds", "Making Repairs", "The Tarnished", "A Lesson in Divinity",
            "A Token of Good Faith", "A Righteous Cause", "Leonid's Letter", "As Above, So Below", "The One That Got Away" },
      text = "Rifugio dei Paladini Reietti. Fai subito il giro (Touring the Grounds), Sturdy Lumber e Glowing Crystal Fragment." }),
    at(KEEP, { zone = "Bandarion Keep", t = { "Touring the Grounds", "Making Repairs", "A Righteous Cause", "Leonid's Letter", "The One That Got Away" } }),
    T(16.3, 56.7, { zone = "Whispering Wood", c = { "Murlocs at the Gates", "The Tarnished" },
      text = "Vile Fin Attacker / Seer; testa di Rudolph Gelhardt; Tarnished Drudge e Zealot." }),
    T(10.8, 64.6, { zone = "Whispering Wood", c = { "As Above, So Below" }, text = "Faintly Glowing Bone." }),
    at(KEEP, { zone = "Bandarion Keep", t = { "Murlocs at the Gates", "The Tarnished", "As Above, So Below" } }),
    obj(UNDERCITY, 57.0, 91.0, { zone = "Undercity", npc = "Tanis Alderwood / Lady Sylvanas Windrunner",
      t = { "A Lesson in Divinity", "A Token of Good Faith" }, manual = true,
      text = "Sylvanas e' nel Royal Quarter (coordinate indicative)." }),

    -- Crociata Scarlatta
    at(BRILL, { zone = "Brill", t = { "At War With The Scarlet Crusade" },
      a = { "Proof of Demise", "At War With The Scarlet Crusade", "The Family Crypt" } }),
    T(79.0, 55.8, { zone = "Scarlet Watch Post", c = { "At War With The Scarlet Crusade" },
      text = "Captain Perrine, 3 Scarlet Zealot, 3 Scarlet Missionary." }),
    T(86.73, 47.72, { zone = "Scarlet Watch Post", npc = "Deathguard Falgan", t = { "A Lesson in Divinity" } }),
    at(BRILL, { zone = "Brill", t = { "At War With The Scarlet Crusade" }, a = { "At War With The Scarlet Crusade" } }),
    T(79.2, 55.6, { zone = "Scarlet Watch Post", c = { "At War With The Scarlet Crusade" }, text = "Captain Vachon e 5 Scarlet Friar." }),
    at(BRILL, { zone = "Brill", t = { "At War With The Scarlet Crusade" }, a = { "At War With The Scarlet Crusade" } }),
    T(51.5, 29.8, { zone = "Tirisfal Glades", c = { "The Family Crypt" },
      text = "Cripta: teschio di Dargol, 8 Wailing Ancestor, 8 Rotting Ancestor." }),
    T(33.0, 48.5, { zone = "Tirisfal Glades", c = { "Proof of Demise" }, text = "10 Scarlet Insignia Ring." }),
    at(BRILL, { zone = "Brill", t = { "Proof of Demise", "The Family Crypt" }, a = { "A New Plague" } }),
    at(BRILL, { zone = "Brill", c = { "A New Plague" }, t = { "A New Plague" }, text = "Johaan's Special Drink." }),
    T(79.5, 25.1, { zone = "Tirisfal Glades", c = { "At War With The Scarlet Crusade" },
      text = "Torre a nord-est: Captain Melrache e 2 Scarlet Bodyguard." }),
    at(BRILL, { zone = "Brill", t = { "At War With The Scarlet Crusade" },
      text = "Tirisfal finita! Prossima tappa: Silverpine Forest (a sud)." }),
  },
})

------------------------------------------------------------------------
-- 2) Silverpine Forest 12-20
------------------------------------------------------------------------
ns.RegisterGuide({
  id = "undeadpaladin_silverpine",
  title = "Paladino Non Morto 12-20",
  zone = "Silverpine Forest",
  race = "Scourge", class = "PALADIN",
  steps = {
    at(HADREC, { zone = "Il Sepolcro", range = "12-13", t = { "Supplying the Sepulcher", "The Dead Fields", "Report to Hadrec" },
      a = { "Prove Your Worth", "A Recipe For Death", "Lost Deathstalkers", "Border Crossings", "Return to Quinn (Again)",
            "Ride to the Undercity", "The Decrepit Ferry" },
      text = "Consegna anche 'Delivery to Silverpine Forest' ad Apothecary Renferrel. Prendi il punto di volo." }),
    S(50.6, 39.0, { zone = "Silverpine Forest", c = { "Prove Your Worth" }, text = "5 Moonrage Whitescalp." }),
    at(HADREC, { zone = "Il Sepolcro", t = { "Prove Your Worth" }, a = { "Arugal's Folly" } }),
    S(52.8, 28.6, { zone = "Silverpine Forest", c = { "Arugal's Folly" }, text = "Remedy of Arugal." }),
    S(58.4, 34.9, { zone = "Lordamere Lake", npc = "Corpse Laden Boat", t = { "The Decrepit Ferry" }, a = { "Rot Hide Clues" } }),
    S(56.2, 9.2, { zone = "Silverpine Forest", range = "13-14", npc = "Deathstalker Erland", a = { "Escorting Erland" },
      text = "Scorta Erland fino a Rane Yorick." }),
    at(YORICK, { zone = "Silverpine Forest", t = { "Escorting Erland", "Lost Deathstalkers", "Return to Quinn (Again)" },
      a = { "Wild Hearts", "The Deathstalkers' Report", "Wild Eyes" } }),
    at(YORICK, { zone = "Silverpine Forest", c = { "The Deathstalkers' Report", "Wild Eyes" },
      text = "Deathstalker Report e Murloc Eye (vedi testo quest)." }),
    S(56.1, 13.0, { zone = "Silverpine Forest", c = { "Wild Hearts" }, text = "6 Discolored Worg Heart." }),
    S(43.4, 18.7, { zone = "Silverpine Forest", c = { "A Recipe For Death" }, text = "Grizzled Bear Heart e Skittering Blood." }),
    at(HADREC, { zone = "Il Sepolcro", range = "14-16",
      t = { "Arugal's Folly", "Wild Hearts", "The Deathstalkers' Report", "Rot Hide Clues", "Wild Eyes" },
      a = { "Arugal's Folly", "Return to Quinn", "The Engraved Ring", "Rot Hide Ichor" } }),
    S(41.2, 27.4, { zone = "Silverpine Forest", c = { "Arugal's Folly" }, text = "6 Glutton Shackle e 3 Darksoul Shackle." }),
    at(HADREC, { zone = "Il Sepolcro", t = { "Arugal's Folly" }, a = { "Arugal's Folly" } }),
    S(58.6, 44.9, { zone = "Silverpine Forest", c = { "Arugal's Folly" }, text = "Testa di Grimson." }),
    S(67.1, 30.4, { zone = "Silverpine Forest", c = { "Rot Hide Ichor" }, text = "8 Rot Hide Ichor." }),
    at(YORICK, { zone = "Silverpine Forest", t = { "Return to Quinn" }, a = { "Ivar the Foul" } }),
    S(51.5, 13.9, { zone = "Silverpine Forest", c = { "Ivar the Foul" }, text = "Uccidi Ivar nella stalla." }),
    at(YORICK, { zone = "Silverpine Forest", t = { "Ivar the Foul" } }),
    at(HADREC, { zone = "Il Sepolcro", range = "16-18", t = { "Arugal's Folly", "Rot Hide Ichor" },
      a = { "Arugal's Folly", "Rot Hide Origins" } }),
    S(49.9, 60.3, { zone = "Silverpine Forest", npc = "Dalaran Crate", t = { "Border Crossings" }, a = { "Maps and Runes" } }),
    S(49.9, 60.3, { zone = "Silverpine Forest", c = { "Maps and Runes" }, text = "Rune-inscribed Pendant." }),
    S(46.5, 74.4, { zone = "Pyrewood Village", npc = "Deathstalker Faerleia", a = { "Pyrewood Ambush" },
      text = "Imboscata di gruppo: cerca compagni se serve." }),
    S(46.2, 73.1, { zone = "Pyrewood Village", c = { "Arugal's Folly" }, text = "6 Pyrewood Shackle." }),
    at(HADREC, { zone = "Il Sepolcro", range = "18-20", t = { "Arugal's Folly", "Maps and Runes" },
      a = { "Dalar's Analysis", "Ambermill Investigations" } }),
    S(59.4, 63.6, { zone = "Ambermill", c = { "Ambermill Investigations" }, text = "8 Dalaran Pendant." }),
    at(HADREC, { zone = "Il Sepolcro", t = { "Ambermill Investigations" }, a = { "The Weaver" } }),
    S(63.4, 64.3, { zone = "Ambermill", c = { "The Weaver" }, text = "Il bastone di Ataeric." }),
    at(HADREC, { zone = "Il Sepolcro", t = { "The Weaver" },
      text = "Fine della guida 12-20. Prossime zone (in arrivo): Hillsbrad, Ashenvale, Thousand Needles..." }),
  },
})

-- LevelGuide - Plugin per Daylight UI
-- Se Daylight UI e' installato, LevelGuide si registra come suo plugin:
--   - la finestra prende skin, font e colore d'accento di Daylight (e li segue se cambi stile)
--   - finestra e freccia diventano spostabili con i "movers" di Daylight
--   - le dissolvenze le gestisce Daylight (le stesse scelte di fade delle sue parti)
--   - nel menu tasto destro del quest tracker compare "Mostra nella guida"
-- Senza Daylight UI l'addon funziona da solo come prima.
-- Usa solo DaylightUI.API (l'unica parte che Daylight promette stabile) e controlla ogni funzione prima di usarla.

local ADDON, ns = ...
local PLUGIN = "LevelGuide"

local function try(fn, ...)
  if type(fn) ~= "function" then return false end
  local ok, res = pcall(fn, ...)
  if not ok then
    if LevelGuideDB and LevelGuideDB.debug then print("|cff33ccffLevelGuide|r Daylight: " .. tostring(res)) end
    return false
  end
  return true, res
end

-- trova il passo del percorso che riguarda una quest (per ID o titolo)
local function FindStep(questID, title)
  local nt = title and ns.norm(title)
  for _, gid in ipairs(ns.guideOrder) do
    for i, step in ipairs(ns.guides[gid].steps) do
      for _, list in ipairs({ step.a or {}, step.c or {}, step.t or {} }) do
        for _, q in ipairs(list) do
          local k = ns.key(q)
          if (questID and k == questID) or (nt and k == nt) then return gid, i end
        end
      end
    end
  end
end

local function QuestTitle(quest)
  if quest.title then return quest.title end
  local id = quest.questID or quest.id
  local get = C_QuestLog and (C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo)
  return id and get and get(id)
end

local function ApplyStyle(API)
  local opts = { skinned = false }
  if API.Font then local _, f = try(API.Font); opts.font = f end
  if API.Accent then
    local ok, r, g, b = pcall(API.Accent)
    if ok and r then opts.accent = { r, g, b } end
  end
  if ns.UI and ns.UI.ApplyDaylight then ns.UI.ApplyDaylight(opts) end
  if ns.Arrow and opts.accent then ns.Arrow.color = opts.accent end
end

-- legge le opzioni da Daylight e le applica
local SETTING_KEYS = { "show", "scale", "autoLocate", "nativePin", "flight", "arrow", "autoQuest", "talents", "talentBuild", "talentPanel" }
local function ApplySettings(API)
  if not API.GetSetting then return end
  local function get(k)
    local ok, v = pcall(API.GetSetting, PLUGIN, k)
    if ok then return v end
  end
  for _, k in ipairs(SETTING_KEYS) do
    local v = get(k)
    if v ~= nil then
      if k == "show" then LevelGuideDB.hidden = not v
      else LevelGuideDB[k] = v end
    end
  end
  local f = _G.LevelGuideFrame
  if f then
    f:SetScale(LevelGuideDB.scale or 1)
    if LevelGuideDB.hidden then f:Hide() else f:Show() end
  end
  if ns.Arrow then ns.Arrow.SetEnabled(LevelGuideDB.arrow ~= false) end
  ns.Refresh()
end

local function Init()
  local D = _G.DaylightUI
  if not (D and D.API and D.RegisterPlugin) then return end
  local API = D.API

  local ok = try(D.RegisterPlugin, D, PLUGIN, {
    needs = { 1, 0 },
    icon = "Interface\\Icons\\INV_Misc_Map_01",
    color = "f58cba",
    short = "Guida",
  })
  if not ok then return end

  local my = API.For and select(2, try(API.For, PLUGIN))
  ns.Daylight = { API = API, my = my }

  -- impostazioni del plugin (dove Daylight salva le scelte di dissolvenza)
  -- pagina opzioni nella sezione "Plugins" della finestra opzioni di Daylight UI
  local buildValues = {}
  if ns.Talents then
    for _, b in ipairs(ns.Talents.List()) do buildValues[b.id] = b.label end
  end
  local guideValues = {}
  for _, gid in ipairs(ns.guideOrder) do guideValues[gid] = ns.guides[gid].title end
  try(D.RegisterModule, D, PLUGIN, {
    plugin = PLUGIN,
    label = "LevelGuide",
    defaults = {
      fade = {},
      show = not LevelGuideDB.hidden,
      scale = LevelGuideDB.scale or 1,
      autoLocate = LevelGuideDB.autoLocate ~= false,
      nativePin = LevelGuideDB.nativePin ~= false,
      flight = LevelGuideDB.flight ~= false,
      arrow = LevelGuideDB.arrow ~= false,
      autoQuest = LevelGuideDB.autoQuest ~= false,
      talents = LevelGuideDB.talents ~= false,
      talentBuild = LevelGuideDB.talentBuild or "ret",
      talentPanel = LevelGuideDB.talentPanel ~= false,
    },
    options = { pages = {
      { id = "main", label = "LevelGuide", desc = "Guida di levelling passo-passo con segnalino e scia.",
        groups = {
          { label = "Guida", items = {
            { type = "toggle", key = "show", label = "Mostra la guida", desc = "Come /lg." },
            { type = "slider", key = "scale", label = "Dimensione finestra", min = 0.6, max = 1.6, step = 0.05, unit = "x" },
            { type = "toggle", key = "autoLocate", label = "Trova il passo giusto al login",
              desc = "Guarda livello, zona e quest gia' completate e riparte dal primo passo da fare." },
            { type = "button", label = "Trova il passo giusto adesso", func = function() ns.Locate(false) end },
            { type = "button", label = "Passo successivo", func = function() ns.Next() end },
            { type = "button", label = "Passo precedente", func = function() ns.Prev() end },
          } },
          { label = "Navigazione", items = {
            { type = "toggle", key = "nativePin", label = "Segnalino nel mondo",
              desc = "Il rombo del gioco con la distanza, sul prossimo obiettivo." },
            { type = "toggle", key = "flight", label = "Prendi il volo",
              desc = "Se la meta e' in un'altra zona lontana, prima ti porta al maestro di volo e ti dice dove volare." },
            { type = "text", label = "La scia di puntini verso il segnalino la disegna Daylight UI." },
            { type = "toggle", key = "arrow", label = "Freccia di riserva",
              desc = "Compare solo se la meta e' su un altro continente o il segnalino non c'e'." },
          } },
          { label = "Quest", items = {
            { type = "toggle", key = "autoQuest", label = "Accetta e consegna da sola",
              desc = "Solo le quest del percorso. Tieni Shift per saltarla; le ricompense a scelta restano a te." },
            { type = "toggle", key = "talents", label = "Consigli sui talenti",
              desc = "Quando hai punti da spendere ti dice dove metterli, secondo la build scelta qui sotto." },
            { type = "dropdown", key = "talentBuild", label = "Build dei talenti",
              desc = "Per livellare e' consigliata Retribution.", values = buildValues },
            { type = "toggle", key = "talentPanel", label = "Percorso accanto ai talenti",
              desc = "Quando apri la finestra dei talenti, a destra compare il percorso della build con i talenti gia' presi spuntati." },
            { type = "text", label = "Comandi: /lg, /lg trova, /lg passo N, /lg guide." },
          } },
        } },
    } },
  })

  -- skin della finestra
  local frame = _G.LevelGuideFrame
  if frame and API.Skin and try(API.Skin, frame, { window = true }) then
    ns.UI.ApplyDaylight({ skinned = true })
  end
  ApplyStyle(API)

  if my then
    -- movers: sposti guida e freccia insieme al resto della UI
    if my.RegisterMover then
      try(my.RegisterMover, frame, "guide", "Guida di levelling", { "RIGHT", UIParent, "RIGHT", -60, 120 })
      if _G.LevelGuideArrow then
        try(my.RegisterMover, _G.LevelGuideArrow, "arrow", "Freccia della guida", { "CENTER", UIParent, "CENTER", 0, 180 })
      end
    end

    -- riconosce la finestra dei talenti di Daylight per agganciarci il percorso
    if ns.TalentPanel then ns.TalentPanel.WatchDaylight(my) end

    -- dissolvenze gestite da Daylight
    if my.RegisterFade and try(my.RegisterFade, {
      key = "panel", scope = PLUGIN, path = "fade",
      frames = function() return { _G.LevelGuideFrame, _G.LevelGuideArrow } end,
    }) then
      ns.Daylight.fades = true
    end

    -- se cambi tema/accento in Daylight, la guida lo segue
    if my.On then
      try(my.On, "StyleChanged", function() ApplyStyle(API) end)
      try(my.On, "SettingChanged", function(scope)
        if scope == PLUGIN then ApplySettings(API) else ApplyStyle(API) end
      end)
    end

    -- tasto destro su una quest nel tracker: "Mostra nella guida"
    if my.AddQuestMenu then
      try(my.AddQuestMenu, "route", {
        label = "Mostra nella guida",
        show = function(quest)
          return FindStep(quest.questID or quest.id, QuestTitle(quest)) ~= nil
        end,
        onClick = function(quest)
          local gid, i = FindStep(quest.questID or quest.id, QuestTitle(quest))
          if gid then
            LevelGuideCharDB.guide, LevelGuideCharDB.step = gid, i
            ns.Refresh()
            if ns.UI then ns.UI.Flash() end
          end
        end,
      })
    end
  end

  ApplySettings(API)
  -- /dui guida apre/chiude la guida
  if my and my.RegisterCommand then
    try(my.RegisterCommand, "guida", function() ns.UI.Toggle() end, "Mostra/nascondi la guida di levelling")
  end
  print("|cff33ccffLevelGuide|r: collegato a Daylight UI. Opzioni: finestra opzioni di Daylight > Plugins > LevelGuide.")
end

ns.DaylightInit = Init

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  -- dopo che Core ha creato finestra e freccia
  C_Timer.After(0, Init)
end)

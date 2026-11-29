-- LevelGuide - Accetta/consegna automatica (stile RestedXP)
-- Solo per le quest del percorso: passo corrente e i prossimi passi. Tieni premuto Shift per saltarla.
-- Se la quest offre piu' ricompense a scelta, la scelta resta a te.

local ADDON, ns = ...

local LOOKAHEAD = 8

-- nomi delle quest del percorso vicino al passo corrente
local function RouteQuests()
  local want = { accept = {}, turnin = {} }
  local g = ns.GetGuide and ns.GetGuide()
  if not g then return want end
  local from = LevelGuideCharDB.step
  for i = from, math.min(#g.steps, from + LOOKAHEAD) do
    local s = g.steps[i]
    for _, q in ipairs(s.a or {}) do want.accept[ns.key(q)] = true end
    for _, q in ipairs(s.t or {}) do want.turnin[ns.key(q)] = true end
  end
  return want
end

local function Enabled()
  return LevelGuideDB and LevelGuideDB.autoQuest ~= false and not IsShiftKeyDown()
end

local function Wanted(list, title, id)
  return (id and list[id]) or (title and list[ns.norm(title)])
end

local f = CreateFrame("Frame")
f:RegisterEvent("GOSSIP_SHOW")
f:RegisterEvent("QUEST_GREETING")
f:RegisterEvent("QUEST_DETAIL")
f:RegisterEvent("QUEST_PROGRESS")
f:RegisterEvent("QUEST_COMPLETE")

f:SetScript("OnEvent", function(_, event)
  if not Enabled() then return end
  local want = RouteQuests()

  if event == "GOSSIP_SHOW" and C_GossipInfo then
    -- prima consegna, poi accetta
    for _, q in ipairs(C_GossipInfo.GetActiveQuests and C_GossipInfo.GetActiveQuests() or {}) do
      if q.isComplete and Wanted(want.turnin, q.title, q.questID) then
        return C_GossipInfo.SelectActiveQuest(q.questID)
      end
    end
    for _, q in ipairs(C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests() or {}) do
      if Wanted(want.accept, q.title, q.questID) then
        return C_GossipInfo.SelectAvailableQuest(q.questID)
      end
    end

  elseif event == "QUEST_GREETING" then
    for i = 1, (GetNumActiveQuests and GetNumActiveQuests() or 0) do
      local title, complete = GetActiveTitle(i)
      if complete and Wanted(want.turnin, title) then return SelectActiveQuest(i) end
    end
    for i = 1, (GetNumAvailableQuests and GetNumAvailableQuests() or 0) do
      if Wanted(want.accept, GetAvailableTitle(i)) then return SelectAvailableQuest(i) end
    end

  elseif event == "QUEST_DETAIL" then
    local id = GetQuestID and GetQuestID()
    if Wanted(want.accept, GetTitleText(), id) then AcceptQuest() end

  elseif event == "QUEST_PROGRESS" then
    local id = GetQuestID and GetQuestID()
    if IsQuestCompletable() and Wanted(want.turnin, GetTitleText(), id) then CompleteQuest() end

  elseif event == "QUEST_COMPLETE" then
    local id = GetQuestID and GetQuestID()
    if Wanted(want.turnin, GetTitleText(), id) then
      local n = GetNumQuestChoices()
      if n <= 1 then GetQuestReward(n) end -- con piu' ricompense scegli tu
    end
  end
end)

local addonName, ns = ...
if type(ns) ~= "table" then
  ns = {}
end

-- Which client's game rules apply, and who the player is (class, race, faction).
-- API differences are still detected per feature where they are used;
-- WOW_PROJECT_ID is never read.
local Client = {}

local select = select

local FIRST_TBC_EXPANSION_LEVEL = 1

-- "forever", "tbc" or "era", read live on every call.
function Client.Get()
  -- Forever has C_TooltipInfo.GetTrainerService; Classic Era and TBC do not.
  local tooltipInfo = _G.C_TooltipInfo
  if tooltipInfo ~= nil and tooltipInfo.GetTrainerService ~= nil then
    return "forever"
  end
  local getLevel = _G.GetClassicExpansionLevel
  local level = getLevel and getLevel()
  if type(level) == "number" and level >= FIRST_TBC_EXPANSION_LEVEL then
    return "tbc"
  end
  return "era"
end

-- Class token, race token and faction of the player, as the skill list and
-- Next at N group read them.
function Client.Player()
  local class = select(2, _G.UnitClass("player"))
  local race = select(2, _G.UnitRace("player"))
  local faction = _G.UnitFactionGroup("player")
  return class, race, faction
end

ns.Client = Client
return Client

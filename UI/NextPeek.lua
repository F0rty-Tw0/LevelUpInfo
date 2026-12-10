local addonName, ns = ...
if type(ns) ~= "table" then
  ns = {}
end

local Client = ns.Client or require("LevelUpInfo.Core.Client")
local Localization = ns.Localization or require("LevelUpInfo.Core.Localization")
local Format = ns.Format or require("LevelUpInfo.Core.Format")
local SkillList = ns.SkillList or require("LevelUpInfo.Data.SkillList")
local NextLevel = ns.NextLevel or require("LevelUpInfo.Data.NextLevel")

local format = string.format
local ipairs = ipairs
local min = math.min
local type = type

local Text = Localization.Text

-- The minimap button tooltip's peek: what the trainer teaches at the next
-- cached level with something new, with prices and a total. Built only on
-- hover, from data read fresh each time; no events, timers or frames.
local NextPeek = {}

local MAX_ROWS = 5
local NEXT_GROUP = "next"
local NO_PRICE = ""
local BLANK_LINE = " "

local db
local charDB

function NextPeek.Install(database, characterDB)
  db = database
  charDB = characterDB
end

local function line(text, color)
  local r, g, b = color:GetRGB()
  return { kind = "line", text = text, r = r, g = g, b = b }
end

local function double(left, right, leftColor, rightColor)
  local lr, lg, lb = leftColor:GetRGB()
  local rr, rg, rb = rightColor:GetRGB()
  return { kind = "double", left = left, right = right, lr = lr, lg = lg, lb = lb, rr = rr, rg = rg, rb = rb }
end

-- White when the player can pay `cost`, red when not (as the window's rows).
local function priceColor(money, cost)
  return money >= cost and _G.HIGHLIGHT_FONT_COLOR or _G.RED_FONT_COLOR
end

-- The skill name, then its rank in gray when it has one.
local function nameText(entry)
  if type(entry.rank) == "string" and entry.rank ~= "" then
    return entry.name .. " " .. Format.ColorCode(_G.GRAY_FONT_COLOR) .. entry.rank .. "|r"
  end
  return entry.name
end

local function skillLine(entry, money)
  local white = _G.HIGHLIGHT_FONT_COLOR
  if entry.cost == nil then
    return double(nameText(entry), NO_PRICE, white, white)
  end
  return double(nameText(entry), _G.GetMoneyString(entry.cost), white, priceColor(money, entry.cost))
end

-- Heading, the first MAX_ROWS skills, "+N more", then the total of every skill.
local function levelLines(level, entries)
  local money = _G.GetMoney()
  local lines = { line(format(Text("Next at %d"), level), _G.NORMAL_FONT_COLOR) }
  for i = 1, min(#entries, MAX_ROWS) do
    lines[#lines + 1] = skillLine(entries[i], money)
  end
  if #entries > MAX_ROWS then
    lines[#lines + 1] = line(format(Text("+%d more"), #entries - MAX_ROWS), _G.GRAY_FONT_COLOR)
  end
  local total = SkillList.GroupTotal(entries, NEXT_GROUP)
  if total ~= nil then
    local color = priceColor(money, total)
    lines[#lines + 1] = double(Text("Total"), _G.GetMoneyString(total), color, color)
  end
  return lines
end

-- Line specs, no tooltip calls: { kind = "line", text, r, g, b } or
-- { kind = "double", left, right, lr, lg, lb, rr, rg, rb }. Empty at max level
-- with nothing cached above it.
function NextPeek.Lines()
  local class, race, faction = Client.Player()
  local playerLevel = _G.UnitLevel("player")
  local level, entries = NextLevel.Find(db.trainers, class, race, faction, playerLevel, charDB.hidden)
  if level ~= nil then
    return levelLines(level, entries)
  end
  if playerLevel < _G.GetMaxPlayerLevel() then
    return { line(Text("Visit your class trainer to see all new skills."), _G.GRAY_FONT_COLOR) }
  end
  return {}
end

-- Computes every line first, so an error adds nothing; then a blank line and
-- the lines in order.
function NextPeek.AddLines(tooltip)
  local lines = NextPeek.Lines()
  if #lines == 0 then
    return
  end
  tooltip:AddLine(BLANK_LINE)
  for _, spec in ipairs(lines) do
    if spec.kind == "double" then
      tooltip:AddDoubleLine(spec.left, spec.right, spec.lr, spec.lg, spec.lb, spec.rr, spec.rg, spec.rb)
    else
      tooltip:AddLine(spec.text, spec.r, spec.g, spec.b)
    end
  end
end

ns.NextPeek = NextPeek
return NextPeek

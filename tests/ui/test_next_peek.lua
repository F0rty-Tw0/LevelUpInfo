-- The minimap tooltip peek: what the trainer teaches at the next cached level
-- that has something, with prices and a total, built from the real skill list
-- and Next at N lookup on a fixture trainer cache.
local Assert = require("tests.helpers.assert")
local Wow = require("tests.helpers.wow")

local W
local NextPeek

local LEVEL = 10
local NEXT_LEVEL = 12
local MAX_LEVEL = 60
local HINT = "Visit your class trainer to see all new skills."
local GRAY_CODE = "|cff808080"
local FADE, INNER_FIRE, MIND_BLAST, RENEW, SHADOW_WORD_PAIN, SMITE = 586, 588, 8092, 139, 589, 585
local NAMES = {
  [FADE] = "Fade",
  [INNER_FIRE] = "Inner Fire",
  [MIND_BLAST] = "Mind Blast",
  [RENEW] = "Renew",
  [SHADOW_WORD_PAIN] = "Shadow Word: Pain",
  [SMITE] = "Smite",
}
local WHITE = { 1, 1, 1 }
local RED = { 1, 0.1, 0.1 }
local GOLD = { 1, 0.82, 0 }
local GRAY = { 0.5, 0.5, 0.5 }

local FILES = {
  "Core/Client.lua",
  "Core/Localization.lua",
  "Core/Format.lua",
  "Data/TrainerCache.lua",
  "Data/BuiltinSpells.lua",
  "Data/SkillList.lua",
  "Data/NextLevel.lua",
  "UI/NextPeek.lua",
}

local function spell(cost, rank)
  return { cost = cost, rank = rank or "Rank 1", races = { Scourge = true } }
end

-- Fresh fake client and modules; `skills` ([spellID] = cache entry) sit at
-- NEXT_LEVEL, or the cache is empty when nil. No built-in class tables load.
local function setup(skills, options)
  options = options or {}
  W = Wow.Install()
  W.level = options.level or LEVEL
  W.maxLevel = MAX_LEVEL
  W.money = options.money or 1000
  for spellID, name in pairs(NAMES) do
    W.spells[spellID] = { name = name, iconID = 1 }
  end
  local ns = { OtherSources = { PRIEST = {} } }
  for _, file in ipairs(FILES) do
    assert(loadfile(file))("LevelUpInfo", ns)
  end
  NextPeek = ns.NextPeek
  local levels = {}
  if skills then
    levels[NEXT_LEVEL] = skills
  end
  local db = { trainers = { PRIEST = { covered = { Scourge = LEVEL }, levels = levels } } }
  NextPeek.Install(db, { hidden = options.hidden or {} })
end

local function assertColor(r, g, b, expected)
  Assert.equal(r, expected[1])
  Assert.equal(g, expected[2])
  Assert.equal(b, expected[3])
end

local function assertDouble(line, left, right, leftColor, rightColor)
  Assert.equal(line.kind, "double")
  Assert.equal(line.left, left)
  Assert.equal(line.right, right)
  assertColor(line.lr, line.lg, line.lb, leftColor)
  assertColor(line.rr, line.rg, line.rb, rightColor)
end

local function assertLine(line, text, color)
  Assert.equal(line.kind, "line")
  Assert.equal(line.text, text)
  assertColor(line.r, line.g, line.b, color)
end

local function sixSkills()
  return {
    [FADE] = spell(10),
    [INNER_FIRE] = spell(20),
    [MIND_BLAST] = spell(30),
    [RENEW] = spell(40),
    [SHADOW_WORD_PAIN] = spell(50),
    [SMITE] = spell(60),
  }
end

local function test_next_level_heading_and_rows()
  setup({ [RENEW] = spell(100, "Rank 1"), [FADE] = spell(200, "") })
  local lines = NextPeek.Lines()
  Assert.equal(#lines, 4)
  assertLine(lines[1], "Next at 12", GOLD)
  assertDouble(lines[2], "Fade", "200c", WHITE, WHITE)
  assertDouble(lines[3], "Renew " .. GRAY_CODE .. "Rank 1|r", "100c", WHITE, WHITE)
  assertDouble(lines[4], "Total", "300c", WHITE, WHITE)
end

local function test_six_entries_show_five_and_plus_one_more()
  setup(sixSkills())
  local lines = NextPeek.Lines()
  Assert.equal(#lines, 8)
  Assert.equal(lines[6].left, "Shadow Word: Pain " .. GRAY_CODE .. "Rank 1|r")
  assertLine(lines[7], "+1 more", GRAY)
  assertDouble(lines[8], "Total", "210c", WHITE, WHITE)
end

local function test_five_entries_no_more_line()
  local skills = sixSkills()
  skills[SMITE] = nil
  setup(skills)
  local lines = NextPeek.Lines()
  Assert.equal(#lines, 7)
  assertDouble(lines[7], "Total", "150c", WHITE, WHITE)
end

local function test_unaffordable_row_and_total_red()
  setup({ [RENEW] = spell(100), [FADE] = spell(200) }, { money = 150 })
  local lines = NextPeek.Lines()
  assertDouble(lines[2], "Fade " .. GRAY_CODE .. "Rank 1|r", "200c", WHITE, RED)
  assertDouble(lines[3], "Renew " .. GRAY_CODE .. "Rank 1|r", "100c", WHITE, WHITE)
  assertDouble(lines[4], "Total", "300c", RED, RED)
end

local function test_nil_cost_empty_right_and_no_total_under_two_priced()
  setup({ [RENEW] = spell(100), [FADE] = spell(nil) })
  local lines = NextPeek.Lines()
  Assert.equal(#lines, 3)
  assertDouble(lines[2], "Fade " .. GRAY_CODE .. "Rank 1|r", "", WHITE, WHITE)
  assertDouble(lines[3], "Renew " .. GRAY_CODE .. "Rank 1|r", "100c", WHITE, WHITE)
end

local function test_hidden_skill_skipped()
  setup({ [RENEW] = spell(100), [FADE] = spell(200) }, { hidden = { Renew = true } })
  local lines = NextPeek.Lines()
  Assert.equal(#lines, 2)
  Assert.equal(lines[2].left, "Fade " .. GRAY_CODE .. "Rank 1|r")
end

local function test_no_data_below_cap_shows_trainer_hint()
  setup(nil)
  local lines = NextPeek.Lines()
  Assert.equal(#lines, 1)
  assertLine(lines[1], HINT, GRAY)
end

local function test_at_cap_returns_empty()
  setup(nil, { level = MAX_LEVEL })
  Assert.equal(#NextPeek.Lines(), 0)
end

local function test_add_lines_empty_adds_nothing()
  setup(nil, { level = MAX_LEVEL })
  NextPeek.AddLines(_G.GameTooltip)
  Assert.equal(#W.tooltip, 0)
end

local function test_add_lines_prefixes_blank_line()
  setup({ [RENEW] = spell(100) })
  NextPeek.AddLines(_G.GameTooltip)
  Assert.equal(#W.tooltip, 3)
  Assert.equal(W.tooltip[1][1], "AddLine")
  Assert.equal(W.tooltip[1][2], " ")
  Assert.equal(W.tooltip[2][1], "AddLine")
  Assert.equal(W.tooltip[2][2], "Next at 12")
  Assert.equal(W.tooltip[3][1], "AddDoubleLine")
  Assert.equal(W.tooltip[3][2], "Renew " .. GRAY_CODE .. "Rank 1|r")
  Assert.equal(W.tooltip[3][3], "100c")
end

return function()
  test_next_level_heading_and_rows()
  test_six_entries_show_five_and_plus_one_more()
  test_five_entries_no_more_line()
  test_unaffordable_row_and_total_red()
  test_nil_cost_empty_right_and_no_total_under_two_priced()
  test_hidden_skill_skipped()
  test_no_data_below_cap_shows_trainer_hint()
  test_at_cap_returns_empty()
  test_add_lines_empty_adds_nothing()
  test_add_lines_prefixes_blank_line()
end

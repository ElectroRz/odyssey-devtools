local Machine = require("../modules/StateMachine")
local Selector = require("../modules/TargetSelector")
local Roller = require("../modules/LootRoller")
local passed = 0
local function check(ok)
    assert(ok, "check " .. (passed + 1))
    passed += 1
end
local function rejects(fn)
    check(not pcall(fn))
end

local graph = {ready = {"active"}, active = {"won", "lost"}, won = {}, lost = {}}
local run = Machine.new(graph, "ready")
graph.ready[1] = "won"
check(not run.transition("won") and run.state() == "ready")
check(run.can("active") and run.transition("active"))
check(run.transition("lost") and run.terminal())
check(not run.transition("active") and run.state() == "lost")
rejects(function() run.can("missing") end)
rejects(function() Machine.new({a = {"b"}}, "a") end)
rejects(function() Machine.new({a = {}}, "b") end)
rejects(function() Machine.new({a = {"a", "a"}}, "a") end)
rejects(function() Machine.new({a = {[2] = "a"}}, "a") end)

local function nearest(distance)
    if distance <= 5 then return -distance end
    return nil
end
for _, pool in ipairs({{b = 3, a = 3}, {a = 3, b = 3}}) do
    check(Selector.select(pool, nearest) == "a")
end
check(Selector.select({a = 3, b = 1}, nearest) == "b")
check(Selector.select({a = 6}, nearest) == nil)
check(Selector.select({}, nearest) == nil)
rejects(function() Selector.select({1}, nearest) end)
rejects(function() Selector.select({a = 1}, function() return 0/0 end) end)
rejects(function() Selector.select({a = 1}, function() return math.huge end) end)

local entries = {{id = "a", weight = 2}, {id = "off", weight = 0}, {id = "b", weight = 3}}
local loot = Roller.new(entries)
entries[1].id = "changed"
entries[1].weight = 0
local counts = {a = 0, off = 0, b = 0}
for ticket = 1, 5 do
    local id = loot.roll(function(total)
        assert(total == 5)
        return ticket
    end)
    check(id == (if ticket <= 2 then "a" else "b"))
    counts[id] += 1
end
for id, count in pairs(counts) do
    check(loot.probabilities[id] == count / 5)
end
rejects(function() loot.probabilities.a = 1 end)
for _, n in ipairs({0, -1, 1.5, 6, math.huge, 0/0}) do
    rejects(function() loot.roll(function() return n end) end)
end
for _, n in ipairs({0, -1, 1.5, 2147483648, math.huge, 0/0}) do
    rejects(function() Roller.new({{id = "x", weight = n}}) end)
end
rejects(function() Roller.new({}) end)
rejects(function() Roller.new({entries[3], entries[3]}) end)
rejects(function() Roller.new({[2] = entries[3]}) end)
print("PASS", passed, "foundation checks")

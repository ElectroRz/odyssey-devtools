local Budget = require("../modules/PerformanceBudget")
local Schedule = require("../modules/DistanceBudget")
local Perception = require("../modules/PerceptionController")
local Limiter = require("../modules/RateLimiter")
local Cleaner = require("../modules/ResourceCleaner")

local checks = 0
local function check(value)
    assert(value, "failed assertion " .. (checks + 1))
    checks += 1
end
local function rejects(fn)
    check(not pcall(fn))
end

local trace = {}
for i = 1, 100 do trace[i] = 101 - i end
local stats = Budget.summarize(trace, 50)
check(stats.count == 100 and stats.p50 == 50 and stats.p95 == 95 and stats.p99 == 99)
check(stats.targetMs == 20 and stats.overTarget == 80 and stats.worst == 100)
check(trace[1] == 100)
check(Budget.summarize({20}, 50).overTarget == 0)
rejects(function() Budget.summarize({}, 60) end)
rejects(function() Budget.summarize({[2] = 1}, 60) end)
rejects(function() Budget.summarize({10}, 0) end)

local bands = {{through = 5, period = 1}, {through = 20, period = 3}}
local scheduler = Schedule.new(bands)
bands[1].period = 2
check(scheduler.due(5, 1, 2))
check(not scheduler.due(20.01, 0, 0))
for tick = 0, 5 do
    local count = 0
    for slot = 0, 8 do
        if scheduler.due(20, tick, slot) then count += 1 end
    end
    check(count == 3)
end
rejects(function() Schedule.new({}) end)
rejects(function() Schedule.new({{through = -0.5, period = 1}}) end)
rejects(function() Schedule.new({bands[2], bands[1]}) end)
rejects(function() Schedule.new({{through = 2, period = 0}}) end)
rejects(function() scheduler.due(2, 0.5, 1) end)

local probes = 0
local function clear()
    probes += 1
    return true
end
check(Perception.check(11, 1, 10, 90, clear) == "range")
check(Perception.check(10, -1, 10, 90, clear) == "cone")
check(probes == 0)
check(Perception.check(10, 0, 10, 180, clear) == "visible")
check(Perception.check(0, -1, 0, 60, clear) == "visible")
check(Perception.check(1, -1, 2, 360, function() return false end) == "occluded")
check(probes == 2)
rejects(function() Perception.check(1, 2, 1, 90, clear) end)
rejects(function() Perception.check(1, 1, 1, 0, clear) end)
rejects(function() Perception.check(1, 1, 1, 90, function() return nil end) end)
rejects(function() Perception.check(1, 1, 1, 90, function() error("probe unavailable") end) end)

local a, b = Limiter.new(2, 2), Limiter.new(2, 2)
check(a.allow(0, 2) and not a.allow(0, 1) and b.allow(0, 1))
check(not a.allow(0.25, 1) and a.allow(0.5, 1))
rejects(function() a.allow(0.4, 1) end)
rejects(function() a.allow(1, 3) end)
check(a.allow(100, 2) and not a.allow(100, 1))
rejects(function() Limiter.new(0, 1) end)
for _, bad in ipairs({-1, math.huge, 0/0}) do
    rejects(function() Budget.summarize({bad}, 60) end)
    rejects(function() scheduler.due(bad, 1, 0) end)
    rejects(function() Perception.check(bad, 1, 1, 90, clear) end)
    rejects(function() a.allow(bad, 1) end)
    rejects(function() Limiter.new(1, bad) end)
end

local scope, order = Cleaner.new(), {}
rejects(function() scope.add(false) end)
scope.add(function() table.insert(order, 1) end)
scope.add(function() error("synthetic failure") end)
scope.add(function()
    table.insert(order, 3)
    assert(#scope.close() == 0)
end)
local failures = scope.close()
check(#failures == 1 and failures[1] == 2)
check(order[1] == 3 and order[2] == 1)
check(#scope.close() == 0 and #order == 2)
rejects(function() scope.add(function() end) end)
print("PASS", checks, "advanced module checks")

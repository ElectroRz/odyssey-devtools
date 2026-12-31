local Budget = require("../modules/PerformanceBudget")
local Schedule = require("../modules/DistanceBudget")
local Perception = require("../modules/PerceptionController")
local Limiter = require("../modules/RateLimiter")
local Cleaner = require("../modules/ResourceCleaner")

-- A synthetic trace for demonstrating units only.
local summary = Budget.summarize({10, 20, 30}, 50)
assert(summary.overTarget == 1)
local work = Schedule.new({{through = 12, period = 1}, {through = 40, period = 4}})
local scope = Cleaner.new()
local active = true
scope.add(function() active = false end)
local seen = 0
for tick = 0, 7 do
    if active and work.due(20, tick, 1) then
        local reason = Perception.check(20, 1, 25, 90, function() return true end)
        if reason == "visible" then seen += 1 end
    end
end
assert(seen == 2 and #scope.close() == 0 and not active)

local requests = Limiter.new(2, 1)
assert(requests.allow(0, 2) and not requests.allow(0, 1) and requests.allow(1, 1))
print("PASS synthetic scheduling, sight, cleanup, timing and admission")

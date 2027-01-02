-- Same deterministic decision workload in Lune or Studio. No rendering or path cost.
local Budget = require("../modules/PerformanceBudget")
local Distance = require("../modules/DistanceBudget")
local Perception = require("../modules/PerceptionController")
local Target = require("../modules/TargetSelector")
local bands = Distance.new({{through=12,period=1},{through=40,period=4},{through=80,period=8}})
local choices = {east=1, west=1}
local function score(value) return value end
local function clear() return true end
local function wall() return false end
local function trial(n, stagger)
    local calls, locks, peak, last, samples = 0, 0, 0, {}, {}
    for t=1, 272 do
        local active = 0
        local start = os.clock()
        for i=1,n do
            local d = (i*17)%80 + 1
            if bands.due(d,t,if stagger then i else 0) then
                active += 1
                local age = t - (last[i] or 0)
                assert(age <= (if d<=12 then 1 elseif d<=40 then 4 else 8))
                last[i] = t
                local reason = Perception.check(d, if i%5==0 then -1 else 1, 65, 90, if i%3==0 then wall else clear)
                if reason=="visible" then
                    assert(Target.select(choices,score)=="east")
                    if t>32 then locks += 1 end
                end
            end
        end
        local elapsed = (os.clock()-start)*1000
        if t>32 then
            calls += active
            peak = math.max(peak,active)
            table.insert(samples,elapsed)
        end
    end
    for i=1,n do assert(last[i] and 272-last[i]<8) end
    return Budget.summarize(samples,60),calls,locks,peak
end
for _,n in {25,50,100,150} do
    local proceed = true
    for pass=1,3 do
        local baseline
        for _,stagger in (if pass==2 then {true,false} else {false,true}) do
            local s,c,l,p = trial(n,stagger)
            local signature = c.."/"..l
            assert(not baseline or signature==baseline, "decision counts diverged")
            baseline = signature
            print(string.format("%d,%d,%s,%d,%d,%d,%.6f,%.6f,%.6f",n,pass,if stagger then "spread" else "aligned",c,l,p,s.p50,s.p95,s.worst))
            if s.p95>2 or s.worst>16 then proceed=false break end
        end
        if not proceed then break end
    end
    if not proceed then print("STOP load gate",n) break end
end

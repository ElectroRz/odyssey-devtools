-- Fixed 12-turn horizon. Each policy sees the same three hazard schedules.
local Limiter = require("../modules/RateLimiter")
local policies = {
    rush = function() return "strike" end,
    guard = function(danger) return if danger then "block" else "strike" end,
    kite = function(danger,t) return if danger or t%2==0 then "move" else "strike" end,
}
local function match(policy,offset,broken)
    local hp,foe,spent,blocked,moved = 9,14,0,0,0
    local limiter = Limiter.new(2,0.5)
    for t=1,12 do
        local danger = (t+offset)%3==0
        local action = policy(danger,t)
        if action=="strike" and limiter.allow(t,1) then
            foe = math.max(0,foe-2)
            spent += 1
        elseif action=="block" then blocked += 1
        elseif action=="move" then moved += 1 end
        if foe==0 then break end
        if danger and (action=="strike" or (broken and action=="block")) then hp -= 3 end
        if hp==0 then break end
    end
    return hp,foe,spent,blocked,moved
end
for _,name in {"rush","guard","kite"} do
    for offset=0,2 do
        local policy = policies[name]
        local hp,foe,spent,blocked,moved = match(policy,offset,false)
        assert(spent<=7 and foe==14-2*spent)
        if name=="rush" then assert(hp==0 and foe>0)
        elseif name=="guard" then
            assert(hp==9 and blocked>0 and match(policy,offset,true)<hp, "broken block escaped")
        else assert(moved>0 and hp==9 and foe>0) end
        print("LAB-03",name,offset,"hp",hp,"foe",foe,"actions",spent,blocked,moved)
    end
end

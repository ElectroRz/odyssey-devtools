-- Independent model. No Studio or production services. Damage before periodic recovery.
local function battle(strategy,seed,mutant)
    local hp,foe,level,revived,dodges=8,16,1,0,0
    for turn=1,18 do
        local hazard=(seed+turn)%4
        local action=strategy(turn,hazard,hp)
        if action=="heal" then hp=math.min(8,hp+3)
        elseif action=="hit" then foe=math.max(0,foe-1-level)
        elseif action=="dodge" and hazard==0 then dodges+=1 end
        if foe<=8 then level=2 end
        if foe==0 then return "win",level,revived,dodges,turn end
        if hazard<=1 and not (action=="guard" or (action=="dodge" and not mutant)) then
            hp=math.max(0,hp-(if hazard==0 then 6 else 3))
        end
        if hp==0 then
            if revived==1 then return "loss",level,revived,dodges,turn end
            revived=1
            hp=5
        end
        assert(hp>0 and hp<=8)
    end
    return "timeout",level,revived,dodges,18
end
local bots={
    beginner=function(t) return if t%2==0 then "hit" else "idle" end,
    intermediate=function(_,h) return if h==0 then "dodge" else "hit" end,
    defensive=function(_,h) return if h<2 then "guard" else "hit" end,
    aggressive=function() return "hit" end,
    strategic=function(_,h,hp)
        if h==0 then return "dodge" end
        if h==1 and hp<=5 then return "guard" end
        if h==2 and hp<=5 then return "heal" end
        return "hit"
    end,
}
local changed,wins,losses,up,recover,avoid=0,0,0,0,0,0
for _,name in {"beginner","intermediate","defensive","aggressive","strategic"} do
    for seed=0,3 do
        local policy=bots[name]
        local status,l,r,d,t=battle(policy,seed,false)
        assert(status~="timeout" and r<=1)
        local original=table.concat({status,l,r,d,t},",")
        assert(original==table.concat({battle(policy,seed,false)},","))
        local detected=original~=table.concat({battle(policy,seed,true)},",")
        if detected then changed+=1 end
        if status=="win" then wins+=1 assert(l==2) else losses+=1 end
        if l==2 then up+=1 end
        recover+=r
        avoid+=d
        print(name..","..seed..","..original..","..tostring(detected))
    end
end
assert(changed>0 and wins>0 and losses>0 and up>0 and recover>0 and avoid>0)

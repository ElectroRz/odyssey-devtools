-- Permanent result takes focus. Pending upgrades survive dismissal until acknowledged.
local Machine = require("../modules/StateMachine")
local Cleaner = require("../modules/ResourceCleaner")
local function replay(events)
    local phase = Machine.new({play={"result"},result={"summary"},summary={}},"play")
    local view, scope, owned, pending, seen, generation = "hud",Cleaner.new(),0,0,{},0
    local function render()
        local nextView = if phase.state()=="result" then "result" elseif pending>0 then "upgrade" else "hud"
        if view==nextView then return end
        assert(#scope.close()==0)
        view,scope,generation = nextView,Cleaner.new(),generation+1
        if view~="hud" then
            owned += 1
            scope.add(function() owned -= 1 end)
        end
        assert(owned==(if view=="hud" then 0 else 1))
    end
    for _,id in events do
        if id=="end" then phase.transition("result")
        elseif not seen[id] then pending += 1 seen[id]=true end
        render()
    end
    assert(view=="result" and pending==2)
    local function confirm(token)
        if token~=generation then return end
        if view=="result" then assert(phase.transition("summary"))
        elseif view=="upgrade" then pending -= 1 generation += 1 end
        render()
    end
    confirm(generation-1)
    assert(view=="result")
    confirm(generation)
    assert(view=="upgrade" and pending==2)
    local old = generation
    confirm(old)
    confirm(old)
    assert(pending==1)
    confirm(generation)
    assert(view=="hud" and owned==0 and pending==0)
    print("LAB-04",table.concat(events,","),"result > upgrade x2 > hud",owned)
end
replay({"L1","end","L1","L2","end"})
replay({"end","L2","L1","L2"})

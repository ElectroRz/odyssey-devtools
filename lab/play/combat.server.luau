-- Studio Play server, one local player. Run after the horde stops.
local players=game:GetService("Players")
assert(game.PlaceId==0 and game.GameId==0 and game:GetService("RunService"):IsServer()
    and game:GetService("RunService"):IsStudio() and #players:GetPlayers()==1)
assert(not workspace:FindFirstChild("LabScouts") and not workspace:FindFirstChild("LabCombat"))
local player=players:GetPlayers()[1]
local remote=Instance.new("RemoteEvent")
remote.Name="LabCombat"
local current=player.Character
local epoch=1
local deadline,seen,casts={},{},{}
local function hum() return current:FindFirstChildOfClass("Humanoid") end
local function reserve(source,id)
    casts[id]={owner=source,epoch=epoch,state="windup"}
    return casts[id]
end
local function resolve(cast,tick,mode)
    if cast.epoch~=epoch or current~=player.Character then return "stale" end
    if seen[cast] then return "duplicate" end
    if cast.state~="windup" then return cast.state end
    if hum().Health<=0 then return "dead" end
    seen[cast]=true
    local key=if mode=="source" then cast.owner else "shared"
    if tick<(deadline[key] or 0) then return "immune" end
    deadline[key]=tick+(if mode=="none" then 0 else 3)
    hum():TakeDamage(7)
    return "accepted"
end
local function check()
    assert(not current:FindFirstChildOfClass("ForceField"))
    for _,mode in {"global","source","none"} do
        deadline={}
        hum().Health=100
        local a,b=reserve("red",1),reserve("blue",2)
        assert(resolve(a,0,mode)=="accepted")
        assert(resolve(a,0,mode)=="duplicate")
        assert(resolve(b,0,mode)==(if mode=="global" then "immune" else "accepted"))
        assert(resolve(reserve("red",3),1,mode)==(if mode=="none" then "accepted" else "immune"))
        assert(resolve(reserve("red",4),3,mode)=="accepted")
        local expected=if mode=="global" then 86 elseif mode=="source" then 79 else 72
        assert(hum().Health==expected)
        remote:SetAttribute(mode,expected)
    end
    local a,b=reserve("red",5),reserve("blue",6)
    a.state="cancelled"
    b.state="interrupted"
    assert(resolve(a,4,"none")=="cancelled" and resolve(b,4,"none")=="interrupted")
    assert(hum().Health==72)
    remote:SetAttribute("window","passed")
end
check()
local pending=reserve("red",7)
player.CharacterAdded:Connect(function(char)
    current=char
    epoch+=1
    deadline,seen,casts={},{},{}
    local h=char:WaitForChild("Humanoid")
    assert(resolve(pending,10,"none")=="stale" and h.Health>0)
    remote:SetAttribute("epoch",epoch)
end)
remote.OnServerEvent:Connect(function(sender,action,...)
    if sender~=player or action~="tap" or select("#",...)~=0 or remote:GetAttribute("tap") then
        remote:SetAttribute("rejectedHealth",hum().Health)
        return
    end
    assert(resolve(reserve("red",8),5,"none")=="accepted")
    remote:SetAttribute("tap",hum().Health)
end)
remote.Parent=workspace
return "ready"

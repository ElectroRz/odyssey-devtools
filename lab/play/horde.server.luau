-- Run once on the Studio Play server, with a matching client probe.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsServer() and game.PlaceId==0 and game.GameId==0)
assert(#game.Players:GetPlayers()==1 and workspace:FindFirstChild("Baseplate"))
local stats=game:GetService("Stats")
local http=game:GetService("HttpService")
assert(not workspace:FindFirstChild("LabProbe"))
local probe=Instance.new("RemoteEvent")
probe.Name="LabProbe"
probe.Parent=workspace
local function npc(i,folder)
    local model=Instance.new("Model")
    model.Name="Scout"..i
    local home=Vector3.new(((i-1)%15-7)*4,4,60+math.floor((i-1)/15)*4)
    local function block(name,size,offset)
        local p=Instance.new("Part")
        p.Name=name
        p.Size=size
        p.CFrame=CFrame.new(home+offset)
        p.Color=Color3.fromRGB(50,166,155)
        p.Parent=model
        return p
    end
    local center=block("HumanoidRootPart",Vector3.new(2,2,1),Vector3.zero)
    center.Transparency=1
    local function join(name,size,pos)
        local p=block(name,size,pos)
        local joint=Instance.new("Motor6D")
        joint.Part0=center
        joint.Part1=p
        joint.C0=CFrame.new(pos)
        joint.Parent=center
        return p
    end
    join("Torso",Vector3.new(2,2,1),Vector3.zero)
    join("Head",Vector3.one*1.4,Vector3.new(0,1.65,0)).Color=Color3.fromRGB(251,182,72)
    for _,side in {-1,1} do
        local label=if side==-1 then "Left " else "Right "
        join(label.."Leg",Vector3.new(1,2,1),Vector3.new(side*0.5,-2,0))
        join(label.."Arm",Vector3.new(1,2,1),Vector3.new(side*1.5,0,0))
    end
    local h=Instance.new("Humanoid")
    h.RequiresNeck=false
    h.WalkSpeed=6
    h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    h.Parent=model
    model.PrimaryPart=center
    model.Parent=folder
    center:SetNetworkOwner(nil)
    return {h=h,root=center,home=home}
end
local function percentile(data,f)
    table.sort(data)
    return data[math.ceil(#data*f)] or 0
end
local busy=false
-- 100 exceeded the AI budget on the first pass. Do not retry it or 150.
local allowed={0,10,25,50}
local stage,pass=1,1
local order={"aligned","spread","spread","aligned","aligned","spread"}
probe.OnServerEvent:Connect(function(player,action,ok)
    if busy or stage>#allowed then return end
    if action=="stop" then stage=#allowed+1 return end
    if action~="trial" or ok~=true then return end
    busy=true
    local n=allowed[stage]
    local mode=order[pass]
    local folder=Instance.new("Folder")
    folder.Name="LabScouts"
    local row={n=n,mode=mode,pass=pass,baseMb=stats:GetTotalMemoryUsageMb(),baseCount=stats.InstanceCount}
    local success,err=pcall(function()
        folder.Parent=workspace
        local actors={}
        for i=1,n do actors[i]=npc(i,folder) end
        task.wait(1)
        row.liveMb=stats:GetTotalMemoryUsageMb()
        row.liveCount=stats.InstanceCount
        assert(row.liveMb-row.baseMb<160,"server memory")
        local ai,intervals,reaction={},{},{}
        probe:FireClient(player,"start")
        local start=os.clock()
        local tick,peak,issued=0,0,0
        repeat
            local dt=run.Heartbeat:Wait()*1000
            assert(dt<250,"server stall")
            table.insert(intervals,dt)
            local t=os.clock()
            local count=0
            for i,a in actors do
                if tick%6==(if mode=="aligned" then 0 else i%6) then
                    count+=1
                    local target=a.home+Vector3.new(0,0,-14)
                    if (a.root.Position-target).Magnitude<24 then
                        a.h:MoveTo(target)
                        issued+=1
                    end
                end
                if not a.reacted and a.home.Z-a.root.Position.Z>0.15 then
                    a.reacted=true
                    table.insert(reaction,(t-start)*1000)
                end
            end
            table.insert(ai,(os.clock()-t)*1000)
            peak=math.max(peak,count)
            tick+=1
        until tick==120 or os.clock()-start>5
        row.ticks=tick
        row.commands=issued
        row.moved=#reaction
        row.peak=peak
        row.ai95=percentile(ai,0.95)
        row.ai50=percentile(ai,0.50)
        row.server95=percentile(intervals,0.95)
        row.reaction95=percentile(reaction,0.95)
        row.reaction50=percentile(reaction,0.5)
        row.alive=0
        for _,a in actors do if a.h.Health>0 then row.alive+=1 end end
    end)
    probe:FireClient(player,"end")
    folder:Destroy()
    task.wait(1)
    row.afterMb=stats:GetTotalMemoryUsageMb()
    row.afterCount=stats.InstanceCount
    row.removed=workspace:FindFirstChild("LabScouts")==nil
    row.safe=success and row.ticks==120 and row.moved==n and row.alive==n and row.removed
        and row.server95<=40 and row.ai95<=2 and row.afterMb-row.baseMb<64
    if not success then warn(err) end
    if not row.safe then stage=#allowed+1
    elseif pass==#order then stage+=1 pass=1
    else pass+=1 end
    busy=false
    probe:FireClient(player,"done",http:JSONEncode(row))
end)
return "ready"

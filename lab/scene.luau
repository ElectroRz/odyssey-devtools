-- Optional Edit-mode scene probe. Start in an unsaved, empty Baseplate only.
local run = game:GetService("RunService")
assert(run:IsEdit() and game.PlaceId==0 and game.GameId==0 and workspace:FindFirstChild("Baseplate"))
local camera = workspace.CurrentCamera
local root = Instance.new("Folder")
root.Name = "DisposableAgents"
assert(not workspace:FindFirstChild(root.Name))
root.Parent=workspace
local function probe()
    local rows = {"actors,trial,median_ms,p95_ms,worst_ms"}
    local actors={}
    local function tick(t)
        for i,p in actors do
            local x = (i-1)%15-7
            local z = math.floor((i-1)/15)-5
            local offset = math.sin(t/12+i)*0.35
            p.CFrame=CFrame.new(x*1.7+offset,2,z*1.7)
        end
        return run.Heartbeat:Wait()*1000
    end
    for _,n in {0,25,50,100,150} do
        for i=#actors+1,n do
            local p=Instance.new("Part")
            p.Anchored=true
            p.CanCollide=false
            p.Size=Vector3.new(1,2,1)
            p.Color=Color3.fromRGB(19,117,125)
            p.Parent=root
            actors[i]=p
        end
        for trial=1,3 do
            local samples={}
            for t=1,40 do
                local ms=tick(t)
                if ms>250 or workspace.CurrentCamera~=camera or not run:IsEdit() then
                    table.insert(rows,"STOP unstable session")
                    return table.concat(rows,"\n")
                end
                if t>10 then table.insert(samples,ms) end
            end
            table.sort(samples)
            table.insert(rows,string.format("%d,%d,%.4f,%.4f,%.4f",n,trial,samples[15],samples[29],samples[30]))
            if samples[29]>40 or samples[30]>100 then
                table.insert(rows,"STOP load gate")
                return table.concat(rows,"\n")
            end
        end
    end
    return table.concat(rows,"\n")
end
local ok, result=pcall(probe)
root:Destroy()
assert(ok,result)
return result

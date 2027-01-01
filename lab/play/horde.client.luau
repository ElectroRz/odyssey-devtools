-- Play client. A single failed gate ends the series, including the empty control.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId==0 and game.GameId==0)
local probe=assert(workspace:WaitForChild("LabProbe",5))
local stats=game:GetService("Stats")
local http=game:GetService("HttpService")
local camera=workspace.CurrentCamera
local original={camera.CFrame,camera.CameraType,camera.FieldOfView,camera.Focus}
local view=CFrame.lookAt(Vector3.new(0,40,125),Vector3.new(0,2,70))
local invalid=false
local function quantile(a,f)
    table.sort(a)
    return a[math.ceil(#a*f)] or 0
end
local active=false
local samples={}
local count=0
local row
local function sample()
    local r={mb=stats:GetTotalMemoryUsageMb(),count=stats.InstanceCount}
    for _,key in {"PhysicsStepTime","RenderCPUFrameTime","RenderGPUFrameTime","DataReceiveKbps","DataSendKbps"} do
        pcall(function() r[key]=stats[key] end)
    end
    return r
end
local frame=run.RenderStepped:Connect(function(dt)
    if active then
        if camera~=workspace.CurrentCamera or (camera.CFrame.Position-view.Position).Magnitude>0.01
            or camera.CFrame.LookVector:Dot(view.LookVector)<0.9999 or camera.FieldOfView~=56 then
            invalid=true
        end
        table.insert(samples,dt*1000)
    end
end)
local function finish()
    frame:Disconnect()
    if workspace.CurrentCamera==camera and camera.CameraType==Enum.CameraType.Scriptable then
        camera.CFrame,camera.CameraType,camera.FieldOfView,camera.Focus=unpack(original)
    end
end
local events
local function stop()
    events:Disconnect()
    finish()
    probe:FireServer("stop")
    probe:SetAttribute("Complete",true)
end
events=probe.OnClientEvent:Connect(function(action,json)
    if action=="start" then
        samples={}
        row.live=sample()
        active=true
    elseif action=="end" then
        active=false
        row.tail=sample()
    elseif action=="done" then
        row.server=http:JSONDecode(json)
        row.after=sample()
        row.frames=#samples
        row.p50=quantile(samples,0.5)
        row.p95=quantile(samples,0.95)
        row.p99=quantile(samples,0.99)
        row.worst=quantile(samples,1)
        row.clean=not workspace:FindFirstChild("LabScouts")
        row.cameraOK=not invalid
        row.safe=row.cameraOK and row.server.safe and row.frames>=30 and row.clean and row.p95<=40 and row.worst<=100
            and row.after.mb-row.base.mb<64 and row.live and row.live.mb-row.base.mb<160
        count+=1
        probe:SetAttribute("Row"..count,http:JSONEncode(row))
        probe:SetAttribute("Count",count)
        if not row.safe or count==24 then stop() return end
        row={base=sample()}
        probe:FireServer("trial",true)
    end
end)
task.delay(0.5,function()
    camera.CameraType=Enum.CameraType.Scriptable
    camera.CFrame=view
    camera.FieldOfView=56
    task.wait(1.5)
    row={base=sample()}
    probe:FireServer("trial",true)
end)
task.delay(240,function() if events.Connected then stop() end end)
return tostring(camera.ViewportSize)

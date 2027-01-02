-- LAB-05. Paste into the Command Bar of a disposable, unpublished Baseplate in Edit.
-- Run again to remove the study and restore the editor camera.
local run=game:GetService("RunService")
assert(game.PlaceId == 0 and game.GameId == 0 and run:IsStudio() and (run:IsEdit() or run:IsClient()))
local playing=not run:IsEdit()
local focusPoint=Vector3.new(40,2.8,0)
local name = "Odyssey_BeaconStudy"
local camera = workspace.CurrentCamera
local function owns(model)
    if camera~=workspace.CurrentCamera or camera.FieldOfView~=40 then return false end
    if not playing then return camera.Focus.Position==focusPoint end
    local last=model:GetAttribute("LastFrame")
    return camera.CameraType==Enum.CameraType.Scriptable and (not last or camera.CFrame==last)
end
local function restore(model)
    if owns(model) then
        camera.CFrame=model:GetAttribute("OriginalFrame")
        camera.Focus=model:GetAttribute("OriginalFocus")
        camera.FieldOfView=model:GetAttribute("OriginalFov")
        camera.CameraType=Enum.CameraType[model:GetAttribute("OriginalType")]
        if playing then
            local ok=camera.CFrame==model:GetAttribute("OriginalFrame")
                and camera.Focus==model:GetAttribute("OriginalFocus")
                and camera.FieldOfView==model:GetAttribute("OriginalFov")
                and camera.CameraType.Name==model:GetAttribute("OriginalType")
            workspace:SetAttribute("BeaconRestored",ok)
        end
    end
end
local previous = workspace:FindFirstChild(name)
if previous then
    assert(previous:GetAttribute("LabOwner") == "BeaconStudy1")
    if playing then
        previous:SetAttribute("Interrupted",true)
    else
        restore(previous)
        previous:Destroy()
    end
    return
end
local refined, reduced = true, false
local rig = Instance.new("Model")
rig.Name = name
rig:SetAttribute("LabOwner","BeaconStudy1")
rig:SetAttribute("OriginalFrame",camera.CFrame)
rig:SetAttribute("OriginalFocus",camera.Focus)
rig:SetAttribute("OriginalFov",camera.FieldOfView)
rig:SetAttribute("OriginalType",camera.CameraType.Name)
rig.Parent = workspace
local ink, jade, gold, pearl = "162839","107e82","ffac43","f8edd0"
local function part(label,x,y,z,color,lit,round)
    local p=Instance.new("Part")
    p.Name=label
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=not lit
    p.Size=Vector3.new(x,y,z)
    p.Material=if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
    if round then p.Shape=Enum.PartType.Ball end
    p.Color=Color3.fromHex(color)
    p.Parent=rig
    return p
end
local cf,rot=CFrame.new,CFrame.Angles
local root=cf(40,0,0)
local lens=part("Amber lens",0.68,0.68,0.2,gold,true,true)
local face=part("Mask",2.15,1.42,1.38,ink)
local cap=part("Canopy",if refined then 3.25 else 2.2,0.28,1.85,jade)
local crown=part("Fin",0.23,if refined then 1.1 else 0.3,0.55,gold)
local torso=part("Shell",1.86,1.83,1.14,jade)
local sash=part("Band",1.99,0.22,1.22,pearl)
local core=part("Heart",0.44,0.44,0.18,gold)
local arms,gloves={},{}
local trim={}
local function accent(parent,offset,x,y,z,color)
    if refined then table.insert(trim,{part("Detail",x,y,z,color),parent,offset}) end
end
accent(face,cf(0,0,0.7)*rot(0,0,math.pi/4),0.79,0.79,0.05,gold)
accent(face,cf(0,0,0.74)*rot(0,0,math.pi/4),0.63,0.63,0.05,ink)
accent(cap,cf(0,-0.13,0.92),3.22,0.055,0.06,pearl)
accent(torso,cf(0,0.18,0.58)*rot(0,0,math.pi/4),0.82,0.82,0.09,ink)
for _,side in {-1,1} do
    part("Boot",0.86,0.56,1.2,ink).CFrame=root*cf(0.69*side,0.28,0.07)
    part("Leg",0.54,1.15,0.67,pearl).CFrame=root*cf(0.64*side,0.95,0)
    arms[side]=part("Arm",0.52,1.17,0.64,ink)
    gloves[side]=part("Cuff",0.82,0.85,0.92,if refined and side==1 then gold else pearl)
    accent(gloves[side],cf(0,0.21,0),0.87,0.14,0.96,ink)
    accent(face,cf(1.09*side,0,0),0.19,0.75,0.84,gold)
    for i=1,3 do
        accent(face,cf(side*(0.55+i*0.12),-0.25,0.70),0.05,0.12+i*0.07,0.05,jade)
    end
end
local grip=part("Grip",0.18,2.2,0.18,ink)
local guard=part("Guard",0.58,0.19,0.58,gold)
local emitter=part("Beacon",0.4,0.49,0.4,pearl,true)
local warning=part("Windup",0.16,0.16,0.16,gold,true,true)
local motes={}
for i=1,if reduced then 1 else 9 do motes[i]=part("Cue",0.13,0.13,0.13,gold,true) end
local t=0
local connection,death,interrupt
local function release()
    if connection then connection:Disconnect() end
    if death then death:Disconnect() end
    if interrupt then interrupt:Disconnect() end
    restore(rig)
end
rig.Destroying:Connect(function()
    release()
end)
local function stop()
    if rig.Parent then release() rig:Destroy() end
end
interrupt=rig:GetAttributeChangedSignal("Interrupted"):Connect(function()
    -- Edit automation can reset camera changes made inside the initiating call.
    task.delay(if playing then 0.9 else 0,stop)
end)
if playing then
    death=game.Players.LocalPlayer.Character:WaitForChild("Humanoid").Died:Once(stop)
end
local function update(dt)
    if not rig.Parent or not owns(rig) then
        stop()
        return
    end
    t=(t+dt)%3
    local wind=math.clamp((t-0.55)/0.8,0,1)
    local pulse=math.clamp((t-1.35)/0.18,0,1)
    local rest=math.clamp((t-1.75)/0.85,0,1)
    local attack=wind-pulse
    local reach=pulse-rest
    local body=root*cf(0,2.32+0.05*math.sin(t*math.pi*2)-0.15*attack,0)*rot(0,0.24*attack-0.18*reach,0)
    torso.CFrame=body
    sash.CFrame=body*cf(0,-0.56,0)
    core.CFrame=body*cf(0,0.18,0.59)*rot(0,0,math.pi/4)
    face.CFrame=body*cf(0,1.64,0)*rot(-0.14*attack,0,0)
    cap.CFrame=face.CFrame*cf(0,0.81,0)
    crown.CFrame=cap.CFrame*cf(-0.74,if refined then 0.54 else 0.26,0)*rot(0,0,0.36)
    lens.CFrame=face.CFrame*cf(0,0,0.82)
    for _,side in {-1,1} do
        local shoulder=body*cf(side*1.23,0.56,0)*rot(if side==1 then 0.48*attack-1.61*reach else -0.18-0.42*attack,0,side*(0.18+0.26*attack))
        arms[side].CFrame=shoulder*cf(0,-0.55,0)
        gloves[side].CFrame=shoulder*cf(0,-1.27,0)
    end
    for _,item in trim do item[1].CFrame=item[2].CFrame*item[3] end
    grip.CFrame=cf(gloves[1].Position)*rot(0,0.18,0)*rot(0.65*reach-0.28*attack,0,-0.55-0.25*attack)*cf(0,0.48,0)
    guard.CFrame=grip.CFrame*cf(0,0.83,0)
    emitter.CFrame=grip.CFrame*cf(0,1.16,0)
    warning.CFrame=emitter.CFrame
    warning.Transparency=if attack>0 then 0.75-attack*0.42 else 1
    warning.Size=Vector3.one*(0.5+attack*0.58)
    local age=math.clamp((t-1.53)/0.56,0,1)
    for i,p in motes do
        local angle=i*2*math.pi/#motes
        local r=if reduced then 0 else 0.6+age
        p.CFrame=cf(emitter.Position)*cf(math.sin(angle)*r,math.cos(angle)*r,age)
        p.Transparency=if t<1.53 then 1 else age
    end
    local slide=if reduced then 0 else 0.65*math.sin(t*math.pi*2/3)
    camera.CFrame=CFrame.lookAt(Vector3.new(44+slide,4.5,11),Vector3.new(40,2.8,0))
    if playing then
        rig:SetAttribute("LastFrame",camera.CFrame)
        camera.Focus=cf(focusPoint)
    end
end
task.delay(if playing then 0.35 else 0,function()
    if not rig.Parent or camera~=workspace.CurrentCamera then stop() return end
    if playing then
        workspace:SetAttribute("BeaconRestored",nil)
        camera.CameraType=Enum.CameraType.Scriptable
    end
    camera.FieldOfView=40
    camera.Focus=cf(focusPoint)
    update(0)
    connection=run.Heartbeat:Connect(update)
end)

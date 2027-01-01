-- Studio Play client. Real ScreenGui with synthetic outcomes.
local player=game.Players.LocalPlayer
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId==0 and game.GameId==0)
local focus=game:GetService("GuiService")
local gui=Instance.new("ScreenGui")
gui.Name="LabChoices"
gui.ResetOnSpawn=false
gui.DisplayOrder=50
assert(not player.PlayerGui:FindFirstChild(gui.Name))
gui.Parent=player.PlayerGui
local event=Instance.new("BindableEvent")
event.Name="Test"
event.Parent=gui
local pending,seen={},{}
local terminal,version,grants=nil,0,0
local restore=focus.SelectedObject
local panel
local function box(class,parent,size,pos,text,color)
    local o=Instance.new(class)
    o.Size=size
    o.Position=pos
    o.BorderSizePixel=0
    o.BackgroundColor3=Color3.fromHex(color)
    if text then
        o.Text=text
        o.TextColor3=Color3.fromHex("F3F9FD")
        o.TextSize=18
        o.Font=Enum.Font.GothamBold
        o.TextWrapped=true
    end
    o.Parent=parent
    return o
end
local render
local function confirm(token,index)
    if token~=version then return end
    if terminal then terminal=nil
    elseif #pending>0 then
        gui:SetAttribute("Grant"..table.remove(pending,1),index)
        grants+=1
    else return end
    render()
end
render=function()
    version+=1
    if panel then panel:Destroy() end
    local state=terminal or (if #pending>0 then "Upgrade" else "HUD")
    gui:SetAttribute("State",state)
    gui:SetAttribute("Grants",grants)
    gui:SetAttribute("Token",version)
    gui:SetAttribute("Pending",#pending)
    if state=="HUD" then
        focus.SelectedObject=if restore and restore.Parent then restore else nil
        return
    end
    panel=box("Frame",gui,UDim2.fromScale(1,1),UDim2.new(),nil,"071423")
    panel.BackgroundTransparency=0.24
    panel.Active=true
    local card=box("Frame",panel,UDim2.fromScale(0.88,0.76),UDim2.fromScale(0.5,0.5),nil,"122337")
    card.AnchorPoint=Vector2.new(0.5,0.5)
    local limit=Instance.new("UISizeConstraint",card)
    limit.MaxSize=Vector2.new(460,225)
    Instance.new("UICorner",card)
    local function label(y,s,size,color)
        local o=box("TextLabel",card,UDim2.fromScale(0.92,0.22),UDim2.fromScale(0.04,y),s,"122337")
        o.TextSize=size
        o.TextColor3=Color3.fromHex(color)
    end
    label(0.03,"ODYSSEY    /    04     •     TEST ARENA",13,"82E8CF")
    label(0.25,terminal or "Choose an upgrade",26,"F5F7FF")
    label(0.46,"Pending upgrades   "..#pending,15,"B2C5D9")
    local token=version
    local buttons={}
    for i,title in (if terminal then {"Continue"} else {"Shield","Speed"}) do
        local button=box("TextButton",card,UDim2.fromScale(if terminal then 0.86 else 0.41,0.22),
            UDim2.fromScale(0.07+0.45*(i-1),0.70),title,if i==1 then "176857" else "365BB1")
        button.Name="Choice"..i
        Instance.new("UICorner",button)
        button.Activated:Connect(function() confirm(token,i) end)
        buttons[i]=button
    end
    if buttons[2] then
        buttons[1].NextSelectionRight=buttons[2]
        buttons[2].NextSelectionLeft=buttons[1]
    end
    focus.SelectedObject=buttons[1]
end
event.Event:Connect(function(action,id)
    if action=="confirm" then confirm(id,1) return end
    if action=="level" and not seen[id] then
        seen[id]=true
        table.insert(pending,id)
    elseif action=="victory" then terminal="Victory"
    else return end
    render()
end)
local function bind(char)
    char:WaitForChild("Humanoid").Died:Once(function()
        if player.Character==char then terminal="Defeat" render() end
    end)
end
player.CharacterAdded:Connect(function(char)
    bind(char)
    gui:SetAttribute("Respawn",true)
    render()
end)
bind(player.Character)
event:Fire("level","A")
return "ready"

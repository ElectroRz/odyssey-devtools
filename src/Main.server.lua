-- Odyssey DevTools - local Roblox Studio plugin
if not plugin then return end
local Core = require(script.Parent.AuditCore)
local Adapter = require(script.Parent.StudioAdapter)
local Selection = game:GetService("Selection")
local TextService = game:GetService("TextService")
local workspaceService = game:GetService("Workspace")

local toolbar = plugin:CreateToolbar("Odyssey DevTools")
local toggle = toolbar:CreateButton("OdysseyDevTools.Toggle", "Open the read-only project audit", "", "DevTools")
toggle.ClickableWhenViewportHidden = true
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 520, 650, 320, 350)
local widget = plugin:CreateDockWidgetPluginGuiAsync("OdysseyDevTools.Audit.v1", info)
widget.Title = "Odyssey DevTools"
local colors = {
    bg = Color3.fromRGB(18, 22, 31), panel = Color3.fromRGB(26, 32, 45),
    text = Color3.fromRGB(231, 237, 248), muted = Color3.fromRGB(164, 177, 199),
    accent = Color3.fromRGB(68, 114, 235), secondary = Color3.fromRGB(43, 54, 74),
}

local function make(className, properties, parent)
    local instance = Instance.new(className)
    for key, value in pairs(properties) do instance[key] = value end
    instance.Parent = parent
    return instance
end
local root = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = colors.bg, BorderSizePixel = 0}, widget)
make("TextLabel", {
    Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 28),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 20,
    TextColor3 = colors.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Project audit",
}, root)
make("TextLabel", {
    Position = UDim2.fromOffset(14, 43), Size = UDim2.new(1, -28, 0, 20),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12,
    TextColor3 = colors.muted, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Read-only inspection  •  v" .. Core.VERSION,
}, root)
local function button(label, x, width, color)
    local b = make("TextButton", {
        Position = UDim2.new(x, 14 - 28 * x, 0, 75), Size = UDim2.new(width, -6 - 28 * width, 0, 35),
        BackgroundColor3 = color, BorderSizePixel = 0, TextColor3 = colors.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12, Text = label,
    }, root)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
    return b
end
local allButton = button("Scan project", 0, 0.36, colors.accent)
local selectionButton = button("Scan selection", 0.36, 0.37, colors.secondary)
local printButton = button("Print", 0.73, 0.27, colors.secondary)
local status = make("TextLabel", {
    Position = UDim2.fromOffset(14, 119), Size = UDim2.new(1, -28, 0, 24),
    BackgroundTransparency = 1, Text = "Choose a scope to begin.",
    TextColor3 = colors.muted, Font = Enum.Font.Gotham, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, root)
local scroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(14, 150), Size = UDim2.new(1, -28, 1, -164),
    BackgroundColor3 = colors.panel, BorderSizePixel = 0,
    CanvasSize = UDim2.fromOffset(0, 0), Active = true, ClipsDescendants = true,
    ScrollBarThickness = 10, ScrollBarImageColor3 = colors.muted, ScrollingDirection = Enum.ScrollingDirection.Y,
}, root)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, scroll)
local padding = 9
local report = make("TextLabel", {
    Position = UDim2.fromOffset(padding, padding), TextWrapped = true, BackgroundTransparency = 1,
    TextColor3 = colors.text, TextSize = 13, Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    Text = "No audit yet. Scan the project or selected instances. Findings are review hints.",
}, scroll)

-- Reserve the scrollbar gutter even when the report fits, so wrapping stays stable.
local function layoutReport()
    if not widget.Enabled then return end
    local width = math.floor(scroll.AbsoluteSize.X) - 2 * padding - scroll.ScrollBarThickness
    if width <= 0 then return end
    local bounds = TextService:GetTextSize(report.Text, report.TextSize, report.Font, Vector2.new(width, 1e6))
    local height = math.ceil(bounds.Y) + report.TextSize
    report.Size = UDim2.fromOffset(width, height)
    scroll.CanvasSize = UDim2.fromOffset(0, height + 2 * padding)
end

local projectServices = {"Workspace", "ReplicatedStorage", "ReplicatedFirst", "ServerScriptService",
    "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Lighting", "SoundService"}
local busy, lastReport, unloading = false, nil, false

local function runScan(isSelection)
    if busy or unloading then return end
    local roots, scope = {}, "Project authoring services"
    if isSelection then
        roots = Adapter.pruneRoots(Selection:Get())
        scope = "Selection (" .. #roots .. " root(s))"
        if #roots == 0 then status.Text = "Select an instance in Explorer first."; return end
    else
        for _, service in ipairs(projectServices) do
            roots[#roots + 1] = game:GetService(service)
        end
    end
    busy = true
    lastReport = nil
    status.Text = "Scanning..."
    report.Text = "Scanning the selected scope..."
    local start = os.clock()
    task.spawn(function()
        local ok, message, summary = pcall(function()
            local audit = Core.new()
            local truncated = Adapter.scan(roots, audit, workspaceService, {
                maxInstances = 75000,
                onProgress = function(count)
                    if unloading then error("Plugin unloaded") end
                    status.Text = ("Scanning %d instances..."):format(count)
                    task.wait()
                end,
            })
            audit:finish()
            return Core.format(audit, {scope = scope, truncated = truncated}),
                ("%s • %d instances • %.2fs"):format(truncated and "Partial scan" or "Scan complete", audit.counts.instances, os.clock() - start)
        end)
        busy = false
        if unloading then return end
        if ok then
            lastReport = message
            report.Text = message
            status.Text = summary
            scroll.CanvasPosition = Vector2.zero
        else
            report.Text = "Audit failed. " .. tostring(message)
            status.Text = "Scan failed"
        end
    end)
end

local connections = {}
connections[#connections + 1] = toggle.Click:Connect(function() widget.Enabled = not widget.Enabled end)
connections[#connections + 1] = widget:GetPropertyChangedSignal("Enabled"):Connect(function()
    toggle:SetActive(widget.Enabled)
    layoutReport()
end)
connections[#connections + 1] = scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutReport)
connections[#connections + 1] = report:GetPropertyChangedSignal("Text"):Connect(layoutReport)
layoutReport()
connections[#connections + 1] = allButton.Activated:Connect(function() runScan(false) end)
connections[#connections + 1] = selectionButton.Activated:Connect(function() runScan(true) end)
connections[#connections + 1] = printButton.Activated:Connect(function()
    if lastReport and not busy then
        print(lastReport)
        status.Text = "Report printed to Studio Output."
    elseif not busy then
        status.Text = "Run a scan before printing."
    end
end)
toggle:SetActive(widget.Enabled)
plugin.Unloading:Connect(function()
    unloading = true
    for _, connection in ipairs(connections) do connection:Disconnect() end
    widget:Destroy()
end)

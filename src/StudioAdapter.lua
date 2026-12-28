-- Roblox Studio instance adapter. Only reads instance properties.
local Adapter = {}

local assetProperties = {
    MeshPart = {"MeshId", "TextureID"},
    SpecialMesh = {"MeshId", "TextureId"},
    Decal = {"Texture"}, Texture = {"Texture"},
    Sound = {"SoundId"}, Animation = {"AnimationId"},
    ImageLabel = {"Image"}, ImageButton = {"Image"},
    ParticleEmitter = {"Texture"}, Beam = {"Texture"}, Trail = {"Texture"},
    SurfaceAppearance = {"ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap"},
    VideoFrame = {"Video"},
}

function Adapter.record(instance, workspace)
    local class = instance.ClassName
    local record = {
        className = class, name = instance.Name, path = instance:GetFullName(),
        parentKey = instance.Parent, isScript = instance:IsA("LuaSourceContainer"),
        isPart = instance:IsA("BasePart"), isEmitter = instance:IsA("ParticleEmitter"),
        assets = {},
    }
    if instance:IsA("BaseScript") then record.disabled = instance.Disabled end
    if record.isPart then
        record.anchored = instance.Anchored
        record.inWorkspace = instance:IsDescendantOf(workspace)
    end
    if record.isEmitter then
        record.emitterEnabled = instance.Enabled
        record.rate = instance.Rate
    end
    local props = assetProperties[class]
    if props then
        record.isAssetObject = true
        for _, property in ipairs(props) do
            local ok, value = pcall(function() return instance[property] end)
            if ok and type(value) == "string" and value ~= "" then
                record.assets[#record.assets + 1] = value
            end
        end
    end
    return record
end

function Adapter.pruneRoots(selection)
    local chosen, roots, seen = {}, {}, {}
    for _, instance in ipairs(selection) do chosen[instance] = true end
    for _, instance in ipairs(selection) do
        local parent, covered = instance.Parent, false
        while parent do
            if chosen[parent] then covered = true; break end
            parent = parent.Parent
        end
        if not covered and not seen[instance] then
            seen[instance] = true
            roots[#roots + 1] = instance
        end
    end
    return roots
end

-- Bounded depth-first scan. A root represents a selected scope.
-- The stack stores sibling arrays so no GetDescendants() allocation is needed.
function Adapter.scan(roots, core, workspace, opts)
    opts = opts or {}
    local maxInstances = opts.maxInstances or 75000
    local yieldEvery = opts.yieldEvery or 400
    local stack = {{items = roots, index = 1}}
    local processed = 0
    while #stack > 0 do
        local frame = stack[#stack]
        local item = frame.items[frame.index]
        if not item then
            stack[#stack] = nil
        else
            if processed >= maxInstances then return true end
            frame.index = frame.index + 1
            core:observe(Adapter.record(item, workspace))
            processed = processed + 1
            local children = item:GetChildren()
            if #children > 0 then
                stack[#stack + 1] = {items = children, index = 1}
            end
            if opts.onProgress and processed % yieldEvery == 0 then
                opts.onProgress(processed)
            end
        end
    end
    return false
end

return Adapter

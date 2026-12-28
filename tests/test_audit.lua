local Core = dofile("src/AuditCore.lua")
local Adapter = dofile("src/StudioAdapter.lua")
local passed = 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if not ok then error("FAIL " .. name .. ": " .. tostring(err), 0) end
    passed = passed + 1
    print("PASS " .. name)
end
local function eq(actual, expected)
    assert(actual == expected, ("Expected %s, got %s"):format(tostring(expected), tostring(actual)))
end
local function observe(records, options)
    local audit = Core.new(options)
    for _, r in ipairs(records) do audit:observe(r) end
    return audit:finish()
end

test("empty scan", function()
    local r = observe({})
    eq(r.counts.instances, 0)
    eq(#r.issues, 0)
    assert(Core.format(r):find("No findings", 1, true))
end)
test("script types and disabled flags", function()
    local r = observe({{isScript=true, disabled=true}, {isScript=true}, {isScript=true, disabled=false}})
    eq(r.counts.scripts, 3); eq(r.counts.disabledScripts, 1)
    eq(r.issueCounts.DISABLED_SCRIPT, 1)
end)
test("only Workspace unanchored parts flagged", function()
    local r = observe({{isPart=true, anchored=false, inWorkspace=true}, {isPart=true, anchored=false, inWorkspace=false}, {isPart=true, anchored=true, inWorkspace=true}})
    eq(r.counts.parts, 3); eq(r.counts.unanchoredParts, 1)
end)
test("emitter threshold and enabled state", function()
    local r = observe({{isEmitter=true, emitterEnabled=true, rate=100}, {isEmitter=true, emitterEnabled=true, rate=101}, {isEmitter=true, emitterEnabled=false, rate=999}})
    eq(r.counts.emitters, 3); eq(r.issueCounts.HIGH_EMITTER_RATE, 1)
end)
test("custom threshold", function()
    local r = observe({{isEmitter=true, emitterEnabled=true, rate=51}}, {emitterRate=50})
    eq(r.issueCounts.HIGH_EMITTER_RATE, 1)
end)
test("duplicate group counted once", function()
    local r = observe({{name="Door", parentKey=1}, {name="Door", parentKey=1}, {name="Door", parentKey=1}, {name="Door", parentKey=2}})
    eq(r.counts.duplicateNameGroups, 1); eq(r.issueCounts.DUPLICATE_SIBLING_NAME, 1)
end)
test("same name different parents is legitimate", function()
    local r = observe({{name="Door", parentKey=1}, {name="Door", parentKey=2}})
    eq(r.counts.duplicateNameGroups, 0)
end)
test("asset strings counted uniquely", function()
    local r = observe({{isAssetObject=true, assets={"rbxassetid://12", ""}}, {isAssetObject=true, assets={"rbxassetid://12", "rbxassetid://13"}}})
    eq(r.counts.assetObjects, 2); eq(r.counts.uniqueAssets, 2)
end)
test("details cap does not cap counts", function()
    local r = observe({{isScript=true, disabled=true}, {isScript=true, disabled=true}}, {maxIssues=1})
    eq(#r.issues, 1); eq(r.issueCounts.DISABLED_SCRIPT, 2)
    assert(Core.format(r):find("1 shown / 2 detected", 1, true))
end)
test("zero detail cap", function()
    local r = observe({{isScript=true, disabled=true}}, {maxIssues=0})
    eq(#r.issues, 0); eq(r.issueCounts.DISABLED_SCRIPT, 1)
end)
test("partial coverage is explicit", function()
    assert(Core.format(observe({}), {truncated=true}):find("PARTIAL", 1, true))
end)
test("finished scans reject more records", function()
    local r = observe({})
    eq(pcall(function() r:observe({}) end), false)
end)
test("class reporting order is deterministic", function()
    local r = observe({{className="ZClass"}, {className="AClass"}})
    local s = Core.format(r)
    assert(s:find("AClass", 1, true) < s:find("ZClass", 1, true))
end)

-- Minimal Roblox-like test doubles. These exercise the adapter without Studio.
local function node(name, class, parent, props)
    local obj = {Name=name, ClassName=class, Parent=parent, children={}}
    for k,v in pairs(props or {}) do obj[k]=v end
    if parent then parent.children[#parent.children+1] = obj end
    function obj:GetChildren() return self.children end
    function obj:GetFullName() return self.Parent and (self.Parent:GetFullName() .. "." .. self.Name) or self.Name end
    function obj:IsDescendantOf(ancestor)
        local p = self.Parent
        while p do if p == ancestor then return true end; p=p.Parent end
        return false
    end
    function obj:IsA(c)
        return self.ClassName == c or
            (c == "BasePart" and (self.ClassName=="Part" or self.ClassName=="MeshPart")) or
            (c=="BaseScript" and self.ClassName=="Script") or
            (c=="LuaSourceContainer" and (self.ClassName=="Script" or self.ClassName=="ModuleScript"))
    end
    return obj
end

test("adapter records properties without reading Source", function()
    local world = node("Workspace", "Workspace")
    local p = node("Mesh", "MeshPart", world, {Anchored=false,MeshId="rbxassetid://1",TextureID="rbxassetid://2"})
    local r=Adapter.record(p, world)
    eq(r.inWorkspace,true); eq(r.anchored,false); eq(#r.assets,2); eq(r.parentKey,world)
end)
test("overlapping selection roots are deduplicated", function()
    local p=node("P","Folder")
    local c=node("C","Folder",p)
    local d=node("D","Folder")
    local roots=Adapter.pruneRoots({c,p,c,d,d})
    eq(#roots,2); eq(roots[1],p); eq(roots[2],d)
end)
test("adapter integrates scan and reports exact coverage", function()
    local world=node("Workspace","Workspace")
    node("A","Part",world,{Anchored=false})
    node("A","Part",world,{Anchored=true})
    local audit=Core.new()
    eq(Adapter.scan({world},audit,world,{maxInstances=3}),false)
    eq(audit.counts.instances,3); eq(audit.counts.unanchoredParts,1); eq(audit.counts.duplicateNameGroups,1)
end)
test("scan cap and progress callback", function()
    local world=node("Workspace","Workspace")
    node("A","Part",world,{Anchored=true}); node("B","Part",world,{Anchored=true})
    local audit=Core.new(); local progress=0
    eq(Adapter.scan({world},audit,world,{maxInstances=2,yieldEvery=1,onProgress=function(n)progress=n end}),true)
    eq(audit.counts.instances,2); eq(progress,2)
end)
test("empty roots", function()
    local audit=Core.new()
    eq(Adapter.scan({},audit,{},{}),false); eq(audit.counts.instances,0)
end)
print(("%d tests passed"):format(passed))

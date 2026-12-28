-- Odyssey DevTools | engine-independent audit logic (MIT)
local AuditCore = {}
AuditCore.VERSION = "0.1.0"

local function addCount(counts, key)
    counts[key] = (counts[key] or 0) + 1
end

local function sortedKeys(map)
    local keys = {}
    for key in pairs(map) do keys[#keys + 1] = key end
    table.sort(keys)
    return keys
end

local function limit(value, fallback)
    if type(value) ~= "number" or value ~= value or value == math.huge or value < 0 then
        return fallback
    end
    return math.floor(value)
end

function AuditCore.new(options)
    options = options or {}
    local state = {
        counts = {instances = 0, scripts = 0, disabledScripts = 0, parts = 0,
            unanchoredParts = 0, emitters = 0, assetObjects = 0, uniqueAssets = 0,
            duplicateNameGroups = 0},
        classes = {}, assets = {}, parents = {}, issues = {}, issueCounts = {},
        maxIssues = limit(options.maxIssues, 150),
        emitterRate = limit(options.emitterRate, 100),
        complete = false,
    }

    local function issue(code, severity, path, message)
        addCount(state.issueCounts, code)
        if #state.issues < state.maxIssues then
            state.issues[#state.issues + 1] = {
                code = code, severity = severity, path = path, message = message,
            }
        end
    end

    function state:observe(record)
        assert(not self.complete, "Audit already finished")
        local c = self.counts
        c.instances = c.instances + 1
        addCount(self.classes, record.className or "Unknown")
        local path = record.path or record.name or "(unknown)"
        if record.isScript then
            c.scripts = c.scripts + 1
            if record.disabled then
                c.disabledScripts = c.disabledScripts + 1
                issue("DISABLED_SCRIPT", "INFO", path, "Script is disabled; verify this is intentional.")
            end
        end
        if record.isPart then
            c.parts = c.parts + 1
            if record.inWorkspace and record.anchored == false then
                c.unanchoredParts = c.unanchoredParts + 1
                issue("UNANCHORED_PART", "REVIEW", path, "Unanchored Workspace part; review if it should be static.")
            end
        end
        if record.isEmitter then
            c.emitters = c.emitters + 1
            if record.emitterEnabled and type(record.rate) == "number" and record.rate > self.emitterRate then
                issue("HIGH_EMITTER_RATE", "REVIEW", path, ("Enabled emitter rate %.1f/s exceeds the configured review threshold of %d/s."):format(record.rate, self.emitterRate))
            end
        end
        if record.isAssetObject then
            c.assetObjects = c.assetObjects + 1
        end
        for _, id in ipairs(record.assets or {}) do
            if type(id) == "string" and id ~= "" and not self.assets[id] then
                self.assets[id] = true
                c.uniqueAssets = c.uniqueAssets + 1
            end
        end
        if record.parentKey ~= nil and type(record.name) == "string" then
            local siblings = self.parents[record.parentKey]
            if not siblings then
                siblings = {}
                self.parents[record.parentKey] = siblings
            end
            local first = siblings[record.name]
            if not first then
                siblings[record.name] = {count = 1, path = path}
            else
                first.count = first.count + 1
                if first.count == 2 then
                    c.duplicateNameGroups = c.duplicateNameGroups + 1
                    issue("DUPLICATE_SIBLING_NAME", "REVIEW", first.path,
                        "At least two siblings share this name; name-based lookups may be ambiguous.")
                end
            end
        end
    end

    function state:finish()
        self.complete = true
        return self
    end
    return state
end

function AuditCore.format(result, meta)
    meta = meta or {}
    local c = result.counts
    local lines = {
        "ODYSSEY DEVTOOLS | PROJECT AUDIT v" .. AuditCore.VERSION,
        ("Scope: %s"):format(meta.scope or "Unknown"),
        ("Coverage: %s"):format(meta.truncated and "PARTIAL (scan limit reached)" or "Selected roots scanned"),
        ("Instances: %d | Scripts: %d (%d disabled)"):format(c.instances, c.scripts, c.disabledScripts),
        ("BaseParts: %d | Unanchored in Workspace: %d"):format(c.parts, c.unanchoredParts),
        ("ParticleEmitters: %d | Asset-bearing objects: %d"):format(c.emitters, c.assetObjects),
        ("Unique nonempty asset strings: %d | Duplicate-name sibling groups: %d"):format(c.uniqueAssets, c.duplicateNameGroups),
        "",
        "FINDINGS BY RULE",
    }
    local total = 0
    for _, code in ipairs(sortedKeys(result.issueCounts)) do
        local count = result.issueCounts[code]
        total = total + count
        lines[#lines + 1] = ("  %s: %d"):format(code, count)
    end
    if total == 0 then lines[#lines + 1] = "  No findings under the current rules." end
    lines[#lines + 1] = ""
    lines[#lines + 1] = ("FINDING DETAILS (%d shown / %d detected)"):format(#result.issues, total)
    for _, item in ipairs(result.issues) do
        lines[#lines + 1] = ("[%s] %s | %s"):format(item.severity, item.code, item.path)
        lines[#lines + 1] = "  " .. item.message
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = "INSTANCE CLASSES"
    for _, class in ipairs(sortedKeys(result.classes)) do
        lines[#lines + 1] = ("  %s: %d"):format(class, result.classes[class])
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = "Review hints, not guaranteed bugs or measured performance. No game data was changed."
    return table.concat(lines, "\n")
end

return AuditCore

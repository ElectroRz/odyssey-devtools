-- One victim and one encounter epoch. All hits are server-confirmed.
local hit = require("../examples/Hit")
local events = {
    {0, "wolf", "bite", 4}, {0, "spark", "arc", 7},
    {0, "wolf", "bite", 4}, -- replay
    {1, "wolf", "claw", 3}, {2, "spark", "pulse", 5},
    {3, "wolf", "pounce", 8}, {4, "spark", "arc2", 4},
}
local function replay(policy, stream)
    assert(policy == "global" or policy == "source" or policy == "none")
    local health, expiry, seen, log = 20, {}, {}, {}
    local queue = table.clone(stream)
    table.sort(queue, function(a, b)
        if a[1] ~= b[1] then return a[1] < b[1] end
        if a[2] ~= b[2] then return a[2] < b[2] end
        return a[3] < b[3]
    end)
    for _, e in queue do
        local tick, source, cast, damage = unpack(e)
        seen[source] = seen[source] or {}
        local key = if policy == "source" then source else "victim"
        local result = "duplicate"
        if not seen[source][cast] then
            seen[source][cast] = true
            local before = health
            health, expiry[key] = hit(health, expiry[key] or 0, tick, damage, if policy == "none" then 0 else 3)
            result = if before == 0 then "dead" elseif health == before then "blocked" else tostring(before-health)
        end
        table.insert(log, result)
    end
    return table.concat(log, ",") .. " hp=" .. health
end
local expected = {
    global = "7,blocked,duplicate,blocked,blocked,8,blocked hp=5",
    source = "7,4,duplicate,blocked,blocked,8,1 hp=0",
    none = "7,4,duplicate,3,5,1,dead hp=0",
}
local reverse = {}
for i = #events, 1, -1 do table.insert(reverse, events[i]) end
for _, policy in {"global","source","none"} do
    local log = replay(policy, events)
    assert(log == expected[policy] and replay(policy, reverse) == log, log)
    print("LAB-01", policy, log)
end
assert(not pcall(replay, "unknown", events))

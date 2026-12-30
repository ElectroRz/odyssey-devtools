--!strict
local LootRoller = {}

export type Entry = {id: string, weight: number}

function LootRoller.new(entries: {Entry})
    assert(type(entries) == "table", "expected loot list")
    local count = 0
    for key in pairs(entries) do
        assert(type(key) == "number" and key > 0 and key % 1 == 0, "invalid loot index")
        count += 1
    end
    local ids: {string} = {}
    local limits: {number} = {}
    local odds: {[string]: number} = {}
    local total = 0
    for index = 1, count do
        local item = rawget(entries, index)
        assert(type(item) == "table", "expected dense list of records")
        local id, weight = item.id, item.weight
        assert(type(id) == "string" and id ~= "" and odds[id] == nil, "invalid or duplicate ID")
        assert(type(weight) == "number" and weight >= 0 and weight % 1 == 0, "invalid integer weight")
        total += weight
        assert(total <= 2147483647, "total exceeds supported ticket range")
        ids[index], limits[index], odds[id] = id, total, weight
    end
    assert(total > 0, "expected positive total")
    for id, weight in pairs(odds) do
        odds[id] = weight / total
    end
    local function roll(draw: (number) -> number): string
        assert(type(draw) == "function", "expected ticket generator")
        local ticket = draw(total)
        assert(type(ticket) == "number" and ticket % 1 == 0 and ticket >= 1 and ticket <= total,
            "expected integer ticket in range")
        for i, limit in ipairs(limits) do
            if ticket <= limit then return ids[i] end
        end
        error("unreachable ticket")
    end
    return table.freeze({roll = roll, probabilities = table.freeze(odds)})
end

return table.freeze(LootRoller)

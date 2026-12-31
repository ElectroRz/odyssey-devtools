--!strict
local DistanceBudget = {}
export type Band = {through: number, period: number}

local function integer(n: number): boolean
    return type(n) == "number" and n >= 0 and n % 1 == 0 and n <= 9007199254740991
end

function DistanceBudget.new(bands: {Band})
    assert(type(bands) == "table", "expected bands")
    local count = 0
    for i in pairs(bands) do
        assert(integer(i) and i > 0, "invalid band index")
        count += 1
    end
    assert(count > 0, "expected at least one band")
    local copy: {Band} = {}
    local previous = -1
    for i = 1, count do
        local band = rawget(bands, i)
        assert(type(band) == "table", "expected dense band list")
        local radius, period = band.through, band.period
        assert(type(radius) == "number" and radius >= 0 and radius > previous and radius < math.huge, "unordered radius")
        assert(integer(period) and period > 0, "invalid period")
        copy[i] = {through = radius, period = period}
        previous = radius
    end
    local function due(distance: number, tick: number, slot: number): boolean
        assert(type(distance) == "number" and distance >= 0 and distance < math.huge, "invalid distance")
        assert(integer(tick) and integer(slot), "expected nonnegative integer tick and slot")
        for _, band in ipairs(copy) do
            if distance <= band.through then
                return tick % band.period == slot % band.period
            end
        end
        return false
    end
    return table.freeze({due = due})
end

return table.freeze(DistanceBudget)

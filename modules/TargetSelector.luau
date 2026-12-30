--!strict
local TargetSelector = {}

-- A nil score excludes a candidate. Resolve equal scores by ascending stable ID.
function TargetSelector.select<T>(candidates: {[string]: T}, score: (T, string) -> number?): string?
    assert(type(candidates) == "table" and type(score) == "function", "expected candidates and scorer")
    local bestId: string? = nil
    local bestScore = -math.huge
    for id, candidate in pairs(candidates) do
        assert(type(id) == "string" and id ~= "", "invalid candidate ID")
        local value = score(candidate, id)
        if value ~= nil then
            assert(type(value) == "number" and math.abs(value) < math.huge, "expected finite score")
            if value > bestScore or (value == bestScore and bestId ~= nil and id < bestId) then
                bestId = id
                bestScore = value
            end
        end
    end
    return bestId
end

return table.freeze(TargetSelector)

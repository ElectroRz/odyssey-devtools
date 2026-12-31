--!strict
local PerceptionController = {}
export type Reason = "range" | "cone" | "occluded" | "visible"

-- Caller supplies distance and cosine from a single server snapshot.
function PerceptionController.check(distance: number, facingDot: number, radius: number,
    fullDegrees: number, lineOfSight: () -> boolean): Reason
    assert(type(distance) == "number" and distance >= 0 and distance < math.huge, "invalid distance")
    assert(type(radius) == "number" and radius >= 0 and radius < math.huge, "invalid radius")
    assert(type(facingDot) == "number" and facingDot >= -1 and facingDot <= 1, "expected normalized dot")
    assert(type(fullDegrees) == "number" and fullDegrees > 0 and fullDegrees <= 360, "invalid FOV")
    assert(type(lineOfSight) == "function", "expected visibility probe")
    if distance > radius then return "range" end
    if distance > 0 and facingDot + 1e-12 < math.cos(math.rad(fullDegrees / 2)) then
        return "cone"
    end
    local clear = lineOfSight()
    assert(type(clear) == "boolean", "visibility probe must return a boolean")
    return if clear then "visible" else "occluded"
end

return table.freeze(PerceptionController)

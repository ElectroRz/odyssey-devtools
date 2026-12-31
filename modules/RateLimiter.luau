--!strict
local RateLimiter = {}

local function positive(x: number): boolean
    return type(x) == "number" and x > 0 and x < math.huge
end

-- One bucket per trusted identity and action. Time is supplied in seconds.
function RateLimiter.new(capacity: number, refill: number)
    assert(positive(capacity) and positive(refill), "invalid token bucket")
    local tokens = capacity
    local last: number? = nil
    local function allow(now: number, cost: number): boolean
        assert(type(now) == "number" and now >= 0 and now < math.huge, "invalid clock")
        assert(positive(cost) and cost <= capacity, "invalid cost")
        local previous = last or now
        assert(now >= previous, "clock moved backwards")
        tokens = math.min(capacity, tokens + (now - previous) * refill)
        last = now
        if tokens < cost then return false end
        tokens -= cost
        return true
    end
    return table.freeze({allow = allow})
end

return table.freeze(RateLimiter)

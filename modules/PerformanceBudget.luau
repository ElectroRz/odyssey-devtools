--!strict
local PerformanceBudget = {}

export type Summary = {
    count: number, p50: number, p95: number, p99: number,
    worst: number, targetMs: number, overTarget: number,
}

function PerformanceBudget.summarize(samples: {number}, fps: number): Summary
    assert(type(samples) == "table", "expected frame samples")
    assert(type(fps) == "number" and fps > 0 and fps < math.huge and 1000 / fps < math.huge, "invalid FPS")
    local sorted: {number} = {}
    local limit = 1000 / fps
    local over, largest = 0, 0
    for index, ms in pairs(samples) do
        assert(type(index) == "number" and index > 0 and index % 1 == 0, "invalid index")
        assert(type(ms) == "number" and ms > 0 and ms < math.huge, "invalid frame duration")
        largest = math.max(largest, index)
        if ms > limit then over += 1 end
        table.insert(sorted, ms)
    end
    local n = #sorted
    assert(n > 0 and n == largest, "expected a nonempty dense list")
    table.sort(sorted)
    return {
        count = n, targetMs = limit, overTarget = over, worst = sorted[n],
        p50 = sorted[math.ceil(n * 50 / 100)],
        p95 = sorted[math.ceil(n * 95 / 100)],
        p99 = sorted[math.ceil(n * 99 / 100)],
    }
end

return table.freeze(PerformanceBudget)

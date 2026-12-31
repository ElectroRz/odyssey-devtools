-- Synthetic single-record store with explicit interleavings. No network calls.
local checks = 0
local function expect(actual, expected)
    assert(actual == expected, tostring(actual) .. " differs from " .. tostring(expected))
    checks += 1
end

local record = {version = 1, owner = 1, balance = 0, pending = "ticket", paid = nil}
local function settle(owner, version, claim, eligible, fault)
    if owner ~= record.owner then return "stale" end
    if version ~= record.version then return "retry" end
    if claim == record.paid then return "confirmed" end
    if claim ~= record.pending or not eligible then return "denied" end
    if fault == "before" then return "unknown" end
    record = {
        version = version + 1, owner = owner, balance = record.balance + 1,
        pending = nil, paid = claim,
    }
    return if fault == "after" then "unknown" else "confirmed"
end

expect(settle(1, 1, "ticket", false), "denied")
expect(settle(1, 1, "other", true), "denied")
expect(settle(1, 1, "ticket", true, "before"), "unknown")
expect(record.balance, 0)
expect(record.pending, "ticket")
-- Disconnect and transfer the lease. Two new workers observe the same revision.
record.owner, record.version = 2, 2
expect(settle(1, 1, "ticket", true), "stale")
local snapshot = record.version
expect(settle(2, snapshot, "ticket", true, "after"), "unknown")
expect(settle(2, snapshot, "ticket", true), "retry")
expect(settle(2, record.version, "ticket", true), "confirmed")
expect(record.balance, 1)
expect(record.pending, nil)
print("PASS", checks, "simulated recovery checks")

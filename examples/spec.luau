local advance = require("./Reward")
local rewards = {5, 10}
for _, case in ipairs({
    {0, 1, 1, 5}, -- first
    {1, 1, 1, 0}, -- replay
    {0, 2, 0, 0}, -- skipped
    {1, 2, 2, 10}, -- next
    {2, 3, 2, 0}, -- past end
}) do
    local last, delta = advance(case[1], case[2], rewards)
    assert(last == case[3] and delta == case[4])
end
print("PASS five checkpoint cases")

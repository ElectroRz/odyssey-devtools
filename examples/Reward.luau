--!strict
-- Pure server-side transition for an ordered checkpoint route.
local function advance(last: number, checkpoint: number, rewards: {number}): (number, number)
    if checkpoint ~= last + 1 then
        return last, 0
    end
    local reward = rewards[checkpoint]
    if reward == nil then
        return last, 0
    end
    return checkpoint, reward
end

return advance

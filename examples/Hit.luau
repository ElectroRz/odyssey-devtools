--!strict
-- Pure server-side example. The caller supplies authoritative time and damage.
return function(health: number, readyAt: number, now: number, damage: number, cooldown: number): (number, number)
    if health <= 0 or now < readyAt or damage <= 0 then
        return health, readyAt
    end
    return math.max(0, health - damage), now + cooldown
end

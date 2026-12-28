# Checkpoint rewards

For a separate cooldown example run `lune run examples/combat.luau`. Hit.luau assumes finite server-owned values, nonnegative health and a positive cooldown. The five transitions cover early, exact, repeated, lethal and post-defeat actions. Network validation and target selection belong to the caller.

Run `lune run examples/spec.luau` from the repository root. In Studio put Reward in a server-only ModuleScript. Use a dense array of nonnegative payouts from server configuration.

```luau
local advance = require(script.Parent.Reward)
local rewards = {5, 10}
local function onVerifiedCheckpoint(profile, index)
    local last, delta = advance(profile.last, index, rewards)
    profile.last = last
    profile.coins += delta
end
```

Call only after verifying the active route and contact on the server. Initialize last to zero. Serialize updates per profile and persist coins and last together. This example covers the transition only.

For a Studio audit fixture, create a Folder in Workspace with two anchored Parts named Block. Add an enabled ParticleEmitter at Rate 101 to one. Scan the folder selection. Expect one duplicate group, one high-rate finding and no unanchored parts. Rename one part and reduce Rate to 100. Scan again and expect both findings to clear.

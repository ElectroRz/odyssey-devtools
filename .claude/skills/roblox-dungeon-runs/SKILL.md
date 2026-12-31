---
name: roblox-dungeon-runs
description: "Design a bounded multiplayer dungeon run from party admission to exit, reward settlement and cleanup. Use procedural-generation for room layout."
---

# Dungeon Runs

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Assign a server-owned run ID and an explicit admission policy. Snapshot participants and difficulty at the chosen lock point. Distinguish lobby, active, resolving and closed states with allowed transitions and a timeout owner.
2. Scope spawns, targets, timers and connection handles to the run. Validate both membership and phase before accepting an action. Define late join, reconnect grace and abandonment rules. If teleporting, revalidate admission at the destination.
3. Freeze eligible results once, persist a claim key per participant and run, then route players out. Keep pending settlement recoverable independently of transient scene cleanup. See [failure cases](references/failures.md).

For modular rooms persist the generator version, seed, stable room IDs and last cleared boundary. Preload within a measured window. Retire a room only after actors, spectators and active callbacks release it. Distinguish spectators from eligible participants. Recover from a checkpoint by rebuilding geometry without replaying grants. Use roblox-multi-place only for transport or isolation decisions.

## Pitfalls

Do not share encounter state between parties, trust client clear signals or depend on a successful teleport to commit loot.

## Acceptance

Simulate two runs, duplicate completion and disconnect during payout. Assert one grant per eligible member and no active handles after close. Validate two parties and exit failures in an isolated experience. Test actual teleports in a published test place when authorized.

[Official reference](https://create.roblox.com/docs/projects/teleport)

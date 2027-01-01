---
name: roblox-enemy-ai
description: "Use for Roblox enemy sensing, target selection, path recovery, patrol, pursuit and return behavior. Delegate damage to the combat resolver."
---

# Enemy AI

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Define a home point, leash distance, perception cadence and separate acquisition and loss thresholds. Filter by faction, encounter and living state before scoring. Resolve ties by stable ID.
2. Specify patrol, pursue, attack, recover and return transitions. Recheck target validity and line of sight before windup. Cancel stale path results with a request generation when the target changes.
3. Measure movement progress over a bounded interval. On obstruction retry with backoff and a capped path budget. Fall back to a reachable home node. Stagger updates across enemies. Use [navigation probes](references/probes.md) for diagnosis.

For late detection or group behavior use the [perception timeline](references/perception.md). Measure the first failing stage before changing range or reaction time.

Compare synchronized and staggered schedules over whole cadence cycles with the same spawn list. Log peak decisions per tick, maximum time since each actor was serviced, probe counts and chosen IDs. Exercise moving targets separately because resampling can change outcomes. Stop increasing crowd size on a missed service deadline. Measure movement and path queues separately from decision logic.

## Pitfalls

Avoid recomputing every path every frame, switching on tiny score differences or damaging through walls from an old callback.

## Acceptance

Use fake clocks and blocked waypoints to test deterministic ties, leash resets and bounded retries. In Studio inspect slopes, narrow doors and moving obstacles with two clients. Record actual recovery time separately from simulated ticks.

[Official reference](https://create.roblox.com/docs/characters/pathfinding)

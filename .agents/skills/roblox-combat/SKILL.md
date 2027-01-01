---
name: roblox-combat
description: "Use for server-authoritative Roblox abilities, hitboxes, damage resolution, auto-combat, NPC targeting and boss phases."
---

# Combat

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Define a server state machine for idle, windup, active, recovery and interruption. Resolve an ability ID against server config. Check actor state, resources, cooldown and target eligibility before reserving the cast. Use server time and a monotonic cast sequence.
2. At the active tick query an oriented box or ray from a validated origin. Filter allies, range and occlusion, map parts to unique actors and deduplicate by cast, hit tick and actor. Resolve base damage, mitigation, shields and clamped health in a pure function. Specify refresh, stack cap and expiry for each status.
3. Route player intent, auto-combat and NPC decisions through the same resolver. Break equal distances by stable actor ID. On a boss phase change invalidate prior casts. Replicate start time and cast ID for animation alignment and reconcile predicted visuals with the confirmed outcome.

For cooperative bosses define the roster snapshot, scaling curve, contribution criteria and reconnect policy. Rehearse phase changes during windup and removal of participants. Probe corners and elevation for unintended safe spots while preserving designed cover.

For bosses reserve telegraph windows across attackers. On phase change cancel obsolete casts and clear their warnings before rescheduling. If repeated control can permanently interrupt attacks, define a visible resistance window or diminishing durations. Replay simultaneous interrupts, party size changes and reduced-effects mode. Check that every damaging tick follows a readable cue and a viable response.

Write a damage policy per ability. Choose one deadline per victim, one per victim and source, or no immunity. Keep replay protection separate. For a single pulse consume each (encounter, victim, source, cast, pulse) once, even on a block. Reject mismatched duplicate payloads. Sort simultaneous hits by a documented server priority and stable IDs before applying them. Replay with reversed arrival order, exact expiry, death and a new encounter. Compare ordered reasons as well as final health. Expire deduplication records only after stale casts become invalid.

## Pitfalls

Never accept client damage, hit lists or animation markers as proof of contact. Recheck living targets and interrupts after delays. Bound automatic targeting frequency.

## Acceptance

With a fake clock and seeded rolls, check one tick before and at cooldown expiry, duplicate body parts, blocked rays, stun during windup and a dead target. Replay identical inputs and compare ordered damage logs, remaining health and status expiries.

[Official reference](https://create.roblox.com/docs/workspace/raycasting)

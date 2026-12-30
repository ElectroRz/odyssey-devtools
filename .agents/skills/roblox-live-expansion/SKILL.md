---
name: roblox-live-expansion
description: "Plan a permanent region, mechanic or progression expansion for a running Roblox experience. Use liveops for calendar events."
---

# Live Expansion

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Inventory published IDs, saved unlocks, client contracts and existing purchases. Mark which features old servers can read and which writes need a minimum reader version.
2. Stage additive definitions behind separate discovery, entry and reward gates. Define prerequisites and a fallback destination. Keep a path for players already inside when entry closes.
3. Build a switch matrix for old and new sessions. Rehearse disablement in reverse dependency order, retaining claim recovery. Use the [rollout matrix](references/rollout.md) when versions coexist.

## Pitfalls

Never reuse a retired ID, revoke an earned unlock or assume switching off the entry portal stops pending jobs. Hold incompatible writes until old readers drain.

## Acceptance

Simulate a mixed-version reconnect and rollback with pending rewards. Compare inventory and route access. In a staging experience check the built portal, return route and old-session recovery with two clients. Record unavailable integration checks.

[Official reference](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places)

---
name: roblox-multi-place
description: "Use when deciding whether to split Roblox places, reserving a server or recovering party transfers between sessions."
---

# Multi-place architecture

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Measure the cost of co-resident content and decide whether the requirement is separate assets, separate players or both. Select a topology with the [decision matrix](references/topology.md). Define origin, destination and allowed return routes.
2. Before TeleportService transfer persist a server-owned handoff ID, roster, roles, checkpoint, source revision and expiry. Send only an opaque lookup hint. Validate destination, identity and current lease against trusted state on arrival. Keep reserved access codes server-side.
3. Handle initiation errors and TeleportInitFailed per member. Use bounded backoff, reconcile partial arrivals and let a timed-out member rejoin or return safely. Reacquire profile ownership before writing. Reuse the same settlement ID across retries and return travel.

## Pitfalls

A reserved server isolates a session, while a new Place changes the content boundary. Never infer party membership or inventory from teleport data. A successful initiation does not prove arrival.

## Acceptance

Model duplicate arrival, unavailable destination and exit failure with fakes. Check one profile writer and one settlement. Live teleports require an authorized published test experience in the Roblox client. Leave that result pending without access.

[Official reference](https://create.roblox.com/docs/projects/teleport)

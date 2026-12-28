---
name: roblox-world-builder
description: "Use for Roblox map blockouts, lighting passes, environmental organization and streaming-aware traversal."
---

# World Builder

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Measure avatar clearance, jump reach and time from spawn to the first landmark. Block out routes with simple anchored shapes and label spawn, checkpoint and return paths.
2. Group models by zone with intentional pivots. Separate collision proxies from decoration. Disable unnecessary collisions while preserving required raycast and touch behavior.
3. Establish a Lighting and Atmosphere baseline, then add local lights at decision points. Test silhouettes in low graphics settings and revisit zones with streaming enabled.

## Pitfalls

Avoid giant persistent models or infinite waits for distant descendants. Never use a client-visible barrier as the sole progression check.

## Acceptance

Traverse each route from a fresh spawn, fall and respawn, then return from a distant zone. Record any trapped avatars, missing floors, late prompts or obscured exits and retest fixes.

[Official reference](https://create.roblox.com/docs/workspace/streaming)

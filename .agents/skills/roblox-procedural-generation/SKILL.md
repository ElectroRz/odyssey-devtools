---
name: roblox-procedural-generation
description: "Use for seeded modular Roblox islands, regions, resource placement and dungeons with reproducible traversal guarantees."
---

# Procedural Generation

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Version the generator and module catalog. Sort candidate IDs before selection. Derive independent Random.new streams from stable world seed, region coordinates and purpose. Record seed and version on rejection. Keep visual decoration independent of topology.
2. Build a connected graph from spawn to objectives before filling side rooms. Match socket type, facing and width, then test oriented bounds, floor clearance, slope and avatar radius. Reserve navigation corridors before weighted resource placement. Enforce per-region quotas and minimum spacing.
3. Validate reachability by graph traversal and sample physical paths for the intended agent. Retry failed modules with bounded backtracking and a known safe fallback. Generate server-owned chunks in bounded batches. Persist resource depletion separately from streamed visuals and recycle only unloaded decorations.

Emit a versioned placement plan with persistent socket and region IDs for both art and navigation consumers. Recheck endpoints and route costs after packaging and streaming. Report minutes per route using a declared movement speed and separate measured walks from estimates.

## Pitfalls

Avoid unordered dictionary iteration, global random calls and unlimited retries. Do not assume a connected graph guarantees walkable geometry or client streaming proves a resource exists.

## Acceptance

Compare sorted placement signatures for repeated seeds and changed chunk order. Exercise impossible sockets, missing templates and a blocked exit. Require reachable objectives, no forbidden overlaps, valid resource quotas and bounded failure with the offending seed reported.

[Official reference](https://create.roblox.com/docs/workspace/streaming)

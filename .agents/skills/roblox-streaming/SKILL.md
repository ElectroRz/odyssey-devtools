---
name: roblox-streaming
description: "Use for runtime residency, missing streamed instances, long-distance travel or open-world memory pressure within a Roblox place."
---

# Streaming architecture

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Record Workspace.StreamingEnabled, streaming radii, spawn and travel endpoints. Draw dependencies from each interaction to collision, prompts, navigation and appearance. Keep server eligibility independent of client residency.
2. Use default streaming for independent scenery. Evaluate ModelStreamingMode Atomic for a small unit that must arrive together. Split giant models before doing so. Justify Persistent or PersistentPerPlayer with a measured residency budget. Keep identity in stable IDs and resolve current instances again on arrival.
3. Bind and unbind local observers on arrival and removal. Use a bounded readiness timeout and a safe waiting state for fast travel. Separate visual distance culling and mesh LOD from content residency. Run the [boundary probes](references/boundaries.md) before tuning radii.

## Pitfalls

Never treat a streamed-out instance as permanent destruction or payment evidence. Local transparency alone does not free memory. Streaming client regions does not retire server AI or remove server-side rooms.

## Acceptance

In a disposable build, cross a boundary both ways, respawn and travel beyond the initial area with two clients. Require correct floor contact, one prompt per action, no stale callbacks and stable post-return counts. Report emulator and physical-device results separately.

[Official reference](https://create.roblox.com/docs/workspace/streaming)

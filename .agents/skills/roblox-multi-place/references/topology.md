# Dungeon topology decision

A Place is a content boundary. A reserved server is an admission and process boundary for a Place. They can be combined. The following are tradeoffs to measure, not cost or speed guarantees.

| Option | Processing and memory | Isolation | Persistence and recovery | Latency | Operations and complexity |
| --- | --- | --- | --- | --- | --- |
| A. Same Place and server | Room assets and simulation compete with the hub. Bound active rooms. | Server filters by run ID, collision and role | Same session, durable checkpoint for crash recovery | No teleport, possible room build spike | One deployment, more lifecycle and visibility bookkeeping |
| B. Separate dungeon Place, shared servers | Smaller active world possible, shared dungeon load remains | Separate hub content, multiple parties may share a process | Cross-server session handoff, retry or return on split party | Join and destination asset load | Coordinate versions, monitor both Places |
| C. Reserved server per party | Independent simulation, repeated baseline memory per server. Same Place still loads its base content. | Explicit server admission plus roster checks | Persist reservation mapping privately. Reconcile missing members and expired runs. | Reservation, launch and join delays | Track server occupancy, orphan runs and rejoin windows |
| D. Hybrid | Shared hub and lightweight local encounters, reserved separate Place for costly runs | Per-mode policy | One claim protocol across both paths, versioned checkpoints | Local fast path and slower isolated path | Highest test matrix and rollout coordination |

Start with A if bounded rooms meet the measured budget. Consider B for content pressure, C for isolation, D only when both modes justify their operating overhead. Compare join p95, peak memory, active servers per party, occupancy, recovery time and failed handoffs using the same scenario.

## Failure rehearsal

1. Close admission, record a checkpoint and durable transfer intent under the expected revision. Preserve recovery even if the party leader leaves.
2. Move a subset. Keep remaining members eligible for a bounded retry under the same intent. Reject expired or mismatched arrivals. Do not start two active copies for a single player.
3. Kill the source after initiation and the destination after credit in separate simulations. Reconcile unresolved records before compensating. Independent keys may advance separately.
4. Route home using an allowlisted hub and a safe spawn if the original instance no longer exists. Preserve credit if return fails. Observe completion from destination acknowledgements.

[Teleport and failure handling](https://create.roblox.com/docs/projects/teleport) · [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)

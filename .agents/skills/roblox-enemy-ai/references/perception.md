# Time the first response

Use one server clock for acquisition stages. Label client presentation separately unless clocks have been aligned. Assign a trace ID per encounter and record:

| Interval | Probe | Interpret a long interval |
| --- | --- | --- |
| Radius crossing → first scheduled sample | Fixed-speed approach with one agent, then a crowd | Cadence, queue starvation or wrong distance band |
| Sample → passing range | Stand just inside and outside the configured radius | Squared versus linear units, root offsets, vertical distance |
| Range → cone | Approach straight ahead, at both edges and behind | Normalize direction vectors. Compare dot product with cosine of **half** the full FOV, in radians. Define zero distance explicitly. |
| Cone → clear line of sight | Open and close a door between eye and torso | Check query filters, self exclusions, decorative blockers and target descendants in the first ray hit |
| Visibility → target commit | Replay the same candidates in reverse order | Threat decay, switching threshold or reaction timer |
| Commit → movement → rendered cue | Repeat on flat ground and a blocked route | Separate path queue, stale waypoint, locomotion and replication latency |

Maintain server threat per encounter and actor. Apply decay from elapsed time, reject dead or departed actors and cap support credit. Keep the current target until a challenger leads by a declared margin. Use stable ID ties. A shared alert carries a last-known location, expiry and group boundary. Require personal visibility for a direct shot and prevent recursive rebroadcast.

Use coarse spatial candidates first. Reserve near-agent slots and partition distant updates by stable bucket. Count overdue agents and cap work per step. Interrupt scheduled sleep on valid combat events. Test patrol → chase → loss → retreat → return with a fake clock. Reserve attack and flank positions, release them on cancellation, and prevent every member from attacking simultaneously. Ranged enemies should reposition when occluded. Melee agents must reach valid contact. Distinguish a stuck navigation retry from an intentional wait.

On real geometry test corners, doorways, steep slopes and a target that becomes unreachable. Report per-stage p95, longest unsampled interval and incorrect hits, with candidate density and device context.

[Raycasting](https://create.roblox.com/docs/workspace/raycasting) · [Pathfinding](https://create.roblox.com/docs/characters/pathfinding)

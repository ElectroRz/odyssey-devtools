# Reproducible frame and memory diagnosis

## Establish the comparison

Choose a representative physical device for each supported tier. Treat 60 FPS (1000/60 ms per frame) on capable desktops and consoles and sustained 30 FPS (1000/30 ms) on mid-range phones as starting targets. Define a playable reduced tier for entry devices. Neither target is a certification. Record OS, power mode, frame cap, resolution, graphics level and thermal state. A Studio device preview checks layout only.

1. Pin build, route, camera, seed, actor counts, network conditions and instrumentation. Capture cold join separately. For a warm trial allow 60 seconds to settle, then record identical timed segments for quiet spawn, dense traversal, combat burst and return. Extend the phone trial until heat effects can be observed. Log exactly which samples were captured.
2. Alternate baseline and candidate order across at least three paired runs. Change one variable. Record frame duration in milliseconds per segment. Sort each run and take the nearest-rank p50, p95 and p99 (1-based index ceil(p × count)). Report count, worst frame, frames strictly over the target and spread across runs. Keep short traces labeled. Never infer sustained performance from a single spike capture.
3. For repeated transitions sample memory categories and instance count after the same recovery interval on each of five cycles. Record active tasks, subscriptions and pooled objects at entry and exit. Compare steady-state slope to an idle control. A high watermark or delayed collection alone cannot establish a leak.
4. Keep equal-framing screenshots, silhouette, warning onset, safe path and damage tick evidence. Reject a cheaper variant that hides a warning, changes collision or loses the focal landmark. If differences are within run-to-run variation, report inconclusive.

Record one row per segment. Use NA for unavailable counters and keep private trace data local.

```csv
build,device,quality,scenario,run,seconds,frames,p50_ms,p95_ms,p99_ms,max_ms,over_target,instances,memory_mb,texture_mb,draw_calls,triangles,rx_kbps,tx_kbps,server_step_ms,warning_visible,notes
```

## Localize before changing code

| Evidence | Controlled probe | Candidate change and risk |
| --- | --- | --- |
| Long script frames | Compare client and server [Script Profiler](https://create.roblox.com/docs/studio/optimization/scriptprofiler) captures. Use Script Performance where available for triage. Label short synchronous spans in [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler). | Remove duplicate work. Keep render callbacks for camera or presentation deadlines. Move periodic sensing out of RenderStepped. Heartbeat still fires every frame, so accumulate elapsed time and cap catch-up. |
| Slow server AI | Record eligible agents, processed agents, oldest queue age, raycasts and route requests per tick. Hold spawn count fixed. | Partition by distance and relevance, stagger buckets, cap path requests and reserve capacity for imminent attacks. Check starvation and reaction latency. |
| GPU-heavy dense views | Repeat the same camera pan with decorative shadows, then transparent layers reduced independently. Record draw calls and triangle count with render stats. | Reuse compatible MeshParts and textures, compare Automatic or Performance RenderFidelity with the original at gameplay scale. Inspect lighting and local light overlap. Test bevels and silhouettes before accepting LOD changes. |
| Physics or replication spikes | Compare moving assemblies, ownership transitions, send/receive rate and contact density. | Simplify CollisionFidelity on decorative meshes or use dedicated proxies. Verify doors, slopes and raycasts. Use [network ownership](https://create.roblox.com/docs/physics/network-ownership) deliberately. Validate hits on the server regardless of owner. |
| Rising memory | Inspect [Developer Console](https://create.roblox.com/docs/studio/developer-console) memory, texture categories and retained instances by phase. Compare repeated reuse with destruction. | Disconnect signals, cancel tasks, release tables and destroy owned instances at teardown. Bound pool size, reset listeners and trim idle objects. Avoid pooling when retention exceeds allocation savings. |
| Burst-only drops | Compare client particles off, reduced and full at fixed cast timing. Estimate steady live particles as emission rate × mean lifetime plus overlapping bursts. Check projected area and texture memory separately. | Send bounded intent and timing, render cosmetics locally, reuse textures and drop distant decoration first. Preserve combat outlines, timing and direction. |

## Adaptive quality trial

Choose thresholds from sustained traces. Example experiment: lower one cosmetic tier after three over-budget windows, recover after six comfortably below budget, hold the tier during a cooldown and log every change. Guard against oscillation. Compare fixed and adaptive modes over the same route. Never lower authoritative simulation correctness or suppress a required warning. If the cost persists with local decoration removed, examine server scope and place boundaries before splitting a world.

Further reading: [Identify issues](https://create.roblox.com/docs/performance-optimization/identify), [Improve performance](https://create.roblox.com/docs/performance-optimization/improve), [Design for performance](https://create.roblox.com/docs/performance-optimization/design), [RunService](https://create.roblox.com/docs/reference/engine/classes/RunService).

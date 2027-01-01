---
name: roblox-performance
description: "Profile Roblox frame drops, memory growth, physics cost or replication spikes under a repeatable workload."
---

# Performance

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Record device, quality, player count and a timed route. Warm up and capture frame times in MicroProfiler, memory by category and network traffic in Developer Console.
2. Bracket suspect Luau work with debug.profilebegin and debug.profileend. Compare idle and active traces. Inspect active assemblies for physics spikes and remote cadence for traffic spikes.
3. Change one variable per run. Disconnect retained signals, anchor static scenery, batch redundant updates or cull distant cosmetic effects according to the observed bottleneck.

Tag every trace with build, device, graphics setting, route, load and capture interval. Keep warm-up and profiler overhead consistent. Flag thermal throttling, background work or missing samples and repeat affected runs before attributing a change to code. Report spread and exclusions.

Set frame-time, memory and simultaneous-effect budgets per device tier. Capture low-frame-rate trails at fixed movement speed and compare continuity and cost against the same route without trails.

Use the [diagnostic worksheet](references/diagnosis.md) for controlled before/after trials, bottleneck isolation and adaptive quality gates. Distinguish client rendering from server simulation and report missing evidence.

Before scaling a crowd, set per-stage stop conditions for tail latency, worst sample and gameplay parity. Include an empty control, fixed camera, warm-up, equal intervals and alternating order where possible. Keep raw trials, including the one that trips a limit. Report median cost and tails separately. A decision-loop timer, a Heartbeat interval and a rendered frame duration answer different questions. Never extrapolate from proxy parts to networked characters.

## Pitfalls

Avoid optimizing from instance counts alone. Do not move authoritative physics to clients solely to improve a timing or compare different graphics settings.

## Acceptance

Repeat the route three times per build. Report median and p95 frame time in ms, traffic and memory after repeated spawn and cleanup cycles. Compare to the agreed budget and check gameplay parity.

[Official reference](https://create.roblox.com/docs/performance-optimization/microprofiler)

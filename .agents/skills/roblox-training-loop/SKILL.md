---
name: roblox-training-loop
description: "Model repeated Roblox training actions, resource capacity, conversion and upgrade pacing for simulators or RPGs."
---

# Training Loop

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Write a server-owned tick contract with eligibility, unit gain, capacity and cooldown. Use elapsed server time, cap catch-up work after pauses and define whether partial intervals carry forward.
2. Derive time to fill from effective gain and accepted cadence. Clamp gain to free capacity. Track held units separately from lifetime progress. For conversion validate the station and commit the debit and reward together.
3. Compare novice and upgraded cycles including travel and spend time. Expose the limiting condition in UI. Use the [cycle worksheet](references/cycle.md) to check rounding and boundary behavior.

## Pitfalls

Do not grant one tick per render frame, trust a client duration or count discarded overflow as earned currency. Avoid assuming offline training is allowed.

## Acceptance

Simulate the same elapsed time at multiple frame rates, a full bag, a pause and duplicate conversion. Check conserved units and explicit caps. In Studio measure round-trip time and input responsiveness with latency and multiple clients.

[Official reference](https://create.roblox.com/docs/performance-optimization/microprofiler)

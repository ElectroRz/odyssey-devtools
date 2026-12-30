---
name: roblox-daily-progression
description: "Implement daily quests, streaks and recurring claims with explicit reset windows, recovery and duplicate protection."
---

# Daily Progression

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Choose a documented server-time reset policy. For fixed UTC windows derive the index as floor((now - anchor) / period) using a positive period in seconds. Specify skipped days, grace and clock rollback behavior.
2. Persist the window, objective revision and credited progress. Reject stale updates and freeze the earned reward definition before rotation. Keep the last claimed window separate from the last login.
3. Commit reward, streak and a stable claim key together. Resolve ambiguous saves against durable state before retrying. Preserve pending claims across reset according to the disclosed expiry policy. Apply [boundary cases](references/windows.md).

## Pitfalls

Do not use local midnight on clients, increment streaks on every join or erase unpaid rewards when resetting counters.

## Acceptance

With a fake clock exercise both sides of reset, a missed day and duplicate claims. Verify one credit and the specified streak. Separately exercise concurrent sessions and a reconnect in isolated storage, recording any untested service behavior.

[Official reference](https://create.roblox.com/docs/cloud-services/data-stores)

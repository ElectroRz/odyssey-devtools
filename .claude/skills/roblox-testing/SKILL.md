---
name: roblox-testing
description: "Use to design Roblox regression coverage, run Lune tests or coordinate multi-client Studio playtests."
---

# Testing

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Capture the smallest failing input and expected observable result. Identify the runtime from project scripts. Keep pure rules separate from services, clocks and random generators.
2. Inject fake clocks and storage. For Lune require relative modules and run lune run tests/spec.luau using the actual entry point. For standard Lua preserve the existing runner. Check both returned values and side effects.
3. In Studio start a server and two clients for replication cases. Drive one client, observe the other, compare server state, then repeat after respawn and disconnect.

Check undeclared identifiers and missing imports with the project analyzer. Load each changed entry point from a clean runtime with the documented path mappings. Verify that mocks do not accidentally supply missing globals. Record unavailable engine dependencies separately from passing unit tests.

Compare discovered suite paths with the expected list. Exercise both branches of each new gate through the public entry point and inspect actual writes. Temporarily invert a condition in a disposable fixture and require the relevant regression to fail before restoring it.

For bot QA, replay identical hazard schedules with rush, guard and retreat policies. Log the seed or schedule, actions, hits, end reason and remaining resources per policy. Verify invariants across strategies and deliberately break one defense in a disposable copy. Require a test that used that defense to fail. Reserve unseen encounters and human playtests for tuning. Never fit difficulty to one scripted win rate.

## Pitfalls

Do not interpret a mocked service as platform coverage. Avoid arbitrary sleeps, production data and tests that pass when no cases run.

## Acceptance

Show a failing regression on the old behavior where feasible, then run the fix with the same seed. Record command, runtime, case count, failures and unexecuted Studio checks.

[Official reference](https://create.roblox.com/docs/studio/testing-modes)

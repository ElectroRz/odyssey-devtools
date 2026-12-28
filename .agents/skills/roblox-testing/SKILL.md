---
name: roblox-testing
description: "Use to design Roblox regression coverage, run Lune tests or coordinate multi-client Studio playtests."
---

# Testing

## Procedure

1. Capture the smallest failing input and expected observable result. Identify the runtime from project scripts. Keep pure rules separate from services, clocks and random generators.
2. Inject fake clocks and storage. For Lune require relative modules and run lune run tests/spec.luau using the actual entry point. For standard Lua preserve the existing runner. Check both returned values and side effects.
3. In Studio start a server and two clients for replication cases. Drive one client, observe the other, compare server state, then repeat after respawn and disconnect.

## Pitfalls

Do not interpret a mocked service as platform coverage. Avoid arbitrary sleeps, production data and tests that pass when no cases run.

## Acceptance

Show a failing regression on the old behavior where feasible, then run the fix with the same seed. Record command, runtime, case count, failures and unexecuted Studio checks.

[Official reference](https://create.roblox.com/docs/studio/testing-modes)

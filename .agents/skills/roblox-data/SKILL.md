---
name: roblox-data
description: "Use for DataStore persistence, schema migrations, player session ownership and recovery after failed saves."
---

# Data

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Define a versioned record with defaults and a user-scoped key. Distinguish a successful nil read from a failed request. Block writable play until the session owns a valid record.
2. Write sequential pure migrations and reject unknown future versions. In UpdateAsync check the stored lease owner and revision before committing. Return nil to cancel stale writes. Keep the callback non-yielding and safe to repeat.
3. Wrap requests in pcall, bound retries with backoff and jitter and observe budget. Stagger autosaves, retain dirty state on failure and coordinate PlayerRemoving with BindToClose through one save path.

Persist a pending reward with a stable operation ID. Apply the grant and mark it settled in one conditional update. A timeout may follow a successful write. Reconcile against durable state under the same ID before retrying or clearing pending work. Test a lost acknowledgement followed by reconnect and require exactly one credit.

For compatible schema extensions, patch owned fields and preserve unknown nested keys. Round-trip both published → candidate → published and candidate → published → candidate saves. If an older writer rebuilds the record destructively, gate new writes or drain that writer before rollout.

For lease replacement, ambiguous writes and shutdown use the [recovery matrix](references/recovery.md). Distinguish single-record conditional updates from eventual reconciliation between keys.

## Pitfalls

Never replace an unreadable profile with defaults or perform grants inside a retried callback. Use a separate test universe for integration checks.

## Acceptance

Run fixtures for missing, old, future and corrupt data. Replay migration twice and compare results. Simulate competing sessions, timeout and reconnect. Verify the newer record survives and failed saves remain visible.

[Official reference](https://create.roblox.com/docs/cloud-services/data-stores)

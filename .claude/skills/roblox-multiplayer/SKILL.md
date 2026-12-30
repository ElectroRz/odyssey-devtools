---
name: roblox-multiplayer
description: "Use for Roblox replication, reconnect snapshots, global rankings, cross-server gifts and notifications under concurrent updates."
---

# Multiplayer

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Define authoritative state and a monotonically versioned snapshot. Use RemoteEvents for intents and deltas. Reserve RemoteFunctions for bounded requests that need a reply. Validate caller, payload and rate on the server. Ignore old revisions and request a fresh snapshot on gaps or reconnect.
2. Use MessagingService for invalidation hints and MemoryStore for temporary coordination with expiry. Reconcile missed notifications from durable records. Project confirmed scores into an OrderedDataStore for global rankings and reconcile stale projections against the canonical score.
3. For gifts persist a sender debit and pending transfer ID together. Credit the recipient once by that ID, then mark delivered. Retry incomplete steps from the durable pending list. Notify only after confirmation and deduplicate notifications. Define manual reconciliation for conflicting terminal states.

For instanced matches namespace messages, pending transfers and subscriptions by match ID. Reject stale callbacks from closed matches. On disconnect release transient resources after the grace period without deleting unsettled transfers. Test reconnect into another match before the old notification arrives.

## Pitfalls

Never grant from a message alone or block the server waiting for a client callback. A timeout is not proof of failed credit. Do not refund without confirming the recipient can no longer claim.

## Acceptance

Simulate two clients and two server workers. Drop and reorder deltas, expire a lease and stop after credit before acknowledgement. Reconnect and retry. Require converged revisions, one debit and credit, no duplicate gift and a recoverable ranking projection.

[Official reference](https://create.roblox.com/docs/cloud-services/cross-server-messaging)

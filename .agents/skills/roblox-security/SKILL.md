---
name: roblox-security
description: "Review Roblox remotes, interaction prompts and server-side grants when client input can change shared state."
---

# Security

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Inventory each entry point and its allowed effect. Derive identity from the server callback and look up price, inventory and permissions on the server.
2. Bound request frequency per player before expensive work. Reject unknown IDs, oversized strings, non-finite numbers and out-of-range quantities. For targets verify ancestry, distance and current interaction state on the server.
3. Serialize mutations per account. Recheck eligibility after yields, deduplicate operation IDs within their proper scope and release locks on failure. Clear transient counters on departure.

Derive payload ceilings from the largest documented legitimate operation, including batching overhead. Test the maximum and one unit above. Whitelist mutable fields and reject attempts to supply reserved item provenance, ownership or grant metadata.

For party rewards verify the server roster, role, run generation and participation window. Exclude spectators and inactive accounts under a disclosed policy. Count support, objectives and assist actions where applicable. Never equate a heartbeat or client movement report with contribution. Revalidate membership after yields and bound both request bursts and action cooldowns.

## Pitfalls

Never accept a client balance, timestamp or claimed user ID as authority. Client cooldowns only provide feedback. Keep secrets out of replicated modules.

## Acceptance

In an isolated test use two players and a mock ledger. Assert invalid types, stale ownership and over-limit calls cause zero writes. Duplicate a valid operation and confirm exactly one grant.

[Official reference](https://create.roblox.com/docs/scripting/security/client-server-boundary)

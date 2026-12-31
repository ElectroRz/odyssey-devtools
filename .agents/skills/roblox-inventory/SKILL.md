---
name: roblox-inventory
description: "Use for server-owned pet, equipment, accessory or character collections, Equip Best, bulk deletion, crafting and transformations."
---

# Inventory

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Separate template ID from immutable instance ID. Store owned records by instance ID, equipped slots as references and discovery Index separately. Define whether discovery precedes Auto Delete. Apply deletion rules only to eligible new drops and preview their scope.
2. For Equip Best sort eligible items by server-computed score and stable ID, then fill compatible slots within caps. Preserve pinned slots. For bulk deletion deduplicate requested IDs and recheck ownership, locks, favorites and equipped state against the latest revision. Reject stale previews.
3. Build a candidate profile for each operation. For crafting or transformation require distinct valid inputs, capacity and a known recipe. Consume inputs, allocate stable output IDs, update Index and record operation result in one versioned profile commit. On retry return the recorded result for the same request.

Keep creation source, originating operation and owner in server-controlled metadata. Allow edits only to named presentation fields. When transforming items, retain a lineage reference and test a batch at the largest supported recipe size.

When capacity blocks delivery, retain a durable pending entitlement with its original provenance. Retry against the latest inventory and check ownership and completion in the same update. Test a full bag, reconnect, then free exactly one slot and submit the same claim twice.

## Pitfalls

Never remove items while validating a batch. Do not trust a client rarity, reuse an operation key for different inputs or reroll outputs inside a retried storage callback.

## Acceptance

Run a full bag, tied scores, duplicate ingredient, locked favorite, stale deletion and save timeout. Assert no dangling equipped IDs or lost protected items, unchanged state on rejection and exactly one output after replay and reconnect.

[Official reference](https://create.roblox.com/docs/cloud-services/data-stores)

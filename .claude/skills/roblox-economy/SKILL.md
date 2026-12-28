---
name: roblox-economy
description: "Use for Roblox reward tuning, currency sinks, shop prices and repeatable developer product fulfillment."
---

# Economy

## Procedure

1. Build a ledger by cohort with starting balance, rewards per minute, spend frequency and target unlock time. Estimate time as remaining price divided by positive net income and flag unreachable targets.
2. Simulate slow, typical and fast routes including loss streaks. Adjust one rate and compare time to first purchase, steady-state balance and free progression.
3. Resolve offers and prices on the server. For developer products dispatch ProcessReceipt by ProductId and persist PurchaseId with the grant atomically. Acknowledge confirmed grants including duplicates and defer unresolved receipts with NotProcessedYet.

## Pitfalls

Never fulfill from a prompt close signal or a client-provided amount. Keep pass ownership checks separate from repeatable products. Avoid floating-point currency drift by using integer units.

## Acceptance

Reconcile final balance against every ledger entry. Test insufficient funds, concurrent buys and receipt replay after reconnect. Require one durable grant per purchase ID and record assumptions separately from observed data.

[Official reference](https://create.roblox.com/docs/production/monetization/developer-products)

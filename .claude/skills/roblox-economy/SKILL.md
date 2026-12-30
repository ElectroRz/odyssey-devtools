---
name: roblox-economy
description: "Use for Roblox reward tuning, currency sinks, shop prices and progression pacing. Use roblox-monetization for platform purchases."
---

# Economy

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Build a ledger by cohort with starting balance, rewards per minute, spend frequency and target unlock time. Estimate time as remaining price divided by positive net income and flag unreachable targets.
2. Simulate slow, typical and fast routes including loss streaks. Adjust one rate and compare time to first purchase, steady-state balance and free progression.
3. Resolve offers and prices on the server. For soft currency recheck the balance and offer revision inside the same serialized update that debits and grants. For paid rewards include only confirmed grants in the ledger.

If capacity shapes pacing, derive it from accepted rate and desired time to fill. Separate lifetime, spendable and held counters. Specify additive and multiplicative stages, rounding and caps. Derive displayed chances from the same final weights used to draw and enumerate small ticket ranges for parity.

## Pitfalls

Never fulfill from a prompt close signal or a client-provided amount. Keep pass ownership checks separate from repeatable products. Avoid floating-point currency drift by using integer units.

## Acceptance

Reconcile final balance against every ledger entry. Test insufficient funds, concurrent buys and operation replay after reconnect. Require one durable grant per transaction ID and record assumptions separately from observed data.

[Official reference](https://create.roblox.com/docs/production/monetization/developer-products)

---
name: roblox-monetization
description: "Use for Roblox passes, developer products, ProcessReceipt, delayed fulfillment, entitlement reconciliation and limited offers."
---

# Monetization

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Map each offer to a server-owned product type, benefit, duration and disclosure. Show current platform price, renewal or expiry rules and eligibility before prompting. Check applicable Roblox rules and regional restrictions. Reconcile pass ownership on join and after purchase via UserOwnsGamePassAsync. Treat lookup failure as unknown.
2. Register one server ProcessReceipt dispatcher. Resolve ProductId using a durable catalog including retired products. If the player or profile is unavailable, defer with NotProcessedYet. Within one profile update check PurchaseId, apply the grant and record its ID together. Return PurchaseGranted only after durable confirmation, including already committed receipts.
3. For timed benefits use a defined start or extension rule and stable grant timestamp. Handle receipts out of order. For scarce stock model reservation, expiry and late fulfillment before enabling sales. A profile write cannot atomically update a separate global stock key. Block launch if a paid entitlement could be lost.

For scarce offers persist reservations with buyer, offer revision and expiry. Bind each receipt to at most one eligible reservation. Quarantine conflicting IDs for reconciliation. Hide checkout when price or authorization is unavailable, but retain the sold benefit for late receipts. Record grant provenance and emit secondary effects only after durable confirmation.

## Pitfalls

Never grant from prompt completion, discard delayed purchases or assume delivery order. Separate simulated receipts from live purchases. Do not spend Robux to validate a mock.

## Acceptance

Use a fake store and receipt adapter. Exercise cancellation, delayed join, replay on two servers, commit followed by timeout, ownership lookup failure and two buyers for a last unit. Require no grant on cancellation alone and one durable fulfillment per paid ID. Record unresolved cases for reconciliation.

[Official reference](https://create.roblox.com/docs/production/monetization/developer-products)

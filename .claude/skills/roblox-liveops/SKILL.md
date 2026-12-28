---
name: roblox-liveops
description: "Use for timed Roblox events, rotating content, staged rollouts and rollback of seasonal rewards."
---

# LiveOps

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Define a versioned event ID, UTC start inclusive and end exclusive, eligibility, reward table, claim deadline and disabled fallback. Specify how active servers receive configuration changes.
2. Evaluate phases from server time with an injectable clock. Send display deadlines to clients and recheck phase on every claim. Persist a claim key per user, event and reward alongside the grant.
3. Stage in an isolated universe, then monitor errors, grants per eligible player and save failures against agreed stop thresholds. Provide a switch to halt new claims while preserving earned rewards.

## Pitfalls

Never reuse an event ID for a new season or trust a countdown on the client. Avoid destructive cleanup before late claims and retries settle.

## Acceptance

Test one second before, at and after both boundaries. Rejoin during a claim, replay it on another server and disable mid-event. Verify one grant, correct fallback UI and preserved balances.

[Official reference](https://create.roblox.com/docs/production/promotion/experience-events)

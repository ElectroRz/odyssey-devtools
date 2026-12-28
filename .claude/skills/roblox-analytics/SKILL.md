---
name: roblox-analytics
description: "Use for Roblox event instrumentation, onboarding funnels, progression, retention, economy diagnostics and controlled experiments."
---

# Analytics

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Define a question and event contract before logging. For example track tutorial start, first successful craft and first equip per onboarding attempt. Document trigger, ordered step, denominator, schema version and deduplication scope. Emit confirmed progression and currency sources or sinks from the server.
2. Use AnalyticsService funnel, economy or custom events according to purpose. Keep dimensions bounded, such as platform class and level band. Aggregate frame-time samples over a fixed interval. Exclude free text, personal identifiers and raw traces. Keep synthetic fixtures out of production telemetry.
3. Compute conversion from eligible unique starters, day-one return from a fully observed acquisition cohort and progression time from consistent timestamps. Compare source minus sink totals to balance deltas. For an experiment pin assignment per unit, predefine primary metric, guardrails and stopping criteria and check exposure balance.

## Pitfalls

Avoid mixing simulated and observed rows, averaging percentiles or labeling correlation as causation. Do not treat players without a full return window as churned.

## Acceptance

Replay duplicate, skipped, late and missing events through a local collector. For ten synthetic starters and six distinct completions require 60 percent despite duplicate completions. Report sample, window, missingness and uncertainty. Inspect captured fields for prohibited data.

[Official reference](https://create.roblox.com/docs/production/analytics/custom-events)

# Engineering coverage and priorities

The v0.4.0 baseline has 32 skills. This review groups them by the decision each owns. P0 means a correctness or diagnostic blocker, P1 a high-value improvement, P2 complementary guidance and P3 a deferred design. Priorities describe this toolkit, not a claim about all games.

| Baseline owners | Gap and decision | Priority |
| --- | --- | --- |
| performance, cross-platform, vfx | Add frame distributions, device trials and teardown probes. Keep mobile and memory inside profiling. | P0 |
| world-builder, procedural-generation, rojo | Separate runtime stream residency from authored layout and source sync. New streaming skill covers open worlds. | P1 |
| enemy-ai, combat, animation | Trace sight through damage and synchronize group warnings. | P1 |
| dungeon-runs, multiplayer, live-expansion | Separate transport from room lifecycle. New multi-place skill covers isolation and failed handoffs. | P0 |
| security, data, inventory, monetization | Reject stale owners and duplicate settlement. Keep receipt and item semantics with existing owners. | P0 |
| architect, luau, testing, release | Add resumable checkpoints for multi-step changes. Keep type analysis and shipping decisions separate. | P1 |
| art-direction, blender, character-design, audio, ui-ux | Define cinematic constraints and accessibility before content implementation. | P2 |
| game-design, economy, analytics, daily-progression, training-loop, liveops | Keep progression semantics stable. Reuse their existing measurement and policy guidance. | P3 |

## Module decisions

StateMachine already validates explicit transitions and seals its API. Use it for room phases, with resource ownership outside the graph. TargetSelector already supports eligibility and deterministic ties. Feed it measured threat and perception results. LootRoller owns integer weights and published probabilities. No second weighted selector is needed.

| Candidate | Decision |
| --- | --- |
| PerformanceBudget, DistanceBudget | P0/P1. Summarize frame samples and partition distance-based work independently of the engine. |
| ResourceCleaner | P0. Bound scope lifetime and isolate cleanup failures. |
| RateLimiter | P0. Admit bounded bursts using caller-supplied server time. |
| PerceptionController | P1. Explain why a candidate failed range, cone or visibility checks. |
| CooldownManager, ThreatTable | P2. Ability locks and encounter policy need more concrete integration cases. A traffic limiter alone cannot authorize an ability. |
| ObjectPool | P2. Use measured allocation pressure and the existing VFX reset guide before introducing a general pool. |
| RewardLedger | P3. A real adapter must define persistence, retries, retention and ownership. Exercise a test double first. |
| ProgressionCurve | P3. No universal curve follows from a training loop. |
| RoomLifecycle, WeightedSelector | Reuse StateMachine and LootRoller. |

See the [catalog](SKILLS.md) and [module contracts](../modules/README.md).

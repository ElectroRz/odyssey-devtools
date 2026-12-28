# Effect slot lifecycle

- **Acquire** an idle slot keyed by effect template. Increment its generation, bind endpoints and restore baseline color, brightness and lifetime. On exhaustion drop secondary sparks before sacrificing a warning marker.
- **Play** once per event ID within the replay window. Capture the slot generation in every scheduled callback. If the slot was returned or reused, ignore that callback.
- **Drain** by disabling emission and trails, then allow the longest remaining particle or trail lifetime to expire. On hard cancellation call Clear on ParticleEmitters and Trails and disable Beams immediately.
- **Return** once. Invalidate the generation, cancel pending tweens, disconnect signals, clear endpoint references and move the slot to idle storage. Destroy surplus idle slots when shrinking the pool. Never schedule pooled instances with Debris.

Synthetic budget example: eight visible auras at 12 particles per second with 0.5 second mean lifetime average 48 live particles. Eight simultaneous bursts of 10 add up to 80 more. This estimate excludes overdraw and is not a measured frame budget.

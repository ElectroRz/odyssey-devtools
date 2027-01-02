---
name: roblox-vfx
description: "Use for Roblox auras, elemental abilities, impact bursts, cinematic accents and reward effects, including pooling and low-end tiers."
---

# VFX

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Draw a timing strip with anticipation, confirmed impact and decay. Anchor to named attachments. Use a Beam between endpoints for directed energy, paired Trail attachments for a moving edge and ParticleEmitter:Emit for finite sparks. Keep persistent auras separate from one-shot bursts.
2. Choose an elemental shape and ColorSequence gradient. Fade size and transparency through lifetime and reserve peak brightness for impact. Trigger cosmetic playback locally from a validated event ID. Preserve hit warnings when reducing camera flash, bloom, reward confetti or cinematic layers.
3. Budget continuous particles as Rate times mean lifetime per emitter plus overlapping bursts. Multiply by visible casters. Measure transparent screen coverage as well as counts. Cull distant cosmetics and provide reduced-motion and low-density presets. For pooled objects follow the [reset protocol](references/pooling.md).

Set a shared per-client cap across all casters and effect pools. Budget both active slots and overlapping particles, reserve capacity for critical cues and drop distant decoration first. Release capacity on cancellation and expiry. Verify peak counts under simultaneous casts and return to baseline after cleanup.

On each target tier test trails at reduced frame cadence, abrupt turns and teleports. Inspect gaps and long connecting streaks. Clear history across discontinuities and retest the fallback against that device's budget.

Pair a full impact shot with a fixed-camera, reduced cue on the same timeline. Freeze anticipation, contact and decay. Mark whether the striking hand, warning boundary and target remain distinct at each phase. If an orbit overlaps the hand, move decoration outward or shorten its life, then repeat without changing damage timing.

## Pitfalls

Never let effects determine damage or obscure targeting. Disabling emission leaves live particles behind. Avoid delayed cleanup that can destroy a reassigned object.

## Acceptance

Replay a burst, cancel mid-cast, reuse the slot and despawn its parent. Check no ghost trails, stale timers or growing connection counts. Compare peak frame time with effects off and on at target concurrency. Verify the lowest tier retains timing and direction.

[Official reference](https://create.roblox.com/docs/effects/particle-emitters)

---
name: roblox-audio
description: "Use when routing Roblox SoundService mixes, creating regional ambience, spatial cues, UI feedback or music transitions."
---

# Audio

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Inventory authorized audio by asset, creator, permission, license scope and intended experience. Verify playback access in the target context. Route legacy Sound objects through SoundGroups for music, ambience, interface and effects. Keep local preferences separate from shared defaults.
2. Parent positional cues to Attachments or parts and tune rolloff by walking a near, middle and far route. Play UI cues locally without distance attenuation. Give overlapping ambient regions a priority and exit margin so boundary jitter cannot restart loops.
3. Crossfade two authorized music channels locally. Cancel previous fades on a new request, interpolate from current gains and stop the outgoing channel only if its transition is still current. Cap overlapping voices, reuse short cues and release idle loops. Preserve mute and per-group volume through respawns.

## Pitfalls

Do not fetch unlicensed tracks or treat a visible asset ID as permission. Avoid stacking duplicate footsteps and avoid requiring sound alone for critical warnings.

## Acceptance

Test rapid A to B to A transitions, late load, missing permission, mute and reconnect. Confirm only the intended loops remain, positional cues attenuate and player settings survive as specified. Record listening checks separately from routing inspection.

[Official reference](https://create.roblox.com/docs/sound)

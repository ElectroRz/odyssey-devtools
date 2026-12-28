---
name: roblox-animation
description: "Use for Roblox rig playback, animation markers, particle bursts, camera effects or tween transitions."
---

# Animation

## Procedure

1. Check rig type, joint names, asset permission and Animator origin. For replicated characters use a server-created Animator. Start NPC tracks on the server.
2. Load a track once per rig, select priority and fade time, then bind marker signals before Play. Trigger a bounded ParticleEmitter burst with Emit at the contact marker.
3. Cancel competing tweens on the same property. Disconnect marker handlers and retire attachments after their particles expire. Handle interruption, death and replacement of the character.

## Pitfalls

Never grant damage from a client marker. Avoid loading tracks on every input or leaving continuous emitters enabled. Provide a reduced-motion path for camera movement.

## Acceptance

Test normal completion, rapid replay and cancellation before contact. Count one burst per reached marker, no stale callbacks after respawn and matching intended visibility on a second client.

[Official reference](https://create.roblox.com/docs/animation/using)

---
name: roblox-animation
description: "Use for Roblox rig playback, animation markers, camera motion or tween transitions. Use roblox-vfx for effect design and pooling."
---

# Animation

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Check rig type, joint names, asset permission and Animator origin. For replicated characters use a server-created Animator. Start NPC tracks on the server.
2. Load a track once per rig, select priority and fade time, then bind marker signals before Play. Emit a cosmetic cue at the contact marker and pass the track instance or cast ID to the effects layer for cancellation.
3. Cancel competing tweens on the same property. Disconnect marker handlers and retire attachments after their particles expire. Handle interruption, death and replacement of the character.

For networked attacks align playback to the server-confirmed start and contact times. When confirmation arrives late, seek or skip stale cosmetic cues according to the remaining window. Invalidate pending markers on server cancellation.

For a skippable shot, capture the current camera identity, transform, focus, mode and field of view before taking ownership. Test framing in the actual execution context. Editor focus can override a transform. Restore the owned state synchronously on skip before removing the subject. Stop updating if ownership changes. Compare all saved fields after a delayed tick and verify that a newer shot survives old cleanup.

## Pitfalls

Never grant damage from a client marker. Avoid loading tracks on every input or leaving continuous emitters enabled. Provide a reduced-motion path for camera movement.

## Acceptance

Test normal completion, rapid replay and cancellation before contact. Count one burst per reached marker, no stale callbacks after respawn and matching intended visibility on a second client.

[Official reference](https://create.roblox.com/docs/animation/using)

---
name: roblox-cross-platform
description: "Use to port a Roblox interaction across desktop, phone, tablet and console or prepare a hardware coverage matrix."
---

# Cross Platform

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. List semantic actions and map each to keyboard or mouse, touch and controller inputs with readable keybind hints. Track changes to preferred input during play. Scope bindings to active contexts and unbind on exit. Test text entry and menu priority.
2. Check portrait, landscape, tablet and TV layouts at different aspect ratios. Respect safe insets and reserved movement controls. Give each modal an initial focus, deterministic directional neighbors, a back action and a focus return target. Check touch reach and simultaneous movement.
3. Build a device matrix with OS, resolution, input, graphics level and physical versus emulated status. Adapt decorative density and draw distance using sustained frame time with separate downgrade and recovery thresholds. Preserve gameplay cues at every tier.

Record three separate outcomes per target. Emulation checks layout, input exercises check bindings and focus, and physical hardware checks touch reach, performance and device behavior. Include device and controller models where used. Never promote a simulated input pass to a hardware pass.

For dynamic catalogs repeat selection, last-row scrolling and focus recovery on each available input path. Record missing device and input combinations explicitly. Simulated pointer events cannot demonstrate touch reach or controller focus.

## Pitfalls

Do not infer input solely from screen size. Never report emulator runs as physical-device passes or platform certification. Avoid oscillating quality on individual slow frames.

## Acceptance

On each available device complete join, primary action, settings and exit without a mouse where applicable. Switch input mid-modal, rotate where supported and reconnect a controller. Record clipped content, missed actions and frame time. Mark unavailable hardware untested.

[Official reference](https://create.roblox.com/docs/input)

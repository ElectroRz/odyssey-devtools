---
name: roblox-ui-ux
description: "Use when implementing Roblox menus, HUDs, touch layouts, gamepad navigation or accessible feedback."
---

# UI UX

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. List primary actions and sketch loading, empty, ready, pending and error states. Define what keeps focus when a modal opens and where focus returns on close.
2. Respect ScreenGui safe insets. Combine AnchorPoint and scale for placement with layout constraints and padding. Use AutomaticSize for expanding labels and a scrolling container for overflow.
3. Bind buttons through Activated, set explicit selection neighbors where needed and pair color with icons or text. Disable duplicate submissions while pending and expose retry after failure.

Keep the full-screen dimmer behind the dialog and block input to the underlying screen. Constrain interactive content to the safe area. Wrap long labels within a bounded width, let rows grow vertically and scroll the body before actions move off screen. Test with long translations and enlarged text.

For catalog screens enumerate every supported entry against its rendered card and action. Capture empty, locked, owned, unavailable, loading and error states with long names. Check counts and scroll access after filtering and reopening.

Test level-up before, during and after a terminal result. Decide which owns focus and persist each pending choice once by server ID. After the result closes, present unacknowledged choices in order. Reject callbacks from previous modal generations, including double confirmation. Assert one input owner at most, no missing choices and a return to the correct HUD or lobby after the last dismissal.

## Pitfalls

Avoid mouse-only hover instructions, hard-coded desktop offsets and unbounded TextScaled. Do not show a successful purchase before server confirmation.

## Acceptance

Use Device Emulator at narrow portrait, landscape and desktop sizes with long labels. Reach every action by controller, dismiss the modal and check restored focus, visible errors and no clipped controls.

[Official reference](https://create.roblox.com/docs/ui/size-modifiers)

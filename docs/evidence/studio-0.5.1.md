# Studio widget evidence — v0.5.1 candidate

Windows, Roblox Studio 0.751.0.7511608, 2026-12-31. Two unsaved Baseplate sessions in Edit mode. The following excerpts omit unrelated console entries, account details and local paths.

Tested package SHA-256 (`dist/OdysseyDevTools.rbxmx`)

```text
a80df7e0df7df161ba4c334ba9e3e25040ab93cc97210749a60f9f5219547401
```

The widget displays the unchanged audit core version v0.1.0. The hash identifies the candidate package.

## Observations

| Action | Observed in Studio |
| --- | --- |
| Scan project, then scroll over the text | 23 instances, 0 findings. The scrollbar moved to the bottom, exposing Workspace and the complete footer. |
| Scan the synthetic model while at the bottom | The view returned to the header. Five instances, four findings, one per rule. |
| Open Output and scroll again | The shorter panel showed all four class rows and the footer at the bottom. Print produced the same ending in Output. |
| Close Output, collapse and reopen the side tab | The report remained available. |
| Widen, then narrow the tab and scroll again | The emitter message rewrapped. The scrollbar adjusted and the last sentence remained reachable. |
| Restore the dock and remove the fixture | Descendant classes and full names across the ten project roots matched the initial snapshot. Fixture names, part transforms and anchoring, script disabled state and emitter rate and enabled state matched before and after inspection. |

Selection report ending from Output

```text
INSTANCE CLASSES
  Model: 1
  Part: 2
  ParticleEmitter: 1
  Script: 1

Review hints, not guaranteed bugs or measured performance. No game data was changed.
```

## Asset warning

The control session without Odyssey and the candidate session before the first scan both logged this line.

```text
ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type
```

The ID was absent from the plugin source and package and from the common Workspace texture, mesh, sound and image properties checked in the control. Other plugins remained enabled. The control establishes that the warning can occur independently of Odyssey. It does not identify the requester. No asset handling changed.

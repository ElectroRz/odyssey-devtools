---
name: roblox-blender
description: "Use for procedural bpy modeling, mesh finishing, UVs, rigging, LOD creation and FBX or GLB handoff from Blender to Roblox Studio."
---

# Blender

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Translate approved views into dimensions, symmetry planes, primary masses and attachment points. Set a forward marker, ground contact and a known-size calibration block. Block out in a dedicated collection and compare orthographic outlines before detailing. For automation use the [bpy recipe](references/pipeline.md).
2. Reserve edge loops at bending joints. Apply scale on a working copy before beveling or binding. Add narrow bevels to catch highlights and weighted normals on broad hard surfaces where shading benefits. Inspect face orientation, degenerate faces and intentional boundaries. Unwrap at hidden seams, check a grid and bake material detail to supported texture maps.
3. Bind deform bones in rest pose, normalize weights and test extremes. Make lower-detail copies by removing unseen loops and small bevels while preserving silhouette, pivot, seams and joint motion. Export only the intended meshes and armature. Follow the [round-trip checks](references/pipeline.md) for FBX or GLB.

For batches, group exports by destination region and sum visible LOD costs against its scene budget. Log failed assets individually and prevent a stale previous export from entering a successful batch.

## Pitfalls

Never reset an artist's scene, apply transforms blindly to an animated rig or assume procedural shader nodes survive export. A render alone is a concept deliverable.

## Acceptance

Record source, export settings, triangles per LOD and texture dimensions. In a blank Studio place compare imported height, forward direction, pivot, normals, textures, collision and a deformation pose against the source. Mark import unverified when only Blender output exists.

[Official reference](https://create.roblox.com/docs/art/modeling/specifications)

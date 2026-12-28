# Blender automation and handoff

## Procedural blockout

Use a scratch .blend. This [bpy mesh example](https://docs.blender.org/api/current/bpy.types.Mesh.html) builds a tapered plinth with a bottom-center origin. Lengths use scene units. The script refuses to replace existing data.

```python
import bpy

key = "SamplePlinth"
if bpy.data.objects.get(key) or bpy.data.meshes.get(key):
    raise ValueError("Choose an unused name")
vertices = [(x*r, y*r, z) for z, r in [(0, 1), (1, 0.7)]
            for x, y in [(-1, -1), (1, -1), (1, 1), (-1, 1)]]
faces = [(3, 2, 1, 0), (4, 5, 6, 7)]
for i in range(4):
    j = (i + 1) % 4
    faces.append((i, j, j + 4, i + 4))
mesh = bpy.data.meshes.new(key)
mesh.from_pydata(vertices, [], faces)
if mesh.validate():
    raise ValueError("Unexpected topology repair")
mesh.update()
obj = bpy.data.objects.new(key, mesh)
bpy.context.collection.objects.link(obj)
edge = obj.modifiers.new("Edge highlight", "BEVEL")
edge.width, edge.segments = 0.04, 2
```

For batches, keep inputs, seed, Blender version and output names in a build log. Prefer data API calls. Before an operator, check mode, view layer, active object and selection. Count loop triangles on the evaluated mesh after modifiers and release temporary meshes with to_mesh_clear().

## Surface and deformation checks

- Cut the plinth at the bottom perimeter, top perimeter and one vertical seam. Match checker size across islands, pad for mipmaps and check the smallest LOD. Bake base color separately from light and shadow. Treat roughness, metalness and normals as data maps. Inspect tangent direction under a moving light.
- For a moving asset, test bind pose, maximum bend and twist. Inspect stray weights on rigid accessories. Keep bone names and joint hierarchy stable across variants. Test each simplified mesh independently.

## Export decision

1. Export a known-height block with asymmetric front and right markers first. Record source height, expected studs and observed studs. Correct one stage by expected / observed and reimport. Never compensate in both exporter and importer.
2. For FBX limit selection to intended mesh and rig, disable extra leaf bones when unnecessary and bake only required motion. For GLB use glTF binary, verify image inclusion, skin export and selected clips. Check installed [export operator options](https://docs.blender.org/api/current/bpy.ops.export_scene.html) before scripting them.
3. Reopen the export in a clean scene, then check the [Studio importer](https://create.roblox.com/docs/art/modeling/3d-importer) preview for warnings and hierarchy. Compare a known pose, ground contact and attachment orientation after import. If a material is missing, inspect image packaging and map assignments before changing UVs. Record which format and LOD actually passed.

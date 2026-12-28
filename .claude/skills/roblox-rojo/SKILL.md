---
name: roblox-rojo
description: "Use for Rojo project mappings, missing instances, source synchronization and reproducible place or model builds."
---

# Rojo

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Find the active project JSON and trace each affected $path relative to that file. Record Studio-owned siblings and save a copy of unsynchronized work.
2. Map .server.lua to Script, .client.lua to LocalScript and plain .lua to ModuleScript. Check init files that turn a directory into a script. Resolve duplicate names before connecting.
3. Build to a temporary .rbxlx for a place or .rbxmx for a model with rojo build project.project.json -o preview.rbxmx adjusted to the real project. Run rojo serve with the same project and inspect pending changes in a disposable copy.

## Pitfalls

Do not sync unexpected deletions. Keep art outside managed paths or deliberately configure $ignoreUnknownInstances on the appropriate node. Avoid editing managed source simultaneously in Studio.

## Acceptance

Compare paths, classes and source in the built tree. Change one fixture, confirm only its intended instance updates, then revert and verify unmanaged siblings survive reconnect.

[Official reference](https://rojo.space/docs/v7/project-format/)

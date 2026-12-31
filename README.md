# Odyssey DevTools

**Roblox engineering workflows, independent Luau modules and a read-only Studio audit plugin.**

Odyssey DevTools includes three independent components. The v0.5.1 candidate fixes report scrolling and resizing in the Studio plugin. [Studio results and limitations](docs/STUDIO_TEST.md) cover the tested Windows build.

| Component | What you get | Start here |
| --- | --- | --- |
| 35 agent skills | Task-specific instructions for Codex and Claude Code | [Catalog](docs/SKILLS.md) |
| 8 Luau modules | Pure gameplay rules, scheduling, profiling summaries and cleanup | [Module APIs](modules/README.md) |
| Studio plugin | A local inventory and review hints for a place or selection | [Plugin installation](#install-in-roblox-studio) |

## Quick start

Download the [stable v0.5.0 archive](https://github.com/ElectroRz/odyssey-devtools/releases/tag/v0.5.0). Extract the archive and open Windows PowerShell 5.1 or PowerShell 7 in its root. Replace the example path with an existing project. These commands install only the performance skill for both clients.

```powershell
$project = "C:\Projects\MyGame"
./scripts/install.ps1 -Project $project -Skill roblox-performance -WhatIf
./scripts/install.ps1 -Project $project -Skill roblox-performance
./scripts/install.ps1 -Project $project -Skill roblox-performance -Verify
```

## Install the skills

Omit `-Skill` to select the whole library. Start a new agent session in the destination. Existing edits or incomplete skill folders stop installation. Review [installation, upgrade and path safety](docs/INSTALL.md) before changing an existing setup. The installer never imports modules or a plugin into a game.

## Three practical examples

1. **Investigate frame drops.** Ask your agent to use roblox-performance to compare a fixed traversal and combat route before and after reducing decorative layers. Start with the [measurement worksheet](.agents/skills/roblox-performance/references/diagnosis.md) and report unavailable device data.
2. **Diagnose a late enemy reaction.** Run `lune run examples/advanced.luau` for a deterministic scheduling and visibility example. Use the [perception timeline](.agents/skills/roblox-enemy-ai/references/perception.md) to distinguish late sampling from blocked sight and slow movement.
3. **Review a Studio scene.** In a blank test place, scan a selection, inspect the reported paths and repeat after a manual change. Follow the [smoke test](docs/STUDIO_TEST.md).

See the [engineering priorities](docs/ENGINEERING.md), [synthetic compatibility fixtures](tests/fixtures/README.md) and [benchmark protocol](benchmarks/). No performance gain or device certification is claimed.

## Studio audit plugin

- **Project inspection:** count instances and scripts, including disabled scripts; flag ambiguous sibling names.
- **Performance review:** count parts and emitters, and highlight unanchored Workspace parts and enabled particle emitters above a review threshold.
- **Asset inventory:** count supported asset-bearing objects and distinct nonempty asset-reference strings.
- **Scoped audits:** scan common authoring services or the current Explorer selection; overlapping selected roots are deduplicated.
- **Audit report:** view rule counts, findings, object paths, and class counts inside a dockable Studio widget. Print the report to Studio Output to copy or share it.

All findings are review hints, not automatically confirmed bugs. The plugin does not benchmark FPS, measure memory, analyze script contents, request external services, or modify your place.

## Install in Roblox Studio

1. Download [dist/OdysseyDevTools.rbxmx](dist/OdysseyDevTools.rbxmx) from this repository (use GitHub's **Download raw file** option), or build it yourself below.
2. Open Roblox Studio in a blank test place. In the Plugins tab, open the local **Plugins Folder** (the menu location can vary with Studio's UI).
3. Copy `OdysseyDevTools.rbxmx` into that folder, then restart Studio.
4. In the **Plugins** tab, locate the **Odyssey DevTools** toolbar and click **DevTools**.
5. Click **Scan project**. Alternatively, select a model in Explorer and click **Scan selection**.
6. Scroll over the report to reach **INSTANCE CLASSES** and the footer. Resize the panel to rewrap long lines. Each completed scan starts at the top.
7. Click **Print** to copy the report from Studio Output. Review object paths before sharing.

Remove the local plugin by closing Studio, deleting its file from the local Plugins folder, and restarting Studio.

Reference: [Roblox Studio plugins](https://create.roblox.com/docs/studio/plugins), [Studio widgets](https://create.roblox.com/docs/studio/build-studio-widgets).

## Build from source

The repository includes complete source and a dependency-free Python 3 packager.

```sh
python scripts/build.py
```

The generated model is written to `dist/OdysseyDevTools.rbxmx`. A Rojo project is included as an alternative:

```sh
rojo build default.project.json -o OdysseyDevTools.rbxmx
```

The checked-in distribution is generated using the Python builder.

## Automated tests

Check the skill library with Python 3.10+ and run the installer tests with PowerShell 7 or Windows PowerShell 5.1 (replace `pwsh` with `powershell.exe`). The standalone examples use Lune 0.11.2 in CI.

```sh
python scripts/skills.py
python tests/test_skills.py
pwsh -NoProfile -File tests/install.ps1
lune run examples/spec.luau
lune run examples/combat.luau
lune run examples/foundations.luau
lune run tests/foundations.luau
lune run examples/advanced.luau
lune run tests/advanced.luau
lune run tests/recovery.luau
python tests/test_contracts.py
```

The audit core and mocked Studio adapter use the shared Lua/Luau language subset. Run with a standard Lua 5.3 or 5.4 interpreter:

```sh
lua tests/test_audit.lua
python scripts/build.py
python tests/test_build.py
```

Alternatively, use `texlua tests/test_audit.lua` if TeX Lua is available. The packaging test verifies deterministic XML and that every embedded script matches the repository source. See the [manual checklist and live results](docs/STUDIO_TEST.md) for widget behavior.

## Audit semantics

| Rule | Meaning |
| --- | --- |
| DISABLED_SCRIPT | A BaseScript has its Disabled property set. It may be intentional. |
| DUPLICATE_SIBLING_NAME | Two or more scanned instances under the same parent share a name. The report counts the group once. |
| UNANCHORED_PART | A scanned BasePart inside Workspace is unanchored. This may be required by gameplay. |
| HIGH_EMITTER_RATE | An enabled ParticleEmitter has Rate greater than 100/s. This is a review threshold, not a performance limit. |

Project scope includes Workspace, ReplicatedStorage, ReplicatedFirst, ServerScriptService, ServerStorage, StarterGui, StarterPack, StarterPlayer, Lighting, and SoundService, plus each service's descendants. It does not scan every DataModel service. Selection scans include the selected roots and their descendants.

The default scan is capped at 75,000 instances; a capped scan is labeled partial. The report shows up to 150 individual findings and keeps aggregate counts for all observed items. The scan yields every 400 instances; edits made while it runs can affect results. Asset references are counted as exact nonempty strings, not validated or canonicalized asset IDs. The asset inventory covers common mesh, texture, image, animation, sound, video, particle, beam, trail, and surface appearance properties.

## Project structure

```text
src/
  Main.server.lua    Studio toolbar, widget, and scan controls
  AuditCore.lua      Engine-independent audit rules and report formatting
  StudioAdapter.lua Roblox instance traversal and property mapping
scripts/build.py     Deterministic Roblox XML packaging
tests/              Automated core, adapter and packaging tests
dist/               Installable preview plugin model
docs/               Studio verification checklist
.github/workflows/  Continuous integration
```

## Contributing

Bug reports, documentation improvements, new low-noise rules and test cases are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

This is a new project from Odyssey Studios Official. It is not affiliated with Roblox Corporation and does not include private game code.

Released under the [MIT License](LICENSE).

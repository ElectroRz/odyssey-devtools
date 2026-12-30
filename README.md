# Odyssey DevTools

**Roblox development skills for Codex and Claude Code, alongside a read-only Studio audit plugin.**

The **v0.4.0 candidate** includes [32 specialized skills](docs/SKILLS.md) for art production, engineering and game operations. Use the library independently of the unchanged v0.1.0 plugin. Live Studio verification remains [open](docs/STUDIO_TEST.md).

## Development domains

- **RPGs and simulators** — [Five workflows](docs/SKILLS.md#rpg-and-simulator-progression) cover expansion, dungeon runs, enemy behavior, daily claims and training.
- **Gameplay engineering** — [StateMachine, TargetSelector and LootRoller](modules/README.md) are standalone Luau modules. Try the [synthetic run](examples/foundations.luau) in Lune. The installer copies skills only.
- **Release engineering** — [Compatibility fixtures](tests/fixtures/README.md) exercise mixed-version saves and packaged configuration checks.
- **Studio tooling** — [Audit a project or selection](#studio-audit-plugin) with the original read-only plugin.

## Install the skills

From Windows PowerShell 5.1 or PowerShell 7 in this checkout, preview installation into an existing game repository. Remove `-WhatIf` to apply. Preview checks both client paths and existing files. Read the [path and cloud storage limitations](docs/INSTALL.md#compatibility-and-safety) before using a synced folder.

```powershell
./scripts/install.ps1 -Project "C:\Projects\MyGame" -WhatIf
```

See the [installation guide](docs/INSTALL.md) for global setup, conflicts and updates. Try asking your agent to use roblox-testing to add a regression case for a repeated checkpoint. Start with the [working example](examples/).

The [benchmark protocol](benchmarks/) describes how to compare agents with and without skills. No performance gains are claimed.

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
6. Click **Print** to send the current report to the Studio Output window.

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

Check the skill library with Python 3.10+ and run the installer tests with PowerShell 7 or Windows PowerShell 5.1 (replace `pwsh` with `powershell.exe`). The standalone example uses Lune.

```sh
python scripts/skills.py
python tests/test_skills.py
pwsh -NoProfile -File tests/install.ps1
lune run examples/spec.luau
lune run examples/combat.luau
lune run examples/foundations.luau
lune run tests/foundations.luau
python tests/test_contracts.py
```

The audit core and mocked Studio adapter use the shared Lua/Luau language subset. Run with a standard Lua 5.3 or 5.4 interpreter:

```sh
lua tests/test_audit.lua
python scripts/build.py
python tests/test_build.py
```

Alternatively, use `texlua tests/test_audit.lua` if TeX Lua is available. The packaging test verifies deterministic XML and that every embedded script matches the repository source. Tests do not replace a live Studio integration test. The [manual checklist](docs/STUDIO_TEST.md) covers that remaining step.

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

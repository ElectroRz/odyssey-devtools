# Roadmap

## Measurement and field work

- Run paired hardware trials with the [profiling worksheet](.agents/skills/roblox-performance/references/diagnosis.md) and publish only consented, sanitized data.
- Compare room teardown and reconnect behavior across [deployment options](.agents/skills/roblox-multi-place/references/topology.md) in authorized staging environments.
- Review the [cinematic proposal](docs/CINEMATICS.md) before prototyping. Measure a minimal cue first and defer an aura controller until design and device evidence exist.

## Reusable gameplay modules

- Evaluate a clock-injected cooldown helper with explicit pause and restart semantics.
- Prototype a reward ledger adapter against duplicate deliveries and ambiguous writes before considering persistence integration.
- Evaluate an encounter participation tracker only after defining disconnect, reconnect and contribution fixtures. Keep it independent of damage and payout rules.

## Compatibility and tooling

- Evaluate opt-in upgrades using a trusted prior manifest, per-file digests, a dry-run diff and recoverable backups. Keep modified and unknown files untouched.
- Test imported ModuleScripts and route contracts in disposable places, then record client and server results independently.

- Validate the Blender export guide with calibrated FBX and GLB fixtures and compare Studio captures on real devices.
- Review read-only MeshPart, animation and active effect inventories. Require synthetic fixtures and measured false positives before flagging collision or performance issues.

- Verify plugin installation, docking, selection scans and removal in a blank Studio place. Record the Studio build and checklist results.
- Exercise discovery and task selection in both agent clients using clean project and user profiles.
- Run the paired benchmark on pinned client versions. Publish redacted inputs, raw scores and limitations before drawing conclusions.
- Evaluate additional audit rules only with reproducible fixtures and documented false positives.

These are proposed milestones without release dates.

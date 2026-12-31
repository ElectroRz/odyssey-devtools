# Changelog

## 0.5.1 — Studio Reliability & Usability (candidate)

- Fixed clipped audit reports by measuring wrapped text at the available width and reserving space for the scrollbar. Use Print to copy text from Output.
- Verified project and selection scrolling, resizing, reopening and printed class counts in [Studio on Windows](docs/STUDIO_TEST.md). The asset type warning also occurred without Odyssey installed. Its source remains unresolved.
- Rebuilt the local plugin package. Audit rules, module APIs, all eight modules and all 35 skills remain unchanged.

## 0.5.0 — Advanced Game Engineering

- Added streaming, multi-place and checkpoint workflows and expanded eight existing skills. All earlier skill names and module APIs remain available.
- Added performance and distance budgets, perception checks, token buckets and resource cleanup. Added deterministic examples and simulated recovery tests.
- Documented profiling trials, deployment choices, review templates and a provisional cinematic design. The original Studio plugin is unchanged.

## 0.4.0 — Engineering & RPG Foundations

- Added five RPG and simulator workflows with optional guides. Updated 21 existing skills and kept all previous names.
- Added independent Luau modules for transitions, target scoring and weighted loot, with deterministic tests.
- Added read-only installation verification, synthetic compatibility and artifact checks, and Windows installer coverage in CI. Updated checkout to v6.
- Preserved the Studio plugin and MIT license.

## 0.3.1 — Compatibility & Reliability

- Support Windows PowerShell 5.1 alongside PowerShell 7. Check project ancestors and selected paths during preview and installation.
- Distinguish Windows Cloud Files markers from redirects. Real OneDrive synchronization remains unverified.
- Ignore only LF versus CRLF differences when comparing installed text. Recheck the source digest before writing.
- Apply project instructions in all 27 workflows. Expand UI, persistence, VFX, profiling, testing, device coverage and Studio MCP guidance.

## 0.3.0 — Creative & Engineering Expansion

- Added twelve [workflows](docs/SKILLS.md) and optional guides for modeling, visual reviews and effect pools.
- Separated animation from effect design and economy tuning from purchase fulfillment.
- Introduced a versioned manifest, selective installation, rollback and reference checks.
- Added synthetic combat and art tasks. The audit plugin is unchanged.

## 0.2.0 — Open Source Genesis

- Added 15 Roblox workflows for Codex and Claude Code with deterministic mirror checks.
- Added a conflict-aware PowerShell installer, installation tests and CI checks.
- Added checkpoint examples, a paired benchmark protocol and community guidelines.
- Retained the v0.1.0 audit plugin and MIT license. Live Studio verification remains open.

## 0.1.0 — initial preview

- Dockable project and selection audit widget.
- Read-only instance inventory, script checks, duplicate sibling name checks and performance review hints.
- Asset-reference counts, text report, Studio Output printing.
- Configurable core limits, scoped scan caps, and bounded finding details.
- Deterministic XML plugin build, optional Rojo project, automated tests, and Studio smoke-test instructions.

Live Studio smoke test remains outstanding.

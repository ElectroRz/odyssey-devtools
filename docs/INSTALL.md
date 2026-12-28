# Install agent skills

Use Git and PowerShell 7+. Start in the [cloned release](../README.md#install-the-skills). Choose an existing project directory. A preview makes no changes.

```powershell
./scripts/install.ps1 -Project "C:\Projects\MyGame" -WhatIf
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Agent Codex
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Agent Claude
```

Omit -Agent for both. Omitting -Project targets the current directory. For personal use across projects run `./scripts/install.ps1 -Global`. Global targets the current user's home. It accepts the same -Agent options.

| Client | Directory relative to project or home |
| --- | --- |
| [Codex](https://developers.openai.com/codex/skills/) | .agents/skills/ |
| [Claude Code](https://code.claude.com/docs/en/skills) | .claude/skills/ |

Only skill files are copied. Project instructions, Roblox Studio, MCP and Rojo are separate. Start a new client session in the destination, check that roblox-testing appears and request a test plan for the checkpoint example. If missing, check the selected root, client settings and skill discovery support.

Identical files are skipped. A differing file or existing incomplete skill folder stops preflight. To upgrade, compare against the old tag, back up custom content and move conflicting folders outside discovery paths before retrying. If interrupted during copying, inspect partial folders and rerun. To uninstall, remove only the installed roblox-* folders listed in the README after checking for local edits. Leave shared parent directories intact.

For the independent Studio plugin see [installation and removal](../README.md#install-in-roblox-studio).

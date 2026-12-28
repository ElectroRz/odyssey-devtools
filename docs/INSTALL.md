# Install agent skills

Use PowerShell 7+ at the root of a trusted checkout containing skills.json. The public v0.2.0 tag contains the previous library. Use the candidate checkout for the expanded catalog. Choose an existing project directory. A preview makes no changes.

```powershell
./scripts/install.ps1 -Project "C:\Projects\MyGame" -WhatIf
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Agent Codex
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Agent Claude
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Skill roblox-blender,roblox-art-direction
```

Omit -Agent for both. Omitting -Project targets the current directory. For personal use across projects run `./scripts/install.ps1 -Global`. Global targets the current user's home. It accepts the same -Agent options.

| Client | Directory relative to project or home |
| --- | --- |
| [Codex](https://developers.openai.com/codex/skills/) | .agents/skills/ |
| [Claude Code](https://code.claude.com/docs/en/skills) | .claude/skills/ |

Choose one command. Without -Skill the entire [catalog](SKILLS.md) is selected. Supply exact names as a PowerShell array for a subset. Only selected skill files and their bundled references are copied. Project instructions, Blender, Roblox Studio, MCP and Rojo are separate. Start a new client session and check for a selected skill. If missing, check the selected root, client settings and skill discovery support.

The installer rejects linked skill paths and checks all selected files before copying. On a write error it attempts to remove newly created files and empty directories in reverse order. Review warnings after an interruption. Avoid concurrent changes during installation. Rollback cannot cover process termination.

Identical files are skipped. A differing file or existing incomplete skill folder stops preflight. To upgrade, compare against the old tag, back up custom content and move conflicting folders outside discovery paths before retrying. If interrupted during copying, inspect partial folders and rerun. To uninstall, remove only the installed roblox-* folders listed in the catalog after checking for local edits. Leave shared parent directories intact.

For the independent Studio plugin see [installation and removal](../README.md#install-in-roblox-studio).

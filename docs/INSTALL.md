# Install agent skills

Start Windows PowerShell 5.1 or PowerShell 7 at the root of a trusted checkout containing skills.json. These instructions cover the v0.5.0 review branch. For released builds use the documentation bundled with the [stable download](https://github.com/ElectroRz/odyssey-devtools/releases/latest). Choose an existing project directory. Run the preview first, then remove -WhatIf or choose a narrower selection.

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

## Verify or upgrade

Run the same selection with `-Verify` to compare installed files against the checkout without writing.

```powershell
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Verify
./scripts/install.ps1 -Project "C:\Projects\MyGame" -Agent Codex -Skill roblox-enemy-ai -Verify
```

Missing files, mismatches and unsafe paths fail verification. Success reports the manifest version matched by the selected content. It does not prove which version was originally installed, client discovery or the absence of extra files. Use the old checkout to verify a prior installation. All 32 previous names are retained. To add only new workflows, select their names from the catalog.

The manifest lists expected paths and a version, without trusted per-file hashes for earlier installations. Version alone cannot distinguish an old file from a user edit. Automatic replacement and pruning are therefore disabled. Stage upgrades in a separate empty project and compare versions before moving any conflicting folder aside.

## Compatibility and safety

Preview runs the same source, path and conflict checks as installation without creating destination files or directories. It cannot guarantee write access, free space or that paths will remain unchanged. A source SHA-256 digest is checked again before copying. This detects changes during installation and does not authenticate the checkout.

Use local filesystem paths. The installer rejects symbolic links, junctions and unknown reparse points along the inspected paths. On Windows it reads the [reparse tag](https://learn.microsoft.com/windows/win32/fileio/reparse-point-tags) and accepts only the [Cloud Files tag family](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-fscc/c8e77b37-3909-4fe6-a4ea-2b9d423b1ee4) for reparse points. If tag inspection is unavailable or blocked, use an ordinary local folder. Local installation and reinstallation were exercised in a OneDrive directory with synchronization inactive on v0.3.1. Online synchronization and cloud-only files remain unverified. Make synced files available locally before preview because reading placeholders can trigger downloads.

The installer compares existing Markdown as strict UTF-8, treating LF and CRLF as equivalent. Changes to case, spaces, a byte order mark or a final newline still conflict. Existing line endings are preserved. Repository validation still requires canonical LF skill sources and byte-identical mirrors.

On a write error the installer attempts to remove newly created files and empty directories in reverse order. Review warnings after an interruption. Avoid concurrent changes during installation. Rollback cannot cover process termination.

Identical files are skipped. A differing file or existing incomplete skill folder stops preflight. To upgrade, compare against the old tag, back up custom content and move conflicting folders outside discovery paths before retrying. If interrupted during copying, inspect partial folders and rerun. To uninstall, remove only the installed roblox-* folders listed in the catalog after checking for local edits. Leave shared parent directories intact.

For the independent Studio plugin see [installation and removal](../README.md#install-in-roblox-studio).

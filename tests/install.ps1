#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot '../scripts/install.ps1'
$work = [IO.Directory]::CreateTempSubdirectory('odyssey-').FullName
function Assert-Install([bool]$Condition, [string]$Label) {
    if (!$Condition) { throw "FAIL $Label" }
    "PASS $Label"
}
try {
    $file = "$work/.claude/skills/roblox-testing/SKILL.md"
    [void][IO.Directory]::CreateDirectory((Split-Path $file))
    Set-Content -LiteralPath $file -Value 'custom'
    $conflict = $false
    try { & $installer -Project $work | Out-Null }
    catch { if ($_.Exception.Message -notlike 'Conflict:*') { throw }; $conflict = $true }
    Assert-Install ($conflict -and (Get-Content $file) -eq 'custom' -and !(Test-Path "$work/.agents")) 'conflict preflight'
    Rename-Item -LiteralPath (Split-Path $file) -NewName custom
    & $installer -Project $work -WhatIf | Out-Null
    Assert-Install (!(Test-Path "$work/.agents")) 'preview'
    & $installer -Project $work -Agent Codex | Out-Null
    Assert-Install (!(Test-Path $file) -and (Test-Path "$work/.agents/skills/roblox-testing/SKILL.md")) 'Codex only'
    & $installer -Project $work | Out-Null
    $installed = @(Get-ChildItem -Force -Recurse $work -Filter SKILL.md)
    Assert-Install ($installed.Count -eq 31 -and (Get-Content "$work/.claude/skills/custom/SKILL.md") -eq 'custom') 'both and unrelated skill'
    foreach ($item in $installed) {
        if ($item.Directory.Name -eq 'custom') { continue }
        $original = Join-Path $PSScriptRoot "../.agents/skills/$($item.Directory.Name)/SKILL.md"
        if ((Get-FileHash $original).Hash -ne (Get-FileHash $item.FullName).Hash) { throw 'Content mismatch' }
    }
    Assert-Install (@(& $installer -Project $work).Count -eq 0) 'idempotence and content'
    # Shadow HOME only in this test scope. Never install into the real profile.
    Set-Variable -Name HOME -Scope Local -Force -Value "$work/profile"
    [void][IO.Directory]::CreateDirectory($HOME)
    if ($HOME -ne "$work/profile") { throw 'Profile isolation failed' }
    & $installer -Global -Agent Claude | Out-Null
    Assert-Install ((Test-Path "$HOME/.claude/skills/roblox-data/SKILL.md") -and !(Test-Path "$HOME/.agents")) 'global Claude in temporary home'
} finally {
    if ((Split-Path $work -Leaf) -like 'odyssey-*' -and
        [IO.Path]::GetFullPath((Split-Path $work)) -eq [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetTempPath())) {
        Remove-Item -LiteralPath $work -Force -Recurse
    }
}

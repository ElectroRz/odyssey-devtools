#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot '../scripts/install.ps1'
$library = (Get-Content "$PSScriptRoot/../skills.json" -Raw | ConvertFrom-Json -AsHashtable).skills
$expected = ($library.Values | ForEach-Object { $_.Count } | Measure-Object -Sum).Sum
$work = [IO.Directory]::CreateTempSubdirectory('odyssey-').FullName
function Assert-Install([bool]$Condition, [string]$Label) {
    if (!$Condition) { throw "FAIL $Label" }
    "PASS $Label"
}
try {
    $invalid = $false
    try { & $installer -Project $work -Skill '../invalid' }
    catch { $invalid = $_.Exception.Message -like 'Unknown skill:*' }
    Assert-Install ($invalid -and !(Test-Path "$work/.agents")) 'reject unknown selection'
    # Simulate an exception after a file was created, without changing user permissions.
    $failed = & {
        function Write-Output { throw 'Simulated output failure' }
        try { & $installer -Project $work -Skill roblox-blender }
        catch { if ($_.Exception.Message -ne 'Simulated output failure') { throw }; return $true }
    }
    Assert-Install ($failed -and !(Test-Path "$work/.agents")) 'rollback after write failure'
    & $installer -Project $work -Skill roblox-blender,roblox-vfx -Agent Codex | Out-Null
    Assert-Install ((Test-Path "$work/.agents/skills/roblox-blender/references/pipeline.md") -and
        (Test-Path "$work/.agents/skills/roblox-vfx/references/pooling.md") -and
        !(Test-Path "$work/.agents/skills/roblox-data")) 'selection with references'
    $ref = "$work/.agents/skills/roblox-blender/references/pipeline.md"
    $backup = [IO.File]::ReadAllBytes($ref)
    Set-Content -LiteralPath $ref -Value 'local'
    $blocked = $false
    try { & $installer -Project $work -Skill roblox-blender | Out-Null }
    catch { $blocked = $_.Exception.Message -like 'Conflict:*' }
    Assert-Install ($blocked -and (Get-Content $ref) -eq 'local' -and !(Test-Path "$work/.claude")) 'reference conflict'
    [IO.File]::WriteAllBytes($ref, $backup)
    $file = "$work/.claude/skills/roblox-testing/SKILL.md"
    [void][IO.Directory]::CreateDirectory((Split-Path $file))
    Set-Content -LiteralPath $file -Value 'custom'
    $conflict = $false
    try { & $installer -Project $work | Out-Null }
    catch { if ($_.Exception.Message -notlike 'Conflict:*') { throw }; $conflict = $true }
    Assert-Install ($conflict -and (Get-Content $file) -eq 'custom' -and !(Test-Path "$work/.agents/skills/roblox-data")) 'conflict preflight'
    Rename-Item -LiteralPath (Split-Path $file) -NewName custom
    & $installer -Project $work -Skill roblox-data -WhatIf | Out-Null
    Assert-Install (!(Test-Path "$work/.agents/skills/roblox-data")) 'preview'
    & $installer -Project $work -Agent Codex | Out-Null
    Assert-Install (!(Test-Path $file) -and (Test-Path "$work/.agents/skills/roblox-testing/SKILL.md")) 'Codex only'
    & $installer -Project $work | Out-Null
    $installed = @(Get-ChildItem -Force -Recurse $work -File)
    Assert-Install ($installed.Count -eq (2 * $expected + 1) -and (Get-Content "$work/.claude/skills/custom/SKILL.md") -eq 'custom') 'both and unrelated skill'
    foreach ($item in $installed) {
        if ($item.Directory.Name -eq 'custom') { continue }
        $relative = [IO.Path]::GetRelativePath($work, $item.FullName).Substring(8)
        $original = Join-Path $PSScriptRoot "../.agents/$relative"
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

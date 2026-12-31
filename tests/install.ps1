#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot '../scripts/install.ps1'
$library = (Get-Content "$PSScriptRoot/../skills.json" -Raw | ConvertFrom-Json).skills
$expected = ($library.PSObject.Properties | ForEach-Object { $_.Value.Count } | Measure-Object -Sum).Sum
$temp = [IO.Path]::GetTempPath().TrimEnd([IO.Path]::DirectorySeparatorChar)
$work = Join-Path $temp ('odyssey-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($work)
function Assert-Install([bool]$Condition, [string]$Label) {
    if (!$Condition) { throw "FAIL $Label" }
    "PASS $Label"
}
function Assert-Conflict([string]$Folder, [string]$Label) {
    foreach ($preview in $true, $false) {
        $blocked = $false
        try { & $installer -Project $Folder -Skill roblox-blender -WhatIf:$preview | Out-Null }
        catch { if ($_.Exception.Message -notlike 'Conflict:*') { throw }; $blocked = $true }
        Assert-Install $blocked "$Label (preview=$preview)"
    }
}
try {
    & {
        . $installer -Project $work -Agent Codex -Skill roblox-data -WhatIf
        foreach ($hex in '9000001A','9000101A','9000F01A','A0000003','A000000C','9000001B','00000000') {
            $expectedCloud = $hex -in '9000001A','9000101A','9000F01A'
            Assert-Install ((Test-CloudTag ([Convert]::ToUInt32($hex,16))) -eq $expectedCloud) "synthetic tag $hex"
        }
    }
    Assert-Install (@(Get-ChildItem -Force $work).Count -eq 0) 'preview keeps empty root'
    $linked = Join-Path $work '.claude'
    $targetDir = Join-Path $work 'outside'
    [void][IO.Directory]::CreateDirectory("$targetDir/nested")
    $kind = if ([IO.Path]::DirectorySeparatorChar -eq '\') { 'Junction' } else { 'SymbolicLink' }
    [void](New-Item -ItemType $kind -Path $linked -Target $targetDir)
    try {
        Assert-Conflict $work 'linked second client'
        Assert-Conflict "$linked/nested" 'linked project ancestor'
        Assert-Install (!(Test-Path "$work/.agents") -and !(Test-Path "$targetDir/skills")) 'no writes through links'
    } finally {
        if ([IO.File]::GetAttributes($linked) -band [IO.FileAttributes]::ReparsePoint) {
            [IO.Directory]::Delete($linked, $false)
        }
    }
    [IO.File]::WriteAllText($linked, 'keep')
    Assert-Conflict $work 'non-directory client path'
    Assert-Install ([IO.File]::ReadAllText($linked) -eq 'keep') 'wrong type preserved'
    [IO.File]::Delete($linked)
    $missing = $false
    try { & $installer -Project $work -Skill roblox-dungeon-runs -Verify }
    catch { $missing = $_.Exception.Message -like 'Missing installation file:*' }
    Assert-Install ($missing -and !(Test-Path "$work/.agents")) 'verify missing selection without writing'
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
    # Mutate only a disposable source after the first file has been installed.
    $fixture = Join-Path $work 'fixture'
    $skillDir = Join-Path $fixture '.agents/skills/roblox-data'
    [void][IO.Directory]::CreateDirectory($skillDir)
    [void][IO.Directory]::CreateDirectory("$fixture/scripts")
    Copy-Item -LiteralPath $installer -Destination "$fixture/scripts/install.ps1"
    [IO.File]::WriteAllText("$fixture/skills.json", '{"version":"0.3.1","skills":{"roblox-data":["SKILL.md"]}}')
    [IO.File]::WriteAllText("$skillDir/SKILL.md", 'original')
    $changed = & {
        function Write-Output { [IO.File]::WriteAllText("$skillDir/SKILL.md", 'changed') }
        try { & "$fixture/scripts/install.ps1" -Project $work }
        catch { if ($_.Exception.Message -notlike 'Source changed:*') { throw }; return $true }
    }
    Assert-Install ($changed -and !(Test-Path "$work/.agents") -and !(Test-Path "$work/.claude")) 'source integrity and rollback'
    & $installer -Project $work -Skill roblox-blender,roblox-vfx -Agent Codex | Out-Null
    Assert-Install ((Test-Path "$work/.agents/skills/roblox-blender/references/pipeline.md") -and
        (Test-Path "$work/.agents/skills/roblox-vfx/references/pooling.md") -and
        !(Test-Path "$work/.agents/skills/roblox-data")) 'selection with references'
    $ref = "$work/.agents/skills/roblox-blender/references/pipeline.md"
    $backup = [IO.File]::ReadAllBytes($ref)
    Set-Content -LiteralPath $ref -Value 'local'
    Assert-Conflict $work 'reference conflict'
    $mismatch = $false
    try { & $installer -Project $work -Agent Codex -Skill roblox-blender -Verify }
    catch { $mismatch = $_.Exception.Message -like 'Conflict:*' }
    Assert-Install ($mismatch -and (Get-Content $ref) -eq 'local') 'verify preserves edited reference'
    Assert-Install ((Get-Content $ref) -eq 'local' -and !(Test-Path "$work/.claude")) 'reference preserved'
    $lf = [Text.Encoding]::UTF8.GetString($backup).Replace([Environment]::NewLine, [string][char]10)
    $crlf = $lf.Replace([string][char]10, [string][char]13 + [char]10)
    [IO.File]::WriteAllText($ref, $crlf)
    $before = (Get-FileHash $ref).Hash
    foreach ($preview in $true, $false) {
        $out = @(& $installer -Project $work -Agent Codex -Skill roblox-blender -WhatIf:$preview)
        Assert-Install (!$out.Count -and (Get-FileHash $ref).Hash -eq $before) "preserve CRLF (preview=$preview)"
    }
    [IO.File]::WriteAllText($ref, $crlf + ' ')
    Assert-Conflict $work 'CRLF with extra whitespace'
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
    $installed = @(Get-ChildItem -Force -Recurse -LiteralPath "$work/.agents","$work/.claude" -File)
    Assert-Install ($installed.Count -eq (2 * $expected + 1) -and (Get-Content "$work/.claude/skills/custom/SKILL.md") -eq 'custom') 'both and unrelated skill'
    foreach ($item in $installed) {
        if ($item.Directory.Name -eq 'custom') { continue }
        $relative = $item.FullName.Substring($work.Length + 1).Substring(8)
        $original = Join-Path $PSScriptRoot "../.agents/$relative"
        if ((Get-FileHash $original).Hash -ne (Get-FileHash $item.FullName).Hash) { throw 'Content mismatch' }
    }
    Assert-Install (@(& $installer -Project $work).Count -eq 0) 'idempotence and content'
    function Get-InstallSnapshot {
        Get-ChildItem -LiteralPath "$work/.agents","$work/.claude" -Recurse -Force -File |
            Sort-Object FullName | ForEach-Object {
                "$($_.FullName)|$($_.LastWriteTimeUtc.Ticks)|$((Get-FileHash -LiteralPath $_.FullName).Hash)"
            }
    }
    $beforeVerify = @(Get-InstallSnapshot)
    $verified = & $installer -Project $work -Verify
    Assert-Install ($verified -like "PASS $(2 * $expected) files match*") 'verify both clients'
    $selected = & $installer -Project $work -Agent Claude -Skill roblox-enemy-ai -Verify
    $selectionCount = $library.'roblox-enemy-ai'.Count
    Assert-Install ($selected -like "PASS $selectionCount files match*") 'verify selected skill with reference'
    Assert-Install (!(Compare-Object $beforeVerify @(Get-InstallSnapshot))) 'verify leaves files and timestamps unchanged'
    $guide = "$work/.claude/skills/roblox-enemy-ai/references/probes.md"
    $savedGuide = Join-Path $work 'held-guide.md'
    Move-Item -LiteralPath $guide -Destination $savedGuide
    try {
        $partial = @(Get-InstallSnapshot)
        $incomplete = $false
        try { & $installer -Project $work -Agent Claude -Skill roblox-enemy-ai -Verify }
        catch { $incomplete = $_.Exception.Message -like 'Conflict:*' }
        Assert-Install ($incomplete -and !(Test-Path -LiteralPath $guide) -and
            !(Compare-Object $partial @(Get-InstallSnapshot))) 'verify rejects incomplete install without repair'
    } finally {
        Move-Item -LiteralPath $savedGuide -Destination $guide
    }
    # Shadow HOME only in this test scope. Never install into the real profile.
    Set-Variable -Name HOME -Scope Local -Force -Value "$work/profile"
    [void][IO.Directory]::CreateDirectory($HOME)
    if ($HOME -ne "$work/profile") { throw 'Profile isolation failed' }
    & $installer -Global -Agent Claude | Out-Null
    Assert-Install ((Test-Path "$HOME/.claude/skills/roblox-data/SKILL.md") -and !(Test-Path "$HOME/.agents")) 'global Claude in temporary home'
} finally {
    if ((Split-Path $work -Leaf) -like 'odyssey-*' -and
        [IO.Path]::GetFullPath((Split-Path $work)) -eq $temp) {
        Remove-Item -LiteralPath $work -Force -Recurse
    }
}

#requires -Version 7.0
[CmdletBinding(DefaultParameterSetName='Project', SupportsShouldProcess)]
param(
    [Parameter(ParameterSetName='Project')]
    [string]$Project = $PWD.Path,
    [Parameter(Mandatory, ParameterSetName='Global')]
    [switch]$Global,
    [ValidateSet('Both','Codex','Claude')]
    [string]$Agent = 'Both',
    [ValidateNotNullOrEmpty()]
    [string[]]$Skill
)
$ErrorActionPreference = 'Stop'
$root = if ($Global) { $HOME } else { (Resolve-Path -LiteralPath $Project).ProviderPath }
if (!(Test-Path -LiteralPath $root -PathType Container)) { throw "Invalid directory: $root" }
$source = Join-Path $PSScriptRoot '../.agents/skills'
$manifest = Get-Content -LiteralPath "$PSScriptRoot/../skills.json" -Raw | ConvertFrom-Json -AsHashtable
$library = $manifest.skills
if (!$library.Count -or $manifest.version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid manifest' }
$names = @($library.Keys | Sort-Object)
if ($Skill) {
    foreach ($requested in $Skill) {
        if ($requested -cnotin $names) { throw "Unknown skill: $requested" }
    }
    $names = @($names | Where-Object { $_ -cin $Skill })
}
$targets = @()
if ($Agent -ne 'Claude') { $targets += '.agents' }
if ($Agent -ne 'Codex') { $targets += '.claude' }

function Test-InstallPath([string]$Path, [bool]$Directory) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if (!$item) { return $false }
    if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $item.PSIsContainer -ne $Directory) {
        throw "Conflict: linked path or wrong type at $Path"
    }
    return $true
}

# Validate the entire selection and both clients before writing.
$pending = foreach ($name in $names) {
    $files = @($library[$name])
    if ($name -cnotmatch '\Aroblox-[a-z0-9]+(-[a-z0-9]+)*\z' -or 'SKILL.md' -cnotin $files -or
        ($files | Sort-Object -Unique).Count -ne $files.Count) { throw "Invalid skill: $name" }
    foreach ($file in $files) {
        if ($file -cnotmatch '\A(SKILL\.md|references/[a-z0-9-]+\.md)\z') { throw "Invalid path: $file" }
        $from = "$source/$name/$file"
        foreach ($dir in @("$PSScriptRoot/../.agents", $source, "$source/$name", (Split-Path $from))) {
            if (!(Test-InstallPath $dir $true)) { throw "Missing directory: $dir" }
        }
        if (!(Test-InstallPath $from $false)) { throw "Missing file: $from" }
        $hash = (Get-FileHash -LiteralPath $from).Hash
        foreach ($target in $targets) {
            $base = Join-Path $root "$target/skills/$name"
            $to = Join-Path $base $file
            foreach ($dir in @("$root/$target","$root/$target/skills")) {
                [void](Test-InstallPath $dir $true)
            }
            if (Test-InstallPath $base $true) {
                [void](Test-InstallPath (Split-Path $to) $true)
                if (!(Test-InstallPath $to $false) -or (Get-FileHash -LiteralPath $to).Hash -ne $hash) {
                    throw "Conflict: review existing skill at $base"
                }
            } else {
                [pscustomobject]@{From=$from; To=$to}
            }
        }
    }
}

$created = [Collections.Generic.Stack[string]]::new()
try {
    foreach ($entry in $pending) {
        if (!$PSCmdlet.ShouldProcess($entry.To, 'Install skill file')) { continue }
        $dirs = [Collections.Generic.Stack[string]]::new()
        $dir = Split-Path $entry.To
        while (!(Test-InstallPath $dir $true)) {
            $dirs.Push($dir)
            $dir = Split-Path $dir
        }
        foreach ($path in $dirs) {
            [void][IO.Directory]::CreateDirectory($path)
            $created.Push($path)
        }
        $stream = [IO.File]::Open($entry.To, 'CreateNew', 'Write')
        try {
            $created.Push($entry.To)
            $bytes = [IO.File]::ReadAllBytes($entry.From)
            $stream.Write($bytes, 0, $bytes.Length)
        } finally { $stream.Dispose() }
        Write-Output "Installed $($entry.To)"
    }
} catch {
    foreach ($path in $created) {
        try {
            if ([IO.Directory]::Exists($path)) { [IO.Directory]::Delete($path, $false) }
            else { [IO.File]::Delete($path) }
        } catch { Write-Warning "Could not roll back $path" }
    }
    throw
}

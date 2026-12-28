#requires -Version 7.0
[CmdletBinding(DefaultParameterSetName='Project', SupportsShouldProcess)]
param(
    [Parameter(ParameterSetName='Project')]
    [string]$Project = $PWD.Path,
    [Parameter(Mandatory, ParameterSetName='Global')]
    [switch]$Global,
    [ValidateSet('Both','Codex','Claude')]
    [string]$Agent = 'Both'
)
$ErrorActionPreference = 'Stop'
$root = if ($Global) { $HOME } else { (Resolve-Path -LiteralPath $Project).ProviderPath }
if (!(Test-Path -LiteralPath $root -PathType Container)) { throw "Invalid directory: $root" }
$source = Join-Path $PSScriptRoot '../.agents/skills'
$skills = @(Get-ChildItem -LiteralPath $source -Directory -Filter 'roblox-*')
if ($skills.Count -ne 15) { throw 'Incomplete skill library' }
$targets = @()
if ($Agent -ne 'Claude') { $targets += '.agents' }
if ($Agent -ne 'Codex') { $targets += '.claude' }

# Preflight both trees before creating any directory.
$pending = foreach ($target in $targets) {
    foreach ($skill in $skills) {
        $from = Join-Path $skill.FullName 'SKILL.md'
        $hash = (Get-FileHash -LiteralPath $from).Hash
        $path = $root
        foreach ($part in $target,'skills',$skill.Name,'SKILL.md') {
            $path = Join-Path $path $part
            if (Test-Path -LiteralPath $path) {
                $item = Get-Item -Force -LiteralPath $path
                if ($item.LinkType -or ($item.PSIsContainer -eq ($part -eq 'SKILL.md'))) {
                    throw "Unsafe path or type conflict: $path"
                }
            }
        }
        if (Test-Path -LiteralPath $path) {
            if ((Get-FileHash -LiteralPath $path).Hash -ne $hash) {
                throw "Conflict: $path. Review and move the existing skill before retrying."
            }
        } elseif (Test-Path -LiteralPath (Split-Path $path)) {
            throw "Conflict: existing skill directory at $(Split-Path $path)"
        } else {
            [pscustomobject]@{From=$from; To=$path}
        }
    }
}
foreach ($entry in $pending) {
    if ($PSCmdlet.ShouldProcess($entry.To, 'Install skill')) {
        [void][IO.Directory]::CreateDirectory((Split-Path $entry.To))
        [IO.File]::Copy($entry.From, $entry.To, $false)
        Write-Output "Installed $($entry.To)"
    }
}

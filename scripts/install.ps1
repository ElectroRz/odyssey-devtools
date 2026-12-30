#requires -Version 5.1
[CmdletBinding(DefaultParameterSetName='Project', SupportsShouldProcess)]
param(
    [Parameter(ParameterSetName='Project')]
    [string]$Project = $PWD.Path,
    [Parameter(Mandatory, ParameterSetName='Global')]
    [switch]$Global,
    [ValidateSet('Both','Codex','Claude')]
    [string]$Agent = 'Both',
    [ValidateNotNullOrEmpty()]
    [string[]]$Skill,
    [switch]$Verify
)
$ErrorActionPreference = 'Stop'
$onWindows = [IO.Path]::DirectorySeparatorChar -eq '\'

function Test-CloudTag([uint32]$Tag) {
    # MS-FSCC IO_REPARSE_TAG_CLOUD and CLOUD_1 through CLOUD_F only.
    return $Tag.ToString('X8') -cmatch '^9000[0-9A-F]01A$'
}

function Get-InstallTag([string]$Path) {
    if (!('Odyssey.InstallReparse' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Odyssey {
    public static class InstallReparse {
        // WIN32_FIND_DATAW, including both fixed-size name buffers.
        [StructLayout(LayoutKind.Explicit, Size = 592)]
        struct FindData {
            [FieldOffset(0)] public uint Attributes;
            [FieldOffset(36)] public uint Reserved0;
        }
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        static extern IntPtr FindFirstFile(string path, out FindData data);
        [DllImport("kernel32.dll")]
        static extern bool FindClose(IntPtr handle);
        public static uint Read(string path) {
            FindData data;
            IntPtr handle = FindFirstFile(path, out data);
            if (handle == new IntPtr(-1))
                throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
            try { return (data.Attributes & 0x400) == 0 ? 0 : data.Reserved0; }
            finally { FindClose(handle); }
        }
    }
}
'@
    }
    return [Odyssey.InstallReparse]::Read($Path)
}

function Test-InstallPath([string]$Path, [bool]$Directory) {
    try { $attrs = [IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] { return $false }
    if ([bool]($attrs -band [IO.FileAttributes]::Directory) -ne $Directory) {
        throw "Conflict: wrong type at $Path"
    }
    if ($attrs -band [IO.FileAttributes]::ReparsePoint) {
        if (!$onWindows -or !(Test-CloudTag (Get-InstallTag $Path))) {
            throw "Conflict: linked or unknown path at $Path"
        }
    }
    return $true
}

function Assert-InstallRoot([string]$Path) {
    if ($onWindows -and $Path -notmatch '^[A-Za-z]:\\') { throw "Require a local path: $Path" }
    $dir = [IO.DirectoryInfo]::new($Path)
    $parents = [Collections.Generic.Stack[string]]::new()
    while ($dir) { $parents.Push($dir.FullName); $dir = $dir.Parent }
    foreach ($parent in $parents) {
        if (!(Test-InstallPath $parent $true)) { throw "Missing directory: $parent" }
    }
}

function Read-SkillText([string]$Path) {
    # Strict UTF-8 preserves BOM, spaces, lone CR and final newline differences.
    $utf8 = [Text.UTF8Encoding]::new($false, $true)
    return $utf8.GetString([IO.File]::ReadAllBytes($Path)).Replace([string][char]13 + [char]10, [string][char]10)
}

$requestedRoot = if ($Global) { $HOME } else { $Project }
$resolved = Resolve-Path -LiteralPath $requestedRoot
if ($resolved.Provider.Name -ne 'FileSystem') { throw 'Require a filesystem project' }
$root = [IO.Path]::GetFullPath($resolved.ProviderPath)
$repo = [IO.Path]::GetDirectoryName($PSScriptRoot)
Assert-InstallRoot $root
Assert-InstallRoot $PSScriptRoot
$source = Join-Path $repo '.agents/skills'
$manifestPath = Join-Path $repo 'skills.json'
if (!(Test-InstallPath $manifestPath $false)) { throw 'Missing manifest' }
$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$library = $manifest.skills.PSObject.Properties
$names = @($library | ForEach-Object { $_.Name } | Sort-Object)
if (!$names.Count -or $manifest.version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid manifest' }
if ($Skill) {
    foreach ($requested in $Skill) {
        if ($requested -cnotin $names) { throw "Unknown skill: $requested" }
    }
    $names = @($names | Where-Object { $_ -cin $Skill })
}
$targets = @()
if ($Agent -ne 'Claude') { $targets += '.agents' }
if ($Agent -ne 'Codex') { $targets += '.claude' }

$checkedFiles = 0
# Validate the entire selection and both clients before writing.
$pending = foreach ($name in $names) {
    $files = @($library[$name].Value)
    if ($name -cnotmatch '\Aroblox-[a-z0-9]+(-[a-z0-9]+)*\z' -or 'SKILL.md' -cnotin $files -or
        @($files | Sort-Object -Unique).Count -ne $files.Count) { throw "Invalid skill: $name" }
    foreach ($file in $files) {
        if ($file -cnotmatch '\A(SKILL\.md|references/[a-z0-9-]+\.md)\z') { throw "Invalid path: $file" }
        $from = Join-Path $source "$name/$file"
        foreach ($dir in @("$repo/.agents", $source, "$source/$name", (Split-Path $from))) {
            if (!(Test-InstallPath $dir $true)) { throw "Missing directory: $dir" }
        }
        if (!(Test-InstallPath $from $false)) { throw "Missing file: $from" }
        $hash = (Get-FileHash -LiteralPath $from).Hash
        $text = Read-SkillText $from
        foreach ($target in $targets) {
            $base = Join-Path $root "$target/skills/$name"
            $to = Join-Path $base $file
            foreach ($dir in @("$root/$target","$root/$target/skills")) {
                [void](Test-InstallPath $dir $true)
            }
            $checkedFiles++
            if (Test-InstallPath $base $true) {
                [void](Test-InstallPath (Split-Path $to) $true)
                if (!(Test-InstallPath $to $false) -or ![string]::Equals($text, (Read-SkillText $to), [StringComparison]::Ordinal)) {
                    throw "Conflict: review existing skill at $base"
                }
            } else {
                [pscustomobject]@{From=$from; To=$to; Hash=$hash}
            }
        }
    }
}

if ($Verify) {
    if (@($pending | Where-Object { $null -ne $_ }).Count) {
        throw "Missing installation file: $(@($pending)[0].To)"
    }
    Write-Output "PASS $checkedFiles files match manifest $($manifest.version) for $Agent"
    return
}

$created = [Collections.Generic.Stack[string]]::new()
try {
    foreach ($entry in $pending) {
        if (!$PSCmdlet.ShouldProcess($entry.To, 'Install skill file')) { continue }
        Assert-InstallRoot $root
        Assert-InstallRoot (Split-Path $entry.From)
        if (!(Test-InstallPath $entry.From $false)) { throw "Missing source: $($entry.From)" }
        $bytes = [IO.File]::ReadAllBytes($entry.From)
        $sha = [Security.Cryptography.SHA256]::Create()
        try { $digest = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '') }
        finally { $sha.Dispose() }
        if ($digest -ne $entry.Hash) { throw "Source changed: $($entry.From)" }
        $dirs = [Collections.Generic.Stack[string]]::new()
        $dir = Split-Path $entry.To
        while (!(Test-InstallPath $dir $true)) {
            $dirs.Push($dir)
            $dir = Split-Path $dir
        }
        Assert-InstallRoot $dir
        foreach ($path in $dirs) {
            [void][IO.Directory]::CreateDirectory($path)
            $created.Push($path)
        }
        $stream = [IO.File]::Open($entry.To, 'CreateNew', 'Write')
        try {
            $created.Push($entry.To)
            $stream.Write($bytes, 0, $bytes.Length)
        } finally { $stream.Dispose() }
        Write-Output "Installed $($entry.To)"
    }
} catch {
    foreach ($path in $created) {
        try {
            Assert-InstallRoot (Split-Path $path)
            if ([IO.Directory]::Exists($path)) { [IO.Directory]::Delete($path, $false) }
            else { [IO.File]::Delete($path) }
        } catch { Write-Warning "Could not roll back $path" }
    }
    throw
}

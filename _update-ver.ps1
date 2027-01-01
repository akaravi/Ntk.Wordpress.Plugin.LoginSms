#Requires -Version 5.1
<#
.SYNOPSIS
  Bump the Karavi Login SMS plugin version (semver MAJOR.MINOR.PATCH) - Karavi `update ver`.

.DESCRIPTION
  Single-source product version update per karavi-rule `global-version-abcd`
  (references/version-update.md) and this project's manifest
  `karavi/karavi.deploy.config/version-manifest.json`.

  Source of truth: the `Version:` header in `KaraviLoginSms.php` (manifest
  host `plugin`). Every other appearance is a derived consumer. Policy read
  from the manifest: `versionPattern = semver` (x.y.z, three segments, no day
  code). `update ver` increments PATCH.

  Before any write the script verifies that every host declared in the
  manifest currently matches the plugin header (same rules as
  `publish-plugin-zip.ps1`). It then locks, preflights every target, writes
  only version values, reconciles by read-back (including the manifest hosts),
  and rolls back on any failure. Dependency fields, lockfiles, and the
  changelog history are never touched.

.PARAMETER RepoRoot
  Repository root. Defaults to the script's own directory.

.PARAMETER WhatIf
  Show the planned version without writing files.

.EXAMPLE
  .\_update-ver.ps1 -WhatIf
  .\_update-ver.ps1
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = '',
    [switch]$WhatIf
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $RepoRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
}
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

# ============================== CONFIG =====================================
# Source of truth: plugin header (manifest sourceOfTruth = pluginHeader).
$SourceOfTruthPattern = 'Version:\s*([0-9]+\.[0-9]+\.[0-9]+)'
# Manifest declaring the hosts (versionPattern = semver).
$VersionManifest = 'karavi/karavi.deploy.config/version-manifest.json'
# Lock file location (gitignored temp workspace).
$LockFile = 'karavi/karavi.temp.status/update-ver.lock'

# Targets: every derived consumer of the product version. Each Pattern must
# match exactly one x.y.z token per match and carry `$1`/`$2` for surrounding
# text. Regex patterns are ASCII with \uXXXX escapes for non-ASCII labels.
# Kept in sync with manifest hosts plus version text in sibling config/docs.
$VersionTargets = @(
    @{ Path = 'KaraviLoginSms.php'; Pattern = '(?m)^(Version:\s*)[0-9]+\.[0-9]+\.[0-9]+'; Replacement = '${1}<V>' }
    @{ Path = 'KaraviLoginSms.php'; Pattern = "(define\(\s*'KARAVI_LOGIN_SMS_VERSION'\s*,\s*')[0-9]+\.[0-9]+\.[0-9]+(')"; Replacement = '${1}<V>${2}' }
    @{ Path = 'readme.txt'; Pattern = '(?m)^(Stable tag:\s*)[0-9]+\.[0-9]+\.[0-9]+'; Replacement = '${1}<V>' }
    @{ Path = 'README.md'; Pattern = '(\|\s*(?:\u0646\u0633\u062e\u0647|Version)\s*\|\s*)[0-9]+\.[0-9]+\.[0-9]+(\s*\|)'; Replacement = '${1}<V>${2}' }
    @{ Path = 'README.md'; Pattern = '(\u0646\u0633\u062e\u0647\u0654\s*)[0-9]+\.[0-9]+\.[0-9]+'; Replacement = '${1}<V>' }
    @{ Path = 'README.md'; Pattern = '(\bin the )[0-9]+\.[0-9]+\.[0-9]+(\s+settings dropdown)'; Replacement = '${1}<V>${2}' }
    @{ Path = 'karavi/karavi.doc/versioning.md'; Pattern = '(\u0646\u0645\u0648\u0646\u0647\u0654 \u0641\u0639\u0644\u06cc: )`[0-9]+\.[0-9]+\.[0-9]+`'; Replacement = '${1}`<V>`' }
    @{ Path = 'karavi/karavi.publish.config/wordpress-plugin.json'; Pattern = '("version"\s*:\s*")[0-9]+\.[0-9]+\.[0-9]+(")'; Replacement = '${1}<V>${2}' }
    @{ Path = 'karavi/karavi.publish.config/wordpress-plugin.json'; Pattern = '((?:This fork build |Version ))[0-9]+\.[0-9]+\.[0-9]+'; Replacement = '${1}<V>' }
    @{ Path = 'wordpress-plugin.install.json'; Pattern = '("version"\s*:\s*")[0-9]+\.[0-9]+\.[0-9]+(")'; Replacement = '${1}<V>${2}' }
    @{ Path = 'wordpress-plugin.install.json'; Pattern = '(--version=)[0-9]+\.[0-9]+\.[0-9]+'; Replacement = '${1}<V>' }
    @{ Path = 'wordpress-plugin.install.json'; Pattern = '(Version )[0-9]+\.[0-9]+\.[0-9]+( of this fork)'; Replacement = '${1}<V>${2}' }
    @{ Path = '.cursor/wordpress-plugin.json'; Pattern = '("version"\s*:\s*")[0-9]+\.[0-9]+\.[0-9]+(")'; Replacement = '${1}<V>${2}' }
)
$VersionTokenPattern = '[0-9]+\.[0-9]+\.[0-9]+'
$SemverPattern = '^[0-9]+\.[0-9]+\.[0-9]+$'
# ===========================================================================

function Read-TextFile {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { throw "File not found: $Path" }
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Get-JsonProperty {
    param($InputObject, [string]$Name)
    if ($null -eq $InputObject) { return $null }
    $prop = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $prop) { return $null }
    return $prop.Value
}

function Get-ManifestHostValue {
    param([hashtable]$HostConfig, [string]$HostName)
    if (-not $HostConfig.ContainsKey('path')) { throw "Manifest host '$HostName' is missing its path." }
    $hostPath = Join-Path $RepoRoot ([string]$HostConfig['path'])
    if (-not (Test-Path -LiteralPath $hostPath)) { throw "Manifest host '$HostName' file not found: $($HostConfig['path'])" }
    if ($HostConfig.ContainsKey('jsonPath')) {
        $jsonPath = [string]$HostConfig['jsonPath']
        $node = (Read-TextFile -Path $hostPath) | ConvertFrom-Json
        foreach ($segment in $jsonPath.Split('.')) {
            $next = Get-JsonProperty -InputObject $node -Name $segment
            if ($null -eq $next) {
                throw "Manifest host '$HostName' JSON path '$jsonPath' not found in $($HostConfig['path'])."
            }
            $node = $next
        }
        if ([string]::IsNullOrWhiteSpace([string]$node)) { throw "Manifest host '$HostName' JSON value is empty." }
        return [string]$node
    }
    if ($HostConfig.ContainsKey('extractPattern')) {
        $text = Read-TextFile -Path $hostPath
        $pattern = [string]$HostConfig['extractPattern']
        $allMatches = $HostConfig.ContainsKey('allMatches') -and [bool]$HostConfig['allMatches']
        $matches = [regex]::Matches($text, $pattern)
        if ($matches.Count -eq 0) { throw "Manifest host '$HostName' did not match in $($HostConfig['path'])." }
        $values = @()
        foreach ($m in $matches) {
            if ($m.Groups.Count -lt 2) { throw "Manifest host '$HostName' extractPattern needs a capture group." }
            $values += $m.Groups[1].Value
        }
        $unique = @($values | Select-Object -Unique)
        if ($unique.Count -ne 1) { throw "Manifest host '$HostName' has conflicting values in $($HostConfig['path']): $($values -join ', ')" }
        if (-not $allMatches) { return [string]$unique[0] }
        return [string]$unique[0]
    }
    throw "Manifest host '$HostName' is missing extractPattern or jsonPath."
}

function Get-ValidatedCurrentVersion {
    $manifestPath = Join-Path $RepoRoot $VersionManifest
    $manifest = (Read-TextFile -Path $manifestPath) | ConvertFrom-Json
    $versionPattern = [string](Get-JsonProperty -InputObject $manifest -Name 'versionPattern')
    if ($versionPattern -ne 'semver') {
        throw "Unsupported versionPattern '$versionPattern' in $VersionManifest (expected semver)."
    }
    $hosts = Get-JsonProperty -InputObject $manifest -Name 'hosts'
    if ($null -eq $hosts) { throw "No hosts declared in version manifest: $VersionManifest" }
    $pluginHost = $hosts.PSObject.Properties['plugin']
    if ($null -eq $pluginHost) { throw "Version manifest must declare hosts.plugin: $VersionManifest" }

    $authoritative = Get-ManifestHostValue -HostConfig (ConvertTo-ManifestHostConfig $pluginHost.Value) -HostName 'plugin'
    if ($authoritative -notmatch $SemverPattern) { throw "Plugin version '$authoritative' is not semver x.y.z." }
    foreach ($prop in $hosts.PSObject.Properties) {
        $value = Get-ManifestHostValue -HostConfig (ConvertTo-ManifestHostConfig $prop.Value) -HostName $prop.Name
        if ($value -ne $authoritative) {
            throw "Version mismatch for manifest host '$($prop.Name)': found '$value', expected '$authoritative'."
        }
    }
    return $authoritative
}

function ConvertTo-ManifestHostConfig {
    param($Value)
    $h = @{}
    foreach ($p in $Value.PSObject.Properties) { $h[$p.Name] = $p.Value }
    return $h
}

function Get-NextPatchVersion {
    param([string]$Current)
    $parts = $Current.Split('.')
    return "$($parts[0]).$($parts[1]).$([int]$parts[2] + 1)"
}

function Assert-TargetMatchesCurrent {
    param([hashtable]$Target, [string]$Current)
    $path = Join-Path $RepoRoot $Target.Path
    $text = Read-TextFile -Path $path
    $matches = [regex]::Matches($text, $Target.Pattern)
    if ($matches.Count -eq 0) { throw "Version target not found in $($Target.Path): $($Target.Pattern)" }
    foreach ($m in $matches) {
        $token = [regex]::Match($m.Value, $VersionTokenPattern)
        if (-not $token.Success -or $token.Value -ne $Current) {
            throw "Version target in $($Target.Path) has '$($m.Value)', expected '$Current'."
        }
    }
    return $matches.Count
}

# --- read, validate, compute (read-only) -----------------------------------
$current = Get-ValidatedCurrentVersion
if ($current -notmatch $SemverPattern) { throw "Current version '$current' is not semver x.y.z." }
$newVersion = Get-NextPatchVersion -Current $current

if ($WhatIf) {
    Write-Host "update ver (whatif): $current -> $newVersion (scheme=semver, source=$VersionManifest hosts)" -ForegroundColor Cyan
    return
}

$lockPath = Join-Path $RepoRoot $LockFile
$lockDir = Split-Path -Parent $lockPath
if (-not (Test-Path -LiteralPath $lockDir)) { New-Item -ItemType Directory -Path $lockDir -Force | Out-Null }
$lockStream = $null
try {
    $lockStream = [System.IO.File]::Open($lockPath, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
}
catch [System.IO.IOException] {
    throw "update ver aborted; lock present ($lockPath). Another run is in progress or a stale lock exists."
}

$backups = @{}
function Backup-File {
    param([string]$Path)
    if (-not $backups.ContainsKey($Path)) { $backups[$Path] = [System.IO.File]::ReadAllBytes($Path) }
}

try {
    # Re-validate inside the lock so a concurrent edit cannot slip through.
    $current = Get-ValidatedCurrentVersion
    $newVersion = Get-NextPatchVersion -Current $current
    Write-Host "update ver: $current -> $newVersion (scheme=semver, source=$VersionManifest hosts)" -ForegroundColor Cyan

    # Preflight every target before any write.
    $expectedCounts = @{}
    foreach ($t in $VersionTargets) {
        $key = $t.Path + '|' + $t.Pattern
        if (-not $expectedCounts.ContainsKey($key)) {
            $expectedCounts[$key] = Assert-TargetMatchesCurrent -Target $t -Current $current
        }
        $fullPath = Join-Path $RepoRoot $t.Path
        if (-not $backups.ContainsKey($fullPath)) { Backup-File $fullPath }
    }

    # Write: replace only the version token in each target file.
    foreach ($t in $VersionTargets) {
        $fullPath = Join-Path $RepoRoot $t.Path
        $text = Read-TextFile -Path $fullPath
        $replacement = $t.Replacement.Replace('<V>', $newVersion)
        $updated = [regex]::Replace($text, $t.Pattern, $replacement)
        if ($updated -eq $text) { throw "No change produced for $($t.Path): $($t.Pattern)" }
        [System.IO.File]::WriteAllText($fullPath, $updated, $Utf8NoBom)
    }

    # Reconcile: every target now holds the new version and the manifest hosts agree.
    $seen = @{}
    foreach ($t in $VersionTargets) {
        $key = $t.Path + '|' + $t.Pattern
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        $count = Assert-TargetMatchesCurrent -Target $t -Current $newVersion
        if ($count -ne $expectedCounts[$key]) {
            throw "Reconcile count mismatch for $($t.Path): expected $($expectedCounts[$key]), found $count."
        }
    }
    $manifestVersion = Get-ValidatedCurrentVersion
    if ($manifestVersion -ne $newVersion) {
        throw "Manifest host read-back mismatch: $manifestVersion != $newVersion."
    }
}
catch {
    $rollbackErrors = @()
    foreach ($entry in $backups.GetEnumerator()) {
        try { [System.IO.File]::WriteAllBytes($entry.Key, $entry.Value) }
        catch { $rollbackErrors += "$($entry.Key): $($_.Exception.Message)" }
    }
    if ($rollbackErrors.Count -gt 0) {
        throw "update ver failed and rollback had errors: $($_.Exception.Message) | $($rollbackErrors -join '; ')"
    }
    throw "update ver failed and rolled back: $($_.Exception.Message)"
}
finally {
    if ($lockStream) { $lockStream.Dispose() }
    if (Test-Path -LiteralPath $lockPath) { Remove-Item -LiteralPath $lockPath -Force }
}

Write-Host "update ver complete: $current -> $newVersion" -ForegroundColor Green

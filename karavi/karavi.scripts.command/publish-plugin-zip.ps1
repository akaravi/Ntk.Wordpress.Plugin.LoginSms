#Requires -Version 5.1
<#
.SYNOPSIS
Builds the canonical WordPress install ZIP for "Karavi Login SMS".

.DESCRIPTION
Validates that every version host matches the plugin header version, stages the
runtime plugin files under karavi/karavi.publish.files, creates:
  - karavi/karavi.publish.files/KaraviLoginSms.zip
  - karavi/karavi.publish.files/archive/KaraviLoginSms_yyyyMMdd_HHmmss.zip
  - karavi/karavi.publish.files/INSTALL-wordpress.txt

This script only builds local artifacts. It never uploads or deploys anything.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Get-ObjectProperty {
    param(
        $InputObject,
        [Parameter(Mandatory = $true)][string]$Name,
        $Default = $null
    )

    if ($null -eq $InputObject) {
        return $Default
    }

    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) {
        return $Default
    }

    return $property.Value
}

function Read-JsonFile {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [switch]$Optional
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        if ($Optional) {
            return $null
        }
        throw "Required JSON file not found: $Path"
    }

    $raw = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    if ([string]::IsNullOrWhiteSpace($raw)) {
        throw "JSON file is empty: $Path"
    }

    return ($raw | ConvertFrom-Json)
}

function Read-TextFile {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Required file not found: $Path"
    }

    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Resolve-HostVersion {
    param(
        [Parameter(Mandatory = $true)][string]$HostName,
        [Parameter(Mandatory = $true)]$HostConfig,
        [Parameter(Mandatory = $true)][string]$RepoRoot
    )

    $relativePath = [string](Get-ObjectProperty -InputObject $HostConfig -Name 'path' -Default '')
    if ([string]::IsNullOrWhiteSpace($relativePath)) {
        throw "Version host '$HostName' is missing a path."
    }

    $filePath = Join-Path $RepoRoot $relativePath
    if (-not (Test-Path -LiteralPath $filePath)) {
        throw "Version host '$HostName' file not found: $relativePath"
    }

    $jsonPath = Get-ObjectProperty -InputObject $HostConfig -Name 'jsonPath' -Default $null
    if ($null -ne $jsonPath -and -not [string]::IsNullOrWhiteSpace([string]$jsonPath)) {
        $data = Read-JsonFile -Path $filePath
        $current = $data
        foreach ($part in ([string]$jsonPath -split '\.')) {
            $current = Get-ObjectProperty -InputObject $current -Name $part -Default $null
            if ($null -eq $current) {
                throw "Version host '$HostName' JSON path '$jsonPath' not found in $relativePath."
            }
        }

        return ([string]$current).Trim()
    }

    $pattern = [string](Get-ObjectProperty -InputObject $HostConfig -Name 'extractPattern' -Default '')
    if ([string]::IsNullOrWhiteSpace($pattern)) {
        throw "Version host '$HostName' is missing extractPattern or jsonPath."
    }

    $raw = Read-TextFile -Path $filePath
    $regex = [regex]::new($pattern)
    $allMatches = [bool](Get-ObjectProperty -InputObject $HostConfig -Name 'allMatches' -Default $false)

    if ($allMatches) {
        $matches = $regex.Matches($raw)
        if ($matches.Count -eq 0) {
            throw "Version host '$HostName' did not match in $relativePath."
        }

        $values = @()
        foreach ($match in $matches) {
            if ($match.Groups.Count -lt 2) {
                throw "Version host '$HostName' extractPattern must contain a capture group."
            }
            $values += $match.Groups[1].Value
        }

        $uniqueValues = @($values | Select-Object -Unique)
        if ($uniqueValues.Count -ne 1) {
            $joined = ($uniqueValues -join ', ')
            throw "Version host '$HostName' has conflicting values in ${relativePath}: $joined"
        }

        return ([string]$uniqueValues[0]).Trim()
    }

    $match = $regex.Match($raw)
    if (-not $match.Success -or $match.Groups.Count -lt 2) {
        throw "Version host '$HostName' did not match in $relativePath."
    }

    return $match.Groups[1].Value.Trim()
}

function Get-ValidatedPluginVersion {
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [Parameter(Mandatory = $true)][string]$ManifestPath
    )

    $manifest = Read-JsonFile -Path $ManifestPath
    $versionPattern = [string](Get-ObjectProperty -InputObject $manifest -Name 'versionPattern' -Default 'semver')
    if ($versionPattern -ne 'semver') {
        throw "Unsupported versionPattern '$versionPattern' in $ManifestPath (expected semver)."
    }

    $hosts = Get-ObjectProperty -InputObject $manifest -Name 'hosts' -Default $null
    if ($null -eq $hosts) {
        throw "No hosts declared in version manifest: $ManifestPath"
    }

    $pluginHost = Get-ObjectProperty -InputObject $hosts -Name 'plugin' -Default $null
    if ($null -eq $pluginHost) {
        throw "Version manifest must declare hosts.plugin: $ManifestPath"
    }

    $authoritativeVersion = Resolve-HostVersion -HostName 'plugin' -HostConfig $pluginHost -RepoRoot $RepoRoot
    $versionRegex = [string](Get-ObjectProperty -InputObject $manifest -Name 'versionRegex' -Default '^[0-9]+\.[0-9]+\.[0-9]+$')
    if ($authoritativeVersion -notmatch $versionRegex) {
        throw "Plugin version '$authoritativeVersion' does not match semver pattern '$versionRegex'."
    }

    foreach ($hostProperty in $hosts.PSObject.Properties) {
        $hostName = $hostProperty.Name
        $hostValue = Resolve-HostVersion -HostName $hostName -HostConfig $hostProperty.Value -RepoRoot $RepoRoot
        if ($hostValue -ne $authoritativeVersion) {
            throw "Version mismatch for '$hostName': found '$hostValue', expected '$authoritativeVersion' (plugin header)."
        }
    }

    return $authoritativeVersion
}

function Copy-RuntimeSubset {
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [Parameter(Mandatory = $true)][string]$PluginDir,
        [Parameter(Mandatory = $true)][string]$MainFile
    )

    $rootFiles = @($MainFile, 'readme.txt')
    if (Test-Path -LiteralPath (Join-Path $RepoRoot 'LICENSE')) {
        $rootFiles += 'LICENSE'
    }

    foreach ($relativeFile in $rootFiles) {
        $source = Join-Path $RepoRoot $relativeFile
        if (-not (Test-Path -LiteralPath $source)) {
            throw "Required plugin file missing: $relativeFile"
        }
        Copy-Item -LiteralPath $source -Destination (Join-Path $PluginDir $relativeFile) -Force
    }

    $pluginDirs = @('gateways', 'languages', 'scripts', 'styles', 'template', 'images')
    foreach ($directory in $pluginDirs) {
        $source = Join-Path $RepoRoot $directory
        if (-not (Test-Path -LiteralPath $source)) {
            throw "Required plugin directory missing: $directory"
        }
        Copy-Item -LiteralPath $source -Destination (Join-Path $PluginDir $directory) -Recurse -Force
    }
}

function New-WordPressPluginZip {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePluginDir,
        [Parameter(Mandatory = $true)][string]$DestinationZipPath,
        [Parameter(Mandatory = $true)][string]$FolderNameInZip
    )

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    if (Test-Path -LiteralPath $DestinationZipPath) {
        Remove-Item -LiteralPath $DestinationZipPath -Force
    }

    $archive = [System.IO.Compression.ZipFile]::Open(
        $DestinationZipPath,
        [System.IO.Compression.ZipArchiveMode]::Create
    )
    try {
        $files = Get-ChildItem -LiteralPath $SourcePluginDir -Recurse -File | Sort-Object FullName
        foreach ($file in $files) {
            $relativePath = $file.FullName.Substring($SourcePluginDir.Length).TrimStart('\', '/').Replace('\', '/')
            $entryName = "$FolderNameInZip/$relativePath"
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive,
                $file.FullName,
                $entryName,
                [System.IO.Compression.CompressionLevel]::Optimal
            )
        }
    }
    finally {
        $archive.Dispose()
    }
}

$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$mainFile = 'KaraviLoginSms.php'
if (-not (Test-Path -LiteralPath (Join-Path $root $mainFile))) {
    throw "Repository root not found or main plugin file missing: $root\$mainFile"
}

$versionManifestPath = Join-Path $root 'karavi\karavi.deploy.config\version-manifest.json'
$zipConfigPath = Join-Path $root 'karavi\karavi.publish.config\zip-naming.json'
$publishConfigPath = Join-Path $root 'karavi\karavi.publish.config\wordpress-plugin.json'

$pluginVersion = Get-ValidatedPluginVersion -RepoRoot $root -ManifestPath $versionManifestPath

$zipConfig = Read-JsonFile -Path $zipConfigPath -Optional
$publishConfig = Read-JsonFile -Path $publishConfigPath -Optional

$zipFileName = [string](Get-ObjectProperty -InputObject $zipConfig -Name 'pattern' -Default 'KaraviLoginSms.zip')
$archiveDirName = [string](Get-ObjectProperty -InputObject $zipConfig -Name 'archiveDir' -Default 'archive')
$pluginFolderName = [string](Get-ObjectProperty -InputObject $zipConfig -Name 'wordpressFolderName' -Default 'KaraviLoginSms')
$pluginSlug = [string](Get-ObjectProperty -InputObject $zipConfig -Name 'wordpressPluginSlug' -Default 'KaraviLoginSms')

if ($null -ne $publishConfig) {
    $configSlug = [string](Get-ObjectProperty -InputObject $publishConfig -Name 'pluginSlug' -Default $pluginSlug)
    $configFolder = [string](Get-ObjectProperty -InputObject $publishConfig -Name 'folderName' -Default $pluginFolderName)
    $configMainFile = [string](Get-ObjectProperty -InputObject $publishConfig -Name 'mainFile' -Default $mainFile)
    $packageConfig = Get-ObjectProperty -InputObject $publishConfig -Name 'package' -Default $null
    $configZip = [string](Get-ObjectProperty -InputObject $packageConfig -Name 'zipFileName' -Default $zipFileName)

    if ($configSlug -ne $pluginSlug) {
        throw "Config mismatch: wordpress-plugin.json pluginSlug '$configSlug' != zip-naming.json '$pluginSlug'."
    }
    if ($configFolder -ne $pluginFolderName) {
        throw "Config mismatch: wordpress-plugin.json folderName '$configFolder' != zip-naming.json '$pluginFolderName'."
    }
    if ($configMainFile -ne $mainFile) {
        throw "Config mismatch: wordpress-plugin.json mainFile '$configMainFile' != '$mainFile'."
    }
    if ($configZip -ne $zipFileName) {
        throw "Config mismatch: wordpress-plugin.json package.zipFileName '$configZip' != zip-naming.json '$zipFileName'."
    }
}

$requiredFiles = @(
    $mainFile,
    'readme.txt',
    'gateways\class-lwp-smsban-api.php',
    'gateways\class-lwp-custom-api.php',
    'languages\karavi-login-sms.pot',
    'scripts\karavi-login-sms.js',
    'styles\karavi-login-sms.css',
    'template\woocommerce\myaccount\form-login.php'
)
foreach ($relativePath in $requiredFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $relativePath))) {
        throw "Required plugin file missing: $relativePath"
    }
}

$publishRoot = Join-Path $root 'karavi\karavi.publish.files'
$archiveRoot = Join-Path $publishRoot $archiveDirName
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$stage = Join-Path $publishRoot "stage-$stamp"
$pluginDir = Join-Path $stage $pluginFolderName
$canonicalZipPath = Join-Path $publishRoot $zipFileName
$archiveZipName = "${pluginSlug}_$stamp.zip"
$archiveZipPath = Join-Path $archiveRoot $archiveZipName

New-Item -ItemType Directory -Force -Path $pluginDir | Out-Null
New-Item -ItemType Directory -Force -Path $archiveRoot | Out-Null

$fileCount = 0
try {
    Copy-RuntimeSubset -RepoRoot $root -PluginDir $pluginDir -MainFile $mainFile

    $ignoredNames = @('.DS_Store', 'Thumbs.db', '.gitkeep')
    Get-ChildItem -LiteralPath $pluginDir -Recurse -File | Where-Object {
        ($ignoredNames -contains $_.Name) -or ($_.Extension -eq '.zip') -or ($_.Extension -eq '.log')
    } | ForEach-Object {
        Remove-Item -LiteralPath $_.FullName -Force
    }

    $stagedPluginHeader = Read-TextFile -Path (Join-Path $pluginDir $mainFile)
    if ($stagedPluginHeader -notmatch ('Version:\s*' + [regex]::Escape($pluginVersion) + '\b')) {
        throw "Staged plugin header does not declare Version $pluginVersion."
    }
    $stagedReadme = Read-TextFile -Path (Join-Path $pluginDir 'readme.txt')
    if ($stagedReadme -notmatch ('Stable tag:\s*' + [regex]::Escape($pluginVersion) + '\b')) {
        throw "Staged readme.txt does not declare Stable tag $pluginVersion."
    }

    $fileCount = (Get-ChildItem -LiteralPath $pluginDir -Recurse -File).Count
    New-WordPressPluginZip -SourcePluginDir $pluginDir -DestinationZipPath $canonicalZipPath -FolderNameInZip $pluginFolderName

    if (Test-Path -LiteralPath $archiveZipPath) {
        Remove-Item -LiteralPath $archiveZipPath -Force
    }
    Copy-Item -LiteralPath $canonicalZipPath -Destination $archiveZipPath -Force

    Get-ChildItem -LiteralPath $publishRoot -File -Filter "${pluginSlug}_*.zip" -ErrorAction SilentlyContinue |
        ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
}
finally {
    if (Test-Path -LiteralPath $stage) {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}

$sizeMb = [math]::Round((Get-Item -LiteralPath $canonicalZipPath).Length / 1MB, 2)
$installNotesPath = Join-Path $publishRoot 'INSTALL-wordpress.txt'
@(
    'Karavi Login SMS - WordPress install ZIP'
    '========================================'
    ''
    ('Plugin slug : ' + $pluginSlug)
    ('Version     : ' + $pluginVersion + ' (validated against version-manifest.json)')
    ('ZIP to use  : ' + $zipFileName + ' (this folder)')
    ('Archive     : ' + $archiveDirName + '/' + $archiveZipName)
    ('Bootstrap   : ' + $pluginFolderName + '/' + $mainFile)
    ''
    'WP-CLI install'
    '--------------'
    ('wp plugin install ' + $canonicalZipPath + ' --force --activate')
    ''
    'WordPress admin'
    '---------------'
    ('Plugins -> Add New -> Upload Plugin -> ' + $zipFileName + ' -> Install -> Activate')
    ''
    'Expected path after install'
    '---------------------------'
    ('wp-content/plugins/' + $pluginFolderName + '/' + $mainFile)
    ''
    'Plesk WP Toolkit / legacy folder'
    '---------------------------------'
    'If install fails with "Destination folder already exists", delete the old folder or use --force.'
    'If the legacy login-with-phone-number plugin is installed, deactivate and delete it before installing KaraviLoginSms.zip.'
) | Set-Content -LiteralPath $installNotesPath -Encoding UTF8

Write-Host "ZIP_PATH=$canonicalZipPath"
Write-Host "ARCHIVE_ZIP_PATH=$archiveZipPath"
Write-Host "WORDPRESS_PLUGIN_SLUG=$pluginSlug"
Write-Host "WORDPRESS_FILE_COUNT=$fileCount"
Write-Host "PLUGIN_VERSION=$pluginVersion"
Write-Host "SIZE_MB=$sizeMb"

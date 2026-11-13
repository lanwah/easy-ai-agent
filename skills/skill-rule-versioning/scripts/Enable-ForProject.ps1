#Requires -Version 5.1
<#
.SYNOPSIS
  Install skill-rule-versioning into a project (rule + optional initial version).

.PARAMETER ProjectRoot
  Target version-unit root: repo root OR a nested skill/subproject directory
  (default: current directory). Parent and child may each have VERSION; versions
  do not auto-link. Install on the child path for an independent nested unit.

.PARAMETER Mode
  Simple | Complex | Auto (default Auto: scripts/references/templates or >3 tracked text files => Complex).

.PARAMETER InitVersion
  Seed version metadata if missing (default: $true). Use -InitVersion:$false to skip.

.PARAMETER Force
  Overwrite existing skill-rule-versioning.mdc without failing.

.PARAMETER NoChangelogRefresh
  If CHANGELOG.md exists but is still a placeholder, do not rewrite it (default: refresh).
#>
[CmdletBinding()]
param(
    [Parameter()]
    [string] $ProjectRoot = (Get-Location).Path,

    [Parameter()]
    [ValidateSet('Simple', 'Complex', 'Auto')]
    [string] $Mode = 'Auto',

    [Parameter()]
    [bool] $InitVersion = $true,

    [Parameter()]
    [switch] $Force,

    [Parameter()]
    [switch] $NoChangelogRefresh
)

$ErrorActionPreference = 'Stop'

function Get-Utf8Text {
    param([Parameter(Mandatory = $true)][string] $Path)
    $utf8 = New-Object System.Text.UTF8Encoding $false
    return [System.IO.File]::ReadAllText($Path, $utf8)
}

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)][string] $Path,
        [Parameter(Mandatory = $true)][string] $Content
    )
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Get-Today {
    Get-Date -Format 'yyyy-MM-dd'
}

function Test-HasFrontmatterVersion {
    param([string] $Content)
    return [bool]($Content -match '(?m)^version:\s*\S+')
}

function Ensure-FrontmatterVersion {
    param(
        [string] $Content,
        [string] $Version
    )
    if (Test-HasFrontmatterVersion $Content) {
        return @{ Content = $Content; Changed = $false }
    }
    if ($Content -match '(?s)\A(---\r?\n)(.*?)(\r?\n---\r?\n)(.*)\z') {
        $newContent = $Matches[1] + "version: $Version`r`n" + $Matches[2] + $Matches[3] + $Matches[4]
        return @{ Content = $newContent; Changed = $true }
    }
    $newContent = "---`r`nversion: $Version`r`n---`r`n`r`n" + $Content
    return @{ Content = $newContent; Changed = $true }
}

function Get-FrontmatterBlock {
    param([string] $Content)
    if ($Content -match '(?s)\A---\r?\n(.*?)\r?\n---\r?\n') {
        return $Matches[1]
    }
    return $null
}

function Get-FrontmatterField {
    param(
        [string] $Content,
        [string] $Field
    )
    $fm = Get-FrontmatterBlock $Content
    if (-not $fm) { return $null }
    if ($fm -match "(?m)^$([regex]::Escape($Field)):\s*(.+)\s*$") {
        return $Matches[1].Trim().Trim("'").Trim('"')
    }
    return $null
}

function Get-DescriptionSummary {
    param([string] $Content)
    $fm = Get-FrontmatterBlock $Content
    if (-not $fm) { return $null }

    $lines = $fm -split '\r?\n'
    $collecting = $false
    $parts = @()

    foreach ($line in $lines) {
        if ($line -match '^description:\s*(.*)$') {
            $rest = $Matches[1].Trim()
            if ($rest -and $rest -notmatch '^>\-?$') {
                $parts += $rest
                break
            }
            $collecting = $true
            continue
        }
        if ($collecting) {
            if ($line -match '^\s+(.+)$') {
                $parts += $Matches[1].Trim()
            }
            else {
                break
            }
        }
    }

    if ($parts.Count -eq 0) { return $null }
    $text = ($parts -join ' ').Trim()
    if ($text.Length -gt 200) {
        $text = $text.Substring(0, 197) + '...'
    }
    return $text
}

function Get-ArtifactInventory {
    param([string] $Root)
    $items = [System.Collections.Generic.List[string]]::new()

    foreach ($dir in @('scripts', 'templates', 'references')) {
        $p = Join-Path $Root $dir
        if (-not (Test-Path -LiteralPath $p)) { continue }
        $files = @(Get-ChildItem -LiteralPath $p -Recurse -File -ErrorAction SilentlyContinue)
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($Root.Length).TrimStart([char]0x5C).TrimStart([char]0x2F)
            $items.Add(($rel -replace '\\', '/'))
        }
    }

    if ($items.Count -eq 0) {
        foreach ($name in @('SKILL.md', 'RULE.md', 'README.md')) {
            if (Test-Path -LiteralPath (Join-Path $Root $name)) {
                $items.Add($name)
            }
        }
    }

    $take = [Math]::Min(12, $items.Count)
    if ($take -eq 0) { return $null }
    $sep = [char]0x3001
    return ($items | Select-Object -First $take) -join $sep
}

function Get-CollectionRelativePath {
    param([string] $Root)
    $norm = $Root -replace '\\', '/'
    if ($norm -match '(?i)easy-ai-agent/(skills/.+)$') {
        return $Matches[1]
    }
    return $null
}

function Get-InstallStrings {
    param([string] $SkillDir)
    $path = Join-Path $SkillDir 'references\changelog-install-strings.json'
    if (-not (Test-Path -LiteralPath $path)) {
        Write-Error "Missing install strings: $path"
    }
    return (Get-Utf8Text -Path $path | ConvertFrom-Json)
}

function Build-InitialChangelogBullets {
    param(
        [string] $Root,
        [string] $MainFile,
        $Strings
    )

    $bullets = [System.Collections.Generic.List[string]]::new()
    $unitName = Split-Path -Leaf $Root
    $bullets.Add(($Strings.unitSkill -f $unitName)) | Out-Null

    $rel = Get-CollectionRelativePath -Root $Root
    if ($rel) {
        $bullets.Add(($Strings.collectionPath -f $rel)) | Out-Null
    }

    $skillName = $unitName
    $desc = $null
    if ($MainFile -and (Test-Path -LiteralPath $MainFile)) {
        $mainContent = Get-Utf8Text -Path $MainFile
        $n = Get-FrontmatterField -Content $mainContent -Field 'name'
        if ($n) { $skillName = $n }
        $desc = Get-DescriptionSummary -Content $mainContent
    }

    if ($desc) {
        $bullets.Add(($Strings.skillCapability -f $skillName, $desc)) | Out-Null
    }

    $arts = Get-ArtifactInventory -Root $Root
    if ($arts) {
        $bullets.Add(($Strings.artifacts -f $arts)) | Out-Null
    }

    $bullets.Add($Strings.versionGate) | Out-Null
    return @($bullets)
}

function Format-ComplexChangelog {
    param(
        [string] $Version,
        [string] $Date,
        [string[]] $Bullets
    )
    $sb = "# Changelog`r`n`r`n## [$Version] - $Date`r`n`r`n### Added`r`n"
    foreach ($b in $Bullets) {
        $sb += "- $b`r`n"
    }
    return $sb
}

function Test-ChangelogIsPlaceholder {
    param(
        [string] $Content,
        [string] $Marker
    )
    if ($Content -match [regex]::Escape($Marker)) {
        return $true
    }
    if ($Content -match '(?ms)^## \[[^\]]+\][^\r\n]*\r?\n\r?\n### Added\r?\n((?:\s*-\s*[^\r\n]+\r?\n?)+)') {
        $added = $Matches[1]
        $lines = @($added -split '\r?\n' | Where-Object { $_ -match '^\s*-\s*.+' })
        if ($lines.Count -le 1) {
            $only = ($lines[0] -replace '^\s*-\s*', '').Trim()
            if ($only.Length -lt 80) { return $true }
        }
    }
    return $false
}

function Update-ChangelogAddedSection {
    param(
        [string] $Content,
        [string] $Version,
        [string[]] $Bullets
    )
    $addedLines = ($Bullets | ForEach-Object { "- $_" }) -join "`r`n"
    $addedBlock = "### Added`r`n$addedLines`r`n"

    $pattern = '(?ms)(## \[' + [regex]::Escape($Version) + '\] - [^\r\n]+\r?\n\r?\n)### Added\r?\n.*?(?=\r?\n### |\r?\n## |\z)'
    if ($Content -match $pattern) {
        return [regex]::Replace($Content, $pattern, "`${1}$addedBlock", 1)
    }

    $patternAny = '(?ms)^(## \[[^\]]+\] - [^\r\n]+\r?\n\r?\n)### Added\r?\n.*?(?=\r?\n### |\r?\n## |\z)'
    if ($Content -match $patternAny) {
        return [regex]::Replace($Content, $patternAny, "`${1}$addedBlock", 1)
    }

    return $null
}

function Ensure-VersionRecordSection {
    param(
        [string] $Content,
        [string] $Version,
        [string] $Date,
        [string] $Summary
    )
    # Match Chinese heading "版本记录" without putting non-ASCII in this .ps1 source
    # (PS 5.1 may mis-decode UTF-8 scripts without BOM).
    $heading = [string]::Concat([char]0x7248, [char]0x672C, [char]0x8BB0, [char]0x5F55)
    $headingPattern = '(?m)^## ' + [regex]::Escape($heading) + '\s*$'
    if ($Content -match $headingPattern) {
        return @{ Content = $Content; Changed = $false }
    }
    $tick = [char]96
    $block = "`r`n`r`n## $heading`r`n`r`n- $tick$Version$tick $Date $Summary`r`n"
    return @{ Content = ($Content.TrimEnd() + $block); Changed = $true }
}

function Find-MainFile {
    param([string] $Root)
    $candidates = @(
        (Join-Path $Root 'SKILL.md'),
        (Join-Path $Root 'RULE.md'),
        (Join-Path $Root 'AGENTS.md'),
        (Join-Path $Root 'README.md')
    )
    foreach ($p in $candidates) {
        if (Test-Path -LiteralPath $p) { return $p }
    }
    $rulesDir = Join-Path $Root '.cursor\rules'
    if (Test-Path -LiteralPath $rulesDir) {
        $mdcs = @(Get-ChildItem -LiteralPath $rulesDir -Filter '*.mdc' -File |
            Where-Object { $_.Name -ne 'skill-rule-versioning.mdc' } |
            Sort-Object Name)
        if ($mdcs.Count -eq 1) { return $mdcs[0].FullName }
        if ($mdcs.Count -gt 1) {
            $preferred = $mdcs | Where-Object { $_.Name -match 'README|index|main' } | Select-Object -First 1
            if ($preferred) { return $preferred.FullName }
            return $mdcs[0].FullName
        }
    }
    return $null
}

function Resolve-Mode {
    param(
        [string] $Root,
        [string] $Requested
    )
    if ($Requested -ne 'Auto') { return $Requested }

    foreach ($name in @('scripts', 'references', 'templates')) {
        if (Test-Path -LiteralPath (Join-Path $Root $name)) { return 'Complex' }
    }

    $textFiles = @(Get-ChildItem -LiteralPath $Root -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object {
            $_.FullName -notmatch '[\\/]\.git[\\/]' -and
            $_.FullName -notmatch '[\\/]node_modules[\\/]' -and
            $_.Extension -match '\.(md|mdc|txt|ps1|py|js|ts|json|yml|yaml)$'
        })
    if ($textFiles.Count -gt 3) { return 'Complex' }
    return 'Simple'
}

$skillDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$template = Join-Path $skillDir 'templates\skill-rule-versioning.mdc'
if (-not (Test-Path -LiteralPath $template)) {
    Write-Error "Template not found: $template"
}

$root = (Resolve-Path -LiteralPath $ProjectRoot).Path
$rulesDir = Join-Path $root '.cursor\rules'
$dest = Join-Path $rulesDir 'skill-rule-versioning.mdc'

if (-not (Test-Path -LiteralPath $rulesDir)) {
    New-Item -ItemType Directory -Path $rulesDir -Force | Out-Null
}

if ((Test-Path -LiteralPath $dest) -and -not $Force) {
    Write-Error "Already exists: $dest`nRe-run with -Force to overwrite, or remove the file first."
}

Copy-Item -LiteralPath $template -Destination $dest -Force
Write-Output "OK wrote $dest"

$resolvedMode = Resolve-Mode -Root $root -Requested $Mode
Write-Output "Mode: $resolvedMode"

if (-not $InitVersion) {
    Write-Output 'InitVersion skipped.'
    exit 0
}

$version = '1.0.0'
$date = Get-Today
$installStrings = Get-InstallStrings -SkillDir $skillDir
$mainFile = Find-MainFile -Root $root

$mainContent = $null
$summary = $installStrings.simpleSummaryFallback
if ($mainFile -and (Test-Path -LiteralPath $mainFile)) {
    $mainContent = Get-Utf8Text -Path $mainFile
    $descSummary = Get-DescriptionSummary -Content $mainContent
    if ($descSummary) { $summary = $descSummary }
}

if ($resolvedMode -eq 'Complex') {
    $versionPath = Join-Path $root 'VERSION'
    $changelogPath = Join-Path $root 'CHANGELOG.md'
    $bullets = Build-InitialChangelogBullets -Root $root -MainFile $mainFile -Strings $installStrings

    if (-not (Test-Path -LiteralPath $versionPath)) {
        Write-Utf8File -Path $versionPath -Content "$version`r`n"
        Write-Output "OK wrote $versionPath"
    }
    else {
        $version = (Get-Utf8Text -Path $versionPath).Trim()
        if (-not $version) { $version = '1.0.0' }
        Write-Output "VERSION exists: $version"
    }

    if (-not (Test-Path -LiteralPath $changelogPath)) {
        $cl = Format-ComplexChangelog -Version $version -Date $date -Bullets $bullets
        Write-Utf8File -Path $changelogPath -Content $cl
        Write-Output "OK wrote $changelogPath (context seed)"
    }
    elseif (-not $NoChangelogRefresh) {
        $clRaw = Get-Utf8Text -Path $changelogPath
        if (Test-ChangelogIsPlaceholder -Content $clRaw -Marker $installStrings.placeholderMarker) {
            $updated = Update-ChangelogAddedSection -Content $clRaw -Version $version -Bullets $bullets
            if ($updated) {
                Write-Utf8File -Path $changelogPath -Content $updated
                Write-Output "OK refreshed placeholder CHANGELOG"
            }
            else {
                $cl = Format-ComplexChangelog -Version $version -Date $date -Bullets $bullets
                Write-Utf8File -Path $changelogPath -Content $cl
                Write-Output "OK rewrote CHANGELOG (could not patch section)"
            }
        }
        else {
            Write-Output "CHANGELOG exists (substantive); not modified"
        }
    }
    else {
        Write-Output "CHANGELOG exists; -NoChangelogRefresh set"
    }

    if ($mainFile) {
        $raw = if ($mainContent) { $mainContent } else { Get-Utf8Text -Path $mainFile }
        $r = Ensure-FrontmatterVersion -Content $raw -Version $version
        if ($r.Changed) {
            Write-Utf8File -Path $mainFile -Content $r.Content
            Write-Output "OK synced version in $mainFile"
        }
        else {
            Write-Output "Main file already has version: $mainFile"
        }
    }
    else {
        Write-Output 'WARN: no main file found to sync frontmatter version.'
    }
}
else {
    if (-not $mainFile) {
        Write-Output 'WARN: Simple mode but no main file (SKILL.md / RULE.md / AGENTS.md / single .mdc); skip seed.'
        exit 0
    }
    $raw = if ($mainContent) { $mainContent } else { Get-Utf8Text -Path $mainFile }
    $r1 = Ensure-FrontmatterVersion -Content $raw -Version $version
    $content = $r1.Content
    $r2 = Ensure-VersionRecordSection -Content $content -Version $version -Date $date -Summary $summary
    $content = $r2.Content
    if ($r1.Changed -or $r2.Changed) {
        Write-Utf8File -Path $mainFile -Content $content
        Write-Output "OK seeded version metadata in $mainFile"
    }
    else {
        Write-Output "Main file already versioned: $mainFile"
    }
}

Write-Output "Done. Baseline $version ($resolvedMode)"
Write-Output 'NOTE: Agent should enrich CHANGELOG / version record from conversation context before handoff (see references/initial-changelog-checklist.md).'

# Read-only project board consistency validator. Never writes to the target repository.
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$RepoRoot,
  [switch]$Detailed,
  [string]$SkillDir,
  [string]$ConfigDefaultsPath,
  [string]$ConfigLocalPath
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if (-not $SkillDir) { $SkillDir = Split-Path -Parent $PSScriptRoot }
if (-not $ConfigDefaultsPath) { $ConfigDefaultsPath = Join-Path $SkillDir 'config.defaults.json' }
if (-not $ConfigLocalPath) { $ConfigLocalPath = Join-Path $SkillDir 'config.local.json' }
. (Join-Path $PSScriptRoot 'ProjectBoardConfig.ps1')
Assert-ProjectBoardNoReparsePoint -Root $RepoRoot
$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path
Assert-ProjectBoardNoReparsePoint -Root $RepoRoot

$config = Get-ProjectBoardConfig -DefaultsPath $ConfigDefaultsPath -LocalPath $ConfigLocalPath
$dirs = ConvertTo-ProjectBoardMap (Get-ProjectBoardValue $config 'directories' @{})
$board = ConvertTo-ProjectBoardMap (Get-ProjectBoardValue $config 'board' @{})
$taskMgmt = ConvertTo-ProjectBoardMap (Get-ProjectBoardValue $config 'taskManagement' @{})
$validation = ConvertTo-ProjectBoardMap (Get-ProjectBoardValue $config 'validation' @{})
$projectProfile = [string](Get-ProjectBoardValue $config 'projectProfile' 'standard')

$plans = [string](Get-ProjectBoardValue $dirs 'plans' 'plans')
$docs = [string](Get-ProjectBoardValue $dirs 'docs' 'docs')
$done = [string](Get-ProjectBoardValue $dirs 'doneFile' 'plans/done.md')
$boardFile = [string](Get-ProjectBoardValue $board 'file' 'project.md')
$ruleFile = [string](Get-ProjectBoardValue $board 'ruleFile' '.cursor/rules/project-board.mdc')
$taskFile = [string](Get-ProjectBoardValue $board 'taskBoardFile' 'Task_Board.md')
$taskGuideFile = [string](Get-ProjectBoardValue $board 'taskGuideFile' 'references/task-management.md')
$extra = Get-ProjectBoardStringList (Get-ProjectBoardValue $dirs 'extra' @())
$configuredPaths = @($plans,$docs,$done,$boardFile,$ruleFile,$taskFile,$taskGuideFile) + $extra
foreach ($rel in $configuredPaths) { Assert-ProjectBoardRelativePath -Path ([string]$rel) -Name 'path' }
foreach ($rel in $configuredPaths) {
  Assert-ProjectBoardNoReparsePoint -Root $RepoRoot -RelativePath ([string]$rel)
  $full = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot ([string]$rel)))
  $prefix = $RepoRoot.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
  if (-not $full.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) { throw "Configured path escapes repository root: $rel" }
}

$taskEnabled = (Get-ProjectBoardValue $taskMgmt 'enabled' $true) -eq $true
$idPrefix = [string](Get-ProjectBoardValue $taskMgmt 'idPrefix' 'TASK')
$requireAcceptance = (Get-ProjectBoardValue $taskMgmt 'requireAcceptanceCriteria' $true) -eq $true
$requireCommit = (Get-ProjectBoardValue $taskMgmt 'requireCommitForCodeTasks' $true) -eq $true
$requireTag = (Get-ProjectBoardValue $taskMgmt 'requireTagForMilestones' $true) -eq $true
$checkGit = (Get-ProjectBoardValue $validation 'checkGit' $true) -eq $true
$checkTaskRefs = (Get-ProjectBoardValue $validation 'checkTaskReferences' $true) -eq $true
$readOnly = (Get-ProjectBoardValue $validation 'readOnly' $true) -eq $true

$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]
$infos = New-Object System.Collections.Generic.List[string]
$checks = New-Object System.Collections.Generic.List[string]

if ($projectProfile -notin @('simple','standard','complex')) { Add-Error "invalid projectProfile: $projectProfile" }

if (-not $readOnly) {
  $warnings.Add('validation.readOnly is not true; validator still runs read-only and never writes')
}

function Add-Check {
  param([string]$Message)
  $script:checks.Add($Message)
}

function Add-Error {
  param([string]$Message)
  $script:errors.Add($Message)
}

function Add-Warning {
  param([string]$Message)
  $script:warnings.Add($Message)
}
function Add-Info {
  param([string]$Message)
  $script:infos.Add($Message)
}

function Invoke-BoardGit {
  param([Parameter(Mandatory = $true)][string[]]$GitArgs)
  # Under $ErrorActionPreference=Stop, git stderr (e.g. non-repo) becomes NativeCommandError.
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    & git @GitArgs 2>$null | Out-Null
    return $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $prev
  }
}

function Test-BoardFile {
  param([string]$Rel)
  if (Test-Path -LiteralPath (Join-Path $RepoRoot $Rel) -PathType Leaf) {
    Add-Check "file: $Rel"
  } else {
    Add-Error "missing file: $Rel"
  }
}

function Test-BoardDirectory {
  param([string]$Rel)
  if (Test-Path -LiteralPath (Join-Path $RepoRoot $Rel) -PathType Container) {
    Add-Check "directory: $Rel"
  } else {
    Add-Error "missing directory: $Rel"
  }
}

function Get-MarkdownTableCells {
  param([string]$Line)
  return @($Line.Trim('|').Split('|') | ForEach-Object { $_.Trim() })
}

Test-BoardFile $boardFile
Test-BoardFile $ruleFile
Test-BoardFile $done
Test-BoardDirectory $plans
Test-BoardDirectory $docs
foreach ($e in $extra) { Test-BoardDirectory ([string]$e) }

$manifestPath = Join-Path $RepoRoot '.project-board/manifest.json'
if (Test-Path -LiteralPath $manifestPath -PathType Leaf) {
  try {
    $manifestData = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($manifestData.managedFiles) {
      foreach ($entry in $manifestData.managedFiles.PSObject.Properties) {
        Assert-ProjectBoardRelativePath -Path ([string]$entry.Name) -Name 'manifest managedFiles path'
        Assert-ProjectBoardNoReparsePoint -Root $RepoRoot -RelativePath ([string]$entry.Name)
        $managedPath = Join-Path $RepoRoot $entry.Name
        if (-not (Test-Path -LiteralPath $managedPath -PathType Leaf)) {
          Add-Warning "managed file is missing: $($entry.Name)"
        } else {
          $actualHash = (Get-FileHash -LiteralPath $managedPath -Algorithm SHA256).Hash.ToLowerInvariant()
          if ($actualHash -ne ([string]$entry.Value).ToLowerInvariant()) {
            Add-Warning "managed file was modified after installation: $($entry.Name)"
          }
        }
      }
      Add-Check 'managed-file manifest verified'
    } else {
      Add-Warning 'managed-file manifest has no managedFiles entries'
    }
  } catch {
    Add-Error "managed-file manifest is invalid: $($_.Exception.Message)"
  }
} else {
  Add-Info 'managed-file manifest unavailable; legacy installation is accepted'
}

if ($taskEnabled) {
  Test-BoardFile $taskFile
  Test-BoardFile $taskGuideFile
}

$boardPath = Join-Path $RepoRoot $boardFile
$taskPath = Join-Path $RepoRoot $taskFile
$rulePath = Join-Path $RepoRoot $ruleFile
$donePath = Join-Path $RepoRoot $done
$taskGuidePath = Join-Path $RepoRoot $taskGuideFile

$currentStageName = $null
$currentStagePlanRel = $null
if (Test-Path -LiteralPath $boardPath -PathType Leaf) {
  $txt = Get-Content -LiteralPath $boardPath -Raw -Encoding UTF8
  if ($txt -notmatch '(?m)^# 项目看板\s*$') {
    Add-Error 'project board missing expected H1'
  }
  $expected = @('项目目标', '当前状态', '关键决策', '待办', '风险', '下一步')
  $heads = @(
    [regex]::Matches($txt, '(?m)^## (.+)$') | ForEach-Object { $_.Groups[1].Value.Trim() }
  )
  if (($heads -join '|') -ne ($expected -join '|')) {
    Add-Error 'project board H2 headings/order invalid'
  }
  if ($txt -notmatch [regex]::Escape(($done -replace '\\', '/'))) {
    Add-Error 'project board missing done archive link'
  }
  if ($taskEnabled -and ($txt -notmatch [regex]::Escape($taskFile))) {
    Add-Warning 'project board does not link Task_Board.md'
  }
  $stageMatch = [regex]::Match($txt, '(?m)^-\s*阶段[：:]\s*(.+?)\s*$')
  if ($stageMatch.Success) {
    $currentStageName = $stageMatch.Groups[1].Value.Trim()
    Add-Check "current stage: $currentStageName"
  } else {
    Add-Warning 'project board 当前状态 missing 阶段 field'
  }
  $planLinkMatch = [regex]::Match($txt, '(?m)^-\s*本阶段计划[：:].*?\[([^\]]+)\]\(([^)]+)\)')
  if ($planLinkMatch.Success) {
    $currentStagePlanRel = ($planLinkMatch.Groups[2].Value -replace '\\', '/').Trim()
    if ($currentStagePlanRel -match '^(?:[a-zA-Z]:)?[\\/]' -or $currentStagePlanRel.Contains('..')) {
      Add-Error "stage plan link must be a repo-relative path without ..: $currentStagePlanRel"
    } else {
      Test-BoardFile $currentStagePlanRel
    }
  } else {
    Add-Warning 'project board 当前状态 missing 本阶段计划 link'
  }
}

if (Test-Path -LiteralPath $rulePath -PathType Leaf) {
  $rule = Get-Content -LiteralPath $rulePath -Raw -Encoding UTF8
  if ($rule -notmatch '(?m)^alwaysApply:\s*true\s*$') {
    Add-Error 'rule alwaysApply must be true'
  }
  if ($rule -match '\{\{[A-Z_]+\}\}') {
    Add-Error 'rule has unresolved template placeholders'
  }
}

$tasks = @{}
$deps = @{}
$doneArchiveText = $null
if (Test-Path -LiteralPath $donePath -PathType Leaf) {
  $doneArchiveText = Get-Content -LiteralPath $donePath -Raw -Encoding UTF8
}

if ($taskEnabled -and (Test-Path -LiteralPath $taskPath -PathType Leaf)) {
  $escapedPrefix = [regex]::Escape($idPrefix)
  $taskIdPattern = "^\|\s*($escapedPrefix-[0-9]+)\s*\|(.+)$"
  $validStatuses = @('TODO', 'IN_PROGRESS', 'BLOCKED', 'REVIEW', 'DONE', 'DEFERRED', 'CANCELLED')
  $lines = Get-Content -LiteralPath $taskPath -Encoding UTF8
  $taskListStarted = $false

  foreach ($line in $lines) {
    if ($line.Trim() -eq '## 任务列表') { $taskListStarted = $true; continue }
    if ($taskListStarted -and $line -match '^##\s+' -and $line.Trim() -ne '## 任务列表') { $taskListStarted = $false }
    if (-not $taskListStarted) { continue }
    if ($line -match '^\|\s*Task ID') { continue }
    if ($line -notmatch '^\|') { continue }
    $cells = Get-MarkdownTableCells $line
    if ($cells.Count -eq 0 -or $cells[0] -match '^[-: ]+$') { continue }
    $taskMatch = [regex]::Match($line, $taskIdPattern)
    if (-not $taskMatch.Success) {
      if ($cells[0] -match ('^' + [regex]::Escape($idPrefix))) { Add-Error "malformed task ID in row: $($cells[0])" }
      elseif ($cells[0] -notmatch '^Task ID$') { Add-Warning "unrecognized task table row: $($cells[0])" }
      continue
    }

    $id = $taskMatch.Groups[1].Value
    if ($tasks.ContainsKey($id)) {
      Add-Error "duplicate task ID: $id"
      continue
    }

    $legacyNoGate = $false
    if ($cells.Count -eq 14) {
      $legacyNoGate = $true
      Add-Warning "task row missing 门禁 column (legacy 14-col); treating as 否: $id"
    } elseif ($cells.Count -ne 15) {
      Add-Error "task row must have exactly 15 columns (found $($cells.Count)): $id"
      continue
    }

    $status = $cells[5]
    $gate = if ($legacyNoGate) { '否' } else { $cells[6] }
    $stage = $cells[2]
    $depCell = if ($legacyNoGate) { $cells[7] } else { $cells[8] }
    $acceptance = if ($legacyNoGate) { $cells[9] } else { $cells[10] }
    $commit = if ($legacyNoGate) { $cells[10] } else { $cells[11] }
    $tag = if ($legacyNoGate) { $cells[11] } else { $cells[12] }
    $type = if ($legacyNoGate) { $cells[13] } else { $cells[14] }

    $tasks[$id] = @{
      cells = $cells
      status = $status
      gate = $gate
      stage = $stage
      legacyNoGate = $legacyNoGate
      commit = $commit
      tag = $tag
    }

    if ($status -notin $validStatuses) {
      Add-Error "invalid status for ${id}: $status"
    }
    if ($gate -notin @('是', '否')) {
      Add-Error "invalid 门禁 value for ${id}: $gate (expected 是 or 否)"
    }

    if ($requireAcceptance -and ([string]::IsNullOrWhiteSpace($acceptance) -or $acceptance -eq '—')) {
      Add-Warning "acceptance criteria missing: $id"
    }
    $validTypes = @('普通','代码','里程碑','代码,里程碑','代码，里程碑')
    if ($type -notin $validTypes) { Add-Error "invalid task type for ${id}: $type" }

    $deps[$id] = @()
    if ($depCell -and $depCell -ne '—') {
      $deps[$id] = @($depCell -split ',\s*')
    }

    if ($status -eq 'DONE') {
      if ($requireCommit -and ($type -match '代码') -and ($commit -eq '—' -or [string]::IsNullOrWhiteSpace($commit))) {
        Add-Warning "DONE code task has no Commit reference: $id"
      }
      if ($requireTag -and ($type -match '里程碑') -and ($tag -eq '—' -or [string]::IsNullOrWhiteSpace($tag))) {
        Add-Warning "DONE milestone task has no Tag reference: $id"
      }
      if ($null -eq $doneArchiveText -or $doneArchiveText -notmatch [regex]::Escape($id)) {
        Add-Warning "DONE task missing from archive: $id"
      }
    }
  }

  # Validate append-only status history. Legacy tasks without history remain valid but are reported as INFO.
  $historyHeader = '| Task ID | 变更类型 | 原状态 | 新状态 | 变更时间 | 原因/授权依据 |'
  $historyRows = @()
  $historyStarted = $false
  $historyIdPattern = '^\|\s*' + [regex]::Escape($idPrefix) + '-'
  foreach ($line in $lines) {
    if ($line.Trim() -eq '## 状态变更记录') { $historyStarted = $true; continue }
    if ($historyStarted -and $line -match '^\|\s*Task ID\s*\|') { continue }
    if ($historyStarted -and $line -match '^\|[-:\s|]+\|?$') { continue }
    if ($historyStarted -and $line -match $historyIdPattern) {
      $historyRows += ,(Get-MarkdownTableCells $line)
    }
    if ($historyStarted -and $line -match '^##\s+' -and $line.Trim() -ne '## 状态变更记录') { $historyStarted = $false }
  }

  $allowedNext = @{
    TODO=@('IN_PROGRESS','DEFERRED','CANCELLED')
    IN_PROGRESS=@('BLOCKED','REVIEW','DEFERRED','CANCELLED')
    BLOCKED=@('IN_PROGRESS','DEFERRED','CANCELLED')
    REVIEW=@('DONE','IN_PROGRESS','BLOCKED')
    DEFERRED=@('TODO','IN_PROGRESS','CANCELLED')
    DONE=@()
    CANCELLED=@()
  }
  $historyByTask = @{}
  $lastTimestampByTask = @{}
  foreach ($row in $historyRows) {
    if ($row.Count -ne 6) {
      Add-Error "status history row must have exactly 6 columns: $($row -join ' | ')"
      continue
    }
    $hid=$row[0]; $event=$row[1]; $from=$row[2]; $to=$row[3]; $when=$row[4]; $reason=$row[5]
    if (-not $tasks.ContainsKey($hid)) { Add-Error "status history references unknown task: $hid"; continue }
    if ($to -notin $validStatuses) { Add-Error "invalid new status in history for ${hid}: $to"; continue }
    $parsedTimestamp = [DateTimeOffset]::MinValue
    $timestampPattern = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,7})?(?:Z|[+-]\d{2}:\d{2})?$'
    $timestampValid = $when -match $timestampPattern -and [DateTimeOffset]::TryParse(
      $when,
      [System.Globalization.CultureInfo]::InvariantCulture,
      [System.Globalization.DateTimeStyles]::AllowWhiteSpaces,
      [ref]$parsedTimestamp
    )
    if (-not $timestampValid) {
      Add-Error "invalid status history timestamp for ${hid}: $when (expected ISO 8601 date-time)"
    } elseif ($lastTimestampByTask.ContainsKey($hid) -and $parsedTimestamp.UtcDateTime -lt $lastTimestampByTask[$hid].UtcDateTime) {
      Add-Error "status history timestamps are out of order for ${hid}: $when"
    } else {
      $lastTimestampByTask[$hid] = $parsedTimestamp
    }
    if (-not $historyByTask.ContainsKey($hid)) { $historyByTask[$hid]=New-Object System.Collections.ArrayList }
    $eventCount = $historyByTask[$hid].Count
    if ($event -eq '创建') {
      if ($eventCount -gt 0 -or $from -ne '—' -or $to -ne 'TODO') {
        Add-Error "invalid task creation history event: $hid (must be the first event: — -> TODO)"
      }
    } elseif ($event -eq '状态变更') {
      if ($eventCount -eq 0) {
        Add-Error "task status history must begin with a creation event: $hid"
      }
      if ($from -notin $validStatuses) {
        Add-Error "invalid old status in history for ${hid}: $from"
      } elseif ($eventCount -gt 0) {
        $previous=$historyByTask[$hid][$eventCount-1]
        if ($previous[3] -ne $from) { Add-Error "discontinuous status history for ${hid}: expected $($previous[3]), found $from" }
      }
      if ($from -in @('DONE','CANCELLED')) {
        if ($to -notin @('TODO','IN_PROGRESS')) {
          Add-Error "reopened terminal task ${hid} must return to TODO or IN_PROGRESS"
        }
        if ([string]::IsNullOrWhiteSpace($reason) -or $reason -notmatch '用户授权') {
          Add-Error "reopening terminal task ${hid} requires reason containing 用户授权 (explicit user authorization) in history"
        }
      } elseif ($from -in $allowedNext.Keys -and $to -notin $allowedNext[$from]) {
        Add-Error "illegal status transition for ${hid}: $from -> $to"
      }
    } else {
      Add-Error "invalid status history event type for ${hid}: $event"
    }
    [void]$historyByTask[$hid].Add($row)
  }
  foreach ($hid in $historyByTask.Keys) {
    $events=$historyByTask[$hid]
    if ($events.Count -gt 0 -and $events[0][1] -ne '创建') {
      Add-Error "task status history must begin with a creation event: $hid"
    }
    if ($events.Count -gt 0 -and $events[$events.Count-1][3] -ne $tasks[$hid].status) {
      Add-Error "latest status history does not match Task_Board status for ${hid}"
    }
  }
  $legacyCount=0
  foreach ($hid in $tasks.Keys) { if (-not $historyByTask.ContainsKey($hid)) { $legacyCount++ } }
  if ($legacyCount -gt 0) { Add-Info "$legacyCount task(s) have no status history; legacy baseline is accepted" }
  Add-Check "status history: $($historyRows.Count) event(s) parsed"

  if ($currentStageName) {
    $gateTasks = @($tasks.Keys | Where-Object { $tasks[$_].stage -eq $currentStageName -and $tasks[$_].gate -eq '是' })
    if ($gateTasks.Count -eq 0) {
      Add-Warning "current stage '$currentStageName' has no 门禁=是 tasks; empty gate blocks release unless user authorizes"
    } else {
      $openGate = @($gateTasks | Where-Object { $tasks[$_].status -notin @('DONE', 'CANCELLED') })
      if ($openGate.Count -eq 0) {
        Add-Info "stage gate satisfied for '$currentStageName'; await user confirmation before advancing"
      } else {
        Add-Check "stage gate open: $($openGate.Count) unfinished 门禁 task(s) in '$currentStageName'"
      }
    }
  }

  if ($checkTaskRefs) {
    foreach ($id in $deps.Keys) {
      foreach ($dep in $deps[$id]) {
        if (-not $tasks.ContainsKey($dep)) {
          Add-Error "unknown dependency $dep referenced by $id"
        }
        if ($dep -eq $id) {
          Add-Error "self dependency: $id"
        }
      }
    }

    foreach ($id in $deps.Keys) {
      $currentStatus = $tasks[$id].status
      if ($currentStatus -notin @('IN_PROGRESS', 'REVIEW', 'DONE')) { continue }
      foreach ($dep in $deps[$id]) {
        if ($tasks.ContainsKey($dep) -and $tasks[$dep].status -ne 'DONE') {
          Add-Error "prerequisite $dep is not DONE while $id is $currentStatus"
        }
      }
    }

    $visiting = @{}
    $visited = @{}
    function Visit-TaskDependency {
      param([string]$Id)
      if ($visiting.ContainsKey($Id)) {
        Add-Error "dependency cycle includes $Id"
        return
      }
      if ($visited.ContainsKey($Id)) { return }
      $visiting[$Id] = $true
      foreach ($d in $deps[$Id]) {
        if ($tasks.ContainsKey($d)) {
          Visit-TaskDependency -Id $d
        }
      }
      $visiting.Remove($Id)
      $visited[$Id] = $true
    }
    foreach ($id in $tasks.Keys) {
      Visit-TaskDependency -Id $id
    }
  }

  Add-Check "tasks: $($tasks.Count) parsed"
}

if ($checkGit) {
  $git = Get-Command git -ErrorAction SilentlyContinue
  if ($null -eq $git) {
    Add-Info 'Git executable unavailable; Commit/Tag checks skipped'
  } else {
    $insideWorkTree = (Invoke-BoardGit -GitArgs @('-C', $RepoRoot, 'rev-parse', '--is-inside-work-tree')) -eq 0
    if (-not $insideWorkTree) { Add-Info 'target is not a Git working tree; Commit/Tag checks skipped' }
    if ($insideWorkTree) {
    foreach ($id in $tasks.Keys) {
      $commitText = $tasks[$id].commit
      $tagText = $tasks[$id].tag
      if ($commitText -and $commitText -ne '—') {
        foreach ($sha in ($commitText -split ',\s*')) {
          if ($sha -notmatch '^(?:[0-9a-fA-F]{40}|[0-9a-fA-F]{64})$') {
            Add-Warning "Commit reference is not a full SHA for ${id}: $sha"
            continue
          }
          if ((Invoke-BoardGit -GitArgs @('-C', $RepoRoot, 'cat-file', '-e', "$sha^{commit}")) -ne 0) {
            Add-Warning "Commit cannot be verified for ${id}: $sha"
          }
        }
      }
      if ($tagText -and $tagText -ne '—') {
        foreach ($tagName in ($tagText -split ',\s*')) {
          if ((Invoke-BoardGit -GitArgs @('-C', $RepoRoot, 'rev-parse', '-q', '--verify', "refs/tags/$tagName")) -ne 0) {
            Add-Warning "Tag cannot be verified for ${id}: $tagName"
          }
        }
      }
    }
    Add-Check 'Git reference checks completed'
    }
  }
}

$status = if ($errors.Count -gt 0) {
  'ERROR'
} elseif ($warnings.Count -gt 0) {
  'WARNING'
} elseif ($infos.Count -gt 0) {
  'INFO'
} else {
  'PASS'
}

$result = [ordered]@{
  ok        = ($errors.Count -eq 0)
  status    = $status
  severityCounts = [ordered]@{ ERROR=$errors.Count; WARNING=$warnings.Count; INFO=$infos.Count; PASS=$(if ($errors.Count -eq 0 -and $warnings.Count -eq 0 -and $infos.Count -eq 0) { 1 } else { 0 }) }
  projectProfile = $projectProfile
  checks    = @($checks)
  errors    = @($errors)
  warnings  = @($warnings)
  infos     = @($infos)
  readOnly  = $true
}

if ($Detailed -or $errors.Count -gt 0 -or $warnings.Count -gt 0) {
  $result | ConvertTo-Json -Depth 8
} else {
  $result | ConvertTo-Json -Depth 5
}

if ($errors.Count -gt 0) { exit 2 }
if ($warnings.Count -gt 0) { exit 1 }
if ($infos.Count -gt 0) { exit 0 }
exit 0

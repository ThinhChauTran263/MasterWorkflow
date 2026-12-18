#Requires -Version 7
<#
.SYNOPSIS
  Install, update or check one language of the agent-principles kit in a project.
.DESCRIPTION
  Same behaviour as scripts/install-principles.sh.
  Copy map (source = <kit>/agent-principles/<Lang>): AGENTS.master.md -> AGENTS.md, NN-*.md -> .agents/rules/,
  prompt-template.md and roles-catalog.md -> .agents/. Stale kit files from older installs are removed.
  -Check writes nothing and reports every file that differs from the kit source.
  -Force overwrites an AGENTS.md that is not a kit file, and existing adapter files.
  -WithAdapters also copies CLAUDE.md, GEMINI.md, .aider.conf.yml, .github/copilot-instructions.md,
  .cursor/rules/*.mdc and .kiro/steering/*.md.
  Exit: 0 ok, 1 drift (check mode), 2 usage error or blocked.
.EXAMPLE
  pwsh -NoProfile -File scripts/install-principles.ps1 -Lang EN -Target D:\Projects\App -WithAdapters
#>
[CmdletBinding()]
param(
  [string]$Lang = 'EN',
  [string]$Target = '.',
  [switch]$Check,
  [switch]$Force,
  [switch]$WithAdapters
)
$ErrorActionPreference = 'Stop'

function Out-Line([string]$Text) { [Console]::Out.WriteLine($Text) }
function Stop-Blocked([string]$Text) { [Console]::Error.WriteLine("INSTALL: BLOCKED - $Text"); exit 2 }

if ($Lang -cnotin @('EN', 'VN')) { Stop-Blocked "-Lang must be EN or VN, got '$Lang'" }
$kit = Split-Path -Parent $PSScriptRoot
$src = Join-Path $kit "agent-principles/$Lang"
if (-not (Test-Path -LiteralPath (Join-Path $src 'AGENTS.master.md') -PathType Leaf)) {
  Stop-Blocked "source not found: $(Join-Path $src 'AGENTS.master.md')"
}
if (-not (Test-Path -LiteralPath $Target -PathType Container)) { Stop-Blocked "target dir not found: $Target" }
$targetRoot = (Resolve-Path -LiteralPath $Target).ProviderPath

function Get-Line1([string]$Path) {
  $first = Get-Content -LiteralPath $Path -TotalCount 1
  if ($null -eq $first) { return '' }
  return ([string]$first).TrimEnd("`r")
}
function Test-KitFile([string]$Path) {
  (Test-Path -LiteralPath $Path -PathType Leaf) -and (Get-Line1 $Path).StartsWith('<!-- @principles-v', [StringComparison]::Ordinal)
}
function Test-KitMaster([string]$Path) { (Test-KitFile $Path) -and (Get-Line1 $Path).Contains('@master-agents') }
function Get-Text([string]$Path) { ([string](Get-Content -LiteralPath $Path -Raw)) -replace "`r`n", "`n" }
function Test-SameText([string]$Source, [string]$Dest) {
  (Test-Path -LiteralPath $Dest -PathType Leaf) -and ((Get-Text $Source) -ceq (Get-Text $Dest))
}
function Join-Rel([string]$Rel) { Join-Path $targetRoot $Rel }

$pairs = [System.Collections.Generic.List[object]]::new()
$pairs.Add([pscustomobject]@{ Src = Join-Path $src 'AGENTS.master.md'; Dst = 'AGENTS.md' })
$roleNames = @(Get-ChildItem -LiteralPath $src -File -Filter '*.md' |
  Where-Object { $_.Name -match '^\d{2}-.+\.md$' } | Sort-Object Name | ForEach-Object Name)
foreach ($name in $roleNames) { $pairs.Add([pscustomobject]@{ Src = Join-Path $src $name; Dst = ".agents/rules/$name" }) }
$pairs.Add([pscustomobject]@{ Src = Join-Path $src 'prompt-template.md'; Dst = '.agents/prompt-template.md' })
$pairs.Add([pscustomobject]@{ Src = Join-Path $src 'roles-catalog.md'; Dst = '.agents/roles-catalog.md' })

$comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
$targetIsKit = [string]::Equals($targetRoot.TrimEnd('\', '/'), $kit.TrimEnd('\', '/'), $comparison)
$adapters = @()
if ($WithAdapters -and -not $targetIsKit) {
  $adapters += 'CLAUDE.md', 'GEMINI.md', '.aider.conf.yml', '.github/copilot-instructions.md'
  foreach ($dir in @('.cursor/rules', '.kiro/steering')) {
    $full = Join-Path $kit $dir
    if (Test-Path -LiteralPath $full -PathType Container) {
      $filter = if ($dir -eq '.cursor/rules') { '*.mdc' } else { '*.md' }
      $adapters += Get-ChildItem -LiteralPath $full -File -Filter $filter | Sort-Object Name | ForEach-Object { "$dir/$($_.Name)" }
    }
  }
}

# Stale kit files: tagged rule files that are not in the source set, a tagged AGENTS.en.md, and the
# v1 leftovers (old catalog copies, checksum files, NN-*.en.md rule files) once AGENTS.md is a kit file.
function Get-StaleFiles {
  $found = [System.Collections.Generic.List[string]]::new()
  $rulesDir = Join-Rel '.agents/rules'
  if (Test-Path -LiteralPath $rulesDir -PathType Container) {
    foreach ($file in Get-ChildItem -LiteralPath $rulesDir -File -Filter '*.md') {
      if ((Test-KitFile $file.FullName) -and ($roleNames -cnotcontains $file.Name)) { $found.Add(".agents/rules/$($file.Name)") }
    }
  }
  if (Test-KitMaster (Join-Rel 'AGENTS.en.md')) { $found.Add('AGENTS.en.md') }
  if (Test-KitMaster (Join-Rel 'AGENTS.md')) {
    $enMaster = Join-Rel 'AGENTS.en.md'
    if ((Test-Path -LiteralPath $enMaster -PathType Leaf) -and (Get-Line1 $enMaster).StartsWith('# AGENTS.en.md — ', [StringComparison]::Ordinal)) {
      $found.Add('AGENTS.en.md')
    }
    $legacy = @('.agents/rules/roles-catalog.md', '.agents/rules/roles-catalog.en.md',
      '.agents/locks/principles.sha256', '.agents/locks/principles.en.sha256')
    $legacy += $roleNames | ForEach-Object { ".agents/rules/$($_ -replace '\.md$', '.en.md')" }
    foreach ($rel in $legacy) { if (Test-Path -LiteralPath (Join-Rel $rel) -PathType Leaf) { $found.Add($rel) } }
  }
  return @($found | Sort-Object -Unique)
}

if ($Check) {
  $drift = 0
  $count = 0
  foreach ($pair in $pairs) {
    $count++
    if (-not (Test-SameText $pair.Src (Join-Rel $pair.Dst))) { Out-Line "CHECK: drift $($pair.Dst)"; $drift++ }
  }
  foreach ($rel in $adapters) {
    $count++
    if (-not (Test-SameText (Join-Path $kit $rel) (Join-Rel $rel))) { Out-Line "CHECK: drift $rel (adapter)"; $drift++ }
  }
  foreach ($rel in Get-StaleFiles) { Out-Line "CHECK: drift $rel (stale kit file, removed by install)"; $drift++ }
  if ($drift -eq 0) { Out-Line "CHECK: OK ($count files, lang=$Lang)"; exit 0 }
  Out-Line "CHECK: DRIFT ($drift)"
  exit 1
}

$agentsFile = Join-Rel 'AGENTS.md'
if ((Test-Path -LiteralPath $agentsFile -PathType Leaf) -and -not (Test-KitMaster $agentsFile) -and -not $Force) {
  Stop-Blocked "$agentsFile is not a kit file (use -Force)"
}

New-Item -ItemType Directory -Force -Path (Join-Rel '.agents/rules') | Out-Null
foreach ($pair in $pairs) { Copy-Item -LiteralPath $pair.Src -Destination (Join-Rel $pair.Dst) -Force }
$count = $pairs.Count

foreach ($rel in $adapters) {
  $dest = Join-Rel $rel
  if ((Test-Path -LiteralPath $dest -PathType Leaf) -and -not $Force) {
    if (-not (Test-SameText (Join-Path $kit $rel) $dest)) { Out-Line "INSTALL: kept existing $rel" }
    continue
  }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
  Copy-Item -LiteralPath (Join-Path $kit $rel) -Destination $dest -Force
  $count++
}

foreach ($rel in Get-StaleFiles) {
  Remove-Item -LiteralPath (Join-Rel $rel) -Force
  Out-Line "INSTALL: removed $rel"
}
$locks = Join-Rel '.agents/locks'
if ((Test-Path -LiteralPath $locks -PathType Container) -and -not (Get-ChildItem -LiteralPath $locks -Force)) {
  Remove-Item -LiteralPath $locks -Force
  Out-Line 'INSTALL: removed .agents/locks/'
}

Out-Line "INSTALL: OK ($count files, lang=$Lang) -> $targetRoot"
exit 0

<#
.SYNOPSIS
  Install the family-trip-planner skill on Windows (PowerShell 5.1 or PowerShell 7).

.EXAMPLE
  .\install.ps1                      # install for every supported tool found
  .\install.ps1 -Target claude       # Claude Code only
  .\install.ps1 -Target zip          # build dist\family-trip-planner.zip for the Claude app
  .\install.ps1 -Target prompt       # build dist\PROMPT.md for any chat model
  .\install.ps1 -Target codex -Project
  .\install.ps1 -Dir D:\my-skills
  .\install.ps1 -Target all -Uninstall

  If scripts are blocked, run:  powershell -ExecutionPolicy Bypass -File .\install.ps1
  or just double-click install.cmd.
#>
[CmdletBinding()]
param(
  [ValidateSet('auto', 'claude', 'codex', 'gemini', 'agents', 'workbuddy', 'all', 'zip', 'prompt')]
  [string]$Target = 'auto',
  [switch]$Project,
  [string]$Dir = '',
  [switch]$Force,
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$SkillName = 'family-trip-planner'
$SrcDir = $PSScriptRoot
$Files = @('SKILL.md', 'LICENSE')
$UserHome = [Environment]::GetFolderPath('UserProfile')
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path (Join-Path $SrcDir 'SKILL.md'))) {
  throw "SKILL.md not found next to this script ($SrcDir)."
}

function Get-ToolHome([string]$Tool) {
  switch ($Tool) {
    'claude'    { if ($env:CLAUDE_CONFIG_DIR) { return $env:CLAUDE_CONFIG_DIR } else { return (Join-Path $UserHome '.claude') } }
    'codex'     { if ($env:CODEX_HOME) { return $env:CODEX_HOME } else { return (Join-Path $UserHome '.codex') } }
    'gemini'    { return (Join-Path $UserHome '.gemini') }
    'agents'    { return (Join-Path $UserHome '.agents') }
    'workbuddy' { return (Join-Path $UserHome '.workbuddy') }
  }
}

function Get-SkillsDir([string]$Tool) {
  # WorkBuddy only reads skills from the home folder.
  if ($Project -and $Tool -ne 'workbuddy') {
    return (Join-Path (Join-Path (Get-Location).Path ".$Tool") 'skills')
  }
  return (Join-Path (Get-ToolHome $Tool) 'skills')
}

function Install-To([string]$Base) {
  $dest = Join-Path $Base $SkillName
  if ($Uninstall) {
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest; Write-Host "Removed  $dest" }
    else { Write-Host "Not found $dest" }
    return
  }
  New-Item -ItemType Directory -Force -Path $Base | Out-Null
  if (Test-Path $dest) {
    if ($Force) { Remove-Item -Recurse -Force $dest }
    else {
      # Keep backups outside the skills folder, or the tool would load them as a second copy.
      $backupRoot = Join-Path (Split-Path $Base -Parent) '.skill-backups'
      New-Item -ItemType Directory -Force -Path $backupRoot | Out-Null
      $stamp = Get-Date -Format 'yyyyMMddHHmmss'
      $backup = Join-Path $backupRoot "$SkillName-$stamp"
      $n = 1
      while (Test-Path $backup) { $backup = Join-Path $backupRoot "$SkillName-$stamp-$n"; $n++ }
      Move-Item $dest $backup
      Write-Host "Backed up the old version to $backup"
    }
  }
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  foreach ($f in $Files) {
    $src = Join-Path $SrcDir $f
    if (Test-Path $src) { Copy-Item $src (Join-Path $dest $f) }
  }
  Write-Host "Installed $dest"
}

function Build-Zip {
  $distDir = Join-Path $SrcDir 'dist'
  New-Item -ItemType Directory -Force -Path $distDir | Out-Null
  $out = Join-Path $distDir "$SkillName.zip"
  if (Test-Path $out) { Remove-Item -Force $out }
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  # Build entries by hand so the paths use forward slashes on every PowerShell version.
  $zip = [System.IO.Compression.ZipFile]::Open($out, [System.IO.Compression.ZipArchiveMode]::Create)
  try {
    foreach ($f in $Files) {
      $src = Join-Path $SrcDir $f
      if (Test-Path $src) {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $src, "$SkillName/$f") | Out-Null
      }
    }
  } finally { $zip.Dispose() }
  Write-Host "Built $out"
  Write-Host "Upload it in the Claude app: Customize > Skills > + > Create skill > Upload a skill."
}

function Build-Prompt {
  $distDir = Join-Path $SrcDir 'dist'
  New-Item -ItemType Directory -Force -Path $distDir | Out-Null
  $out = Join-Path $distDir 'PROMPT.md'
  $text = [System.IO.File]::ReadAllText((Join-Path $SrcDir 'SKILL.md'), [System.Text.Encoding]::UTF8)
  # Drop the YAML front matter (the first block between two '---' lines).
  $body = [regex]::Replace($text, '\A---\r?\n[\s\S]*?\r?\n---\r?\n\s*', '')
  # The intro line is stored as \u escapes so this file stays plain ASCII for Windows PowerShell 5.1.
  $intro = [regex]::Unescape('\u8bf7\u5728\u672c\u6b21\u5bf9\u8bdd\u4e2d\u6309\u4e0b\u9762\u7684\u8bf4\u660e\u5de5\u4f5c\u3002\u6ca1\u6709\u8054\u7f51\u3001\u6587\u6863\u6216\u63d0\u9192\u5de5\u5177\u65f6\uff0c\u6309\u300c\u5de5\u5177\u4e0d\u5168\u65f6\u600e\u4e48\u529e\u300d\u4e00\u8282\u7684\u66ff\u4ee3\u505a\u6cd5\u5904\u7406\u3002')
  [System.IO.File]::WriteAllText($out, "$intro`n`n$body", $Utf8NoBom)
  Write-Host "Built $out"
  Write-Host "Paste its content into the system prompt / custom instructions of any chat model."
}

if ($Dir) {
  Install-To $Dir
  exit 0
}

switch ($Target) {
  'zip'    { Build-Zip }
  'prompt' { Build-Prompt }
  'all'    { foreach ($t in 'claude', 'codex', 'gemini', 'agents', 'workbuddy') { Install-To (Get-SkillsDir $t) } }
  'auto' {
    $found = $false
    foreach ($t in 'claude', 'codex', 'gemini', 'workbuddy') {
      if (Test-Path (Get-ToolHome $t)) { Install-To (Get-SkillsDir $t); $found = $true }
    }
    if (-not $found) {
      Write-Host 'No supported tool found (looked for .claude, .codex, .gemini, .workbuddy in your user folder).'
      Write-Host 'Pick one with -Target, e.g. .\install.ps1 -Target claude, or run .\install.ps1 -Target prompt.'
      exit 1
    }
  }
  default { Install-To (Get-SkillsDir $Target) }
}

if ($Target -notin @('zip', 'prompt') -and -not $Uninstall) {
  Write-Host 'Done. Start a new session in your AI tool so it picks up the skill.'
}

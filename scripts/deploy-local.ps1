<#
.SYNOPSIS
  Copies the BBBDisenchant addon folder into the local WoW Forever AddOns folder for testing.

.DESCRIPTION
  Mirrors ./BBBDisenchant to <WoW>\_forever_\Interface\AddOns\BBBDisenchant (files removed from
  the repo are removed there too). Then /reload in game to pick up Lua changes; a new or renamed
  file in the TOC needs a full client restart.

  AddOns folder, first match wins:
    -AddOnsPath parameter
    $env:WOW_FOREVER_ADDONS
    the WoW install path from the registry + \_forever_\Interface\AddOns
    C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns

.EXAMPLE
  .\scripts\deploy-local.ps1
#>
param([string]$AddOnsPath)

$ErrorActionPreference = 'Stop'
$addon = 'BBBDisenchant'
$source = Join-Path (Split-Path $PSScriptRoot -Parent) $addon

if (-not $AddOnsPath) { $AddOnsPath = $env:WOW_FOREVER_ADDONS }
if (-not $AddOnsPath) {
  try {
    $wow = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft' -ErrorAction Stop).InstallPath
    # InstallPath may point at a flavour folder (e.g. ...\_retail_\); go up to the WoW root.
    if ((Split-Path $wow -Leaf) -like '_*_') { $wow = Split-Path $wow -Parent }
    $AddOnsPath = Join-Path $wow '_forever_\Interface\AddOns'
  } catch {}
}
if (-not $AddOnsPath -or -not (Test-Path $AddOnsPath)) {
  $AddOnsPath = 'C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns'
}
if (-not (Test-Path $AddOnsPath)) { throw "AddOns folder not found: $AddOnsPath (pass -AddOnsPath or set WOW_FOREVER_ADDONS)" }

$target = Join-Path $AddOnsPath $addon
$version = (Select-String -Path (Join-Path $source "$addon.toc") -Pattern '^## Version:\s*(.+)$').Matches[0].Groups[1].Value.Trim()

# robocopy /MIR: mirror the folder. Exit codes below 8 mean success.
robocopy $source $target /MIR /NJH /NJS /NDL /NP | Out-Host
if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }
$global:LASTEXITCODE = 0

Write-Host "Deployed $addon $version to $target"
Write-Host "In game: /reload (restart the client if you added or renamed files)."

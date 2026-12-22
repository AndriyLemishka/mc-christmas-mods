# ============================================================
# One-command Forge 1.19.2 RPG + Cataclysm client mods installer
# Branch: rpg-cataclysm (v2.0-rpg)
# Usage:
#   irm https://raw.githubusercontent.com/AndriyLemishka/mc-christmas-mods/rpg-cataclysm/install.ps1 | iex
# ============================================================
param(
    [switch]$Standard,
    [string]$McDir = "$env:APPDATA\.minecraft"
)

$ErrorActionPreference = "Stop"
$ModsDir = Join-Path $McDir "mods"

$BaseZipUrl = if ($Standard) {
    "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v1.2/client_mods_standard.zip"
} else {
    "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v1.2/client_mods_optimized.zip"
}
$BossZipUrl = "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v2.0-rpg/rpg_cataclysm_boss.zip"
$EconZipUrl = "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v2.0-rpg/rpg_economy_quests.zip"

$TmpBase = Join-Path $env:TEMP "mc_base_mods.zip"
$TmpBoss = Join-Path $env:TEMP "mc_rpg_boss.zip"
$TmpEcon = Join-Path $env:TEMP "mc_rpg_econ.zip"

Write-Host "=== Minecraft Forge 1.19.2 RPG Mods Installer (v2.0-rpg) ===" -ForegroundColor Cyan
Write-Host "Target folder: $ModsDir"

# 1. Download all packs FIRST
Write-Host "[1/3] Downloading base client mods..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $BaseZipUrl -OutFile $TmpBase -UseBasicParsing
Write-Host "[2/3] Downloading L_Ender's Cataclysm..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $BossZipUrl -OutFile $TmpBoss -UseBasicParsing
Write-Host "[3/3] Downloading Economy, Quests, Artifacts & Backpacks..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $EconZipUrl -OutFile $TmpEcon -UseBasicParsing

if (-not (Test-Path $ModsDir)) {
    New-Item -ItemType Directory -Force -Path $ModsDir | Out-Null
}

# 2. Backup existing jars only AFTER successful downloads
$Existing = Get-ChildItem -Path $ModsDir -Filter "*.jar" -ErrorAction SilentlyContinue
if ($Existing.Count -gt 0) {
    $Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupDir = Join-Path $McDir "mods_backup_$Stamp"
    New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
    $Existing | Move-Item -Destination $BackupDir -Force
    Write-Host "Old mods backed up to: $BackupDir" -ForegroundColor DarkGray
}

# 3. Extract all archives
Write-Host "Extracting mods into $ModsDir ..." -ForegroundColor Green
Expand-Archive -Path $TmpBase -DestinationPath $ModsDir -Force
Expand-Archive -Path $TmpBoss -DestinationPath $ModsDir -Force
Expand-Archive -Path $TmpEcon -DestinationPath $ModsDir -Force
Remove-Item (Join-Path $ModsDir "OptiFine*.jar") -Force -ErrorAction SilentlyContinue
$RpDir = Join-Path $McDir "resourcepacks"
if (-not (Test-Path $RpDir)) { New-Item -ItemType Directory -Force -Path $RpDir | Out-Null }
Invoke-WebRequest -Uri "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v2.0-rpg/ModGuide_UA_RU_v1.zip" -OutFile (Join-Path $RpDir "ModGuide_UA_RU_v1.zip") -UseBasicParsing
$IpnCfgDir = Join-Path $McDir "config\inventoryprofilesnext"
if (-not (Test-Path $IpnCfgDir)) { New-Item -ItemType Directory -Force -Path $IpnCfgDir | Out-Null }
'{"ModSettings":{"first_run":false,"enable_profiles":false,"enable_profiles_ui":false},"GuiSettings":{"enable_profiles_ui":false}}' | Set-Content (Join-Path $IpnCfgDir "inventoryprofiles.json") -Encoding UTF8
$LcCfg = Join-Path $McDir "config\lightmanscurrency-client.lcconfig"
if (Test-Path $LcCfg) {
    (Get-Content $LcCfg -Raw) -replace '(?m)^(\s*button=)152,3','$1-9999,-9999' -replace '(?m)^(\s*buttonCreative=)171,3','$1-9999,-9999' | Set-Content $LcCfg -NoNewline
}
Remove-Item -Force $TmpBase, $TmpBoss, $TmpEcon

$Count = (Get-ChildItem -Path $ModsDir -Filter "*.jar").Count
Write-Host ""
Write-Host "=== DONE! Installed $Count mods (RPG + Cataclysm) ===" -ForegroundColor Cyan
Write-Host "1. Open TLauncher and select: Forge 1.19.2"
Write-Host "2. Multiplayer -> Add Server -> 91.197.6.16:29282"


# ============================================================
# One-command Forge 1.19.2 RPG + Cataclysm client mods installer
# Branch: rpg-cataclysm (v2.0-rpg)
# Usage:
#   irm https://raw.githubusercontent.com/AndriyLemishka/mc-christmas-mods/rpg-cataclysm/install.ps1 | iex
# ============================================================
param(
    [string]$ZipUrl = "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v2.0-rpg/client_mods_rpg_optimized.zip",
    [string]$McDir  = "$env:APPDATA\.minecraft"
)

$ErrorActionPreference = "Stop"
$ModsDir = Join-Path $McDir "mods"
$TmpZip  = Join-Path $env:TEMP "mc_christmas_rpg_mods.zip"

Write-Host "=== Minecraft Forge 1.19.2 RPG Mods Installer (v2.0-rpg) ===" -ForegroundColor Cyan
Write-Host "Target folder: $ModsDir"

# 1. Download FIRST so existing mods are never moved if download fails
Write-Host "Downloading RPG modpack from GitHub Release..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $ZipUrl -OutFile $TmpZip -UseBasicParsing

if (-not (Test-Path $ModsDir)) {
    New-Item -ItemType Directory -Force -Path $ModsDir | Out-Null
}

# 2. Backup existing jars only AFTER successful download
$Existing = Get-ChildItem -Path $ModsDir -Filter "*.jar" -ErrorAction SilentlyContinue
if ($Existing.Count -gt 0) {
    $Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupDir = Join-Path $McDir "mods_backup_$Stamp"
    New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
    $Existing | Move-Item -Destination $BackupDir -Force
    Write-Host "Old mods backed up to: $BackupDir" -ForegroundColor DarkGray
}

# 3. Extract downloaded mods
Write-Host "Extracting mods into $ModsDir ..." -ForegroundColor Green
Expand-Archive -Path $TmpZip -DestinationPath $ModsDir -Force
Remove-Item -Force $TmpZip

$Count = (Get-ChildItem -Path $ModsDir -Filter "*.jar").Count
Write-Host ""
Write-Host "=== DONE! Installed $Count mods (RPG + Cataclysm) ===" -ForegroundColor Cyan
Write-Host "1. Open TLauncher and select: Forge 1.19.2"
Write-Host "2. Multiplayer -> Add Server -> 91.197.6.16:29282"

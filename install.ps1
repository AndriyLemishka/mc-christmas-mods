# ============================================================
# One-command Forge 1.19.2 client mods installer (TLauncher)
# Usage:
#   irm https://raw.githubusercontent.com/AndriyLemishka/mc-christmas-mods/main/install.ps1 | iex
# ============================================================
param(
    [string]$ZipUrl = "https://github.com/AndriyLemishka/mc-christmas-mods/releases/latest/download/client_mods.zip",
    [string]$McDir  = "$env:APPDATA\.minecraft"
)

$ErrorActionPreference = "Stop"
$ModsDir = Join-Path $McDir "mods"
$TmpZip  = Join-Path $env:TEMP "mc_christmas_client_mods.zip"

Write-Host "=== Minecraft Forge 1.19.2 Mods Installer ===" -ForegroundColor Cyan
Write-Host "Target folder: $ModsDir"

if (-not (Test-Path $ModsDir)) {
    New-Item -ItemType Directory -Force -Path $ModsDir | Out-Null
}

# Backup existing jars if folder is not empty
$Existing = Get-ChildItem -Path $ModsDir -Filter "*.jar" -ErrorAction SilentlyContinue
if ($Existing.Count -gt 0) {
    $Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupDir = Join-Path $McDir "mods_backup_$Stamp"
    New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
    $Existing | Move-Item -Destination $BackupDir -Force
    Write-Host "Old mods backed up to: $BackupDir" -ForegroundColor DarkGray
}

Write-Host "Downloading client_mods.zip from GitHub Release..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $ZipUrl -OutFile $TmpZip -UseBasicParsing

Write-Host "Extracting mods into $ModsDir ..." -ForegroundColor Green
Expand-Archive -Path $TmpZip -DestinationPath $ModsDir -Force
Remove-Item -Force $TmpZip

$Count = (Get-ChildItem -Path $ModsDir -Filter "*.jar").Count
Write-Host ""
Write-Host "=== DONE! Installed $Count mods ===" -ForegroundColor Cyan
Write-Host "1. Open TLauncher and select: Forge 1.19.2"
Write-Host "2. Multiplayer -> Add Server -> 91.197.6.16:29282"

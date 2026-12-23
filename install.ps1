# ============================================================
# One-command Forge 1.19.2 HORROR EDITION installer (TLauncher)
# Usage:
#   irm https://raw.githubusercontent.com/AndriyLemishka/mc-christmas-mods/horror-edition/install.ps1 | iex
# ============================================================
param(
    [string]$McDir = "$env:APPDATA\.minecraft"
)

$ErrorActionPreference = "Stop"
$ModsDir = Join-Path $McDir "mods"
$Urls = @(
    "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v3.0-horror/client_mods_horror_base.zip",
    "https://github.com/AndriyLemishka/mc-christmas-mods/releases/download/v3.0-horror/client_mods_horror_pack.zip"
)

Write-Host "=== Minecraft Forge 1.19.2 HORROR EDITION Installer ===" -ForegroundColor Red

if (-not (Test-Path $ModsDir)) {
    New-Item -ItemType Directory -Force -Path $ModsDir | Out-Null
}

# Backup existing jars
$Existing = Get-ChildItem -Path $ModsDir -Filter "*.jar" -ErrorAction SilentlyContinue
if ($Existing.Count -gt 0) {
    $Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupDir = Join-Path $McDir "mods_backup_$Stamp"
    New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
    $Existing | Move-Item -Destination $BackupDir -Force
    Write-Host "Old mods backed up to: $BackupDir" -ForegroundColor DarkGray
}

$Idx = 0
foreach ($Url in $Urls) {
    $Idx++
    $TmpZip = Join-Path $env:TEMP "horror_part_$Idx.zip"
    Write-Host "[$Idx/2] Downloading $(Split-Path $Url -Leaf)..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $Url -OutFile $TmpZip -UseBasicParsing
    Expand-Archive -Path $TmpZip -DestinationPath $ModsDir -Force
    Remove-Item $TmpZip -Force -ErrorAction SilentlyContinue
}

$Installed = (Get-ChildItem -Path $ModsDir -Filter "*.jar").Count
Write-Host ""
Write-Host "=== DONE! Installed $Installed mods (HORROR EDITION) ===" -ForegroundColor Red
Write-Host "1. Open TLauncher and select: Forge 1.19.2"
Write-Host "2. Multiplayer -> Server -> 91.197.6.16:29282"

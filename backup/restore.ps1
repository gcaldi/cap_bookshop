# CAP Bookshop Project - Quick Restore Script
# Run this script to restore the project from backup

param(
    [string]$TargetPath = ".",
    [switch]$SkipInstall
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " CAP Bookshop Project Restoration" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$BackupPath = $PSScriptRoot

# Step 1: Copy files
Write-Host "[1/5] Copying files from backup..." -ForegroundColor Yellow
if ($TargetPath -ne ".") {
    if (-not (Test-Path $TargetPath)) {
        New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
    }
    Copy-Item -Path "$BackupPath\*" -Destination $TargetPath -Recurse -Force -Exclude "RESTORE_GUIDE.md","restore.ps1"
    Set-Location $TargetPath
}
Write-Host "✓ Files copied successfully" -ForegroundColor Green

# Step 2: Install dependencies
if (-not $SkipInstall) {
    Write-Host "[2/5] Installing NPM dependencies..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Dependencies installed successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to install dependencies" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "[2/5] Skipping NPM install (as requested)" -ForegroundColor Gray
}

# Step 3: Clean old database
Write-Host "[3/5] Cleaning old database files..." -ForegroundColor Yellow
Remove-Item "*.db" -ErrorAction SilentlyContinue
Remove-Item "*.sqlite" -ErrorAction SilentlyContinue
Write-Host "✓ Old database files removed" -ForegroundColor Green

# Step 4: Deploy database
Write-Host "[4/5] Deploying database schema and data..." -ForegroundColor Yellow
cds deploy --to sqlite
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Database deployed successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to deploy database" -ForegroundColor Red
    exit 1
}

# Step 5: Verify
Write-Host "[5/5] Verifying installation..." -ForegroundColor Yellow
if (Test-Path "db.sqlite") {
    $dbSize = (Get-Item "db.sqlite").Length
    Write-Host "✓ Database file created ($([math]::Round($dbSize/1KB, 2)) KB)" -ForegroundColor Green
} else {
    Write-Host "✗ Database file not found" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host " Restoration Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Start server:  " -NoNewline
Write-Host "cds watch" -ForegroundColor Yellow
Write-Host "  2. Open browser:  " -NoNewline
Write-Host "http://localhost:4004" -ForegroundColor Yellow
Write-Host "  3. Test APIs:     " -NoNewline
Write-Host "Open test-api.http in VS Code" -ForegroundColor Yellow
Write-Host ""
Write-Host "Documentation: See docs/ folder or backup/RESTORE_GUIDE.md" -ForegroundColor Gray
Write-Host ""

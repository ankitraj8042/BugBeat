# Bug Beat - Quick Startup Script
# Double-click this file or run: .\START_APP.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   BUG BEAT - Starting Application" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Start Backend Server
Write-Host "[1/3] Starting Backend Server..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList '-NoExit', '-Command', 'cd C:\Users\SushilSC\Desktop\BugBeat\backend; python main.py'
Write-Host "      Backend server opened in new window" -ForegroundColor Green
Start-Sleep -Seconds 3
Write-Host ""

# Step 2: Launch Android Emulator
Write-Host "[2/3] Launching Android Emulator (Pixel 7)..." -ForegroundColor Yellow
Set-Location "C:\Users\SushilSC\Desktop\BugBeat\bug_beat"
flutter emulators --launch Pixel_7
Write-Host "      Waiting for emulator to boot (45 seconds)..." -ForegroundColor Green
Start-Sleep -Seconds 45
Write-Host ""

# Step 3: Run Flutter App
Write-Host "[3/3] Starting Flutter App..." -ForegroundColor Yellow
flutter run
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   App is now running!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

@echo off
REM Bug Beat Startup Script
REM This script starts both the backend server and Flutter app

echo ========================================
echo   BUG BEAT - Starting Application
echo ========================================
echo.

REM Step 1: Start Backend Server
echo [1/3] Starting Backend Server...
start "Bug Beat Backend" cmd /k "cd /d C:\Users\SushilSC\Desktop\BugBeat\backend && python main.py"
echo      Backend will open in new window
timeout /t 3 /nobreak >nul
echo.

REM Step 2: Launch Android Emulator
echo [2/3] Launching Android Emulator (Pixel 7)...
cd /d C:\Users\SushilSC\Desktop\BugBeat\bug_beat
flutter emulators --launch Pixel_7
echo      Waiting for emulator to boot (45 seconds)...
timeout /t 45 /nobreak
echo.

REM Step 3: Run Flutter App
echo [3/3] Starting Flutter App...
flutter run
echo.

echo ========================================
echo   App is now running!
echo ========================================
pause

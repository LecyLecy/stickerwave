@echo off
setlocal
title Stickerwave - WhatsApp Audio Sticker Studio

set "APP_DIR=%~dp0"
set "APP_URL=http://127.0.0.1:3456"
set "CHROME_EXE="

if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "CHROME_EXE=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined CHROME_EXE if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME_EXE=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined CHROME_EXE if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "CHROME_EXE=%LocalAppData%\Google\Chrome\Application\chrome.exe"

if not exist "%APP_DIR%src\index.js" (
    echo [ERROR] Folder Stickerwave tidak ditemukan di: "%APP_DIR%"
    pause
    exit /b 1
)

:: Cek apakah server sudah berjalan di port 3456
powershell -NoProfile -Command "try { Invoke-WebRequest -Uri '%APP_URL%/api/status' -UseBasicParsing -TimeoutSec 1 | Out-Null; exit 0 } catch { exit 1 }" >nul 2>&1
if %errorlevel%==0 (
    echo Stickerwave sudah berjalan. Membuka di Google Chrome...
    if defined CHROME_EXE (
        start "" "%CHROME_EXE%" "%APP_URL%"
    ) else (
        start "" "%APP_URL%"
    )
    exit /b 0
)

cd /d "%APP_DIR%"
set "NO_OPEN=1"

:: Tunggu server siap lalu buka di Google Chrome
if defined CHROME_EXE (
    start "" /b powershell -NoProfile -WindowStyle Hidden -Command "for ($i=0; $i -lt 40; $i++) { try { Invoke-WebRequest -Uri '%APP_URL%/api/status' -UseBasicParsing -TimeoutSec 1 | Out-Null; Start-Process '%CHROME_EXE%' '%APP_URL%'; break } catch { Start-Sleep -Milliseconds 300 } }"
) else (
    start "" /b powershell -NoProfile -WindowStyle Hidden -Command "for ($i=0; $i -lt 40; $i++) { try { Invoke-WebRequest -Uri '%APP_URL%/api/status' -UseBasicParsing -TimeoutSec 1 | Out-Null; Start-Process '%APP_URL%'; break } catch { Start-Sleep -Milliseconds 300 } }"
)

echo Menjalankan Stickerwave...
echo Tutup jendela ini (atau tekan Ctrl+C) untuk menghentikan server.
echo.

node src/index.js
if errorlevel 1 (
    echo.
    echo [ERROR] Stickerwave berhenti dengan error.
    pause
)

@echo off
setlocal
set "adb=adb.exe"
if exist "%~dp0adb.exe" set "adb=%~dp0adb.exe"
"%adb%" get-state >nul 2>&1
if errorlevel 1 (
    echo Put this file next to adb.exe, connect one phone and allow USB debugging.
    exit /b 1
)
if /i "%~1"=="reset" goto reset
if not "%~1"=="" (
    echo Usage: pixel-felica.cmd [reset]
    exit /b 1
)
echo SKU:
"%adb%" shell getprop ro.boot.hardware.sku
echo Verified Boot:
"%adb%" shell getprop ro.boot.verifiedbootstate
echo Cellular country:
"%adb%" shell getprop gsm.operator.iso-country
echo Recent messages, oldest first. Open Osaifu-Keitai and rerun to check the latest result.
"%adb%" logcat -d -v time -s CountryDetectionService:D PixelNfc:I | findstr /L /C:"Result='" /C:"Detection successful" /C:"Result of getting country" /C:"not ROW sku"
exit /b 0

:reset
"%adb%" shell getprop ro.boot.hardware.sku | findstr /X /C:"GM45K" >nul
if errorlevel 1 (
    echo This procedure was tested on GM45K.
    exit /b 1
)
"%adb%" shell cmd connectivity airplane-mode | findstr /X /C:"enabled" >nul
if errorlevel 1 (
    echo Enable Airplane mode, reconnect Wi-Fi and connect the Japanese VPN first.
    exit /b 1
)
choice /C YN /N /M "Japan VPN connected? Clear Pixel System Service storage and restart it now [Y/N]? "
if not "%errorlevel%"=="1" exit /b 1
echo Phone time at start of this attempt:
"%adb%" shell date
"%adb%" shell pm clear --user 0 com.google.android.pixelsystemservice || exit /b 1
"%adb%" shell am crash --user 0 com.google.android.pixelsystemservice || exit /b 1
echo Open Osaifu-Keitai, then run pixel-felica.cmd to read the latest timestamped result.

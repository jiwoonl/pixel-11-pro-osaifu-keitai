@echo off
if not exist "%~dp0pixel-felica.cmd" (
    echo Put pixel-felica.cmd in the same folder as this file.
    pause
    exit /b 1
)
call "%~dp0pixel-felica.cmd" reset
pause

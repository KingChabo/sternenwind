@echo off
rem Starts STERNENWIND on Windows. Needs the free Godot Engine 4.7 (standard version, 64 bit).
setlocal EnableExtensions DisableDelayedExpansion
title STERNENWIND
cd /d "%~dp0"

rem A finished build wins, if there is one.
if exist "export\sternenwind.exe" goto build

rem Otherwise look for Godot: next to this file, in Downloads, then in PATH.
set "GODOT="
for %%F in ("Godot_v4.7*_win64.exe") do set "GODOT=%%~fF"
if defined GODOT goto found
for /d %%D in ("Godot_v4.7*") do for %%F in ("%%~fD\Godot_v4.7*_win64.exe") do set "GODOT=%%~fF"
if defined GODOT goto found
for %%F in ("%USERPROFILE%\Downloads\Godot_v4.7*_win64.exe") do set "GODOT=%%~fF"
if defined GODOT goto found
for /d %%D in ("%USERPROFILE%\Downloads\Godot_v4.7*") do for %%F in ("%%~fD\Godot_v4.7*_win64.exe") do set "GODOT=%%~fF"
if defined GODOT goto found
for %%F in (godot.exe) do set "GODOT=%%~$PATH:F"
if defined GODOT goto found

echo.
echo   Godot 4.7 was not found.
echo.
echo   1. Download "Godot Engine" for Windows (standard version, not .NET).
echo   2. Unpack it and put the file Godot_v4.7..._win64.exe into this folder:
echo      %CD%
echo   3. Start this file again.
echo.
echo   Press a key to open the official download page.
pause >nul
start "" "https://godotengine.org/download/windows/"
exit /b 1

:found
if exist ".godot\ready.txt" goto play
echo.
echo   First start: Godot is preparing the pictures and sounds. This takes a moment.
rem Godot sometimes stops halfway the first time, so try again until everything is there.
set "TRIES=0"
:import
set /a TRIES+=1
start "" /wait "%GODOT%" --headless --path "%CD%" --import
if exist ".godot\imported\icon.svg-*.ctex" if exist ".godot\imported\Lato-Bold.ttf-*.fontdata" goto ready
if %TRIES% LSS 4 goto import
echo.
echo   That did not work. Delete the folder .godot and start this file again.
pause
exit /b 1

:ready
echo ready>".godot\ready.txt"

:play
start "" "%GODOT%" --path "%CD%"
exit /b 0

:build
start "" "export\sternenwind.exe"
exit /b 0

@echo off
cd /d "%~dp0"
if not exist ".godot\imported\meadow.png-*.ctex" (
    "godotexe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --import
    if errorlevel 1 exit /b 1
)
start "" "%~dp0godotexe\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." --windowed --resolution 960x540

@echo off
:: Restore "Open with Code" to Windows context menu

:: Ensure running as Admin
fltmc >nul 2>&1 || (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process -Verb RunAs -FilePath '%~0'"
    exit /b
)

:: Detect VS Code path
set "vscode_path="

:: 1. Try from PATH
for /f "tokens=*" %%i in ('where code.exe 2^>nul') do (
    set "vscode_path=%%~fi"
    goto found
)

:: 2. Fallback to common install locations
if exist "%LocalAppData%\Programs\Microsoft VS Code\Code.exe" (
    set "vscode_path=%LocalAppData%\Programs\Microsoft VS Code\Code.exe"
    goto found
)
if exist "%ProgramFiles%\Microsoft VS Code\Code.exe" (
    set "vscode_path=%ProgramFiles%\Microsoft VS Code\Code.exe"
    goto found
)
if exist "%ProgramFiles(x86)%\Microsoft VS Code\Code.exe" (
    set "vscode_path=%ProgramFiles(x86)%\Microsoft VS Code\Code.exe"
    goto found
)

:found
if not defined vscode_path (
    echo Error: VS Code not found in PATH or common install locations.
    echo Install VS Code or specify its location manually in this script.
    pause
    exit /b 1
)

echo Found VS Code at: %vscode_path%

:: Generate registry file
set "regfile=%temp%\OpenWithCode.reg"
(
    echo Windows Registry Editor Version 5.00
    echo;
    echo [-HKEY_CLASSES_ROOT\Directory\shell\OpenWithCode]
    echo [-HKEY_CLASSES_ROOT\Directory\Background\shell\OpenWithCode]
    echo [-HKEY_CLASSES_ROOT\*\shell\OpenWithCode]
    echo;
    echo [HKEY_CLASSES_ROOT\Directory\shell\OpenWithCode]
    echo @="Open with Code"
    echo "Icon"="\"%vscode_path:\=\\%\",0"
    echo;
    echo [HKEY_CLASSES_ROOT\Directory\shell\OpenWithCode\command]
    echo @="\"%vscode_path:\=\\%\" \"%%1\""
    echo;
    echo [HKEY_CLASSES_ROOT\Directory\Background\shell\OpenWithCode]
    echo @="Open with Code"
    echo "Icon"="\"%vscode_path:\=\\%\",0"
    echo;
    echo [HKEY_CLASSES_ROOT\Directory\Background\shell\OpenWithCode\command]
    echo @="\"%vscode_path:\=\\%\" \"%%V\""
    echo;
    echo [HKEY_CLASSES_ROOT\*\shell\OpenWithCode]
    echo @="Open with Code"
    echo "Icon"="\"%vscode_path:\=\\%\",0"
    echo;
    echo [HKEY_CLASSES_ROOT\*\shell\OpenWithCode\command]
    echo @="\"%vscode_path:\=\\%\" \"%%1\""
) > "%regfile%"

:: Preview registry file
echo Opening registry file for preview...
notepad "%regfile%"

:: Confirmation
set /p "confirm=Apply these registry changes? (y/n): "
if /i "%confirm%" neq "y" (
    echo Cancelled. No changes made.
    pause
    exit /b
)

:: Apply registry changes silently
regedit /s "%regfile%"

:: Restart File Explorer
echo Restarting File Explorer...
taskkill /f /im explorer.exe >nul
start explorer.exe

echo.
echo ✅ Success! "Open with Code" restored to context menu.
pause

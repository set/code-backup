@echo off
setlocal enabledelayedexpansion

:: VSCode Configuration Exporter (Windows)
:: This script will export your current VSCode settings, keybindings, and extensions

echo =========================================
echo VSCode Configuration Exporter
echo =========================================
echo.

:: Set VSCode user directory for Windows
set "VSCODE_USER_DIR=%APPDATA%\Code\User"

echo Detected OS: Windows
echo VSCode User Directory: %VSCODE_USER_DIR%
echo.

:: Check if VSCode is installed
where code >nul 2>nul
if errorlevel 1 (
    echo ❌ VSCode CLI ^(code^) not found in PATH.
    echo Please ensure VSCode is installed and 'code' command is available.
    echo You may need to add VSCode to your PATH or reinstall VSCode.
    pause
    exit /b 1
)

echo ✅ VSCode CLI found
echo.

:: Check if VSCode user directory exists
if not exist "%VSCODE_USER_DIR%" (
    echo ❌ VSCode user directory not found: %VSCODE_USER_DIR%
    echo Please ensure VSCode has been run at least once to create the user directory.
    pause
    exit /b 1
)

echo ✅ VSCode user directory found
echo.

:: Get current directory (where the export files will be saved)
set "EXPORT_DIR=%CD%"
echo 📁 Export directory: %EXPORT_DIR%
echo.

echo 🚀 Starting VSCode configuration export...
echo.

:: Ask user to confirm
set /p "confirm=This will export your current VSCode configuration. Continue? (Y/n): "
if /i "%confirm%"=="n" (
    echo ❌ Export cancelled
    pause
    exit /b 0
)

:: Export settings
echo 📋 Exporting settings...
if exist "%VSCODE_USER_DIR%\settings.json" (
    copy "%VSCODE_USER_DIR%\settings.json" "%EXPORT_DIR%\" >nul
    echo ✅ settings.json exported
) else (
    echo ⚠️  settings.json not found, creating empty settings file
    echo {} > "%EXPORT_DIR%\settings.json"
)

:: Export keybindings
echo ⌨️  Exporting keybindings...
if exist "%VSCODE_USER_DIR%\keybindings.json" (
    copy "%VSCODE_USER_DIR%\keybindings.json" "%EXPORT_DIR%\" >nul
    echo ✅ keybindings.json exported
) else (
    echo ⚠️  keybindings.json not found, creating empty keybindings file
    echo // Place your key bindings in this file to override the defaults > "%EXPORT_DIR%\keybindings.json"
    echo [] >> "%EXPORT_DIR%\keybindings.json"
)

:: Export extensions
echo 🧩 Exporting extensions...

:: Export simple extension list
code --list-extensions > "%EXPORT_DIR%\extensions.txt"
if errorlevel 1 (
    echo ❌ Failed to export extensions list
) else (
    for /f %%i in ('type "%EXPORT_DIR%\extensions.txt" ^| find /c /v ""') do set extension_count=%%i
    echo ✅ !extension_count! extensions exported to extensions.txt
)

:: Export extensions with versions
code --list-extensions --show-versions > "%EXPORT_DIR%\extensions-with-versions.txt"
if errorlevel 1 (
    echo ❌ Failed to export extensions with versions
) else (
    echo ✅ Extensions with versions exported to extensions-with-versions.txt
)

:: Update README with current date and VSCode version
echo 📝 Updating README...
if exist "%EXPORT_DIR%\README.md" (
    :: Get VSCode version (first line only)
    for /f "tokens=*" %%a in ('code --version') do (
        set "VSCODE_VERSION=%%a"
        goto :version_done
    )
    :version_done
    
    :: Get current date
    for /f "tokens=*" %%a in ('echo %date% %time%') do set "CURRENT_DATE=%%a"
    
    echo ✅ README.md found ^(manual update of date/version recommended^)
) else (
    echo ⚠️  README.md not found, skipping update
)

:: Create ZIP archive option
echo.
set /p "create_zip=📦 Create a ZIP archive of the exported configuration? (y/N): "
if /i "%create_zip%"=="y" (
    :: Generate archive name with timestamp
    for /f "tokens=1-4 delims=/ " %%a in ('date /t') do set "archive_date=%%c%%a%%b"
    for /f "tokens=1-2 delims=: " %%a in ('time /t') do set "archive_time=%%a%%b"
    set "archive_name=vscode-config-%archive_date%-%archive_time%.zip"
    
    echo 📦 Creating ZIP archive: !archive_name!
    
    :: Check if PowerShell is available for creating ZIP
    powershell -command "Get-Command Compress-Archive" >nul 2>nul
    if not errorlevel 1 (
        powershell -command "Compress-Archive -Path 'settings.json','keybindings.json','extensions.txt','extensions-with-versions.txt','install.sh','install.bat','export.sh','export.bat','README.md' -DestinationPath '!archive_name!' -Force" 2>nul
        if not errorlevel 1 (
            echo ✅ Archive created: !archive_name!
        ) else (
            echo ❌ Failed to create archive. Please create manually.
        )
    ) else (
        echo ❌ PowerShell Compress-Archive not available. Please create ZIP manually.
    )
)

:: Show summary
echo.
echo =========================================
echo 📊 Export Summary
echo =========================================

if exist "%EXPORT_DIR%\settings.json" (
    for %%a in ("%EXPORT_DIR%\settings.json") do echo 📋 settings.json: %%~za bytes
)

if exist "%EXPORT_DIR%\keybindings.json" (
    for %%a in ("%EXPORT_DIR%\keybindings.json") do echo ⌨️  keybindings.json: %%~za bytes
)

if exist "%EXPORT_DIR%\extensions.txt" (
    for /f %%i in ('type "%EXPORT_DIR%\extensions.txt" ^| find /c /v ""') do echo 🧩 Extensions: %%i total
)

echo.
echo 📁 All files exported to: %EXPORT_DIR%
echo.
echo 🚀 Next steps:
echo    1. Review the exported files
echo    2. Share with others or commit to version control
echo    3. Use install.bat to install on other machines

echo.
echo ✅ Export completed successfully!
pause

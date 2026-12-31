: <<'WINDOWS_BATCH'
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Adobe-Genuine-Manager-Windows.ps1" %*
exit /b %errorlevel%
WINDOWS_BATCH
exec /bin/bash "$(dirname "$0")/remove-adobe-genuine-macos.sh" "$@"

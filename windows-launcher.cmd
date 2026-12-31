@echo off
setlocal
rem Windows 10/11: download a pinned PowerShell menu, verify its SHA-256,
rem then launch interactively. Run Command Prompt as administrator for AGS.
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $p=Join-Path $env:TEMP ('agm-menu-'+[guid]::NewGuid().ToString()+'.ps1'); $code=1; try { Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/fast4gvpn/Adobe-Genuine-Manager/976e99b/Adobe-Genuine-Manager-Windows.ps1' -OutFile $p -UseBasicParsing; if ((Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash -ne '7102D1F97A8D912C5FC55A59D0A5E4A7724AEF58F220EFB6432D6CA30FED24FE') { throw 'SHA-256 khong khop; da dung.' }; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p; $code=$LASTEXITCODE } catch { Write-Error $_; $code=1 } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }; exit $code"
exit /b %errorlevel%

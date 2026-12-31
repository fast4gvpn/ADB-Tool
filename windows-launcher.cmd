@echo off
setlocal
rem Windows 10/11: download a pinned PowerShell menu, verify its SHA-256,
rem then launch interactively. Run Command Prompt as administrator for AGS.
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $p=Join-Path $env:TEMP ('agm-menu-'+[guid]::NewGuid().ToString()+'.ps1'); $code=1; try { Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/fast4gvpn/Adobe-Genuine-Manager/a86097a/Adobe-Genuine-Manager-Windows.ps1' -OutFile $p -UseBasicParsing; if ((Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash -ne 'E6899E61F9E0039DACF422ED508FBC3FC37F84730E9118CEB1916EF310753145') { throw 'SHA-256 khong khop; da dung.' }; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p; $code=$LASTEXITCODE } catch { Write-Error $_; $code=1 } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }; exit $code"
exit /b %errorlevel%

# Starts DigiPharma for the local network. Run in PowerShell:  & "C:\BDA Flat\pharma\DigiPharma-live\start-live.ps1"
# Needs: SQL Server (SQLEXPRESS) running; Docker Desktop running with MlBills (cd ..\MlBills; docker compose up -d).
# The API and web server run HIDDEN (no windows to close by mistake). Output goes to logs\. Safe to run again: a part that is already running is left alone.
# To stop:  & "C:\BDA Flat\pharma\DigiPharma-live\stop-live.ps1"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$logs = Join-Path $here 'logs'; New-Item -ItemType Directory -Force $logs | Out-Null
function Test-Port($port) { [bool](Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) }

if (Test-Port 5199) { Write-Host "API already running (5199)." } else {
  $env:ASPNETCORE_ENVIRONMENT = 'Production'
  Start-Process -FilePath 'dotnet' -ArgumentList 'BMFPharmacy.API.dll' -WorkingDirectory (Join-Path $here 'api') -WindowStyle Hidden `
    -RedirectStandardOutput (Join-Path $logs 'api.out.log') -RedirectStandardError (Join-Path $logs 'api.err.log')
  Write-Host "API started."
}
if (Test-Port 8080) { Write-Host "Web already running (8080)." } else {
  Start-Process -FilePath 'node' -ArgumentList 'serve-web.js' -WorkingDirectory $here -WindowStyle Hidden `
    -RedirectStandardOutput (Join-Path $logs 'web.out.log') -RedirectStandardError (Join-Path $logs 'web.err.log')
  Write-Host "Web started."
}
Start-Sleep -Seconds 5
try { $r = Invoke-WebRequest http://localhost:8080/api/config/public -UseBasicParsing -TimeoutSec 10; Write-Host "DigiPharma is up (HTTP $($r.StatusCode))." -ForegroundColor Green }
catch { Write-Host "DigiPharma did not answer yet - wait a few seconds and run this again, or look in $logs" -ForegroundColor Yellow }
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like '192.168.*' -or $_.IPAddress -like '10.*' } | ForEach-Object { Write-Host "  Open on other devices: http://$($_.IPAddress):8080" }

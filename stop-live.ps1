# Stops DigiPharma (the API on 5199 and the web server on 8080). MlBills (Docker) is not touched.
foreach ($port in 5199, 8080) {
  Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique |
    ForEach-Object { $p = Get-Process -Id $_ -ErrorAction SilentlyContinue; if ($p -and $p.ProcessName -in 'dotnet','node') { Stop-Process -Id $_ -Confirm:$false; Write-Host "Stopped $($p.ProcessName) on $port." } }
}

DigiPharma on the local network (this laptop) - set up 23 Nov 2026
====================================================================

WHAT RUNS
  api\              the API, Release build, Production mode, http://localhost:5199 (only this PC can reach it)
  web\              the web app (built from Frontend\dist), config.js = same address
  serve-web.js      serves web\ on port 8080 for the whole network and passes /api to the API
  ..\MlBills        the bill reader (Docker), http://localhost:8088
  SQL Server        localhost\SQLEXPRESS, database DigiPharma (the SAME database as development)

  Settings: api\appsettings.Production.json  (holds the JWT key and the MlBills key - never share or commit it)
            The JWT key is new, so people signed in on the development site must sign in again here.

START (after a restart of the PC)
  1. Make sure SQL Server (SQLEXPRESS) runs and Docker Desktop is open; MlBills starts by itself (restart: unless-stopped).
  2. In PowerShell:   & "C:\BDA Flat\pharma\DigiPharma-live\start-live.ps1"
     Two minimized windows open (API and web). Closing them stops DigiPharma.

ADDRESS FOR OTHER DEVICES
  Ethernet: http://192.168.1.25:8080     Wi-Fi: http://192.168.1.4:8080
  (the address can change when the router gives a new one; give this PC a fixed address in the router to keep it)

ONE-TIME: LET OTHER DEVICES IN  (must be done by you, as administrator - Claude does not change firewall settings)
  The Wi-Fi network "SRS Medical18" is set to PUBLIC, and Windows blocks incoming connections on public networks.
  Open PowerShell as administrator and run:

     Set-NetConnectionProfile -InterfaceAlias "Wi-Fi" -NetworkCategory Private
     New-NetFirewallRule -DisplayName "DigiPharma web 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow -Profile Private

  Only do the first line if "SRS Medical18" is your own shop network (not a public hotspot).
  Then open http://192.168.1.4:8080 on a phone or another PC on the same Wi-Fi.

SAFETY NOTES
  - This is plain http: on the shop network the password travels unencrypted. Fine for a trusted shop Wi-Fi; for anything
    reachable from outside, put it behind HTTPS (deploy\iis or deploy\docker in the DigiPharma folder).
  - The development servers (dotnet run on 7099/5099 and npm run dev on 5173) may still be running; they use the same
    database. Stop them when you do not need them.
  - Back up the DigiPharma database regularly (SQL Server Management Studio > Back Up), as you did with the .bak files.
  - SRS Medicals' Free Trial ends 23 Nov 2026: renew it, or the pharmacy becomes read-only.

UPDATE TO A NEW VERSION
  cd "C:\BDA Flat\pharma\DigiPharma"
  dotnet publish Backend\BMFPharmacy.API\BMFPharmacy.API.csproj -c Release -o ..\DigiPharma-live\api     (keep appsettings.Production.json)
  cd Frontend; npx vite build; robocopy dist ..\..\DigiPharma-live\web /MIR /XF config.js
  then stop and start again (start-live.ps1).

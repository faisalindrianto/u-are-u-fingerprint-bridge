# Run once as Administrator, from the folder that holds FingerprintBridge.exe:
#   powershell -ExecutionPolicy Bypass -File .\install-autostart.ps1
# Starts the bridge at every logon of this user with admin rights (no UAC prompt),
# never stops it after 3 days (the schtasks default), and restarts it if it crashes.
# Remove: powershell -ExecutionPolicy Bypass -File .\install-autostart.ps1 -Uninstall
param([switch]$Uninstall)

$name = 'FingerprintBridge'
if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $name -Confirm:$false
    "Removed. The bridge no longer starts at logon."
    return
}

$exe = Join-Path $PSScriptRoot 'FingerprintBridge.exe'
if (-not (Test-Path $exe)) { throw "FingerprintBridge.exe not found next to this script ($PSScriptRoot)" }

$action    = New-ScheduledTaskAction -Execute $exe -WorkingDirectory $PSScriptRoot
$trigger   = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName $name
"Installed for user $env:USERNAME. The bridge is running now and starts at every logon."

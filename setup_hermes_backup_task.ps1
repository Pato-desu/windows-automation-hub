<#
.SYNOPSIS
    Registers the nightly Hermes -> Google Drive backup in Windows Task Scheduler.
.DESCRIPTION
    Runs tasks\hermes_drive_backup.py every day at -Time (default 04:00). If the PC was off
    at that time it runs as soon as possible after (StartWhenAvailable). The script makes a
    full `hermes backup`, drops attachments/, uploads the zip to the private Drive folder
    "Hermes Backups" and keeps the newest 7. Needs the Google token Hermes already holds.
    Restore on another PC:  hermes import <zip>
#>

param (
    [string]$TaskName = "Hermes_Drive_Backup",
    [string]$Time = "04:00",
    [string]$PythonExe = ""
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Script    = Join-Path $ScriptDir "tasks\hermes_drive_backup.py"

# Pick a pythonw that can import the Google client libs (pythonw = no console window)
if (-not $PythonExe) {
    $candidates = @((Get-Command pythonw -All -ErrorAction SilentlyContinue).Source) +
                  @("$env:LOCALAPPDATA\Microsoft\WindowsApps\pythonw.exe")
    foreach ($c in $candidates) {
        if (-not $c -or -not (Test-Path $c)) { continue }
        $py = Join-Path (Split-Path $c) "python.exe"
        if (-not (Test-Path $py)) { $py = $c -replace 'pythonw', 'python' }
        & $py -c "import googleapiclient, google.oauth2" 2>$null
        if ($LASTEXITCODE -eq 0) { $PythonExe = $c; break }
    }
}
if (-not $PythonExe) {
    Write-Host "[ERROR] No Python with google-api-python-client found. Pass -PythonExe <path>." -ForegroundColor Red
    exit 1
}

Write-Host "Task: $TaskName | Daily at $Time | $PythonExe"

$Action   = New-ScheduledTaskAction -Execute $PythonExe -Argument "`"$Script`"" -WorkingDirectory $ScriptDir
$Trigger  = New-ScheduledTaskTrigger -Daily -At $Time
$Settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries `
              -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 2) `
              -RunOnlyIfNetworkAvailable
Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Settings $Settings -Force | Out-Null

if ($?) {
    Write-Host "[SUCCESS] '$TaskName' registered. Log: $ScriptDir\logs\hermes_drive_backup.log" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Registration failed." -ForegroundColor Red
}

<#
.SYNOPSIS
    Windows Automation Hub - Master Control Center
.DESCRIPTION
    A centralized launcher and dashboard for all automations in this repository.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# --- Main Form ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "Windows Automation Hub"
$form.Size = New-Object System.Drawing.Size(460, 860)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.TopMost = $true
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 246, 248)

$fontTitle   = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
$fontSection = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$fontRegular = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
$fontSmall   = New-Object System.Drawing.Font("Segoe UI", 8.5, [System.Drawing.FontStyle]::Regular)
$fontBold    = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)

# --- Header ---
$lblHeader = New-Object System.Windows.Forms.Label
$lblHeader.Text = "Windows Automation Hub"
$lblHeader.Font = $fontTitle
$lblHeader.ForeColor = [System.Drawing.Color]::FromArgb(30, 41, 59)
$lblHeader.Location = New-Object System.Drawing.Point(20, 15)
$lblHeader.Size = New-Object System.Drawing.Size(400, 28)
$form.Controls.Add($lblHeader)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "Control center for all your Windows background tasks and timers."
$lblSub.Font = $fontRegular
$lblSub.ForeColor = [System.Drawing.Color]::FromArgb(100, 116, 139)
$lblSub.Location = New-Object System.Drawing.Point(20, 43)
$lblSub.Size = New-Object System.Drawing.Size(400, 20)
$form.Controls.Add($lblSub)

# --- Helper to launch child UI ---
function Launch-ChildUI([string]$scriptName) {
    $path = Join-Path $ScriptDir $scriptName
    if (Test-Path $path) {
        Start-Process wscript.exe -ArgumentList "`"$(Join-Path $ScriptDir 'run_hidden.vbs')`" `"$path`"" -WorkingDirectory $ScriptDir
    }
}

# --- Card 1: Power Timer ---
$card1 = New-Object System.Windows.Forms.GroupBox
$card1.Text = "Sleep & Shutdown Timer"
$card1.Font = $fontSection
$card1.Location = New-Object System.Drawing.Point(20, 70)
$card1.Size = New-Object System.Drawing.Size(400, 95)
$form.Controls.Add($card1)

$lblC1 = New-Object System.Windows.Forms.Label
$lblC1.Text = "Schedule PC to sleep or shut down after X minutes with live countdown."
$lblC1.Font = $fontSmall
$lblC1.ForeColor = [System.Drawing.Color]::FromArgb(71, 85, 105)
$lblC1.Location = New-Object System.Drawing.Point(15, 22)
$lblC1.Size = New-Object System.Drawing.Size(260, 60)
$card1.Controls.Add($lblC1)

$btnOpen1 = New-Object System.Windows.Forms.Button
$btnOpen1.Text = "Open Timer"
$btnOpen1.Font = $fontBold
$btnOpen1.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnOpen1.ForeColor = [System.Drawing.Color]::White
$btnOpen1.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnOpen1.Location = New-Object System.Drawing.Point(280, 30)
$btnOpen1.Size = New-Object System.Drawing.Size(105, 38)
$btnOpen1.Add_Click({ Launch-ChildUI "power_timer.ps1" })
$card1.Controls.Add($btnOpen1)

# --- Card 2: Dumbbell Reminder ---
$card2 = New-Object System.Windows.Forms.GroupBox
$card2.Text = "Dumbbell Workout Reminder"
$card2.Font = $fontSection
$card2.Location = New-Object System.Drawing.Point(20, 175)
$card2.Size = New-Object System.Drawing.Size(400, 95)
$form.Controls.Add($card2)

$lblC2 = New-Object System.Windows.Forms.Label
$lblC2.Text = "Monitors YouTube/Stremio watchtime and nudges to workout when threshold is met."
$lblC2.Font = $fontSmall
$lblC2.ForeColor = [System.Drawing.Color]::FromArgb(71, 85, 105)
$lblC2.Location = New-Object System.Drawing.Point(15, 22)
$lblC2.Size = New-Object System.Drawing.Size(260, 60)
$card2.Controls.Add($lblC2)

$btnOpen2 = New-Object System.Windows.Forms.Button
$btnOpen2.Text = "Manage"
$btnOpen2.Font = $fontBold
$btnOpen2.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnOpen2.ForeColor = [System.Drawing.Color]::White
$btnOpen2.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnOpen2.Location = New-Object System.Drawing.Point(280, 30)
$btnOpen2.Size = New-Object System.Drawing.Size(105, 38)
$btnOpen2.Add_Click({ Launch-ChildUI "dumbell_ui.ps1" })
$card2.Controls.Add($btnOpen2)

# --- Card 3: OBS Wake Handler ---
$card3 = New-Object System.Windows.Forms.GroupBox
$card3.Text = "OBS Studio Wake Handler"
$card3.Font = $fontSection
$card3.Location = New-Object System.Drawing.Point(20, 280)
$card3.Size = New-Object System.Drawing.Size(400, 95)
$form.Controls.Add($card3)

$lblC3 = New-Object System.Windows.Forms.Label
$lblC3.Text = "Restores and maximizes OBS Studio whenever Windows wakes from sleep."
$lblC3.Font = $fontSmall
$lblC3.ForeColor = [System.Drawing.Color]::FromArgb(71, 85, 105)
$lblC3.Location = New-Object System.Drawing.Point(15, 22)
$lblC3.Size = New-Object System.Drawing.Size(260, 60)
$card3.Controls.Add($lblC3)

$btnOpen3 = New-Object System.Windows.Forms.Button
$btnOpen3.Text = "Manage"
$btnOpen3.Font = $fontBold
$btnOpen3.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnOpen3.ForeColor = [System.Drawing.Color]::White
$btnOpen3.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnOpen3.Location = New-Object System.Drawing.Point(280, 30)
$btnOpen3.Size = New-Object System.Drawing.Size(105, 38)
$btnOpen3.Add_Click({ Launch-ChildUI "obs_wake_ui.ps1" })
$card3.Controls.Add($btnOpen3)

# --- Card 4: Google Drive Backup ---
$card4 = New-Object System.Windows.Forms.GroupBox
$card4.Text = "Google Drive Backup"
$card4.Font = $fontSection
$card4.Location = New-Object System.Drawing.Point(20, 385)
$card4.Size = New-Object System.Drawing.Size(400, 95)
$form.Controls.Add($card4)

$lblC4 = New-Object System.Windows.Forms.Label
$lblC4.Text = "Backs up Google Drive with rclone. Deleted or changed files are archived by date."
$lblC4.Font = $fontSmall
$lblC4.ForeColor = [System.Drawing.Color]::FromArgb(71, 85, 105)
$lblC4.Location = New-Object System.Drawing.Point(15, 22)
$lblC4.Size = New-Object System.Drawing.Size(260, 60)
$card4.Controls.Add($lblC4)

$btnOpen4 = New-Object System.Windows.Forms.Button
$btnOpen4.Text = "Manage"
$btnOpen4.Font = $fontBold
$btnOpen4.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnOpen4.ForeColor = [System.Drawing.Color]::White
$btnOpen4.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnOpen4.Location = New-Object System.Drawing.Point(280, 30)
$btnOpen4.Size = New-Object System.Drawing.Size(105, 38)
$btnOpen4.Add_Click({ Launch-ChildUI "gdrive_backup_ui.ps1" })
$card4.Controls.Add($btnOpen4)

# --- Card 5: Hermes Drive Backup ---
$card5 = New-Object System.Windows.Forms.GroupBox
$card5.Text = "Hermes Drive Backup"
$card5.Font = $fontSection
$card5.Location = New-Object System.Drawing.Point(20, 490)
$card5.Size = New-Object System.Drawing.Size(400, 110)
$form.Controls.Add($card5)

$lblC5 = New-Object System.Windows.Forms.Label
$lblC5.Font = $fontSmall
$lblC5.ForeColor = [System.Drawing.Color]::FromArgb(71, 85, 105)
$lblC5.Location = New-Object System.Drawing.Point(15, 22)
$lblC5.Size = New-Object System.Drawing.Size(260, 80)
$card5.Controls.Add($lblC5)

$hermesLog = Join-Path $ScriptDir "logs\hermes_drive_backup.log"
function Update-HermesCard {
    $last = if (Test-Path $hermesLog) { Get-Content $hermesLog -Tail 1 -ErrorAction SilentlyContinue } else { "no runs yet" }
    $lblC5.Text = "Daily 04:00 upload of a Hermes backup (no attachments) to Drive.`nLast log: $last"
}
Update-HermesCard

$btnRun5 = New-Object System.Windows.Forms.Button
$btnRun5.Text = "Run now"
$btnRun5.Font = $fontBold
$btnRun5.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnRun5.ForeColor = [System.Drawing.Color]::White
$btnRun5.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnRun5.Location = New-Object System.Drawing.Point(280, 22)
$btnRun5.Size = New-Object System.Drawing.Size(105, 34)
$btnRun5.Add_Click({
    try { Start-ScheduledTask -TaskName "Hermes_Drive_Backup" -ErrorAction Stop; $lblC5.Text = "Started. Check the log in a minute." }
    catch { $lblC5.Text = "Task not registered. Run setup_hermes_backup_task.ps1 first." }
})
$card5.Controls.Add($btnRun5)

$btnLog5 = New-Object System.Windows.Forms.Button
$btnLog5.Text = "View log"
$btnLog5.Font = $fontRegular
$btnLog5.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnLog5.Location = New-Object System.Drawing.Point(280, 62)
$btnLog5.Size = New-Object System.Drawing.Size(105, 34)
$btnLog5.Add_Click({ Update-HermesCard; if (Test-Path $hermesLog) { Start-Process notepad.exe $hermesLog } })
$card5.Controls.Add($btnLog5)

# --- Card 6: Spicetify / Vencord repair ---
$card6 = New-Object System.Windows.Forms.GroupBox
$card6.Text = "Spicetify & Vencord Repair"
$card6.Font = $fontSection
$card6.Location = New-Object System.Drawing.Point(20, 610)
$card6.Size = New-Object System.Drawing.Size(400, 110)
$form.Controls.Add($card6)

$lblC6 = New-Object System.Windows.Forms.Label
$lblC6.Font = $fontSmall
$lblC6.ForeColor = [System.Drawing.Color]::FromArgb(71, 85, 105)
$lblC6.Text = "Manual only. Reinstalls or re-applies the mod if you uninstalled it or an update removed it."
$lblC6.Location = New-Object System.Drawing.Point(15, 22)
$lblC6.Size = New-Object System.Drawing.Size(365, 34)
$card6.Controls.Add($lblC6)

$script:repairProc = $null
$script:repairName = ""
$script:repairLog = ""
$repairTimer = New-Object System.Windows.Forms.Timer
$repairTimer.Interval = 1500
$repairTimer.Add_Tick({
    if ($script:repairProc -and $script:repairProc.HasExited) {
        $repairTimer.Stop()
        $last = if (Test-Path $script:repairLog) { Get-Content $script:repairLog -Tail 1 } else { "" }
        $res = if ($script:repairProc.ExitCode -eq 0) { "finished" } else { "FAILED" }
        $lblC6.Text = "$($script:repairName) $res.`n$last"
        $btnFixSpice.Enabled = $true; $btnFixVenc.Enabled = $true
    }
})
function Start-Repair([string]$name, [string]$script, [string]$logName) {
    $py = (Get-Command pythonw -ErrorAction SilentlyContinue).Source
    if (-not $py) { $lblC6.Text = "pythonw not found in PATH."; return }
    $script:repairName = $name
    $script:repairLog = Join-Path $ScriptDir "logs\$logName"
    $lblC6.Text = "Fixing $name, this can take a minute..."
    $btnFixSpice.Enabled = $false; $btnFixVenc.Enabled = $false
    $script:repairProc = Start-Process $py -ArgumentList "`"$(Join-Path $ScriptDir $script)`"" -WorkingDirectory $ScriptDir -PassThru
    $repairTimer.Start()
}

$btnFixSpice = New-Object System.Windows.Forms.Button
$btnFixSpice.Text = "Fix Spicetify"
$btnFixSpice.Font = $fontBold
$btnFixSpice.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnFixSpice.ForeColor = [System.Drawing.Color]::White
$btnFixSpice.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnFixSpice.Location = New-Object System.Drawing.Point(15, 62)
$btnFixSpice.Size = New-Object System.Drawing.Size(175, 36)
$btnFixSpice.Add_Click({ Start-Repair "Spicetify" "tasks\spicetify_reinstall.py" "spicetify_reinstall.log" })
$card6.Controls.Add($btnFixSpice)

$btnFixVenc = New-Object System.Windows.Forms.Button
$btnFixVenc.Text = "Fix Vencord"
$btnFixVenc.Font = $fontBold
$btnFixVenc.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
$btnFixVenc.ForeColor = [System.Drawing.Color]::White
$btnFixVenc.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnFixVenc.Location = New-Object System.Drawing.Point(205, 62)
$btnFixVenc.Size = New-Object System.Drawing.Size(175, 36)
$btnFixVenc.Add_Click({ Start-Repair "Vencord" "tasks\vencord_reinstall.py" "vencord_reinstall.log" })
$card6.Controls.Add($btnFixVenc)

# --- Bottom Bar: Shortcut Creator ---
$btnShortcuts = New-Object System.Windows.Forms.Button
$btnShortcuts.Text = "Install / Update All Shortcuts (Desktop & Start Menu)"
$btnShortcuts.Font = $fontRegular
$btnShortcuts.BackColor = [System.Drawing.Color]::FromArgb(241, 245, 249)
$btnShortcuts.ForeColor = [System.Drawing.Color]::FromArgb(30, 41, 59)
$btnShortcuts.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnShortcuts.Location = New-Object System.Drawing.Point(20, 735)
$btnShortcuts.Size = New-Object System.Drawing.Size(400, 38)
$btnShortcuts.Add_Click({
    $p = Join-Path $ScriptDir "create_all_shortcuts.ps1"
    Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -File `"$p`"" -WorkingDirectory $ScriptDir
})
$form.Controls.Add($btnShortcuts)

# Show Form
[void]$form.ShowDialog()

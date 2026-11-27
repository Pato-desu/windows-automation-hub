# ⚙️ Windows Automation Hub

A modular, extensible framework for running scripts on your Windows PC based on specific system conditions, schedules, or events.

---

## 🖥️ Graphical Control Panels & Tools

The hub includes dedicated GUI dialogs for each automation that can be pinned directly to your Windows Start menu or Taskbar:

| Tool | Script | Description |
| :--- | :--- | :--- |
| **Automation Hub Dashboard** | `automation_hub_ui.ps1` | Central dashboard launching all tools and managing shortcuts. |
| **Power Timer** | `power_timer.ps1` | Set PC to sleep or shut down in X minutes with live countdown & cancel. |
| **Dumbbell Reminder** | `dumbell_ui.ps1` | Start/stop background monitor, toggle Windows Startup, and test alerts. |
| **OBS Wake Manager** | `obs_wake_ui.ps1` | Register/fix Task Scheduler wake trigger, test OBS restoration now. On wake it also reopens ShareX and Wispr Flow if they are not running. |
| **Google Drive Backup** | `gdrive_backup_ui.ps1` | Start/stop/dry-run an rclone Drive backup, view status, optional nightly schedule. |
| **Hermes Drive Backup** | `tasks/hermes_drive_backup.py` | Nightly upload of a Hermes backup (chats, config, memories; no attachments) to Drive. Has a card in the dashboard with Run now and View log. |
| **Spicetify & Vencord Repair** | `tasks/spicetify_reinstall.py`, `tasks/vencord_reinstall.py` | Two manual tasks with a dashboard card (Fix Spicetify / Fix Vencord). Nothing is scheduled. |

### Google Drive Backup
Runs `rclone sync gdrive: <Dest> --backup-dir <ArchiveRoot>\<timestamp>`: the backup mirrors Drive, and anything deleted or replaced is moved to a dated archive folder (pruned after `KeepDays`). `rclone.exe` is auto-detected from the `rclone-*` folder in this directory (gitignored); your Drive login stays in `%APPDATA%
clone
clone.conf`. Defaults (destination `Z:\Google Drive Backup`, archive `Z:\Google Drive Archive`, 90 days) are in `gdrive_backup_common.ps1` and can be overridden with an untracked `gdrive_backup_config.json`, e.g. `{ "Dest": "D:\Backup" }`. Malware-flagged files that Google refuses to download are reported as a warning, not a failure.

### Hermes Drive Backup
The opposite direction of the tool above: it pushes a backup of the Hermes agent to your Drive. `setup_hermes_backup_task.ps1` registers the Task Scheduler job `Hermes_Drive_Backup` (daily 04:00, runs late if the PC was off). Each run does a full `hermes backup`, removes `attachments/` from the zip, uploads it to the private Drive folder `Hermes Backups` and keeps the newest 7 (older ones go to the Drive trash). It reuses the Drive login Hermes already stores in `%LOCALAPPDATA%\hermes\google_token.json`, so nothing secret lives in this repo. The zip contains Hermes API keys, so keep that Drive folder private. Log: `logs/hermes_drive_backup.log`. Run it now with `python runner.py --run hermes_drive_backup`; restore on a new PC with `hermes import <zip>`.

### Spicetify & Vencord Repair
Two manual tasks, deliberately not scheduled. Use the **Fix Spicetify** and **Fix Vencord** buttons on the dashboard (or `python runner.py --run spicetify_reinstall` / `vencord_reinstall`) after an uninstall or when an update removed the mod. Spicetify: installs Spotify with winget if missing, installs Spicetify and the Marketplace if missing, then runs `upgrade` and `backup apply` (with a `restore` fallback), and recreates the Start Menu "Spotify" shortcut that applies Spicetify before launch if the old one is gone. Vencord: installs Discord with winget if missing, closes Discord, downloads the official `VencordInstallerCli.exe`, runs `-install` (or `-repair` if already patched) on the newest Discord `app-*` folder, deletes the installer and reopens Discord. Logs: `logs/spicetify_reinstall.log`, `logs/vencord_reinstall.log`.

### Pinning Tools to Windows Start
Run `create_all_shortcuts.ps1` (or right-click -> *Run with PowerShell*). It creates shortcuts with native Windows icons in this directory, on your Desktop, and in your Start Menu. Right-click any shortcut and select **Pin to Start**.

---

## 📁 Repository Structure

```
windows-automation-hub/
├── tasks.json               # Central configuration defining tasks and conditions
├── runner.py                # Core engine: evaluates conditions and executes scripts
├── setup_windows_task.ps1   # Helper to register background task in Task Scheduler
├── conditions/              # Built-in condition evaluators
│   └── evaluators.py        # Logic for time, disk space, folder, process checks
├── tasks/                   # Directory where your custom scripts live
│   ├── example_disk_cleanup.py
│   ├── example_folder_organizer.py
│   └── example_system_info.ps1
└── logs/                    # Execution logs (automation.log)
```

---

## 🚀 Quick Start

### 1. List Configured Tasks
See all registered tasks, their condition types, and execution status:
```bash
python runner.py --list
```

### 2. Run Condition Evaluation (Single Pass)
Checks all enabled task conditions and runs any scripts whose conditions are met:
```bash
python runner.py
```

### 3. Force Run a Task
Run a specific task immediately regardless of conditions:
```bash
python runner.py --run system_info_snapshot
```

### 4. Background Watch Mode
Continuously monitors conditions at a set polling interval (e.g. every 60 seconds):
```bash
python runner.py --watch 60
```

---

## ⚙️ How to Add Your Own Tasks

Add a new task definition to `tasks.json` and place your script in `tasks/`.

### Task Configuration Schema (`tasks.json`)

```json
{
  "id": "my_custom_task",
  "name": "My Custom Task Name",
  "enabled": true,
  "script": "tasks/my_script.py",
  "type": "python",
  "condition": {
    "type": "interval",
    "seconds": 1800,
    "cooldown_seconds": 300
  }
}
```

### Supported Script Types (`type`)
- `python`: Executes Python scripts via `sys.executable`.
- `powershell`: Executes `.ps1` PowerShell scripts with execution policy bypass.
- `batch` / `cmd`: Executes `.bat` / `.cmd` Windows scripts.
- `executable`: Runs binary `.exe` commands directly.

---

## 🎯 Supported Condition Types

| Condition Type | Parameters | Description |
| :--- | :--- | :--- |
| `always` | None | Runs every time the runner is executed (subject to cooldown). |
| `interval` | `seconds` | Runs if the specified number of seconds has elapsed since last run. |
| `disk_space_below` | `drive`, `min_free_percent` | Runs if drive free space falls below percentage threshold (e.g., C: < 15%). |
| `folder_not_empty` | `path` | Runs if target folder contains 1 or more files. |
| `file_exists` | `path` | Runs if specific trigger file exists on disk. |
| `process_running` | `process_name` | Runs if specified process (e.g. `chrome.exe`) is actively running. |
| `process_not_running` | `process_name` | Runs if specified process is NOT running. |
| `time_window` | `start_hour`, `end_hour` | Runs only within specific hours of the day (e.g., 22 to 6 for night tasks). |

---

## ⏰ Automatic Execution via Windows Task Scheduler

To make tasks run in the background automatically on your Windows PC:

Run the PowerShell setup script (or right-click -> *Run with PowerShell*):
```powershell
.\setup_windows_task.ps1 -IntervalMinutes 15 -RunAtLogon
```
This registers a background scheduled task that wakes up every 15 minutes and on logon to check and run any due tasks.

---

## 📊 Logs & State Tracking

- **Execution Logs**: `logs/automation.log` records timestamped output and stderr/stdout from all task runs.
- **Task State**: `.task_state.json` tracks last execution timestamps and pass/fail status to enforce cooldowns and avoid duplicate executions.

"""Reinstall / repair Spicetify in Spotify (manual task, button on the dashboard).

1. Installs Spotify with winget if it is missing.
2. Installs Spicetify (official script) plus the Marketplace if spicetify.exe is missing.
3. Applies it: `spicetify upgrade`, `backup apply`; on failure `restore` then `backup apply`.
4. Recreates the "Spotify" Start Menu shortcut that upgrades + applies Spicetify before
   opening Spotify, but only if the existing one (Program Files\\Spicetify) is gone.
Nothing here is scheduled. Run by hand: python runner.py --run spicetify_reinstall
"""
import os
import shutil
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

HUB_DIR = Path(__file__).resolve().parent.parent
LOG_FILE = HUB_DIR / "logs" / "spicetify_reinstall.log"
NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)
SPOTIFY_EXE = Path(os.environ["APPDATA"]) / "Spotify" / "Spotify.exe"
SPICETIFY_EXE = Path(os.environ["LOCALAPPDATA"]) / "spicetify" / "spicetify.exe"
OLD_LAUNCHER = Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Spicetify" / "Spicetify-Spotify silent.vbs"
LAUNCHER = HUB_DIR / "tasks" / "spotify_spicetify_launch.vbs"
INSTALL_PS = "iwr -useb https://raw.githubusercontent.com/spicetify/spicetify-cli/master/install.ps1 | iex"
MARKET_PS = "iwr -useb https://raw.githubusercontent.com/spicetify/spicetify-marketplace/main/resources/install.ps1 | iex"


def log(msg):
    line = f"[{datetime.now():%Y-%m-%d %H:%M:%S}] {msg}"
    try:
        LOG_FILE.parent.mkdir(exist_ok=True)
        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write(line + "\n")
    except OSError:
        pass
    if sys.stdout:  # None under pythonw
        print(line, flush=True)


def run(cmd, label=None):
    r = subprocess.run(cmd, capture_output=True, text=True, creationflags=NO_WINDOW)
    if label:
        log(f"{label}: exit code {r.returncode}")
        for line in (r.stdout + r.stderr).strip().splitlines()[-4:]:
            log("  " + line)
    return r.returncode


def ps(script, label):
    return run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", script], label)


def ensure_spotify():
    if SPOTIFY_EXE.exists():
        return
    log("Spotify not found, installing with winget")
    run(["winget", "install", "-e", "--id", "Spotify.Spotify", "--silent",
         "--accept-package-agreements", "--accept-source-agreements"], "winget spotify")
    for _ in range(40):
        if SPOTIFY_EXE.exists():
            break
        time.sleep(3)
    else:
        raise SystemExit("Spotify is still not installed. Install it from spotify.com (not the Store version) and run this again.")
    run(["taskkill", "/F", "/IM", "Spotify.exe"])  # first launch after install; Spicetify patches it next


def spicetify_cmd():
    return str(SPICETIFY_EXE) if SPICETIFY_EXE.exists() else (shutil.which("spicetify") or str(SPICETIFY_EXE))


def make_shortcut():
    if OLD_LAUNCHER.exists():
        log("Existing Spicetify launcher found, shortcut left alone")
        return
    LAUNCHER.write_text(
        'Set sh = CreateObject("WScript.Shell")\r\n'
        'Set wmi = GetObject("winmgmts://./root/cimv2")\r\n'
        'If wmi.ExecQuery("SELECT Name FROM Win32_Process WHERE Name = \'Spotify.exe\'").Count = 0 Then\r\n'
        '    sh.Run "cmd /c ""%LOCALAPPDATA%\\spicetify\\spicetify.exe upgrade & '
        '%LOCALAPPDATA%\\spicetify\\spicetify.exe apply || (%LOCALAPPDATA%\\spicetify\\spicetify.exe restore & '
        '%LOCALAPPDATA%\\spicetify\\spicetify.exe backup apply)""", 0, True\r\n'
        'End If\r\n',
        encoding="utf-8")
    lnk = Path(os.environ["APPDATA"]) / "Microsoft" / "Windows" / "Start Menu" / "Programs" / "Spotify.lnk"
    script = ("$s=(New-Object -ComObject WScript.Shell).CreateShortcut('%s');"
              "$s.TargetPath='wscript.exe';$s.Arguments='\"%s\"';$s.IconLocation='%s,0';$s.Save()"
              % (lnk, LAUNCHER, SPOTIFY_EXE))
    ps(script, "create Start Menu shortcut")


def main():
    ensure_spotify()
    if not SPICETIFY_EXE.exists() and not shutil.which("spicetify"):
        log("Spicetify not found, installing")
        ps(INSTALL_PS, "install spicetify")
        ps(MARKET_PS, "install marketplace")
        if not SPICETIFY_EXE.exists():
            raise SystemExit("Spicetify install failed, see the log.")
    sp = spicetify_cmd()
    run([sp, "upgrade"], "spicetify upgrade")
    if run([sp, "apply"], "spicetify apply") != 0:
        run([sp, "restore"], "spicetify restore")
        if run([sp, "backup", "apply"], "spicetify backup apply") != 0:
            raise SystemExit("Spicetify apply failed, see the log.")
    make_shortcut()
    log("Done.")


if __name__ == "__main__":
    try:
        main()
    except SystemExit as e:
        log(f"ERROR: {e}")
        sys.exit(1)
    except Exception as e:
        log(f"ERROR: {e!r}")
        sys.exit(1)

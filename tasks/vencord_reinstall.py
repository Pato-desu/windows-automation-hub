"""Reinstall / repair Vencord in Discord (manual task, button on the dashboard).

1. Installs Discord with winget if it is missing.
2. Closes Discord, downloads the official VencordInstallerCli.exe, patches the newest
   Discord app-* folder (-install, or -repair when already patched), deletes the installer.
3. Starts Discord again.
Nothing here is scheduled. Run by hand: python runner.py --run vencord_reinstall
"""
import os
import subprocess
import sys
import tempfile
import time
import urllib.request
from datetime import datetime
from pathlib import Path

HUB_DIR = Path(__file__).resolve().parent.parent
LOG_FILE = HUB_DIR / "logs" / "vencord_reinstall.log"
NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)
DISCORD_DIR = Path(os.environ["LOCALAPPDATA"]) / "Discord"
CLI_URL = "https://github.com/Vencord/Installer/releases/latest/download/VencordInstallerCli.exe"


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


def run(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, creationflags=NO_WINDOW, **kw)


def latest_app_dir():
    dirs = [d for d in DISCORD_DIR.glob("app-*") if (d / "Discord.exe").exists()]
    def key(d):
        return tuple(int(p) if p.isdigit() else 0 for p in d.name[4:].split("."))
    return max(dirs, key=key) if dirs else None


def ensure_discord():
    app = latest_app_dir()
    if app:
        return app
    log("Discord not found, installing with winget")
    r = run(["winget", "install", "-e", "--id", "Discord.Discord", "--silent",
             "--accept-package-agreements", "--accept-source-agreements"])
    log(f"winget exit code {r.returncode}")
    for _ in range(60):  # Discord finishes unpacking its app-* folder after the installer exits
        app = latest_app_dir()
        if app:
            return app
        time.sleep(3)
    raise SystemExit("Discord is still not installed. Install it from discord.com and run this again.")


def main():
    app = ensure_discord()
    log(f"Discord folder: {app}")
    run(["taskkill", "/F", "/IM", "Discord.exe"])
    time.sleep(2)

    patched = (app / "resources" / "_app.asar").exists()
    flag = "-repair" if patched else "-install"
    cli = Path(tempfile.gettempdir()) / "VencordInstallerCli.exe"
    log(f"Downloading {CLI_URL}")
    urllib.request.urlretrieve(CLI_URL, cli)
    try:
        r = run([str(cli), flag, "-branch", "stable", "-location", str(app)])
        log(f"VencordInstallerCli {flag} exit code {r.returncode}")
        for line in (r.stdout + r.stderr).strip().splitlines()[-8:]:
            log("  " + line)
        if r.returncode != 0:
            raise SystemExit("Vencord installer failed, see the log.")
    finally:
        cli.unlink(missing_ok=True)

    ok = (app / "resources" / "_app.asar").exists()
    log("Vencord patch present: %s" % ok)
    if not ok:
        raise SystemExit("Patch not found after install, see the log.")
    subprocess.Popen([str(DISCORD_DIR / "Update.exe"), "--processStart", "Discord.exe"],
                     creationflags=NO_WINDOW)
    log("Done, Discord restarted.")


if __name__ == "__main__":
    try:
        main()
    except SystemExit as e:
        log(f"ERROR: {e}")
        sys.exit(1)
    except Exception as e:
        log(f"ERROR: {e!r}")
        sys.exit(1)

"""Hermes backup -> private Google Drive folder (Windows Automation Hub task).

1. `hermes backup` (full) into a staging dir
2. rewrite the zip without attachments/ (big, regenerable pastes/uploads)
3. upload to Drive folder "Hermes Backups", keep newest KEEP_REMOTE, trash the rest
Uses the Drive-scoped OAuth token Hermes already holds (google_token.json).
"""
import json
import os
import shutil
import subprocess
import sys
import zipfile
from datetime import datetime
from pathlib import Path

HUB_DIR = Path(__file__).resolve().parent.parent
LOG_FILE = HUB_DIR / "logs" / "hermes_drive_backup.log"
NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)  # pythonw/Task Scheduler: no console flashes

HOME = Path(os.environ.get("HERMES_HOME") or Path(os.environ["LOCALAPPDATA"]) / "hermes")
TOKEN = HOME / "google_token.json"
STAGING = HOME / "cache" / "drive-backup-staging"
FOLDER_NAME = "Hermes Backups"
KEEP_REMOTE = 7
EXCLUDE_TOP_DIRS = {"attachments"}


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


def make_backup() -> Path:
    shutil.rmtree(STAGING, ignore_errors=True)
    STAGING.mkdir(parents=True)
    out = STAGING / f"hermes-backup-{datetime.now():%Y-%m-%d-%H%M%S}.zip"
    hermes = shutil.which("hermes") or str(HOME / "bin" / "hermes.exe")
    r = subprocess.run([hermes, "backup", "-o", str(out), "-k", "0"],
                       capture_output=True, text=True, creationflags=NO_WINDOW)
    log("hermes backup exit code %s" % r.returncode)
    if r.returncode != 0 or not out.exists():
        raise SystemExit(f"hermes backup failed: {r.stderr[-500:]}")
    return out


def strip_excluded(src: Path) -> Path:
    dst = src.with_name(src.stem + "-lite.zip")
    dropped = 0
    with zipfile.ZipFile(src) as zin, zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
        for info in zin.infolist():
            parts = info.filename.split("/")
            if parts[0] in EXCLUDE_TOP_DIRS:
                dropped += info.file_size
                continue
            with zin.open(info) as fi, zout.open(info, "w") as fo:
                shutil.copyfileobj(fi, fo, 1024 * 1024)
    with zipfile.ZipFile(dst) as z:
        bad = z.testzip()
        if bad:
            raise SystemExit(f"zip verify failed at {bad}")
        if not any(n == "state.db" for n in z.namelist()):
            raise SystemExit("state.db missing from backup")
    log(f"stripped {dropped/1e6:.0f} MB of attachments; final {dst.stat().st_size/1e6:.1f} MB")
    final = src.with_name(src.name)  # keep original timestamped name on Drive
    src.unlink()
    dst.rename(final)
    return final


def drive():
    from google.oauth2.credentials import Credentials
    from google.auth.transport.requests import Request
    from googleapiclient.discovery import build
    creds = Credentials.from_authorized_user_file(str(TOKEN))
    if not creds.valid:
        creds.refresh(Request())
        data = json.loads(creds.to_json())
        TOKEN.write_text(json.dumps(data, indent=2))
    return build("drive", "v3", credentials=creds, cache_discovery=False)


def get_folder(svc) -> str:
    q = (f"name='{FOLDER_NAME}' and mimeType='application/vnd.google-apps.folder' "
         "and trashed=false and 'root' in parents")
    res = svc.files().list(q=q, fields="files(id)").execute().get("files", [])
    if res:
        return res[0]["id"]
    meta = {"name": FOLDER_NAME, "mimeType": "application/vnd.google-apps.folder"}
    return svc.files().create(body=meta, fields="id").execute()["id"]


def upload(svc, folder_id, path: Path):
    from googleapiclient.http import MediaFileUpload
    media = MediaFileUpload(str(path), mimetype="application/zip",
                            resumable=True, chunksize=8 * 1024 * 1024)
    req = svc.files().create(body={"name": path.name, "parents": [folder_id]},
                             media_body=media, fields="id,name,size")
    resp = None
    while resp is None:
        _, resp = req.next_chunk(num_retries=5)
    if int(resp["size"]) != path.stat().st_size:
        raise SystemExit(f"size mismatch on Drive: {resp['size']} vs {path.stat().st_size}")
    log(f"uploaded {resp['name']} ({int(resp['size'])/1e6:.1f} MB) id={resp['id']}")


def prune(svc, folder_id):
    q = f"'{folder_id}' in parents and name contains 'hermes-backup-' and trashed=false"
    files = svc.files().list(q=q, fields="files(id,name)", pageSize=200).execute()["files"]
    files.sort(key=lambda f: f["name"], reverse=True)  # timestamp in name
    for f in files[KEEP_REMOTE:]:
        svc.files().update(fileId=f["id"], body={"trashed": True}).execute()
        log(f"trashed old backup {f['name']}")
    log(f"{min(len(files), KEEP_REMOTE)} backups kept on Drive")


def main():
    try:
        run()
    except BaseException as e:  # SystemExit messages and crashes both land in the log
        log(f"FAILED: {e!r}")
        raise


def run():
    final = make_backup()
    final = strip_excluded(final)
    svc = drive()
    folder = get_folder(svc)
    upload(svc, folder, final)
    prune(svc, folder)
    shutil.rmtree(STAGING, ignore_errors=True)
    log("done")


if __name__ == "__main__":
    sys.exit(main())

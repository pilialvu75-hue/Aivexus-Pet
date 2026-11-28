"""Publish only verified immutable release assets to the separate OTA branch.

Debug APKs are deliberately excluded: CI debug certificates are not persistent.
"""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import urllib.request

repo = os.environ["GH_REPO"]
tag = os.environ["TAG"]
number = int(os.environ["BUILD_NUMBER"])
name = "AIVEXUS-Pet-Windows-Setup.exe"
local = Path("release") / name
if not local.is_file():
    print("No Windows artifact; leaving OTA feed unchanged")
    raise SystemExit(0)

def git(*args, **kwargs):
    return subprocess.check_output(["git", *args], text=True, **kwargs).strip()

def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

url = f"https://github.com/{repo}/releases/download/{tag}/{name}"
with tempfile.TemporaryDirectory() as temp:
    downloaded = Path(temp) / name
    urllib.request.urlretrieve(url, downloaded)
    checksum = digest(local)
    if downloaded.stat().st_size != local.stat().st_size or digest(downloaded) != checksum:
        raise RuntimeError("Published installer differs from CI artifact")

manifest = {
    "version": f"0.1.{number}", "versionCode": number,
    "channel": "stable", "min_supported": "0.0.0",
    "windows_url": url, "windows_file_name": name,
    "windows_size_bytes": local.stat().st_size,
    "windows_sha256": checksum,
    "changelog": "AIVEXUS Pet internal preview; physical validation pending",
    "critical": False,
}
git("config", "user.name", "github-actions[bot]")
git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
remote = git("ls-remote", "--heads", "origin", "refs/heads/ota-feed")
if remote:
    git("fetch", "origin", "refs/heads/ota-feed")
    git("checkout", "--detach", "FETCH_HEAD")
    previous = Path("update/version.json")
    if previous.exists() and int(json.loads(previous.read_text())["versionCode"]) >= number:
        print("OTA feed already at this or a newer build")
        raise SystemExit(0)
else:
    git("checkout", "--orphan", "ota-feed-init")
    git("rm", "-rf", "--ignore-unmatch", ".")
target = Path("update/version.json")
target.parent.mkdir(parents=True, exist_ok=True)
target.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
git("add", "update/version.json")
git("commit", "-m", f"Publish verified Windows OTA {number}")
git("push", "origin", "HEAD:refs/heads/ota-feed")

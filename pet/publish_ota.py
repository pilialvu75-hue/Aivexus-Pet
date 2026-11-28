"""Publish verified release assets to an independent OTA branch.
Debug APKs are never eligible. Platform feeds are independent.
"""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import urllib.request
from signing.prepare_candidate import validate

repo = os.environ["GH_REPO"]
tag = os.environ["TAG"]
number = int(os.environ["BUILD_NUMBER"])

def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()

def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

def verified_asset(name):
    local = Path("release") / name
    url = f"https://github.com/{repo}/releases/download/{tag}/{name}"
    with tempfile.TemporaryDirectory() as temp:
        downloaded = Path(temp) / name
        urllib.request.urlretrieve(url, downloaded)
        checksum = digest(local)
        if downloaded.stat().st_size != local.stat().st_size or digest(downloaded) != checksum:
            raise RuntimeError("Published asset differs from CI artifact")
    return url, local.stat().st_size, checksum

def manifest_for(platform):
    name = "AIVEXUS-Pet-Windows-Setup.exe" if platform == "windows" else "AIVEXUS-Pet-Android.apk"
    local = Path("release") / name
    if not local.is_file():
        return None
    if platform == "android":
        validate(local, Path("signed-candidate/receipt.json"), number, os.environ["ANDROID_CERT_SHA256"])
    url, size, sha = verified_asset(name)
    result = {"version": f"0.1.{number}", "versionCode": number,
              "channel": "stable", "min_supported": "0.0.0",
              "changelog": "AIVEXUS Pet preview; physical validation pending",
              "critical": False}
    prefix = "windows" if platform == "windows" else "apk"
    result.update({f"{prefix}_url": url, f"{prefix}_file_name": name,
                   f"{prefix}_size_bytes": size, f"{prefix}_sha256": sha})
    if platform == "android":
        result["certificate_sha256"] = os.environ["ANDROID_CERT_SHA256"].replace(":", "").lower().strip()
    return result

manifests = {p: m for p in ("windows", "android") if (m := manifest_for(p)) is not None}
if not manifests:
    raise SystemExit(0)

git("config", "user.name", "github-actions[bot]")
git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
if git("ls-remote", "--heads", "origin", "refs/heads/ota-feed"):
    git("fetch", "origin", "refs/heads/ota-feed")
    git("checkout", "--detach", "FETCH_HEAD")
else:
    git("checkout", "--orphan", "ota-feed-init")
    git("rm", "-rf", "--ignore-unmatch", ".")
changed = False
for platform, manifest in manifests.items():
    target = Path("update") / ("version.json" if platform == "windows" else "android.json")
    if target.exists():
        previous = json.loads(target.read_text())
        if int(previous["versionCode"]) >= number:
            continue
        if platform == "android" and previous.get("certificate_sha256") != manifest["certificate_sha256"]:
            raise RuntimeError("Android OTA certificate rotation refused")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    git("add", str(target))
    changed = True
if changed:
    git("commit", "-m", f"Publish verified platform OTA {number}")
    git("push", "origin", "HEAD:refs/heads/ota-feed")

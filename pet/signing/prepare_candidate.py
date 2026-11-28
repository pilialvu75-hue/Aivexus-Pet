"""Validate candidate receipt and bytes before exposing a signed APK."""
import hashlib
import json
import os
from pathlib import Path
import shutil

def validate(apk, receipt, number, cert):
    cert = cert.replace(":", "").strip().lower()
    if len(cert) != 64 or any(c not in "0123456789abcdef" for c in cert):
        raise ValueError("Missing or invalid approved certificate")
    data = json.loads(receipt.read_text(encoding="utf-8"))
    with apk.open("rb") as f:
        checksum = hashlib.file_digest(f, "sha256").hexdigest()
    if (data["package_id"] != "com.aivexus.aivexus_pet"
        or data["version_code"] != number
        or data["certificate_sha256"] != cert
        or data["apk_sha256"] != checksum
        or data["apk_size_bytes"] != apk.stat().st_size):
        raise ValueError("Signed candidate does not match verification receipt")
    return data

if __name__ == "__main__":
    src = Path("signed-candidate")
    if not src.exists() or not any(src.iterdir()):
        print("No signed candidate; Android OTA stays unchanged")
    else:
        apk = src / "AIVEXUS-Pet-Android.apk"
        validate(apk, src / "receipt.json", int(os.environ["BUILD_NUMBER"]), os.environ["ANDROID_CERT_SHA256"])
        target = Path("release")
        target.mkdir(exist_ok=True)
        shutil.copyfile(apk, target / apk.name)

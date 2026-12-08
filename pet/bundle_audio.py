"""Verified, offline audio staging for the Pet distribution builds."""
import hashlib
import json
from pathlib import Path
import shutil
import wave

EFFECTS = ("pet_bleat.wav", "pet_bleat_long.wav", "pet_howl.wav")


def stage_audio(source: Path, destination: Path) -> None:
    checksums = json.loads((source / "sha256.json").read_text(encoding="utf-8"))
    if set(checksums) != set(EFFECTS):
        raise ValueError("Unexpected Pet audio manifest")
    # Verify everything before writing output, so a failed check cannot leave
    # a partially updated bundle.
    for name in EFFECTS:
        path = source / name
        if hashlib.sha256(path.read_bytes()).hexdigest() != checksums[name]:
            raise ValueError(f"Unexpected audio digest: {name}")
        with wave.open(str(path), "rb") as sound:
            if (sound.getnchannels(), sound.getsampwidth(), sound.getframerate(),
                    sound.getcomptype()) != (1, 2, 22050, "NONE") or sound.getnframes() == 0:
                raise ValueError(f"Unexpected audio format: {name}")

    destination.mkdir(parents=True, exist_ok=True)
    for name in EFFECTS:
        shutil.copyfile(source / name, destination / name)

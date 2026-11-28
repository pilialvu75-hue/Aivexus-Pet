"""Offline normalization of bundled PCM16 effects, shared across platforms."""
import math
import struct
import wave
from pathlib import Path

TARGET_RMS_DBFS = -18.0
PEAK_DBFS = -1.0

def normalize_pcm16(path: Path):
    with wave.open(str(path), "rb") as f:
        params = f.getparams()
        if params.sampwidth != 2 or params.comptype != "NONE":
            raise ValueError(f"Expected PCM16 WAV: {path.name}")
        samples = [v[0] for v in struct.iter_unpack("<h", f.readframes(params.nframes))]
    peak = max(map(abs, samples), default=0)
    if not peak:
        raise ValueError(f"Silent effect: {path.name}")
    # Exclude very quiet tails/silence from the active RMS estimate.
    threshold = max(1, peak * 0.05)
    active = [v for v in samples if abs(v) >= threshold]
    rms = math.sqrt(sum(v*v for v in active) / len(active))
    gain = min(32767 * 10**(TARGET_RMS_DBFS/20) / rms,
               32767 * 10**(PEAK_DBFS/20) / peak)
    data = b"".join(struct.pack("<h", round(v * gain)) for v in samples)
    temp = path.with_suffix(".tmp")
    with wave.open(str(temp), "wb") as f:
        f.setparams(params)
        f.writeframes(data)
    temp.replace(path)
    print(f"Normalized {path.name}: gain {20*math.log10(gain):+.1f} dB")

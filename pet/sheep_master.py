import base64
import hashlib
import zlib

def generate_master(root, out):
    raw = zlib.decompress(base64.b64decode((root / "art/sheep-master-64.b64").read_text().strip(), validate=True))
    if len(raw) != 10 * 2048 or hashlib.sha256(raw).hexdigest() != "7f58bf202b6a64650f955a49fec33c7c1121ab335e6f6de02ecf295f689bf506":
        raise RuntimeError("Invalid 64-pixel sheep master")
    frames = [raw[i:i+2048].hex() for i in range(0, len(raw), 2048)]
    ids = [0,1,2,39,40,41,5,6,7,8]
    colors = [(0,0,0),(24,18,28),(62,52,66),(120,90,137),(185,154,199),(32,185,190),(220,188,128),(255,237,177),(255,250,215),(54,53,56),(246,218,153),(255,255,255),(188,170,194),(14,100,114),(233,155,183),(127,110,142)]
    values = ",".join('"'+s+'"' for s in frames)
    dest = out / "android/app/src/main/kotlin/com/aivexus/aivexus_pet"
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "SheepMasterFrames.kt").write_text("package com.aivexus.aivexus_pet\ninternal val masterFrames=arrayOf("+values+")\ninternal val masterIds=intArrayOf("+",".join(map(str,ids))+")\ninternal val masterColors=intArrayOf("+",".join("android.graphics.Color.rgb(%d,%d,%d)"%c for c in colors)+")\n", encoding="utf-8")
    (out / "windows/runner/sheep_master_frames.h").write_text("#pragma once\ninline constexpr const char* masterFrames[]={"+values+"};\ninline constexpr int masterIds[]={"+",".join(map(str,ids))+"};\ninline const COLORREF masterColors[]={"+",".join("RGB(%d,%d,%d)"%c for c in colors)+"};\n", encoding="utf-8")
    (out / "lib/sheep_master_frames.dart").write_text("import 'dart:ui';\nconst masterFrames=<String>["+values+"];\nconst masterIds=<int>["+",".join(map(str,ids))+"];\nconst masterColors=<Color>["+",".join("Color(0xff%02x%02x%02x)"%c for c in colors)+"];\n", encoding="utf-8")

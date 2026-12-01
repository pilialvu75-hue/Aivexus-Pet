import base64
import json
import hashlib
import zlib

def clean_frame(frame, strip_shadow=True):
    # Work in the palette-index grid at build time, never in the render loop.
    pixels = list(frame)
    for y in range(52, 64):
        for x in range(64):
            i = y * 64 + x
            if strip_shadow and pixels[i] in "34cf":
                pixels[i] = "0"
    remaining = {i for i, c in enumerate(pixels) if c != "0"}
    largest = set()
    while remaining:
        seed = remaining.pop()
        component = {seed}
        queue = [seed]
        while queue:
            i = queue.pop()
            x, y = i % 64, i // 64
            for yy in range(max(0, y-1), min(64, y+2)):
                for xx in range(max(0, x-1), min(64, x+2)):
                    j = yy * 64 + xx
                    if j in remaining:
                        remaining.remove(j)
                        component.add(j)
                        queue.append(j)
        if len(component) > len(largest):
            largest = component
    if len(largest) < 300:
        raise RuntimeError("Empty sheep sprite after cleanup")
    return "".join(c if i in largest else "0" for i, c in enumerate(pixels))

def generate_master(root, out):
    raw = zlib.decompress(base64.b64decode((root / "art/sheep-master-64.b64").read_text().strip(), validate=True))
    if len(raw) != 10 * 2048 or hashlib.sha256(raw).hexdigest() != "7f58bf202b6a64650f955a49fec33c7c1121ab335e6f6de02ecf295f689bf506":
        raise RuntimeError("Invalid 64-pixel sheep master")
    jump_roll = zlib.decompress(base64.b64decode((root / "art/sheep-jump-roll-64.b64").read_text().strip(), validate=True))
    if len(jump_roll) != 10 * 2048 or hashlib.sha256(jump_roll).hexdigest() != "9328c8784dabfc76f2aa18a945819f73aae5c978df06cb5088c087b416f8a3f0":
        raise RuntimeError("Invalid jump and roll master")
    raw += jump_roll
    frames = [clean_frame(raw[i:i+2048].hex()) for i in range(0, len(raw), 2048)]
    ids = [0,1,2,39,40,41,5,6,7,8,9,10,11,12,13,14,15,16,17,18]
    # These direct crops were individually shadow-masked before indexing.
    # Do not run lower-row lavender removal on the sleeping sheep's face.
    expressions = zlib.decompress(base64.b64decode((root / "art/sheep-sleep-expressions-64.b64").read_text().strip(), validate=True))
    if len(expressions) != 10 * 2048 or hashlib.sha256(expressions).hexdigest() != "f9a39b439971b39ca18ca734397e442818f3f10d6b0f50b78891cf11dd4b778e":
        raise RuntimeError("Invalid sleep and expression master")
    frames += [expressions[i:i+2048].hex() for i in range(0, len(expressions), 2048)]
    ids += [4,29,30,31,3,32,19,20,21,42]
    outdoors = zlib.decompress(base64.b64decode((root / "art/sheep-outdoors-64.b64").read_text().strip(), validate=True))
    if len(outdoors) != 9 * 2048 or hashlib.sha256(outdoors).hexdigest() != "4ccb46c28c5351757140c9e6ef4caea5c5e715f9ea4178684742149860ca66f0":
        raise RuntimeError("Invalid flower, grazing and climbing master")
    frames += [clean_frame(outdoors[i:i+2048].hex(), strip_shadow=False) for i in range(0, len(outdoors), 2048)]
    ids += [43,44,45,46,47,48,22,23,24]
    bath = zlib.decompress(base64.b64decode((root / "art/sheep-bath-shake-64.b64").read_text().strip(), validate=True))
    if len(bath) != 6 * 2048 or hashlib.sha256(bath).hexdigest() != "a8c3bb2fe8f02e64d7c395eccff8118d7205c438c058465698ba9aedf467413b":
        raise RuntimeError("Invalid bath and shake master")
    frames += [bath[i:i+2048].hex() for i in range(0, len(bath), 2048)]
    ids += [36,37,38,49,50,51]
    if any(len(frame) != 4096 or sum(c != "0" for c in frame) < 300 for frame in frames):
        raise RuntimeError("Invalid visible sheep frame")
    if len(frames) != len(ids) or len(set(ids)) != len(ids):
        raise RuntimeError("Invalid sheep master frame mapping")
    colors = [(0,0,0),(24,18,28),(62,52,66),(120,90,137),(185,154,199),(32,185,190),(220,188,128),(255,237,177),(255,250,215),(54,53,56),(246,218,153),(255,255,255),(188,170,194),(14,100,114),(233,155,183),(127,110,142)]
    values = ",".join('"'+s+'"' for s in frames)
    dest = out / "android/app/src/main/kotlin/com/aivexus/aivexus_pet"
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "SheepMasterFrames.kt").write_text("package com.aivexus.aivexus_pet\ninternal val masterFrames=arrayOf("+values+")\ninternal val masterIds=intArrayOf("+",".join(map(str,ids))+")\ninternal val masterColors=intArrayOf("+",".join("android.graphics.Color.rgb(%d,%d,%d)"%c for c in colors)+")\n", encoding="utf-8")
    (out / "windows/runner/sheep_master_frames.h").write_text("#pragma once\ninline constexpr const char* masterFrames[]={"+values+"};\ninline constexpr int masterIds[]={"+",".join(map(str,ids))+"};\ninline const COLORREF masterColors[]={"+",".join("RGB(%d,%d,%d)"%c for c in colors)+"};\n", encoding="utf-8")
    (out / "lib/sheep_master_frames.dart").write_text("import 'dart:ui';\nconst masterFrames=<String>["+values+"];\nconst masterIds=<int>["+",".join(map(str,ids))+"];\nconst masterColors=<Color>["+",".join("Color(0xff%02x%02x%02x)"%c for c in colors)+"];\n", encoding="utf-8")

    # A single indexed source for the two non-interactive sky actors.
    props = json.loads((root / "art/sheep-sky.json").read_text(encoding="utf-8"))
    for name in ("Ufo", "Moon"):
        item = props[name]
        width, height = item["width"], item["height"]
        rows, colors = item["rows"], item["colors"]
        if len(rows) != height or any(len(row) != width or any(c not in "0123456789abcdef" for c in row) for row in rows) or len(colors) != 16:
            raise RuntimeError("Invalid sky sprite: " + name)
        pixels = "".join(rows)
        key = "sky" + name
        with (dest / "SheepMasterFrames.kt").open("a", encoding="utf-8") as f:
            f.write("internal const val "+key+"Pixels="+json.dumps(pixels)+"\n")
            f.write("internal val "+key+"Colors=intArrayOf("+",".join("android.graphics.Color.rgb(%d,%d,%d)"%tuple(c) for c in colors)+")\n")
        with (out / "windows/runner/sheep_master_frames.h").open("a", encoding="utf-8") as f:
            f.write("inline constexpr const char* "+key+"Pixels="+json.dumps(pixels)+";\n")
            f.write("inline const COLORREF "+key+"Colors[]={"+",".join("RGB(%d,%d,%d)"%tuple(c) for c in colors)+"};\n")
        with (out / "lib/sheep_master_frames.dart").open("a", encoding="utf-8") as f:
            f.write("const "+key+"Pixels="+json.dumps(pixels)+";\n")
            f.write("const "+key+"Colors=<Color>["+",".join("Color(0xff%02x%02x%02x)"%tuple(c) for c in colors)+"];\n")

"""Generate native render tables from the same transparent PNGs as the gallery."""
import hashlib
import json
import math
import struct
import zlib

# Order is a storage protocol: legacy avatar indices 0 through 29 are unchanged.
# Each preset defines idle, walk/flight, airborne and reaction frames.
PRESETS = {
    "lamu": ((0, 0, 1, 2, 2, 3, 3), (6, 7, 8, 9, 20, 17), (4, 5, 6, 7, 8, 9), (15, 16, 21, 15)),
    "ataru": ((0, 0, 1, 2, 2, 3, 3), (18, 19, 20, 21), (4, 5, 6, 7, 8, 9, 10, 11), (14, 15, 16, 14)),
    "miku": ((7, 7, 7, 19, 7, 7, 21), (0, 9, 2, 11), (12, 12, 17, 7), (3, 12, 13, 14, 15, 15, 17, 18, 7)),
    "luffy": ((0, 0, 1, 0, 1, 1), (2, 12, 3, 13), (4, 5, 14, 15, 4), (6, 8, 11, 0)),
}
# One authored frame per beat (120ms); repeat to hold a pose.
LUFFY_SCENES = (
    (0, 0, 1, 1, 6, 6, 16, 7, 7, 17, 8, 8, 1, 0, 0),
    (0, 0, 4, 15, 18, 18, 19, 9, 9, 9, 10, 10, 20, 0, 0),
    (0, 0, 6, 8, 11, 11, 11, 21, 21, 11, 11, 21, 1, 1, 0),
)


# Two small zig-zag rays beside the sprite (one pulse, not a screen flash).
LAMU_SPARKS = ((18,39,9,47,17,50,5,62), (76,35,85,41,79,46,91,55))
LAMU_SPARK_TICKS = 12  # 480 ms, then the ordinary flight begins


def lamu_flight_track():
    """Columns: altitude and release-altitude weight in permille, sprite frame."""
    def ease(t):
        return t*t*(3-2*t)
    flight = (6, 7, 8, 9, 20, 17)
    track = []
    for t in range(113):
        if t < 18:
            a = ease(t/18)
            row = (round(1000*a), round(1000*(1-a)), (4,5,6,7)[t//5])
        elif t < 90:
            a = 1 - .09*math.sin(math.pi*(t-18)/72)**2*math.sin(math.pi*(t-18)/24)**2
            row = (round(1000*a), 0, flight[((t-18)//3)%len(flight)])
        else:
            a = 1-ease((t-90)/22)
            row = (round(1000*a), 0, (10,12,11,13)[min(3,(t-90)//6)])
        track.append(row)
    return track


def lamu_ataru_duo_track():
    """x, y and frame for each full-size sprite, followed by bolt visibility."""
    track = []
    for t in range(75):
        if t < 18:
            q = t/18
            row = (round(24*q), -round(6*math.sin(math.pi*q)), (6,7,8,9)[t//4%4],
                   96-round(16*q), 0, (18,19,20,21)[t//4%4], 0)
        elif t < 30:
            row = (24, -2, (15,16,21)[(t-18)//4], 80, 0,
                   (14,15,16)[(t-18)//4], int(21 <= t <= 27))
        elif t < 48:
            q = (t-30)/18
            row = (24-round(10*q), -2, (16,13,13)[(t-30)//6], 80+round(16*q),
                   -round(10*math.sin(math.pi*q)), (17,18,17)[(t-30)//6], 0)
        else:
            q = (t-48)/26
            row = (round(14*(1-q)), 0, (13,14,0)[(t-48)//9], 96, 0,
                   (12,13,0)[(t-48)//9], 0)
        track.append(row)
    return track


def miku_note_track():
    """Miku x and frame, and the musical note x/y/visibility, at 40 ms per tick."""
    walk = (0, 9, 2, 11)
    trip = (3, 12, 13, 14, 15, 16, 15)
    up = (15, 17, 18, 19, 20, 21, 7)
    track = []
    for t in range(125):
        if t < 18:
            row = (8, 7, 62+t*2, 43-round(t*.7), 1)
        elif t < 46:
            q = (t-18)/28
            row = (8+round(62*q), walk[((t-18)//3)%4], 98+round(56*q), 31-round(12*math.sin(math.pi*q)), 1)
        elif t < 74:
            q = (t-46)/28
            row = (70+round(15*q), trip[(t-46)//4], 154+round(16*math.sin(math.pi*q)), 31+round(9*q), 1)
        elif t < 102:
            q = (t-74)/28
            row = (85, up[(t-74)//4], 154-round(27*q), 40-round(14*math.sin(math.pi*q/2)), 1)
        else:
            row = (85, (19,21,7)[min(2,(t-102)//7)], 126, 26, int(t <= 105))
        track.append(row)
    return track


def decode_rgba(path):
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path}: not a PNG")
    parts = []
    pos = 8
    while pos < len(data):
        length, tag = struct.unpack_from(">I4s", data, pos)
        payload = data[pos + 8:pos + 8 + length]
        if tag == b"IHDR":
            w, h, depth, color, compression, filtering, interlace = struct.unpack(">IIBBBBB", payload)
            if (w, h, depth, color, compression, filtering, interlace) != (512, 192, 8, 6, 0, 0, 0):
                raise ValueError(f"{path}: expected a 512 × 192 straight RGBA atlas")
        if tag == b"IDAT":
            parts.append(payload)
        pos += 12 + length
    stride = 512 * 4
    raw = zlib.decompress(b"".join(parts))
    if len(raw) != 192 * (stride + 1):
        raise ValueError(f"{path}: invalid scanlines")
    prev = bytearray(stride)
    rows = []
    for pos in range(0, len(raw), stride + 1):
        mode = raw[pos]
        row = bytearray(raw[pos + 1:pos + 1 + stride])
        for i in range(stride):
            a = row[i-4] if i >= 4 else 0
            b = prev[i]
            c = prev[i-4] if i >= 4 else 0
            if mode == 0:
                pred = 0
            elif mode == 1:
                pred = a
            elif mode == 2:
                pred = b
            elif mode == 3:
                pred = (a+b)//2
            elif mode == 4:
                p = a+b-c
                pa, pb, pc = abs(p-a), abs(p-b), abs(p-c)
                pred = a if pa <= pb and pa <= pc else b if pb <= pc else c
            else:
                raise ValueError(f"{path}: invalid filter")
            row[i] = (row[i]+pred) & 255
        rows.append(row)
        prev = row
    return rows


def load_preset(root, name):
    folder = root / "art/gallery" / name
    meta = json.loads((folder / "manifest.json").read_text(encoding="utf-8"))
    palette = [tuple(c) for c in meta["palette"]]
    if (meta["character"], meta["frameCount"], meta["facing"]) not in ((name, 22, "left"), (name, 22, "right")) or len(palette) != 16:
        raise ValueError(f"{name}: invalid sprite metadata")
    colors = {rgb: i for i, rgb in enumerate(palette) if i}
    rows = decode_rgba(folder / f"{name}-atlas-64.png")
    frames, normalized = [], []
    for n in range(22):
        dx, dy = n % 8 * 64, n // 8 * 64
        frame = []
        for y in range(dy, dy+64):
            row = rows[y]
            line = ""
            for x in range(dx*4, (dx+64)*4, 4):
                r, g, b, a = row[x:x+4]
                if a not in (0, 255):
                    raise ValueError(f"{name}: unexpected partial alpha")
                line += format(colors[(r, g, b)] if a else 0, "x")
            frame.append(line)
        frames.append("".join(frame))
        normalized.append("".join(r[::-1] if meta["facing"] == "left" else r for r in frame))
    if hashlib.sha256(bytes.fromhex("".join(frames))).hexdigest() != meta["rawSha256"]:
        raise ValueError(f"{name}: atlas does not match the approved frame data")
    return palette, normalized


def generate_sprite_presets(root, out, kotlin_dir):
    sprites = [load_preset(root, key) for key in PRESETS]
    moves = list(PRESETS.values())
    def nested(blocks, wrap):
        return wrap(",".join(blocks))
    def colors(p, rgb):
        return ",".join(rgb(*c) for c in p)
    def frames(f):
        return ",".join(json.dumps(s) for s in f)
    def ids(seq):
        return ",".join(map(str, seq))
    banner = "// Generated by pet/sprite_presets.py. Do not edit.\n"
    d = banner + "const spritePresetFrames = <List<String>>[\n"
    d += ",\n".join(f"[{frames(f)}]" for _, f in sprites) + "\n];\n"
    d += "const spritePresetColors = <List<int>>[" + ",".join(
        "["+colors(p, lambda r,g,b: hex(0xff000000|(r<<16)|(g<<8)|b))+"]" for p,_ in sprites
    ) + "];\n"
    d += "const spritePresetMoves = <List<List<int>>>[" + ",".join(
        nested(("["+ids(s)+"]" for s in v), lambda x:"["+x+"]") for v in moves
    ) + "];\n"
    d += "const luffySceneFrames = <List<int>>[" + ",".join("["+ids(s)+"]" for s in LUFFY_SCENES) + "];\n"
    lamu_track = lamu_flight_track()
    d += "const lamuFlightTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in lamu_track) + "];\n"
    d += "const lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+";\n"
    d += "const lamuSparkBolts = <List<int>>[" + ",".join("["+ids(row)+"]" for row in LAMU_SPARKS) + "];\n"
    duo = lamu_ataru_duo_track()
    d += "const lamuAtaruDuoTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in duo) + "];\n"
    note = miku_note_track()
    d += "const mikuNoteTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in note) + "];\n"
    (out / "lib/sprite_preset_data.dart").write_text(d, encoding="utf-8")
    k = banner + "package com.aivexus.aivexus_pet\nimport android.graphics.Color\ninternal object SpritePresetData {\n"
    k += "val frames = arrayOf(\n" + ",\n".join(f"arrayOf({frames(f)})" for _,f in sprites) + "\n)\n"
    k += "val colors = arrayOf(" + ",".join(
        "intArrayOf("+colors(p, lambda r,g,b: f"Color.rgb({r},{g},{b})")+")" for p,_ in sprites
    ) + ")\n"
    k += "val moves = arrayOf(" + ",".join(
        nested(("intArrayOf("+ids(s)+")" for s in v), lambda x:"arrayOf("+x+")") for v in moves
    ) + ")\n}\n"
    k = k[:-2] + "val luffyScenes = arrayOf(" + ",".join("intArrayOf("+ids(s)+")" for s in LUFFY_SCENES) + ")\n}\n"
    k = k[:-2] + "val lamuFlightTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in lamu_track) + ")\n}\n"
    k = k[:-2] + "const val lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+"\n"
    k += "val lamuSparkBolts = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in LAMU_SPARKS) + ")\n}\n"
    k = k[:-2] + "val lamuAtaruDuoTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in duo) + ")\n}\n"
    k = k[:-2] + "val mikuNoteTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in note) + ")\n}\n"
    (kotlin_dir / "SpritePresetData.kt").write_text(k, encoding="utf-8")
    w = banner + "#pragma once\nnamespace pet {\ninline const char* spritePresetFrames[][22] = {\n"
    w += ",\n".join("{"+frames(f)+"}" for _,f in sprites) + "\n};\n"
    w += "inline const COLORREF spritePresetColors[][16] = {" + ",".join(
        "{"+colors(p, lambda r,g,b: f"RGB({r},{g},{b})")+"}" for p,_ in sprites
    ) + "};\n"
    # Pad the native timeline rows with -1; runtime trims at the first sentinel.
    w += "inline constexpr int spritePresetMoves[][4][10] = {" + ",".join(
        nested(("{"+ids((*s,*([-1]*(10-len(s)))))+"}" for s in v), lambda x:"{"+x+"}") for v in moves
    ) + "};\n}\n"
    assert len({len(s) for s in LUFFY_SCENES}) == 1
    w = w[:-2] + f"inline constexpr int luffyScenes[][{len(LUFFY_SCENES[0])}] = {{" + ",".join(
        "{"+ids(s)+"}" for s in LUFFY_SCENES
    ) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuFlightTrack[][3] = {" + ",".join("{"+ids(row)+"}" for row in lamu_track) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+";\n"
    w += "inline constexpr int lamuSparkBolts[][8] = {" + ",".join("{"+ids(row)+"}" for row in LAMU_SPARKS) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuAtaruDuoTrack[][7] = {" + ",".join("{"+ids(row)+"}" for row in duo) + "};\n}\n"
    w = w[:-2] + "inline constexpr int mikuNoteTrack[][5] = {" + ",".join("{"+ids(row)+"}" for row in note) + "};\n}\n"
    (out / "windows/runner/sprite_preset_data.h").write_text(w, encoding="utf-8")

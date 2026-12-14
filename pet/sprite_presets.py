"""Generate native render tables from the same transparent PNGs as the gallery."""
import hashlib
import json
import math
import struct
import zlib

if __package__:
    from .ranma_akane_scene import ranma_akane_track
    from .shampoo_ramen import track as shampoo_ramen_track
    from .ranma_cameos import ORDER as RANMA_ORDER, genma_track, happosai_track
    from .zoro_tree import zoro_tree_track
    from .luffy_gear5_scenes import gear5_stage, GEAR5_SLOT
    from .luffy_gear234_scenes import gear234_stage, GEAR234_SLOTS, AMBIENT_ORDER
    from .chopper_transform import PALETTE as MONSTER_PALETTE, TRANSFORM_BEATS, transformation_frames
else:
    from ranma_akane_scene import ranma_akane_track
    from shampoo_ramen import track as shampoo_ramen_track
    from ranma_cameos import ORDER as RANMA_ORDER, genma_track, happosai_track
    from zoro_tree import zoro_tree_track
    from luffy_gear5_scenes import gear5_stage, GEAR5_SLOT
    from luffy_gear234_scenes import gear234_stage, GEAR234_SLOTS, AMBIENT_ORDER
    from chopper_transform import PALETTE as MONSTER_PALETTE, TRANSFORM_BEATS, transformation_frames

# Order is a storage protocol: legacy avatar indices 0 through 29 are unchanged.
# Each preset defines idle, walk/flight, airborne and reaction frames.
PRESETS = {
    "lamu": ((0, 0, 1, 2, 2, 3, 3), (6, 7, 8, 9, 20, 17), (4, 5, 6, 7, 8, 9), (15, 16, 21, 15)),
    "ataru": ((0, 0, 1, 2, 2, 3, 3), (18, 19, 20, 21), (4, 5, 6, 7, 8, 9, 10, 11), (14, 15, 16, 14)),
    "miku": ((7, 7, 7, 19, 7, 7, 21), (0, 9, 2, 11), (12, 12, 17, 7), (3, 12, 13, 14, 15, 15, 17, 18, 7)),
    "luffy": ((0, 0, 1, 0, 1, 1), (2, 12, 3, 13), (4, 5, 14, 15, 4), (6, 8, 11, 0)),
    "chopper": ((0, 0, 1, 0, 2, 0), (3, 4, 5, 6, 7, 8), (9, 10, 11, 12, 13), (0, 14, 15, 0)),
    "zoro": ((0,0,1,2,1,0), (3,4,5,6,7,8), (9,10,11,12), (13,14,15,0)),
    # Existing storage IDs 17 and 18, appended render slots 6 and 7.
    "elfWoman": ((0,0,1,0,2,0), (4,5,6,7,8,9), (10,11,12,13), (14,15,3,0)),
    "elfMan": ((0,1,0,0,2,0), (4,5,6,7,8,9), (10,11,12,13), (15,14,3,0)),
    "luffyGear5": ((0,7,14), (1,2,3,4), (8,9,10,11), (15,16,17,18)),
    **{f"luffyGear{gear}": ((0,), (1,2,3), (4,5,6), (7,8,9)) for gear in (2,3,4)},
    "ranma": ((0,1,0,2), (3,4,5,6), (7,8,9,10,11), (12,15,18,21)),
    "akane": ((0,1,0,2), (4,3,6,5), (7,8,10,9,11), (18,13,15,21)),
    "ranmaGirl": ((0,1,0,2), (3,4,5,6), (7,8,9,10,11), (12,15,18,21)),
    "akaneGi": ((0,1,0,2), (4,3,6,5), (7,8,10,9,11), (18,13,15,21)),
    "shampooCameo": ((10,), (0,1,2,3), (6,7), (10,11,12)),
    "genmaCameo": ((3,4), (0,1,2), (0,1), (3,4,6)),
    "happosaiCameo": ((5,6), (0,1,2), (3,4), (4,5,6)),
    "gorjuss": ((0,0,1,2), (3,4,5,6,7,8), (9,10,11,12), (13,16,17,18,19,19,20,21,15,0)),
}
LUFFY_STAGE_SLOTS = (3,3,3,*(GEAR5_SLOT,)*4,*GEAR234_SLOTS)
# A unique action per elf, driven by one shared beat track on both overlays:
# Elfa grows a seed into a mote; Elfo lifts a lantern and a firefly escapes.
ELF_SCENE = (0,0,16,16,17,17,17,18,18,18,18,19,19,19,19,20,20,20,20,21,21,3,0,0)

# One authored frame per beat (120ms); repeat to hold a pose.
LUFFY_SCENES = (
    (0, 0, 1, 1, 6, 6, 16, 7, 7, 17, 8, 8, 1, 0, 0),
    (0, 0, 4, 15, 18, 18, 19, 9, 9, 9, 10, 10, 20, 0, 0),
    (0, 0, 6, 8, 11, 11, 11, 21, 21, 11, 11, 21, 1, 1, 0),
    # Seven transformation scenes use separate wide stage tracks.
    *((0,)*15,)*7,
)


# Both native overlays tick every 40 ms. First cue after 25–45 s, then every 55–95 s.
AMBIENT_STAGE_TICKS = (625, 1125, 1375, 2375)
# Discovers a cotton candy, lifts it, takes a bite, then hops with delight.
CHOPPER_SCENE = (0,0,1,1,16,16,16,17,17,17,18,18,19,19,20,20,21,21,10,11,13,21,21,0,0)


# One continuous wrong-turn gag: check the compass, strut one way, turn, then shrug.
# Columns: left edge on the 192 px stage, sprite pose, face left.
ZORO_LOST_TRACK = (
    (48,0,0),(48,1,0),(48,16,0),(48,16,0),(48,17,0),(48,18,0),(48,16,0),
    (54,3,0),(62,4,0),(70,5,0),(78,6,0),(86,7,0),(94,8,0),
    (94,19,0),(94,19,0),(94,20,1),(94,20,1),
    (86,3,1),(76,4,1),(66,5,1),(56,6,1),(46,7,1),(36,8,1),
    (36,21,0),(36,21,0),(36,21,0),(40,3,0),(44,4,0),(48,0,0),(48,0,0),
)


def luffy_stage(scene):
    """192x96 stage. Rows: sprite x, frame, crop, then flat x/y/w/h/RGB commands."""
    if 3 <= scene <= 6:
        return gear5_stage(scene)
    if 7 <= scene <= 9:
        return gear234_stage(scene)
    if scene not in (0, 2):
        return ()
    rows = []
    wood, dark, gold, light = 0x9E5125, 0x4C261A, 0xEFAD38, 0xFFDE72
    for beat in range(28):
        rects = []
        def rect(x, y, w, h, color):
            rects.extend((x, y, w, h, color))
        crop = 64
        if scene == 0:
            x, frame = 0, 0
            reach = (0,0,0,0,97,128,158,179,184,184,184,184,184,180,158,127,99,0,0,0,0,0,0,0,0,0,0,0)[beat]
            if reach:
                frame, crop = 7, 48
                rect(69, 50, reach-69, 8, 0x3F2215)
                rect(69, 52, reach-69, 4, 0xF7C788)
                rect(69, 52, reach-69, 1, 0xF8DEBA)
                rect(reach-5, 47, 10, 13, 0x3F2215)
                rect(reach-7, 50, 14, 8, 0x3F2215)
                rect(reach-4, 49, 8, 9, 0xDFA462)
                rect(reach-2, 49, 5, 5, 0xF8DEBA)
                if 7 <= beat <= 9:
                    rect(reach-34, 45, 22, 1, 0xE2BC83)
                    rect(reach-48, 61, 29, 1, 0xE2BC83)
            elif beat in (2,3):
                frame = 6
            elif 17 <= beat < 20:
                frame = 8
        else:
            x = (0,0,0,5,12,22,32,42,52,60,67,70,70,70,70,70,70,70,70,70,70,70,70,66,50,33,16,0)[beat]
            frame = (0,0,1,2,12,3,13,2,12,3,13,4,15,4,1,1,10,10,10,10,10,0,0,2,12,3,13,0)[beat]
            if 1 <= beat <= 25:
                rect(121, 71, 35, 18, dark)
                rect(123, 73, 31, 14, wood)
                rect(124, 84, 29, 2, 0x773C22)
                for band in (125, 150):
                    rect(band, 72, 3, 15, gold)
                opened = 14 <= beat <= 22
                if opened:
                    rect(122, 59, 33, 12, dark)
                    rect(124, 61, 29, 7, wood)
                    rect(124, 69, 29, 4, gold)
                    rect(132, 67, 12, 4, light)
                else:
                    rect(122, 65, 33, 9, dark)
                    rect(124, 67, 29, 5, 0xB46A34)
                rect(135, 73, 7, 6, gold)
                rect(138, 75, 1, 3, dark)
                if 14 <= beat <= 22:
                    t = beat-14
                    for i, velocity in enumerate((-3, -1, 1, 3)):
                        tt = t-i
                        if tt < 0:
                            continue
                        cx = 137 + velocity * (tt+1)
                        cy = 67 - 9*tt + tt*tt
                        rect(cx, cy, 5, 5, gold)
                        rect(cx+1, cy, 2, 4, light)
                    if 15 <= beat <= 18:
                        rect(139, 34, 2, 10, light)
                        rect(135, 38, 10, 2, light)
        rows.append((x, frame, crop, *rects))
    return rows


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


def decode_rgba(path, tile_size=64):
    atlas_width, atlas_height = 8*tile_size, 3*tile_size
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
            if (w, h, depth, color, compression, filtering, interlace) != (atlas_width, atlas_height, 8, 6, 0, 0, 0):
                raise ValueError(f"{path}: expected a {atlas_width} × {atlas_height} straight RGBA atlas")
        if tag == b"IDAT":
            parts.append(payload)
        pos += 12 + length
    stride = atlas_width * 4
    raw = zlib.decompress(b"".join(parts))
    if len(raw) != atlas_height * (stride + 1):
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
    tile_size = meta["frameWidth"]
    expected = 128 if name in {"ranma", "ranmaGirl", "akane", "akaneGi"} else 64
    if (tile_size, meta["frameHeight"], meta["columnCount"]) != (expected, expected, 8):
        raise ValueError(f"{name}: invalid sprite dimensions")
    rows = decode_rgba(folder / f"{name}-atlas-{tile_size}.png", tile_size)
    frames, normalized = [], []
    for n in range(22):
        dx, dy = n % 8 * tile_size, n // 8 * tile_size
        frame = []
        for y in range(dy, dy+tile_size):
            row = rows[y]
            line = ""
            for x in range(dx*4, (dx+tile_size)*4, 4):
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
    sizes = [math.isqrt(len(f[0])) for _, f in sprites]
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
    d += f"const gorjussPresetSlot = {list(PRESETS).index('gorjuss')};\n"
    d += "const spritePresetSourceSizes = <int>[" + ids(sizes) + "];\n"
    d += "const spritePresetColors = <List<int>>[" + ",".join(
        "["+colors(p, lambda r,g,b: hex(0xff000000|(r<<16)|(g<<8)|b))+"]" for p,_ in sprites
    ) + "];\n"
    d += "const spritePresetMoves = <List<List<int>>>[" + ",".join(
        nested(("["+ids(s)+"]" for s in v), lambda x:"["+x+"]") for v in moves
    ) + "];\n"
    d += "const elfSceneFrames = <int>[" + ids(ELF_SCENE) + "];\n"
    d += f"const luffyGear5Slot = {GEAR5_SLOT};\n"
    d += "const luffyStageSlots = <int>[" + ids(LUFFY_STAGE_SLOTS) + "];\n"
    d += "const luffyAmbientOrder = <int>[" + ids(AMBIENT_ORDER) + "];\n"
    d += "const luffySceneFrames = <List<int>>[" + ",".join("["+ids(s)+"]" for s in LUFFY_SCENES) + "];\n"
    luffy_stages = [luffy_stage(i) for i in range(len(LUFFY_SCENES))]
    d += "const luffyStages = <List<List<int>>>[" + ",".join("["+",".join("["+ids(row)+"]" for row in stage)+"]" for stage in luffy_stages) + "];\n"
    d += "const chopperTransformBeats = <List<List<int>>>[" + ",".join("["+",".join("["+ids(row)+"]" for row in scene)+"]" for scene in TRANSFORM_BEATS) + "];\n"
    chopper_art = transformation_frames()
    zoro_tree = zoro_tree_track()
    d += "const zoroTreeTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in zoro_tree) + "];\n"
    d += "const zoroLostTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in ZORO_LOST_TRACK) + "];\n"
    d += "const chopperSceneFrames = <int>[" + ids(CHOPPER_SCENE) + "];\n"
    lamu_track = lamu_flight_track()
    d += "const lamuFlightTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in lamu_track) + "];\n"
    d += "const lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+";\n"
    d += "const lamuSparkBolts = <List<int>>[" + ",".join("["+ids(row)+"]" for row in LAMU_SPARKS) + "];\n"
    duo = lamu_ataru_duo_track()
    d += "const lamuAtaruDuoTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in duo) + "];\n"
    pair = ranma_akane_track()
    ramen = shampoo_ramen_track()
    cameo_tracks = (("genmaPillowTrack", genma_track()), ("happosaiTeaTrack", happosai_track()))
    d += "const ranmaAkaneTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in pair) + "];\n"
    d += "const shampooRamenTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in ramen) + "];\n"
    d += "const ranmaAmbientOrder = <int>[" + ids(RANMA_ORDER) + "];\n"
    for name, rows in cameo_tracks:
        d += f"const {name} = <List<int>>[" + ",".join("["+ids(row)+"]" for row in rows) + "];\n"
    note = miku_note_track()
    d += "const mikuNoteTrack = <List<int>>[" + ",".join("["+ids(row)+"]" for row in note) + "];\n"
    (out / "lib/sprite_preset_data.dart").write_text(d, encoding="utf-8")
    k = banner + "package com.aivexus.aivexus_pet\nimport android.graphics.Color\ninternal object SpritePresetData {\n"
    k += f"const val gorjussPresetSlot = {list(PRESETS).index('gorjuss')}\n"
    k += "val sourceSizes = intArrayOf(" + ids(sizes) + ")\n"
    k += "val frames = arrayOf(\n" + ",\n".join(f"arrayOf({frames(f)})" for _,f in sprites) + "\n)\n"
    k += "val colors = arrayOf(" + ",".join(
        "intArrayOf("+colors(p, lambda r,g,b: f"Color.rgb({r},{g},{b})")+")" for p,_ in sprites
    ) + ")\n"
    k += "val moves = arrayOf(" + ",".join(
        nested(("intArrayOf("+ids(s)+")" for s in v), lambda x:"arrayOf("+x+")") for v in moves
    ) + ")\n}\n"
    k = k[:-2] + f"const val luffyGear5Slot = {GEAR5_SLOT}\n"
    k += "val luffyStageSlots = intArrayOf("+ids(LUFFY_STAGE_SLOTS)+")\n"
    k += "val luffyAmbientOrder = intArrayOf("+ids(AMBIENT_ORDER)+")\n}\n"
    k = k[:-2] + "val luffyScenes = arrayOf(" + ",".join("intArrayOf("+ids(s)+")" for s in LUFFY_SCENES) + ")\n}\n"
    k = k[:-2] + "val chopperMonsterFrames = arrayOf("+frames(chopper_art)+")\n"
    k += "val chopperMonsterPalette = intArrayOf("+",".join(str(c) for c in MONSTER_PALETTE)+")\n"
    k += "val chopperTransformBeats = createChopperTransformBeats()\n"
    k += "private fun createChopperTransformBeats() = arrayOf("+",".join("arrayOf("+",".join("intArrayOf("+ids(row)+")" for row in scene)+")" for scene in TRANSFORM_BEATS)+")\n}\n"
    k = k[:-2] + "val zoroLostTrack = arrayOf("+",".join("intArrayOf("+ids(row)+")" for row in ZORO_LOST_TRACK)+")\n}\n"
    k = k[:-2] + "val chopperSceneFrames = intArrayOf("+ids(CHOPPER_SCENE)+")\n}\n"
    k = k[:-2] + "val elfSceneFrames = intArrayOf("+ids(ELF_SCENE)+")\n}\n"
    k = k[:-2] + "val ambientStageTicks = intArrayOf("+ids(AMBIENT_STAGE_TICKS)+")\n}\n"
    k = k[:-2] + "val luffyStages = createLuffyStages()\n"
    k += "private fun createLuffyStages() = arrayOf(" + ",".join("arrayOf<IntArray>("+",".join("intArrayOf("+ids(row)+")" for row in stage)+")" for stage in luffy_stages) + ")\n}\n"
    k = k[:-2] + "val lamuFlightTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in lamu_track) + ")\n}\n"
    k = k[:-2] + "const val lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+"\n"
    k += "val lamuSparkBolts = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in LAMU_SPARKS) + ")\n}\n"
    k = k[:-2] + "val lamuAtaruDuoTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in duo) + ")\n}\n"
    k = k[:-2] + "val ranmaAkaneTrack = createRanmaAkaneTrack()\n"
    k += "private fun createRanmaAkaneTrack() = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in pair) + ")\n"
    # Keep the new scene outside the JVM class initializer's 64 KiB limit.
    k += "val shampooRamenTrack: Array<IntArray> = createShampooRamenTrack()\n"
    k += "private fun createShampooRamenTrack() = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in ramen) + ")\n"
    k += "val ranmaAmbientOrder = intArrayOf(" + ids(RANMA_ORDER) + ")\n"
    for name, rows in cameo_tracks:
        fn = "create" + name[0].upper() + name[1:]
        k += f"val {name}: Array<IntArray> = {fn}()\n"
        k += f"private fun {fn}() = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in rows) + ")\n"
    k += "val mikuNoteTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in note) + ")\n}\n"
    z = banner + "package com.aivexus.aivexus_pet\ninternal object ZoroTreeData {\n"
    z += "val track = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in zoro_tree) + ")\n}\n"
    (kotlin_dir / "ZoroTreeData.kt").write_text(z, encoding="utf-8")
    (kotlin_dir / "SpritePresetData.kt").write_text(k, encoding="utf-8")
    w = banner + "#pragma once\nnamespace pet {\ninline const char* spritePresetFrames[][22] = {\n"
    # MSVC caps individual string tokens: adjacent 4KiB literals avoid
    # C2026 for a full 128² cell without changing its compiled bytes.
    def cpp_frames(data):
        return ",".join(" ".join(json.dumps(f[i:i+4096]) for i in range(0,len(f),4096)) for f in data)
    w += ",\n".join("{"+cpp_frames(f)+"}" for _,f in sprites) + "\n};\n"
    w += f"inline constexpr int gorjussPresetSlot = {list(PRESETS).index('gorjuss')};\n"
    w += "inline constexpr int spritePresetSourceSizes[] = {" + ids(sizes) + "};\n"
    w += "inline const COLORREF spritePresetColors[][16] = {" + ",".join(
        "{"+colors(p, lambda r,g,b: f"RGB({r},{g},{b})")+"}" for p,_ in sprites
    ) + "};\n"
    # Pad the native timeline rows with -1; runtime trims at the first sentinel.
    w += "inline constexpr int spritePresetMoves[][4][10] = {" + ",".join(
        nested(("{"+ids((*s,*([-1]*(10-len(s)))))+"}" for s in v), lambda x:"{"+x+"}") for v in moves
    ) + "};\n}\n"
    w = w[:-2] + f"inline constexpr int luffyGear5Slot = {GEAR5_SLOT};\n"
    w += "inline constexpr int luffyStageSlots[] = {"+ids(LUFFY_STAGE_SLOTS)+"};\n"
    w += "inline constexpr int luffyAmbientOrder[] = {"+ids(AMBIENT_ORDER)+"};\n}\n"
    assert len({len(s) for s in LUFFY_SCENES}) == 1
    w = w[:-2] + f"inline constexpr int luffyScenes[][{len(LUFFY_SCENES[0])}] = {{" + ",".join(
        "{"+ids(s)+"}" for s in LUFFY_SCENES
    ) + "};\n}\n"
    w = w[:-2] + "inline const char* chopperMonsterFrames[] = {"+frames(chopper_art)+"};\n"
    w += "inline constexpr int chopperMonsterPalette[] = {"+ids(MONSTER_PALETTE)+"};\n"
    w += f"inline constexpr int chopperTransformBeats[][{len(TRANSFORM_BEATS[0])}][4] = {{" + ",".join("{"+",".join("{"+ids(row)+"}" for row in scene)+"}" for scene in TRANSFORM_BEATS)+"};\n}\n"
    w = w[:-2] + "inline constexpr int zoroLostTrack[][3] = {"+",".join("{"+ids(row)+"}" for row in ZORO_LOST_TRACK)+"};\n}\n"
    w = w[:-2] + "inline constexpr int chopperSceneFrames[] = {"+ids(CHOPPER_SCENE)+"};\n}\n"
    w = w[:-2] + "inline constexpr int elfSceneFrames[] = {"+ids(ELF_SCENE)+"};\n}\n"
    w = w[:-2] + "inline constexpr int ambientStageTicks[] = {"+ids(AMBIENT_STAGE_TICKS)+"};\n}\n"
    # Stage rows are terminated with a negative x; zero padding is not rendered.
    width = max(len(row) for stage in luffy_stages for row in stage) + 1
    w = w[:-2] + "inline constexpr int luffyStageLengths[] = {"+ids(map(len,luffy_stages))+"};\n"
    w += f"inline constexpr int luffyStages[{len(luffy_stages)}][{max(map(len,luffy_stages))}][{width}] = {{" + ",".join(
        "{"+",".join("{"+ids((*row,-1))+"}" for row in stage)+"}" for stage in luffy_stages
    ) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuFlightTrack[][3] = {" + ",".join("{"+ids(row)+"}" for row in lamu_track) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+";\n"
    w += "inline constexpr int lamuSparkBolts[][8] = {" + ",".join("{"+ids(row)+"}" for row in LAMU_SPARKS) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuAtaruDuoTrack[][7] = {" + ",".join("{"+ids(row)+"}" for row in duo) + "};\n}\n"
    pair_width = max(map(len,pair))+1
    w = w[:-2] + f"inline constexpr int ranmaAkaneTrack[][{pair_width}] = {{" + ",".join("{"+ids((*row,-1))+"}" for row in pair) + "};\n"
    width = max(len(row) for row in ramen)+1
    w += f"inline constexpr int shampooRamenTrack[][{width}] = {{" + ",".join("{"+ids((*row,-1))+"}" for row in ramen) + "};\n"
    w += "inline constexpr int ranmaAmbientOrder[] = {" + ids(RANMA_ORDER) + "};\n"
    for name, rows in cameo_tracks:
        width = max(map(len,rows))+1
        w += f"inline constexpr int {name}[][{width}] = {{" + ",".join("{"+ids((*row,-1))+"}" for row in rows) + "};\n"
    w += "inline constexpr int mikuNoteTrack[][5] = {" + ",".join("{"+ids(row)+"}" for row in note) + "};\n}\n"
    size = max(map(len,zoro_tree))+1
    w = w[:-2] + f"inline constexpr int zoroTreeTrack[][{size}] = {{" + ",".join("{"+ids((*row,-1))+"}" for row in zoro_tree) + "};\n}\n"
    (out / "windows/runner/sprite_preset_data.h").write_text(w, encoding="utf-8")

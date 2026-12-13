"""Generate native render tables from the same transparent PNGs as the gallery."""
import hashlib
import json
import math
import struct
import zlib

if __package__:
    from .zoro_tree import zoro_tree_track
    from .chopper_transform import PALETTE as MONSTER_PALETTE, TRANSFORM_BEATS, transformation_frames
else:
    from zoro_tree import zoro_tree_track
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
    # Render-only transformation, not a selectable or persisted AvatarKind.
    "luffyGear5": ((0,7,14), (1,2,3,4), (8,9,10,11), (15,16,17,18)),
    "luffyGear2": ((0,1,2), (6,7,8,9), (10,11,12,13), (15,16,17,18)),
    "luffyGear3": ((0,1,2), (6,7,8,9), (10,11,12,13), (15,16,17,18)),
    "luffyGear4": ((0,1,2), (6,7,8,9), (10,11,12,13), (15,16,17,18)),
}
# A unique action per elf, driven by one shared beat track on both overlays:
# Elfa grows a seed into a mote; Elfo lifts a lantern and a firefly escapes.
ELF_SCENE = (0,0,16,16,17,17,17,18,18,18,18,19,19,19,19,20,20,20,20,21,21,3,0,0)

# One authored frame per beat (120ms); repeat to hold a pose.
LUFFY_SCENES = (
    (0, 0, 1, 1, 6, 6, 16, 7, 7, 17, 8, 8, 1, 0, 0),
    (0, 0, 4, 15, 18, 18, 19, 9, 9, 9, 10, 10, 20, 0, 0),
    (0, 0, 6, 8, 11, 11, 11, 21, 21, 11, 11, 21, 1, 1, 0),
    # Stage-only scene; keep the regular-size fallback table well formed.
    *((0, 0, 1, 6, 8, 4, 5, 14, 15, 9, 10, 4, 1, 1, 0),)*4,
)
# Each transformation keeps the same AvatarKind. Positive poses still use
# regular Luffy; negative poses use the render-only slot assigned to the scene.
LUFFY_STAGE_SLOTS = (3, 3, 3, 9, 10, 11, 8)
LUFFY_AMBIENT_ORDER = (6, 0, 3, 1, 4, 2, 5)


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
    """192x96 stage. Rows: x, signed frame, crop, then x/y/w/h/RGB commands."""
    if scene in (3,4,5):
        return luffy_form_stage(scene)
    if scene == 6:
        # Keep the normal Luffy asset and old stage row format unchanged.
        # Small bounce, then an unmistakable sustained hand-over-eyes laugh.
        x = (0,0,0,0,0,3,7,14,24,33,41,46,48,48,49,49,48,47,45,43,38,27,17,8,2,0,0,0)
        pose = (0,1,6,4,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15,-16,-17,-18,-19,-22,-22,4,1,0)
        track = []
        for beat, (dx, frame) in enumerate(zip(x, pose)):
            puffs = []
            if beat in (2,3,4,5,23,24,25,26):
                # Small drifting vapor highlights, never a full-screen flash.
                q = beat if beat < 10 else beat-21
                for off, alt in ((-27,0),(23,8),(-12,13),(32,-6)):
                    xx, yy = 47+dx+off, 57-q*6+alt
                    puffs.extend((xx,yy,7,5,0xB9BAD4,xx+1,yy-2,5,4,0xE9EDFF))
            track.append((dx,frame,64,*puffs))
        return track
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


def luffy_form_stage(scene):
    # Three independent gags: steam dash, an inflated hand's weight, then
    # a big springy Boundman bounce. Every track ends in ordinary Luffy.
    if scene == 3:
        # Crouch and build up steam; two speedy bursts with deliberate holds.
        x = (0,0,0,0,0,0,0,0,0,1,7,34,65,90,94,92,76,51,29,12,2,0,0,0,0,0,0,0)
        poses = (0,1,6,-1,-2,-3,-4,-5,-6,-7,-8,-9,-9,-10,-11,-12,-13,-14,-15,-16,-17,-18,-19,-20,-22,4,1,0)
        color, effect_beats = 0xDCE7ED, range(3,22)
    elif scene == 4:
        # He inflates one big hand. It lands, pulls him sideways, then deflates.
        x = (0,0,0,0,0,0,0,3,6,9,14,22,32,41,46,46,45,43,39,33,26,17,9,3,0,0,0,0)
        poses = (0,1,6,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-13,-14,-15,-16,-17,-18,-19,-20,-22,4,1,0)
        color, effect_beats = 0xE2B681, (12,13,14,15,16,19,20)
    else:
        # Boundman flexes then rebounds three times, getting lower each time.
        x = (0,0,0,0,0,0,1,7,17,28,40,52,61,65,61,55,49,43,35,35,35,21,11,3,0,0,0,0)
        poses = (0,1,6,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15,-15,-15,-17,-18,-19,-20,-22,4,1,0)
        color, effect_beats = 0xBDB0DD, (9,12,15,17,18,19,21)
    out = []
    for beat, (dx, pose) in enumerate(zip(x,poses)):
        effects = []
        if beat in effect_beats:
            if scene == 3:
                for offset,y in ((-14,35),(-5,47),(5,30)):
                    xx = max(0,dx+offset)
                    effects.extend((xx,y,7+(beat%4)*2,2,color))
            elif scene == 4:
                for offset,y in ((57,83),(66,87),(73,80)):
                    effects.extend((dx+offset,y,4,2,color))
            else:
                for offset,y in ((14,85),(25,87),(67,86),(74,82)):
                    effects.extend((dx+offset,y,7,3,color))
        out.append((dx,pose,64,*effects))
    return out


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
    d += "const elfSceneFrames = <int>[" + ids(ELF_SCENE) + "];\n"
    d += "const luffyStageSlots = <int>[" + ids(LUFFY_STAGE_SLOTS) + "];\n"
    d += "const luffyAmbientOrder = <int>[" + ids(LUFFY_AMBIENT_ORDER) + "];\n"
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
    k = k[:-2] + "val luffyStageSlots = intArrayOf("+ids(LUFFY_STAGE_SLOTS)+")\n}\n"
    k = k[:-2] + "val luffyAmbientOrder = intArrayOf("+ids(LUFFY_AMBIENT_ORDER)+")\n}\n"
    k = k[:-2] + "val luffyScenes = arrayOf(" + ",".join("intArrayOf("+ids(s)+")" for s in LUFFY_SCENES) + ")\n}\n"
    k = k[:-2] + "val chopperMonsterFrames = arrayOf("+frames(chopper_art)+")\n"
    k += "val chopperMonsterPalette = intArrayOf("+",".join(str(c) for c in MONSTER_PALETTE)+")\n"
    k += "val chopperTransformBeats = arrayOf("+",".join("arrayOf("+",".join("intArrayOf("+ids(row)+")" for row in scene)+")" for scene in TRANSFORM_BEATS)+")\n}\n"
    k = k[:-2] + "val zoroLostTrack = arrayOf("+",".join("intArrayOf("+ids(row)+")" for row in ZORO_LOST_TRACK)+")\n}\n"
    k = k[:-2] + "val chopperSceneFrames = intArrayOf("+ids(CHOPPER_SCENE)+")\n}\n"
    k = k[:-2] + "val elfSceneFrames = intArrayOf("+ids(ELF_SCENE)+")\n}\n"
    k = k[:-2] + "val ambientStageTicks = intArrayOf("+ids(AMBIENT_STAGE_TICKS)+")\n}\n"
    k = k[:-2] + "val luffyStages = arrayOf(" + ",".join("arrayOf<IntArray>("+",".join("intArrayOf("+ids(row)+")" for row in stage)+")" for stage in luffy_stages) + ")\n}\n"
    k = k[:-2] + "val lamuFlightTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in lamu_track) + ")\n}\n"
    k = k[:-2] + "const val lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+"\n"
    k += "val lamuSparkBolts = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in LAMU_SPARKS) + ")\n}\n"
    k = k[:-2] + "val lamuAtaruDuoTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in duo) + ")\n}\n"
    k = k[:-2] + "val mikuNoteTrack = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in note) + ")\n}\n"
    z = banner + "package com.aivexus.aivexus_pet\ninternal object ZoroTreeData {\n"
    z += "val track = arrayOf(" + ",".join("intArrayOf("+ids(row)+")" for row in zoro_tree) + ")\n}\n"
    (kotlin_dir / "ZoroTreeData.kt").write_text(z, encoding="utf-8")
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
    w = w[:-2] + "inline constexpr int luffyStageSlots[] = {"+ids(LUFFY_STAGE_SLOTS)+"};\n}\n"
    w = w[:-2] + "inline constexpr int luffyAmbientOrder[] = {"+ids(LUFFY_AMBIENT_ORDER)+"};\n}\n"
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
    w = w[:-2] + f"inline constexpr int luffyStages[{len(luffy_stages)}][{len(luffy_stages[0])}][{width}] = {{" + ",".join(
        "{"+",".join("{"+ids((*row,-1))+"}" for row in stage)+"}" for stage in luffy_stages
    ) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuFlightTrack[][3] = {" + ",".join("{"+ids(row)+"}" for row in lamu_track) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuSparkTicks = "+str(LAMU_SPARK_TICKS)+";\n"
    w += "inline constexpr int lamuSparkBolts[][8] = {" + ",".join("{"+ids(row)+"}" for row in LAMU_SPARKS) + "};\n}\n"
    w = w[:-2] + "inline constexpr int lamuAtaruDuoTrack[][7] = {" + ",".join("{"+ids(row)+"}" for row in duo) + "};\n}\n"
    w = w[:-2] + "inline constexpr int mikuNoteTrack[][5] = {" + ",".join("{"+ids(row)+"}" for row in note) + "};\n}\n"
    size = max(map(len,zoro_tree))+1
    w = w[:-2] + f"inline constexpr int zoroTreeTrack[][{size}] = {{" + ",".join("{"+ids((*row,-1))+"}" for row in zoro_tree) + "};\n}\n"
    (out / "windows/runner/sprite_preset_data.h").write_text(w, encoding="utf-8")

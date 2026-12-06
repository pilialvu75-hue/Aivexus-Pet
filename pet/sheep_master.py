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
    reentry = zlib.decompress(base64.b64decode((root / "art/sheep-reentry-64.b64").read_text().strip(), validate=True))
    if len(reentry) != 2 * 2048 or hashlib.sha256(reentry).hexdigest() != "7638896f28f3d8437a3804051ff12b2b713adb2c2df7d062a9c17a97d3b522ee":
        raise RuntimeError("Invalid atmospheric reentry master")
    frames += [reentry[i:i+2048].hex() for i in range(0, len(reentry), 2048)]
    frames.append(frames[ids.index(3)])
    ids += [52,53,54]
    # Explicit aliases to approved master poses, not new original drawings.
    for target, source in ((25,23),(26,3),(27,11),(28,13)):
        frames.append(frames[ids.index(source)])
        ids.append(target)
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

    # Flames require a dedicated palette; soot reuses the surprised pose.
    flame = [(0,0,0),(24,18,28),(62,52,66),(120,90,137),(185,154,199),(32,185,190),(220,188,128),(255,237,177),(255,250,215),(54,53,56),(246,218,153),(255,255,255),(233,155,183),(224,55,22),(255,133,25),(255,204,53)]
    soot = [(0,0,0),(24,18,28),(62,52,66),(120,90,137),(185,154,199),(32,185,190),(51,49,57),(75,72,81),(105,102,109),(54,53,56),(65,63,70),(255,255,255),(188,170,194),(14,100,114),(233,155,183),(127,110,142)]
    black = list(soot)
    black[6], black[7], black[8], black[10] = (45,42,53),(64,61,75),(104,100,116),(80,76,92)
    for key, palette in (("flameColors", flame), ("sootColors", soot), ("blackSheepColors", black)):
        with (dest / "SheepMasterFrames.kt").open("a", encoding="utf-8") as f:
            f.write("internal val "+key+"=intArrayOf("+",".join("android.graphics.Color.rgb(%d,%d,%d)"%c for c in palette)+")\n")
        with (out / "windows/runner/sheep_master_frames.h").open("a", encoding="utf-8") as f:
            f.write("inline const COLORREF "+key+"[]={"+",".join("RGB(%d,%d,%d)"%c for c in palette)+"};\n")
        with (out / "lib/sheep_master_frames.dart").open("a", encoding="utf-8") as f:
            f.write("const "+key+"=<Color>["+",".join("Color(0xff%02x%02x%02x)"%c for c in palette)+"];\n")

    # Generate the same timeline on all platforms from a single table.
    def reentry_id(t):
        if t < 15: return 3
        if t < 96: return 52 + (t // 5) % 2
        if t < 128: return 54
        if t < 145: return 49
        if t < 160: return 50
        if t < 178: return 51
        if t < 207: return 9 + min(4, (t - 178) * 5 // 29)
        if t < 224: return 36 + (t - 207) // 2 % 3
        return 31
    timeline = [reentry_id(t) for t in range(240)]
    assert timeline[89] in (52,53) and timeline[90] in (52,53)
    assert timeline[96] == 54 and timeline[127] == 54 and timeline[128] == 49
    assert timeline[178] == 9 and timeline[207] == 36 and timeline[239] == 31
    if not set(timeline).issubset(ids):
        raise RuntimeError("Reentry timeline contains unavailable frame")
    values = ",".join(map(str, timeline))
    with (dest / "SheepMasterFrames.kt").open("a", encoding="utf-8") as f:
        f.write("internal val reentryFrames=intArrayOf("+values+")\n")
    with (out / "windows/runner/sheep_master_frames.h").open("a", encoding="utf-8") as f:
        f.write("inline constexpr int reentryFrames[]={"+values+"};\n")
    with (out / "lib/sheep_master_frames.dart").open("a", encoding="utf-8") as f:
        f.write("const reentryFrames=<int>["+values+"];\n")

    # Foreground impact effects in the same 96x96 logical sprite space.
    # Each record is x,y,w,h,palette (two hex digits per field).
    # Splash particles arc up and out, residual flames shrink, then steam rises.
    effects = []
    for t in range(240):
        rects = []
        def rect(x,y,w,h,c):
            x,y,w,h = int(x),int(y),int(w),int(h)
            if 0 <= x < 96 and 0 <= y < 96 and w > 0 and h > 0:
                rects.append((x,y,min(w,96-x),min(h,96-y),c))
        if 96 <= t < 108:
            u = (t-96)/12
            for i in range(3):
                h = int((1-u)*(13+i*3))
                rect(34+i*10, 52-h, 4+i%2, h, 3)
                rect(35+i*10, 52-h//2, 2, h//2, 4)
        if 90 <= t < 120:
            for i in range(12):
                age = t-90-(i%3)*3
                if 0 <= age < 24:
                    u = age/24
                    side = -1 if i%2==0 else 1
                    x = 46+side*(8+(29+(i%4)*3)*u)
                    y = 81-(30+(i%4)*6)*4*u*(1-u)
                    rect(x,y,3+i%2,5-(age//8),i%2)
                    rect(x+1,y,1,2,2)
        if 101 <= t < 128:
            for i in range(4):
                age = t-101-i*3
                if 0 <= age < 20:
                    rect(29+i*10+((age//4)%2)*3,48-age,4+age//5,3+age//6,5+i%2)
        effects.append("".join("".join(f"{v:02x}" for v in item) for item in rects))
    assert effects[90] and effects[100] and effects[115] and not effects[128]
    effect_values = ",".join(json.dumps(s) for s in effects)
    for filename, language in ((dest / "SheepMasterFrames.kt","kt"),(out / "windows/runner/sheep_master_frames.h","cpp"),(out / "lib/sheep_master_frames.dart","dart")):
        with filename.open("a", encoding="utf-8") as f:
            if language == "kt":
                f.write("internal val reentryEffects=arrayOf("+effect_values+")\n")
            elif language == "cpp":
                f.write("inline constexpr const char* reentryEffects[]={"+effect_values+"};\n")
            else:
                f.write("const reentryEffects=<String>["+effect_values+"];\n")

    # Shared remaining single-sheep scene pose table. Index is remaining ticks.
    special_ids = (2,4,5,15,16,19,23,24,29,30)
    def special_id(scene, tick):
        if scene in (2,4): return 9 + (tick // 8) % 5
        if scene == 5: return 47 if tick % 24 < 12 else 48
        if scene == 15: return 4 if tick % 20 < 10 else 30
        if scene == 16: return 3 if tick % 40 < 10 else 29 if tick % 40 < 15 else 4
        if scene == 19: return 4 if tick % 30 < 20 else 30
        if scene == 23: return 5 + (tick // 5) % 4
        if scene == 24: return (0,1,2,39,40,41)[(tick // 5) % 6]
        if scene == 29: return (0,1,2,39,40,41)[(tick // 5) % 6] if 35 <= tick <= 115 else 4
        return 20 if 35 <= tick <= 100 else 4
    special = [special_id(scene, tick) for scene in special_ids for tick in range(151)]
    if not set(special).issubset(ids):
        raise RuntimeError("Special routine references missing master")
    for filename, language in ((dest / "SheepMasterFrames.kt","kt"),(out / "windows/runner/sheep_master_frames.h","cpp"),(out / "lib/sheep_master_frames.dart","dart")):
        with filename.open("a", encoding="utf-8") as f:
            a,b = ",".join(map(str,special_ids)), ",".join(map(str,special))
            if language == "kt":
                f.write("internal val specialSceneIds=intArrayOf("+a+")\ninternal val specialSceneFrames=intArrayOf("+b+")\n")
            elif language == "cpp":
                f.write("inline constexpr int specialSceneIds[]={"+a+"};\ninline constexpr int specialSceneFrames[]={"+b+"};\n")
            else:
                f.write("const specialSceneIds=<int>["+a+"];\nconst specialSceneFrames=<int>["+b+"];\n")

    # Approved wolf sheet: 20 original, transparent, indexed 64x64 poses.
    wolf = zlib.decompress(base64.b64decode((root / "art/wolf-master-64.b64").read_text().strip(), validate=True))
    if len(wolf) != 20 * 2048 or hashlib.sha256(wolf).hexdigest() != "f7df1ce850a9616c1054d59ab606537dd7321d3d452fde9939f14d95b9c3001d":
        raise RuntimeError("Invalid approved wolf atlas")
    wolf_frames = [wolf[i:i+2048].hex() for i in range(0,len(wolf),2048)]
    if any(sum(c!="0" for c in f)<300 for f in wolf_frames):
        raise RuntimeError("Empty wolf pose")
    wolf_colors = [(0,0,0),(24,20,20),(55,48,49),(91,83,84),(124,113,115),(155,144,145),(180,164,161),(215,194,163),(243,219,182),(255,241,211),(255,232,133),(224,154,132),(248,192,157),(32,185,190),(14,100,114),(108,95,96)]
    segments = [(25,-5),(18,-4),(15,8),(15,9),(15,10),(13,11),(12,12),(13,13),(10,14),(10,15),(10,16),(25,17),(10,18),(8,19),(7,11),(6,10),(6,9),(8,8),(14,-5)]
    moon = [pose for count,pose in segments for _ in range(count)]
    if len(moon)!=240 or any(p>=20 or p<0 and -p-1 not in ids for p in moon):
        raise RuntimeError("Invalid moon reveal timeline")
    fleece = "".join(c if i//64>=53 and i%64<25 else "0" for i,c in enumerate(wolf_frames[11]))
    for filename,language in ((dest / "SheepMasterFrames.kt","kt"),(out / "windows/runner/sheep_master_frames.h","cpp"),(out / "lib/sheep_master_frames.dart","dart")):
        with filename.open("a",encoding="utf-8") as f:
            a=",".join(json.dumps(s) for s in wolf_frames)
            b=",".join(map(str,moon))
            if language=="kt":
                f.write("internal val wolfFrames=arrayOf("+a+")\ninternal val wolfColors=intArrayOf("+",".join("android.graphics.Color.rgb(%d,%d,%d)"%c for c in wolf_colors)+")\ninternal val moonRevealFrames=intArrayOf("+b+")\ninternal const val wolfFleece="+json.dumps(fleece)+"\n")
            elif language=="cpp":
                f.write("inline constexpr const char* wolfFrames[]={"+a+"};\ninline const COLORREF wolfColors[]={"+",".join("RGB(%d,%d,%d)"%c for c in wolf_colors)+"};\ninline constexpr int moonRevealFrames[]={"+b+"};\ninline constexpr const char* wolfFleece="+json.dumps(fleece)+";\n")
            else:
                f.write("const wolfFrames=<String>["+a+"];\nconst wolfColors=<Color>["+",".join("Color(0xff%02x%02x%02x)"%c for c in wolf_colors)+"];\nconst moonRevealFrames=<int>["+b+"];\nconst wolfFleece="+json.dumps(fleece)+";\n")

"""Rebuild two original 64px Fantasy pixel-art atlases (dev tool: Pillow)."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw


PALETTES = {
    # Transparent, ink, leather, leather highlight, forest, tunic, light
    # cloth, skin shadow, skin, skin light, hair shadow, hair, hair light,
    # trim, effect, effect highlight.
    "elfWoman": ("000000", "26232a", "4f3840", "89604f", "174439", "2e7561",
                 "72ae83", "ad624c", "db956b", "f9c393", "542237", "963d4b",
                 "e87861", "eabc63", "77e2c2", "d5ffe2"),
    "elfMan": ("000000", "202b30", "4b3944", "94694f", "263f53", "3d6c78",
               "7baeae", "99614c", "c88a60", "edb684", "483c47", "747183",
               "b3acba", "eac57b", "f2cd7a", "fff0bc"),
}


def frame(woman, i, rgb):
    im = Image.new("P", (64, 64))
    im.putpalette([v for triplet in rgb for v in triplet])
    d = ImageDraw.Draw(im)
    gait = i - 4 if 4 <= i < 10 else -1
    stride = (-7, -4, 1, 7, 4, -1)[gait] if gait >= 0 else 0
    lift = (0, 3, 5, 0, 3, 5)[gait] if gait >= 0 else 0
    jump = i - 10 if 10 <= i < 14 else -1
    special = i - 16 if 16 <= i <= 21 else -1
    y0 = (0, 1, 1, 0, 1, 1)[gait] if gait >= 0 else int(i in (1, 15))
    if jump >= 0:
        y0 = (3, -2, -3, 2)[jump]
    if special in (0, 1):
        y0 = (3, 5)[special]

    def poly(pts, fill, outline=1):
        d.polygon([(x, y + y0) for x, y in pts], fill=fill, outline=outline)

    def rect(pts, fill):
        x1, y1, x2, y2 = pts
        d.rectangle((x1, y1 + y0, x2, y2 + y0), fill)

    def line(pts, fill, width=1):
        d.line([(x, y + y0) for x, y in pts], fill=fill, width=width)

    def dot(x, y, c):
        d.point((x, y + y0), c)

    # Feet are on a shared baseline; only the passing foot lifts.
    drop = max(0, y0)
    for x, offset, z, deep in ((25, -stride, lift if stride > 0 else 0, True),
                                (32, stride, lift if stride < 0 else 0, False)):
        if jump in (1, 2):
            offset, z = (3 if deep else -4), (4 if deep else 1)
        ex, ey = x + offset, 61 - drop - z
        poly([(x-3, 49), (x+3, 49), (ex+2, ey-6), (ex+5, ey-3),
              (ex+5, ey), (ex-3, ey), (ex-4, ey-3)], 2 if deep else 3)
        line([(ex-1, ey-4), (ex+2, ey-4)], 3 if deep else 13)

    cloth_x = 18 - (2 if stride > 0 else 0)
    if woman:
        poly([(25, 30), (37, 31), (39, 43), (46, 51), (39, 54),
              (35, 57), (30, 55), (24, 57), (19, 54), (cloth_x, 53), (23, 41)], 5)
        poly([(29, 39), (36, 40), (36, 46), (41, 52), (36, 54),
              (29, 52), (23, 54), (27, 47)], 6, 5)
        line([(24, 46), (22, 53), (27, 51), (30, 52)], 4)
        line([(33, 45), (34, 49), (36, 52)], 5)
        poly([(27, 30), (19, 29), (16, 33), (17, 40), (12, 45),
              (15, 47), (21, 44), (25, 38)], 11)
        line([(18, 35), (18, 40), (16, 43)], 12)
    else:
        poly([(24, 29), (35, 29), (40, 35), (36, 45), (41, 51),
              (37, 55), (29, 53), (23, 55), (17, 52), (20, 38)], 5)
        poly([(23, 31), (27, 33), (20, 49), (16, 55), (11, 51),
              (14, 43), (15, 34)], 4)
        line([(16, 37), (15, 43), (13, 51)], 6)
        line([(22, 37), (21, 46), (23, 51)], 6)
        line([(25, 39), (34, 34)], 3, 2)
        poly([(22, 43), (28, 44), (28, 51), (21, 52), (19, 49)], 3)
        dot(24, 47, 13)

    line([(23, 42), (31, 44), (38, 42)], 1, 2)
    rect((31, 42, 34, 44), 13)
    # Right-facing face, long ear and a different silhouette for each elf.
    poly([(22, 14), (29, 10), (40, 12), (43, 18), (43, 23), (46, 25),
          (43, 28), (43, 31), (39, 34), (32, 34), (29, 32), (23, 31)], 8)
    poly([(33, 16), (40, 16), (42, 20), (42, 25), (44, 25), (41, 28),
          (41, 30), (38, 32), (34, 32), (31, 29), (31, 23)], 9, 8)
    poly([(25, 20), (15, 17), (17, 23), (21, 28), (26, 28), (28, 24)], 8)
    line([(18, 20), (24, 23), (22, 25)], 7)
    if woman:
        poly([(16, 19), (17, 13), (22, 8), (31, 6), (38, 8), (44, 13),
              (44, 19), (40, 17), (35, 16), (36, 21), (29, 18), (25, 22)],
             11)
        line([(20, 16), (24, 11), (31, 9), (37, 10), (42, 14)], 12, 2)
        poly([(20, 16), (16, 15), (14, 11), (16, 8), (20, 9), (22, 13)], 6)
        line([(16, 10), (19, 13)], 14)
    else:
        poly([(17, 18), (18, 13), (21, 9), (29, 7), (36, 8), (44, 13),
              (45, 17), (41, 18), (38, 15), (34, 21), (31, 19),
              (25, 22), (26, 17)], 11)
        line([(21, 15), (24, 11), (29, 10), (34, 11), (42, 15)], 12, 2)
        line([(20, 15), (28, 14), (32, 15)], 4, 2)
        dot(32, 15, 13)
    if i == 2 or special == 5:
        line([(36, 24), (40, 24)], 1)
    else:
        rect((37, 22, 40, 25), 15)
        rect((39, 22, 41, 25), 1)
        dot(39, 22, 15)
    line([(39, 29), (41, 29)], 7)
    if i == 3 or special == 4:
        line([(38, 28), (39, 30), (41, 29)], 1)
    dot(21, 27, 13)

    # A bent elbow and articulated hand make the run/jump and magic distinct.
    hx = 42 + (stride // 2 if gait >= 0 else 0)
    hy = 44 - (stride // 4 if gait >= 0 else 0)
    if jump in (1, 2):
        hx, hy = (46, 31) if jump == 1 else (43, 26)
    if i in (14, 15):
        hx, hy = (46, 36) if i == 14 else (44, 41)
    if special >= 0:
        hx, hy = ((43, 49), (47, 47), (47, 35), (48, 34), (45, 30), (44, 43))[special]
    mid = max(36, hx - 6)
    poly([(34, 33), (39, 34), (mid, hy-4), (hx, hy-3), (hx+1, hy+1),
          (hx-2, hy+3), (mid-2, hy+1), (33, 40)], 5)
    line([(37, 35), (mid-1, hy-2)], 6, 2)
    poly([(hx-1, hy-2), (hx+2, hy-2), (hx+3, hy+1), (hx, hy+2),
          (hx-2, hy+1)], 9)
    if special == 1 and woman:
        line([(51, 52), (52, 48), (52, 46)], 4)
        dot(53, 47, 6)
    if 2 <= special <= 4:
        if woman:
            sx, sy = ((51, 30), (52, 25), (53, 19))[special-2]
            poly([(sx-3, sy), (sx-1, sy-3), (sx+2, sy-4), (sx+3, sy),
                  (sx+2, sy+3), (sx-2, sy+3)], 14, 6)
            dot(sx, sy-1, 15)
            dot(sx+4, sy-5, 15)
            dot(sx-4, sy+4, 14)
        else:
            # First a lantern rises in his hand, then a firefly slips away.
            lx, ly = hx+2, hy+4
            line([(hx+1, hy-1), (lx, ly)], 13)
            poly([(lx-2, ly), (lx+1, ly), (lx+3, ly+3), (lx+2, ly+8),
                  (lx-3, ly+8), (lx-4, ly+3)], 3)
            rect((lx-2, ly+3, lx+1, ly+6), 13 if special < 4 else 6)
            if special >= 3:
                xx, yy = (55, 27) if special == 3 else (59, 18)
                line([(xx-2, yy), (xx+2, yy)], 14)
                dot(xx, yy-1, 15)
                dot(xx, yy+1, 15)
    return im


def main():
    out = Path(__file__).parent / "art" / "gallery"
    for name, hexes in PALETTES.items():
        rgb = [tuple(bytes.fromhex(c)) for c in hexes]
        frames = [frame(name == "elfWoman", i, rgb) for i in range(22)]
        atlas = Image.new("RGBA", (512, 192))
        packed = ""
        for i, tile in enumerate(frames):
            packed += "".join(format(x, "x") for x in tile.getdata())
            tile.info["transparency"] = 0
            atlas.paste(tile.convert("RGBA"), (i % 8 * 64, i // 8 * 64))
        path = out / name
        path.mkdir(exist_ok=True)
        atlas.save(path / f"{name}-atlas-64.png", optimize=True)
        (path / "manifest.json").write_text(json.dumps({
            "character": name, "frameWidth": 64, "frameHeight": 64,
            "columnCount": 8, "frameCount": 22, "facing": "right",
            "encoding": "4bpp high nibble first / row-major", "transparentIndex": 0,
            "palette": rgb, "rawSha256": hashlib.sha256(bytes.fromhex(packed)).hexdigest(),
            "source": "Original pixel art by AIVEXUS Pet; no third-party sprite pixels."
        }, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

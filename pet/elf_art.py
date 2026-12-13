"""Rebuild two original 64px Fantasy pixel-art atlases (dev tool: Pillow)."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw


PALETTES = {
    # Transparent, ink, leather, leather light, forest shadow, forest cloth,
    # forest light, skin shadow, skin, skin light, hair shadow, hair, hair
    # light, brass trim, effect halo, effect center.
    "elfWoman": ("000000", "271f2c", "503641", "936249", "123c35", "226b51",
                 "56a476", "a8624f", "db956b", "f9c393", "785037", "b67b4c",
                 "efbd75", "eabc63", "77e2c2", "d5ffe2"),
    "elfMan": ("000000", "23242b", "503b41", "956548", "253f38", "376c51",
               "67a472", "965749", "c88a60", "edb684", "494454", "747183",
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
        y0 = (3, 6)[special]
    lean = int(i in (3, 8, 15) or special in (0, 1))

    def poly(pts, fill, outline=1):
        d.polygon([(x, y + y0) for x, y in pts], fill=fill, outline=outline)

    def rect(pts, fill):
        x1, y1, x2, y2 = pts
        d.rectangle((x1, y1 + y0, x2, y2 + y0), fill)

    def line(pts, fill, width=1):
        d.line([(x, y + y0) for x, y in pts], fill=fill, width=width)

    def dot(x, y, c):
        d.point((x, y + y0), c)

    # Cloak and quiver sit behind the main silhouette.
    if woman:
        if 0 <= special < 5:
            # During her skit the bow hangs visibly across her back.
            stowed = [(19, 17), (14, 22), (12, 31), (13, 37), (19, 44)]
            line([stowed[0], stowed[-1]], 2)
            line(stowed, 1, 3)
            line(stowed, 3)
        poly([(24, 23), (20, 33), (17, 33), (18, 19), (14, 14),
              (17, 10), (23, 16), (26, 22)], 2)
        line([(17, 18), (21, 21), (20, 29)], 3)
        poly([(17, 9), (19, 12), (15, 15), (12, 12), (13, 9)], 6)
        line([(15, 13), (20, 18)], 13)
    else:
        trail = 1 if stride > 0 else 0
        poly([(25, 22), (22, 38), (20, 46), (15-trail, 50), (12-trail, 46),
              (15, 34), (18, 25)], 4)
        line([(20, 28), (18, 33), (15-trail, 45)], 5)
        line([(17, 40), (15-trail, 46)], 6)

    # Tall boots, segmented knees and real forward/back steps.
    drop = max(0, y0)
    for x, offset, z, deep in ((25, -stride, lift if stride > 0 else 0, True),
                                (32, stride, lift if stride < 0 else 0, False)):
        if jump in (1, 2):
            offset, z = (3 if deep else -4), (4 if deep else 1)
        ex, ey = x + offset, 61 - drop - z
        knee = (x + ex) // 2
        poly([(x-3, 40), (x+3, 41), (knee+3, ey-13),
              (ex+2, ey-6), (ex-3, ey-7), (knee-3, ey-12)], 4 if deep else 5)
        poly([(knee-3, ey-15), (knee+3, ey-15), (knee+4, ey-12),
              (ex+2, ey-5), (ex+5, ey-2), (ex+5, ey),
              (ex-3, ey), (ex-4, ey-2), (knee-4, ey-12)], 2)
        line([(knee-2, ey-14), (knee+2, ey-14)], 3)
        line([(ex, ey-7), (ex, ey-5), (ex+2, ey-3)], 3 if not deep else 2)
        if not deep:
            dot(knee+1, ey-14, 13)

    # The green tunic has panels, an off-center cloak clasp and leather belt.
    poly([(24, 21), (33, 21), (39, 25), (39, 30), (35, 38),
          (41, 46), (36, 49), (31, 47), (28, 48), (22, 47),
          (18, 45), (22, 37), (20, 30)], 5)
    poly([(27, 24), (35, 23), (36, 29), (32, 37), (35, 46),
          (30, 45), (26, 41), (27, 33), (24, 29)], 6, 5)
    line([(24, 25), (28, 29), (34, 26)], 13)
    line([(28, 29), (29, 34), (28, 37)], 13)
    poly([(29, 39), (35, 39), (38, 45), (35, 47), (30, 45)], 5, 4)
    line([(32, 41), (34, 45), (36, 45)], 13)
    line([(21, 38), (29, 39), (36, 38)], 2, 3)
    rect((28, 37, 31, 39), 13)
    rect((29, 38, 30, 38), 2)
    poly([(20, 38), (25, 39), (25, 43), (20, 44), (18, 42)], 3)
    dot(21, 41, 13)

    # Head is deliberately smaller relative to the body than the chibi pets.
    def head(points, fill, outline=1):
        poly([(x+lean, y) for x, y in points], fill, outline)

    head([(23, 9), (32, 7), (38, 10), (40, 15), (41, 17), (41, 19),
          (38, 21), (36, 24), (29, 24), (24, 21)], 8)
    head([(31, 10), (37, 11), (38, 15), (40, 17), (38, 20),
          (35, 22), (31, 21), (29, 19)], 9, 8)
    head([(26, 14), (18, 12), (20, 16), (23, 19), (26, 18)], 8)
    line([(20+lean, 14), (25+lean, 17)], 7)
    if woman:
        head([(22, 10), (20, 8), (17, 9), (17, 6), (20, 3),
              (25, 3), (28, 7), (31, 5), (37, 7), (41, 11),
              (41, 13), (37, 12), (35, 15), (31, 12), (29, 16),
              (26, 13), (24, 15)], 11)
        line([(18+lean, 7), (22+lean, 5), (25+lean, 7)], 12)
        line([(27+lean, 9), (32+lean, 7), (37+lean, 9), (39+lean, 11)], 12)
        line([(24+lean, 11), (22+lean, 18), (22+lean, 24)], 10, 2)
        dot(22+lean, 18, 13)
    else:
        head([(21, 13), (20, 10), (22, 7), (27, 4), (33, 5),
              (39, 8), (42, 12), (39, 14), (35, 11), (33, 14),
              (29, 13), (26, 15), (25, 12)], 11)
        line([(23+lean, 10), (27+lean, 7), (33+lean, 7), (38+lean, 10)], 12)
        line([(22+lean, 11), (27+lean, 10), (32+lean, 11)], 4)
        dot(29+lean, 10, 13)
    if i == 2 or special == 5:
        line([(35+lean, 16), (38+lean, 16)], 1)
    else:
        rect((35+lean, 15, 38+lean, 17), 15)
        line([(37+lean, 15), (37+lean, 17)], 1, 2)
    line([(37+lean, 20), (38+lean, 20)], 7)
    if i == 3 or special == 4:
        line([(36+lean, 19), (37+lean, 21), (38+lean, 20)], 1)

    hx = 42 + (stride // 2 if gait >= 0 else 0)
    hy = 34 - (stride // 4 if gait >= 0 else 0)
    if jump in (1, 2):
        hx, hy = (46, 26) if jump == 1 else (43, 22)
    if i in (14, 15):
        hx, hy = (45, 28) if i == 14 else (44, 32)
    if special >= 0:
        hx, hy = ((42, 44), (47, 45), (46, 34), (47, 33), (46, 27), (42, 36))[special]
    if woman and special in (-1, 5):
        # Curved field bow; no projectile or violent interaction.
        y = max(25, min(39, hy))
        curve = [(hx-1, y-15), (hx+1, y-11), (hx+5, y-6), (hx+7, y),
                 (hx+4, y+7), (hx+1, y+10), (hx-1, y+14)]
        line([curve[0], curve[-1]], 2)
        line(curve, 1, 3)
        line(curve, 3)
        dot(hx+5, y-5, 13)
        hx += 6
        hy = y
    mid = max(34, hx - 6)
    poly([(33, 24), (37, 23), (39, 28), (mid, hy-4), (hx, hy-3),
          (hx+1, hy), (hx-2, hy+3), (mid-1, hy+1), (32, 30)], 5)
    line([(35, 25), (36, 27), (mid-1, hy-1)], 6)
    line([(mid, hy-2), (hx-1, hy-1)], 2, 2)
    poly([(hx-1, hy-2), (hx+2, hy-2), (hx+3, hy+1), (hx, hy+2),
          (hx-2, hy+1)], 9)
    if special == 1 and woman:
        line([(51, 49), (52, 45), (52, 43)], 4)
        dot(53, 44, 6)
    if 2 <= special <= 4:
        if woman:
            sx, sy = ((51, 29), (53, 23), (54, 17))[special-2]
            poly([(sx-3, sy), (sx-1, sy-3), (sx+2, sy-4), (sx+3, sy),
                  (sx+2, sy+3), (sx-2, sy+3)], 14, 6)
            dot(sx, sy-1, 15)
            dot(sx+4, sy-5, 15)
            dot(sx-4, sy+4, 14)
        else:
            lx, ly = hx+2, hy+4
            line([(hx+1, hy-1), (lx, ly)], 13)
            poly([(lx-2, ly), (lx+1, ly), (lx+3, ly+3), (lx+2, ly+8),
                  (lx-3, ly+8), (lx-4, ly+3)], 3)
            rect((lx-2, ly+3, lx+1, ly+6), 13 if special < 4 else 6)
            if special >= 3:
                xx, yy = (55, 26) if special == 3 else (59, 17)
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

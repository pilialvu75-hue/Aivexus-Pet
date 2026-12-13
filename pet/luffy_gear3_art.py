"""Generate Gear 3 pixel art from Pet's original Luffy rig and a new drawn hand.

Run with Pillow; this is a developer art tool, not an app dependency. No episode,
game, or reference-video pixel data is read or copied.
"""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw


NAME = "luffyGear3"
CELL = 64
COLS = 8
FRAMES = 22

# Frame: original body pose, x/y shift, tilt, hand center x/y, hand radii x/y.
# The arm grows, drops to the ground, drags the same Luffy off balance, then
# returns to normal. Air/dust trails are distinct visual layers.
POSES = (
    (0, 0, 0, 0, 0, 0, 0, 0),
    (4, -1, 0, 0, 0, 0, 0, 0),
    (15, -2, 0, 0, 0, 0, 0, 0),
    (4, -3, 0, 0, 36, 36, 3, 3),
    (6, -4, 0, 0, 41, 37, 5, 5),
    (6, -4, 0, 2, 43, 36, 8, 8),
    (6, -4, 0, 3, 44, 34, 11, 10),
    (6, -4, 0, 5, 43, 32, 14, 12),
    (6, -4, 0, 6, 43, 31, 16, 14),
    (6, -4, 0, 7, 43, 33, 17, 15),
    (6, -4, -2, 10, 43, 40, 17, 16),
    (6, -4, -2, 14, 42, 46, 16, 15),
    (6, -4, -2, 11, 43, 44, 17, 16),
    (6, -4, -2, 8, 43, 46, 17, 15),
    (6, -4, 0, 5, 44, 44, 15, 13),
    (6, -4, 0, 1, 44, 41, 12, 10),
    (6, -4, 0, 1, 45, 37, 9, 8),
    (6, -3, 0, 0, 45, 36, 6, 5),
    (6, -2, 0, 0, 45, 37, 4, 4),
    (4, -1, 0, 0, 0, 0, 0, 0),
    (10, 0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0, 0),
)


def poly(draw, center, radii, points, fill, outline=None):
    x, y = center
    rx, ry = radii
    draw.polygon(
        [(x + round(px * rx / 10), y + round(py * ry / 10)) for px, py in points],
        fill=fill,
        outline=outline,
    )


def giant_hand(draw, center, radii, palm_end):
    """Three emphasized knuckles and a curled thumb read at sprite scale."""
    x, y = center
    rx, ry = radii
    if rx < 5:
        draw.ellipse((x-rx, y-ry, x+rx, y+ry), fill=3, outline=12)
        draw.point((x-1, y-1), fill=1)
        return
    arm_end = (x - (rx * 3 // 4), y + 2)
    draw.line((palm_end, arm_end), fill=12, width=6)
    draw.line((palm_end, arm_end), fill=6, width=4)
    draw.line(((palm_end[0], palm_end[1]-1), (arm_end[0], arm_end[1]-1)), fill=3, width=2)
    draw.line(((palm_end[0], palm_end[1]-2), (arm_end[0], arm_end[1]-2)), fill=1)
    poly(draw, center, radii, [
        (-10,0),(-9,-5),(-7,-6),(-5,-9),(-2,-9),(0,-10),(3,-9),
        (5,-9),(8,-7),(10,-3),(10,4),(8,7),(5,9),(-1,10),
        (-6,8),(-9,6),(-10,3),
    ], 3, 12)
    poly(draw, center, radii, [
        (-9,2),(-6,4),(-2,3),(3,2),(9,-1),(9,4),(7,7),
        (5,8),(-1,9),(-5,7),(-8,6),
    ], 5)
    poly(draw, center, radii, [
        (-7,-5),(-4,-8),(1,-9),(5,-7),(8,-4),(6,-3),
        (2,-6),(-3,-6),(-5,-3),
    ], 2)
    if rx >= 9:
        poly(draw, center, radii, [
            (-7,0),(-5,-3),(-1,-5),(3,-4),(4,-2),(3,0),
            (-1,0),(-4,3),(-6,3),
        ], 2, 6)
        poly(draw, center, radii, [(-5,-1),(-3,-3),(1,-4),(1,-2),(-2,-2),(-4,0)], 1)
        for qx, qy in ((-1,-9),(4,-8),(8,-6)):
            bx, by = x+round(qx*rx/10), y+round(qy*ry/10)
            draw.line(((bx, by), (bx-1, by+3)), fill=6)
        draw.line(((x+2, y+ry-3), (x+rx-4, y+ry-5)), fill=6)


def dust(draw, x, y, scale):
    for dx, dy, r, color in ((-3, 1, 1, 4), (0, 0, 2, 1), (3, -1, 1, 2)):
        cx, cy = x+dx*scale, y+dy*scale
        draw.ellipse((cx-r,cy-r,cx+r,cy+r), fill=color)


def pose(atlas, i, rgb):
    body_i, sx, sy, tilt, x, y, rx, ry = POSES[i]
    xx, yy = body_i % COLS * CELL, body_i // COLS * CELL
    body = atlas.crop((xx, yy, xx+CELL, yy+CELL))
    if tilt:
        body = body.rotate(tilt, center=(30,55), resample=Image.Resampling.NEAREST)
    tile = Image.new("P", (CELL, CELL))
    tile.putpalette([v for t in rgb for v in t])
    rgb_to_index = {v: j for j,v in enumerate(rgb)}
    body_idx = Image.new("P", body.size)
    body_idx.putdata([rgb_to_index[(r,g,b)] if a else 0 for r,g,b,a in list(body.getdata())])
    tile.paste(body_idx, (sx,sy), body.getchannel("A"))
    draw = ImageDraw.Draw(tile)

    if 1 <= i <= 3:
        # Draw breath around the crouch; the small hand appears before swelling.
        dust(draw, 42+i, 36-i, 1)
    if rx:
        giant_hand(draw, (x,y), (rx,ry), (36+sx, 38))
    if 10 <= i <= 14:
        wings = {10: ((29,58),), 11: ((24,58),(58,57)), 12: ((20,58),(55,53)),
                 13: ((23,55),(54,50)), 14: ((25,53),(51,48))}
        for dx, dy in wings[i]:
            dust(draw, dx, dy, 1)
    if 14 <= i <= 20:
        t = i-14
        dust(draw, min(55, 47+2*t), 42-4*t, 1)
        if t >= 2:
            dust(draw, min(54, 45+2*t), 48-3*t, 1)
    if i == 19:
        draw.line(((44,32),(49,31),(53,29)), fill=2)
    return tile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--asset-root", type=Path,
                        default=Path(__file__).parent/"art"/"gallery")
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    base = args.asset_root/"luffy"
    origin = Image.open(base/"luffy-atlas-64.png").convert("RGBA")
    rgb = [tuple(c) for c in json.loads((base/"manifest.json").read_text())["palette"]]
    atlas = Image.new("RGBA", (CELL*COLS,CELL*3))
    packed = []
    for i in range(FRAMES):
        tile = pose(origin, i, rgb)
        packed.extend(tile.getdata())
        tile.info["transparency"] = 0
        atlas.paste(tile.convert("RGBA"), (i%COLS*CELL,i//COLS*CELL))
    out = args.out or args.asset_root/NAME
    out.mkdir(parents=True, exist_ok=True)
    atlas.save(out/f"{NAME}-atlas-64.png", optimize=True)
    raw = bytes((packed[i] << 4)|packed[i+1] for i in range(0,len(packed),2))
    (out/"manifest.json").write_text(json.dumps({
        "character": NAME, "frameWidth": CELL, "frameHeight": CELL,
        "columnCount": COLS, "frameCount": FRAMES, "facing": "right",
        "encoding": "4bpp high nibble first / row-major", "transparentIndex": 0,
        "palette": rgb, "rawSha256": hashlib.sha256(raw).hexdigest(),
        "source": "Original Gear 3 fan art using AIVEXUS Pet's in-project Luffy poses; no external pixels reused.",
    }, indent=2)+"\n", encoding="utf-8")


if __name__ == "__main__":
    main()

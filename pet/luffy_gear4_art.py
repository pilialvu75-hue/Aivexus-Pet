"""Generate original Gear 4 (Boundman) sprites (development tool: Pillow)."""
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

PALETTE = ("000000", "22192b", "472437", "723345", "a03e4d", "d75b65",
           "75394b", "b86055", "e9956b", "ffc489", "ffdeb3", "534d6b",
           "807898", "b5a9c5", "f7e9f1", "fffcf1")

# Side-facing silhouettes. width, compression, hand-rise, leg swing,
# steam orbit phase, and face. Engine owns world movement.
POSES = (
    (4, 4, -1, 0, 0, 0), (5, 6, 0, 0, 1, 0), (7, 5, 2, 1, 2, 0),
    (9, 2, 4, -1, 3, 1), (10, 0, 7, 1, 4, 1), (11, -2, 9, 2, 0, 2),
    (12, -3, 10, 4, 1, 2), (12, -2, 8, 6, 2, 2),
    (12, 0, 6, 7, 3, 1), (12, -1, 7, -4, 4, 2),
    (11, 0, 4, -6, 0, 2), (11, 1, 3, -3, 1, 1),
    (12, 3, 1, -2, 2, 1), (13, 6, -1, 1, 3, 0),
    (14, 8, -3, 3, 4, 0), (13, 6, -2, 0, 0, 2),
    (12, 3, 1, -2, 1, 2), (11, 1, 4, -1, 2, 1),
    (9, 2, 3, 0, 3, 1), (7, 4, 1, 2, 4, 0),
    (5, 5, 0, 0, 0, 0), (4, 4, -2, 1, 1, 2),
)

def pose(i, rgb):
    im = Image.new("P", (64, 64))
    im.putpalette([v for t in rgb for v in t])
    d = ImageDraw.Draw(im)
    swell, squat, rise, kick, steam, face = POSES[i]
    head = 14 + squat
    shoulders = 24 + squat
    belt = 43 + squat // 3
    x = 33 + (-1 if kick < 0 else 0)
    def oval(box,c,o=None,w=1):
        d.ellipse(box, fill=c, outline=o, width=w)
    def poly(pts,c,o=1):
        d.polygon(pts, fill=c, outline=o)
    def stroke(pts,c,w=1):
        d.line(pts, fill=c, width=w)
    def bar(box,c):
        d.rectangle(box,fill=c)

    # Cloud ribbon loops over each shoulder but remains behind the silhouette.
    cloud_y = shoulders - 7
    if i not in (0,21):
        cloud_left = 10 + steam
        cloud_right = 53 - steam
        d.arc((cloud_left, cloud_y - 10, cloud_right, cloud_y + 12), 160, 377, fill=12, width=4)
        d.arc((cloud_left, cloud_y - 11, cloud_right, cloud_y + 10), 161, 372, fill=14, width=2)
        for cx, cy, r in ((cloud_left, cloud_y+3,3),(cloud_right,cloud_y+3,4),
                         (19+steam*2,cloud_y-7,2),(46-steam,cloud_y-9,3)):
            oval((cx-r,cy-r,cx+r,cy+r),13,12)
            oval((cx-r+1,cy-r+1,cx+r-1,cy+1),14)

    # Sandals and tiny legs contrast visibly with the inflated upper torso.
    for ax, fx, depth in ((x-6, x-10-kick//2, 0), (x+7, x+8+kick,1)):
        py = 60 - (max(0,kick)*depth + max(0,-kick)*(1-depth))//2
        kx = (ax + fx)//2
        poly(((ax-4,belt-4),(ax+3,belt-4),(kx+4,belt+6),
              (fx+4,py-5),(fx-3,py-4),(kx-3,belt+6)), 8 if depth else 7)
        stroke(((fx-1,py-5),(fx+2,py-5)),10)
        poly(((fx-3,py-6),(fx+3,py-6),(fx+7,py-3),(fx+7,py),
              (fx-4,py),(fx-5,py-3)),6)
        stroke(((fx-3,py-2),(fx+6,py-2)),9)

    # Far forearm (inflated and raised), then the chest with open red vest.
    ar = 5 + swell//3
    far_x = 18 - swell//3
    far_y = shoulders + 4 - rise//2
    oval((far_x-ar-2,far_y-ar,far_x+ar+3,far_y+ar+2),2,1,2)
    oval((far_x-ar,far_y-ar+1,far_x+ar,far_y+ar-1),3)
    stroke(((far_x-5,far_y+2),(far_x,far_y+5),(far_x+4,far_y+2)),5,2)
    oval((far_x-ar+1,far_y-ar+2,far_x-1,far_y-1),4)

    sx = 7 + swell//2
    oval((x-sx,shoulders-3,x+sx, belt+2),4,1,2)
    poly(((x-8,shoulders-2),(x+6,shoulders-2),(x+9,shoulders+5),
          (x+6,belt-2),(x-5,belt-2),(x-10,belt-12)),8)
    poly(((x-8,shoulders+1),(x-2,shoulders),(x-5,shoulders+4),
          (x-7,belt-5),(x-9,belt-7)),7,7)
    poly(((x+2,shoulders),(x+6,shoulders+1),(x+8,shoulders+6),
          (x+5,belt-6),(x+2,belt-4)),9,9)
    # X chest scar; compact knees, belt and spotted shorts.
    stroke(((x-4,shoulders+5),(x+1,shoulders+8),(x+5,shoulders+12)),6,2)
    stroke(((x+5,shoulders+4),(x+1,shoulders+8),(x-3,shoulders+12)),7,2)
    stroke(((x-sx+3,shoulders+6),(x-sx+4,belt-5)),5,2)
    stroke(((x+sx-3,shoulders+6),(x+sx-4,belt-5)),3,2)
    poly(((x-sx+1,belt-3),(x+sx-2,belt-3),(x+10,belt+5),
          (x+2,belt+6),(x-2,belt+4),(x-10,belt+6),(x-11,belt+1)),11)
    stroke(((x-9,belt-2),(x+8,belt-2)),5,2)
    stroke(((x-8,belt+3),(x-4,belt+4)),13,2)
    stroke(((x+4,belt+4),(x+9,belt+3)),13,2)
    for ox, oy in ((-5,0),(6,2)):
        bar((x+ox,belt+oy,x+ox+1,belt+oy+1),12)

    # Forward high fist; shape changes independently of chest and far fist.
    near_x = min(50, x + 12 + swell//3 + (1 if kick>3 else 0))
    near_y = shoulders + 5 - rise
    stroke(((x+sx-3,shoulders+11),(near_x-5,near_y+5)),1,8)
    stroke(((x+sx-3,shoulders+10),(near_x-5,near_y+4)),4,5)
    poly(((near_x-ar,near_y+1),(near_x-ar+1,near_y-ar+2),
          (near_x-3,near_y-ar),(near_x+ar-2,near_y-ar),
          (near_x+ar+1,near_y-2),(near_x+ar+1,near_y+3),
          (near_x+4,near_y+ar),(near_x-5,near_y+ar+1)),2)
    poly(((near_x-ar+1,near_y-1),(near_x-4,near_y-ar+1),
          (near_x+ar-2,near_y-ar+1),(near_x+ar-1,near_y-2),
          (near_x+3,near_y-3),(near_x+1,near_y+1),
          (near_x-3,near_y+3),(near_x-6,near_y+2)),3,3)
    stroke(((near_x-5,near_y-2),(near_x,near_y-4),(near_x+5,near_y-3)),5,2)
    stroke(((near_x-4,near_y+4),(near_x,near_y+5),(near_x+5,near_y+1)),4,2)

    # Hat on back (flat gold/red strip), familiar scar, uneven black hair.
    oval((x-11,head+3,x+1,head+14),6,1)
    stroke(((x-10,head+7),(x-5,head+10),(x,head+8)),9,2)
    stroke(((x-10,head+5),(x-5,head+7)),4)
    poly(((x-8,head-3),(x-4,head-7),(x+1,head-8),(x+5,head-7),
          (x+11,head-3),(x+11,head+2),(x+10,head+7),
          (x+7,head+10),(x-1,head+10),(x-6,head+7)),8)
    poly(((x-1,head-3),(x+7,head-4),(x+10,head-2),(x+9,head+5),
          (x+6,head+8),(x-1,head+7),(x-3,head+3)),9,9)
    poly(((x-8,head+3),(x-10,head-1),(x-8,head-5),(x-6,head-5),
          (x-6,head-8),(x-2,head-7),(x+1,head-9),(x+4,head-7),
          (x+8,head-7),(x+11,head-5),(x+11,head-2),(x+7,head-3),
          (x+7,head),(x+4,head-3),(x+1,head),(x,head-3),
          (x-3,head-1),(x-4,head+2),(x-6,head)),1)
    stroke(((x-6,head-5),(x-3,head-6),(x+2,head-7),(x+5,head-6)),11)
    stroke(((x-1,head+3),(x+1,head+4)),7)
    if face == 0:
        stroke(((x+1,head+1),(x+3,head+2)),1)
        stroke(((x+6,head+2),(x+8,head+1)),1)
        stroke(((x+3,head+6),(x+7,head+6)),2)
    else:
        bar((x+1,head,x+3,head+2),15)
        bar((x+6,head,x+8,head+2),15)
        bar((x+3,head+1,x+3,head+2),1)
        bar((x+8,head+1,x+8,head+2),1)
        if face == 1:
            stroke(((x+3,head+6),(x+6,head+6),(x+8,head+4)),1)
        else:
            oval((x+2,head+4,x+8,head+8),2,1)
            stroke(((x+3,head+5),(x+7,head+5)),15)
    return im

def main():
    name = "luffyGear4"
    rgb = [tuple(bytes.fromhex(c)) for c in PALETTE]
    atlas = Image.new("RGBA", (512, 192))
    packed = ""
    for i in range(len(POSES)):
        tile = pose(i, rgb)
        packed += "".join(format(x, "x") for x in tile.getdata())
        tile.info["transparency"] = 0
        atlas.paste(tile.convert("RGBA"), (i % 8 * 64, i // 8 * 64))
    dest = Path(__file__).parent / "art" / "gallery" / name
    dest.mkdir(parents=True, exist_ok=True)
    atlas.save(dest / f"{name}-atlas-64.png", optimize=True)
    (dest / "manifest.json").write_text(json.dumps({
        "character":name,"frameWidth":64,"frameHeight":64,"columnCount":8,
        "frameCount":22,"facing":"right","encoding":"4bpp high nibble first / row-major",
        "transparentIndex":0,"palette":rgb,"rawSha256":hashlib.sha256(bytes.fromhex(packed)).hexdigest(),
        "source":"Original fan art; no screenshots, vendor sheets, game or episode frames reused."
    }, indent=2)+"\n", encoding="utf-8")

if __name__ == "__main__":
    main()

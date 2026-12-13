"""Generate original Gear 2 transformation pixels (dev tool: Pillow)."""
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

# Ink, shadows, skin, straw, red vest, navy shorts and cool steam.
PALETTE = ("000000", "231628", "4b2929", "b96355", "e89072", "f8bc90",
           "ffd5a1", "985723", "e39746", "fad277", "912e3a", "dd464c",
           "e66c62", "303955", "afbfcc", "fcf1ec")

# head x/y, pelvis x/y, leading foot, following foot, front hand, back hand.
# Feet stay on 58 during the initial pump and finish; translations are external.
KEYS = (
    (34,23,31,42,(36,58),(23,58),(43,38),(24,38)),
    (34,25,31,44,(36,58),(23,58),(42,41),(23,42)),
    (35,29,30,46,(37,58),(22,58),(43,47),(21,44)),
    (35,32,28,47,(38,58),(21,58),(45,51),(19,47)),
    (36,34,27,48,(38,58),(20,58),(45,54),(18,48)),
    (35,32,28,47,(38,58),(21,58),(44,51),(19,46)),
    (36,33,27,48,(38,58),(20,58),(45,53),(18,47)),
    (37,31,27,47,(39,58),(18,57),(44,48),(17,46)),
    (40,28,28,45,(44,55),(16,57),(46,42),(14,44)),
    (41,25,29,43,(48,54),(16,52),(47,35),(17,42)),
    (41,23,30,42,(43,51),(21,53),(49,34),(18,39)),
    (39,22,31,41,(36,53),(24,52),(45,35),(21,41)),
    (40,25,28,44,(43,57),(19,55),(48,41),(17,40)),
    (41,25,29,43,(48,54),(16,52),(47,35),(17,42)),
    (41,23,30,42,(43,51),(21,53),(49,34),(18,39)),
    (39,22,31,41,(36,53),(24,52),(45,35),(21,41)),
    (39,27,31,45,(45,57),(22,56),(48,41),(20,42)),
    (38,31,31,46,(45,58),(20,58),(48,46),(18,45)),
    (36,29,30,46,(41,58),(21,58),(45,46),(19,46)),
    (35,27,30,45,(39,58),(21,58),(43,43),(21,43)),
    (34,25,31,44,(37,58),(22,58),(42,42),(23,41)),
    (34,23,31,42,(36,58),(23,58),(43,39),(24,39)),
)


def pose(i, rgb):
    im = Image.new("P", (64, 64))
    im.putpalette([v for t in rgb for v in t])
    d = ImageDraw.Draw(im)
    hx, hy, px, py, ff, bf, fh, bh = KEYS[i]
    sx, sy = (hx + px + 2) // 2, hy + 9

    def fill(a,c,o=1): d.polygon(a, fill=c, outline=o)
    def line(a,c,w=1): d.line(a, fill=c, width=w)
    def oval(a,c,o=None): d.ellipse(a,fill=c,outline=o)
    def rect(a,c): d.rectangle(a,fill=c)

    # Animated steam escaping in soft separated puffs, not an opaque aura.
    if 2 <= i <= 20:
        jets = ((sx-9,sy-1,0),(sx+8,sy-3,3),(px-6,py+5,5))
        for x,y,offset in jets:
            if i < 4 and offset > i: continue
            for k in range(2 if 5 <= i <= 17 else 1):
                n = (i*2 + offset + k*6) % 12
                u = x - n // (2 if i in range(8,17) else 4) + (2 if k else 0)
                v = y-n
                if n < 6:
                    oval((u-1,v-1,u+1,v+1),14)
                    d.point((u,v-1),fill=15)
                else:
                    oval((u-2,v-1,u+2,v+2),14)
                    oval((u-2,v-2,u+1,v),15)
        if 8 <= i <= 16:
            for j in range(3):
                x = 5+j*3+(i+j)%3
                y = 31+j*6+i%4
                line(((x,y),(x+6-j,y)),14)
                d.point((x+7-j,y),fill=15)

    def arm(start, hand, dark, is_front):
        x,y = start
        ex,ey = hand
        m = ((x+ex)//2, (y+ey)//2+2)
        line(((x,y),m,(ex,ey)),1,7)
        line(((x,y),m,(ex,ey)),dark,4)
        line(((x+1,y-1),(m[0]+1,m[1]-1)),5 if is_front else 4,1)
        oval((ex-3,ey-3,ex+3,ey+3),5 if is_front else 4,1)
        line(((ex+1,ey-1),(ex+2,ey)),6 if is_front else 5)

    def leg(start, foot, front):
        x,y = start
        ex,ey = foot
        knee = ((x+ex)//2+(-1 if front else 1),(y+ey)//2-1)
        line(((x,y),knee,(ex,ey-3)),1,8)
        line(((x,y),knee),13 if front else 2,6)
        line(((knee[0]-2,knee[1]+1),(knee[0]+2,knee[1]+1)),14,2)
        line(((knee[0],knee[1]+3),(ex,ey-3)),5 if front else 4,4)
        fill([(ex-4,ey-3),(ex-1,ey-4),(ex+3,ey-3),(ex+5,ey-1),
              (ex+5,ey+1),(ex-4,ey+1)],8 if front else 7)
        line(((ex-3,ey),(ex+4,ey)),9 if front else 8)
        d.point((ex+1,ey-2),fill=6)

    arm((sx-5,sy+1),bh,4,False)
    leg((px-5,py-1),bf,False)
    leg((px+3,py),ff,True)
    fill([(sx-5,sy-2),(sx+5,sy-2),(sx+8,sy+3),
          (px+7,py),(px-8,py-1),(sx-8,sy+5)],10)
    fill([(sx-5,sy),(sx-1,sy+1),(sx-4,sy+7),(px-3,py-1),
          (px-7,py-2)],11,10)
    fill([(sx-1,sy+1),(sx+4,sy),(px+3,py),(px-2,py-1)],4,10)
    line(((sx+1,sy+3),(px+1,py-3)),5)
    line(((sx+6,sy+3),(px+6,py-2)),11,3)
    line(((sx+6,sy+4),(px+5,py-2)),12)
    d.point((px+5,py-2),fill=9)
    line(((px-6,py),(px+6,py+1)),13,2)
    arm((sx+5,sy+2),fh,4,True)

    # The straw-hat silhouette and old red shirt distinguish Gear 2 from 5.
    oval((hx-9,hy-8,hx+7,hy+8),5,1)
    oval((hx-12,hy-8,hx-7,hy),4,1)
    fill([(hx-9,hy-7),(hx-2,hy-9),(hx+6,hy-6),(hx+7,hy-3),
          (hx+1,hy-3),(hx-1,hy+1),(hx-3,hy-2),(hx-6,hy+3),
          (hx-9,hy+1)],1)
    line(((hx-6,hy-6),(hx-3,hy-3),(hx-6,hy)),2,1)
    oval((hx-12,hy-14,hx+3,hy-4),8,1)
    oval((hx-9,hy-13,hx,hy-7),9)
    fill([(hx-12,hy-8),(hx+3,hy-11),(hx+3,hy-7),(hx-12,hy-4)],10,1)
    line(((hx-10,hy-7),(hx+1,hy-10)),11,2)
    fill([(hx-16,hy-5),(hx-11,hy-8),(hx+3,hy-9),(hx+10,hy-7),
          (hx+11,hy-5),(hx+4,hy-5),(hx-8,hy-3),(hx-14,hy-2)],8,1)
    line(((hx-13,hy-5),(hx-3,hy-7),(hx+6,hy-7)),9)
    if 3 <= i <= 8:
        line(((hx+1,hy),(hx+4,hy+1)),1)
        line(((hx+2,hy+5),(hx+6,hy+4)),1)
    else:
        rect((hx+2,hy-1,hx+4,hy+1),15)
        d.point((hx+4,hy),fill=1)
        line(((hx+1,hy+5),(hx+4,hy+6),(hx+6,hy+4)),2)
    line(((hx+2,hy+2),(hx+3,hy+3)),3)
    d.point((hx-6,hy+5),fill=4)
    if 3 <= i <= 17:
        line(((hx-2,hy+2),(hx,hy+2)),3)
    return im


def main():
    name = "luffyGear2"
    rgb = [tuple(bytes.fromhex(c)) for c in PALETTE]
    atlas = Image.new("RGBA", (512,192))
    packed = ""
    for i in range(22):
        tile = pose(i,rgb)
        packed += "".join(format(x,"x") for x in tile.tobytes())
        tile.info["transparency"] = 0
        atlas.paste(tile.convert("RGBA"), (i%8*64,i//8*64))
    out = Path(__file__).parent / "art" / "gallery" / name
    out.mkdir(parents=True, exist_ok=True)
    atlas.save(out/f"{name}-atlas-64.png", optimize=True)
    (out/"manifest.json").write_text(json.dumps({
        "character":name,"frameWidth":64,"frameHeight":64,"columnCount":8,
        "frameCount":22,"facing":"right","encoding":"4bpp high nibble first / row-major",
        "transparentIndex":0,"palette":rgb,"rawSha256":hashlib.sha256(bytes.fromhex(packed)).hexdigest(),
        "source":"Original fan art; no screenshots, vendor sheets, game or episode frames reused."
    },indent=2)+"\n", encoding="utf-8")


if __name__ == "__main__":
    main()

"""Generate original Gear 5 transformation sprites (dev tool: Pillow)."""
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

PALETTE = ("000000", "27233b", "635674", "978bb1", "c4c6df", "f9f8ff",
           "c38163", "f6b481", "ffd6a9", "8f3855", "dd6077",
           "573b80", "8757bd", "875830", "dab36a", "ddedff")


def pose(i, rgb):
    im = Image.new("P", (64, 64))
    im.putpalette([v for t in rgb for v in t])
    d = ImageDraw.Draw(im)
    land = i in (0, 7, 14, 21)
    skew = (0, 1, 0, -1, 0, 1, -1)[i % 7]
    dy = (0, -6, -11, -9, -6, -3, 0)[i % 7]
    laugh = i not in (0, 7, 14, 21)
    # Signature Gear 5 laugh: one hand shades the eyes, the other at
    # the stomach, with bare legs and sandals splayed out while floating.
    belly_laugh = 9 <= i <= 16
    reach = i % 7 in (2, 3, 4)
    left = (17, 44) if not reach else (11, 34 + i % 4)
    right = (46, 37) if not reach else (53, 26 + i % 4)

    def pts(a):
        return [(x+skew, round(y*.84)+9+dy) for x,y in a]
    def fill(a,c,o=1):
        d.polygon(pts(a), fill=c, outline=o)
    def line(a,c,w=1):
        d.line(pts(a), fill=c, width=w)
    def oval(a,c,o=None):
        d.ellipse(pts((a[:2],a[2:])),fill=c,outline=o)
    def rect(a,c):
        d.rectangle(pts((a[:2],a[2:])),fill=c)

    # Roll the ring around the shoulders, with white puffs drifting upward.
    cloud_lift = i % 3
    if belly_laugh:
        d.arc(pts(((7,17),(56,48))), 153, 500, fill=2, width=5)
        d.arc(pts(((7,17),(56,48))), 153, 500, fill=5, width=3)
    else:
        oval((8, 24-cloud_lift, 54, 43-cloud_lift), None, 2)
    for x,y,r in ((12,33,5),(16,28,5),(21,26,4),(43,27,5),(49,30,5),(51,35,4)):
        y -= cloud_lift
        oval((x-r,y-r,x+r,y+r),4,2)
        oval((x-r+1,y-r,x+r-1,y+r-3),5)
    for x,y in ((7,26),(55,23),(59,34)):
        if (x + i) % 4 != 0:
            oval((x-1,y,x+1,y+2),15)

    # Bent legs and broad white cuffs; poses shift outward while bouncing.
    rear = (20 + (i % 7), 59 if land else 56)
    front = (40 - (i % 7)//2, 60 if land else 54 + i % 5)
    if reach:
        rear, front = (16+i%4,56+i%3),(48-i%5,53)
    if belly_laugh:
        rear, front = (10+i%3,48+i%4),(53-i%3,46+i%4)
    for x,y,is_front in ((*rear,False),(*front,True)):
        start = 36 if is_front else 27
        k = (start+x)//2
        fill([(start-4,38),(start+5,37),(k+5,y-11),(x+3,y-10),
              (x-3,y-9),(k-5,y-11)],5 if is_front else 4)
        line([(k-4,y-12),(x+2,y-11)],3,2)
        fill([(x-3,y-11),(x+3,y-11),(x+2,y-6),(x+4,y-4),
              (x-2,y-2),(x-4,y-5)],7 if is_front else 6)
        fill([(x-2,y-5),(x+4,y-5),(x+7,y-3),(x+6,y),
              (x-3,y),(x-5,y-2)],13)
        line([(x-2,y-1),(x+4,y-1)],14)

    fill([(22,24),(36,24),(40,30),(38,41),(34,46),(26,45),
          (23,41),(20,34)],7)
    line([(24,30),(27,34),(34,36)],9,2)
    line([(33,29),(30,33),(28,36)],10)
    line([(25,27),(34,26)],8,2)
    fill([(20,25),(25,23),(26,28),(22,34),(25,40),(20,43),
          (17,39),(17,31)],5)
    fill([(35,23),(41,26),(44,31),(41,38),(44,43),(38,44),
          (35,39),(36,33)],5)
    line([(19,34),(20,39),(23,39)],4,2)
    line([(40,30),(39,36),(41,42)],4,2)
    fill([(23,39),(32,41),(40,39),(41,43),(32,46),(23,43)],11)
    line([(25,41),(32,43),(39,41)],12,2)
    fill([(31,44),(33,45),(33,48),(28+(i%3),52),(26,49)],12,11)

    for x,y,start in ((*left,23),(*right,39)):
        mid=(start+x)//2
        fill([(start-2,25),(start+3,28),(mid+2,y-1),(x+2,y-3),
              (x+3,y),(x+1,y+3),(x-3,y+3),(mid-1,y+2),(start-3,32)],7)
        line([(start,28),(mid,y),(x,y-1)],8,2)
        line([(x-1,y),(x+1,y+2)],6)

    # Scalloped cloud-like white hair, open-mouth grin and curled brows.
    oval((22,12,40,28),7,1)
    oval((25,14,39,26),8)
    spikes = [(19,16),(19,12),(21,10),(21,7),(27,8),(28,5),(33,6),
              (35,3+i%2),(38,7),(42,8),(44,11),(42,15),(41,17),
              (38,14),(35,15),(32,12),(29,15),(26,13),(24,17)]
    fill(spikes,5,2)
    line([(21,12),(27,11),(29,8),(33,9),(35,7),(38,11),(41,12)],4,2)
    line([(26,16),(28,16),(29,17)],9)
    line([(34,16),(37,15),(38,17)],9)
    if belly_laugh:
        fill([(25,19),(29,17),(37,17),(40,21),(39,25),(35,29),
              (30,28),(27,25)], 1)
        fill([(27,20),(31,18),(36,18),(38,21),(37,25),(34,27),
              (30,26)],9)
        line([(28,20),(32,19),(36,19),(37,20)],5,2)
        line([(31,25),(34,25),(36,24)],10,2)
        # Sleeve curves high, with the palm and knuckles over the forehead.
        fill([(23,26),(18,24),(15,18),(17,13),(22,9),(28,10),
              (28,15),(23,16),(22,21),(26,23)],5)
        line([(19,22),(17,18),(19,14),(22,12)],4,2)
        fill([(26,10),(30,10),(36,12),(37,14),(34,16),(29,13),(26,14)],8)
        line([(30,11),(34,13)],6)
        # Second hand sits across the belly, not beside the body.
        fill([(41,24),(46,27),(44,32),(39,36),(33,35),(32,33),
              (34,30),(38,30)],5)
        fill([(37,30),(40,31),(40,34),(36,36),(30,34),(30,31),
              (33,30)],8)
        line([(32,33),(34,34),(37,34)],6)
    elif laugh:
        line([(26,19),(28,18),(30,19)],1)
        line([(34,19),(36,18),(38,19)],1)
        fill([(28,21),(37,21),(36,25),(33,27),(30,25)],9)
        line([(29,21),(36,21)],5,2)
        line([(31,25),(34,25)],10)
    else:
        rect((27,18,28,19),1)
        rect((35,18,36,19),1)
        line([(29,22),(31,24),(34,24),(37,22)],1,2)
        line([(30,22),(35,22)],5)
    if belly_laugh:
        # Tilt back and rock without cropping the 64 px cell.
        im = im.rotate((7,11,14,10)[i%4], resample=Image.Resampling.NEAREST,
                       center=(32,33), fillcolor=0)
    return im


def main():
    name="luffyGear5"
    rgb=[tuple(bytes.fromhex(c)) for c in PALETTE]
    atlas=Image.new("RGBA",(512,192))
    packed=""
    for i in range(22):
        tile=pose(i,rgb)
        packed+="".join(format(x,"x") for x in tile.getdata())
        tile.info["transparency"]=0
        atlas.paste(tile.convert("RGBA"),(i%8*64,i//8*64))
    out=Path(__file__).parent/"art"/"gallery"/name
    out.mkdir(exist_ok=True)
    atlas.save(out/f"{name}-atlas-64.png",optimize=True)
    (out/"manifest.json").write_text(json.dumps({
        "character":name,"frameWidth":64,"frameHeight":64,"columnCount":8,
        "frameCount":22,"facing":"right","encoding":"4bpp high nibble first / row-major",
        "transparentIndex":0,"palette":rgb,"rawSha256":hashlib.sha256(bytes.fromhex(packed)).hexdigest(),
        "source":"Original fan art; no screenshots, vendor sheets, game or episode frames reused."
    },indent=2)+"\n",encoding="utf-8")


if __name__=="__main__":
    main()

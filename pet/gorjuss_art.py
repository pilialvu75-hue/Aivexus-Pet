"""Original Gorjuss-inspired AIVEXUS Pet pixel art. No external image inputs."""
from PIL import Image, ImageDraw
from pathlib import Path
import hashlib, json
from io import BytesIO

COLORS = ('000000','181320','28202e','3a2c3b','664352','efc9ae','cc9084','f7dfc7',
          '542d49','813f65','a9577d','ce7699','f0d9c1','3c3342','d79b53','f3bf6b')
palette = [tuple(bytes.fromhex(c)) for c in COLORS]

def draw(i):
    im = Image.new('P', (64,64))
    d = ImageDraw.Draw(im)
    stride = (-4,-2,1,5,6,2)[i-3] if 3<=i<=8 else 0
    lift = (2,4,6,3)[i-9] if 9<=i<=12 else 0
    bob = -lift + (1 if i in (1,4,7,13,14,18,19) else 0)
    lean = 1 if i in (2,14,16,17,18,19,20) else 0
    def p(points, fill, x=0, y=0, outline=None):
        d.polygon([(a+x,b+y) for a,b in points], fill=fill, outline=outline)
    def line(points, fill, x=0, y=0, width=1):
        d.line([(a+x,b+y) for a,b in points],fill=fill,width=width)
    for n, s in ((30,-stride),(36,stride)):
        # Rear shoe stays a distinct contact; front/right toes lift only in
        # swing. Keep two cream bands above each shoe at the 96px overlay.
        hip = n + (-1 if n==30 else 1)
        end = hip+s
        swing = 3 if (n==30 and i in (5,6)) or (n==36 and i in (3,8)) else 0
        foot = 58-lift-swing-(1 if n==30 else 0)
        top = 44+bob-(bool(swing))
        line([(hip,top),(end,foot)],1,width=6)
        line([(hip,top),(end,foot)],13,width=4)
        for y in (foot-8,foot-4):
            x = hip + round(s*(y-top)/max(1,foot-top))
            d.rectangle((x-1,y,x+1,y+1),fill=12)
        p([(end-2,foot-1),(end+2,foot-1),(end+5,foot+1),
           (end+4,foot+3),(end-3,foot+3),(end-3,foot+1)],2,outline=1)
    bend = (i in (13,14,15,18,19))
    h = stride//2 if i in range(3,9) else (-2 if i in (10,11) else 0)
    p([(25,10),(36,8),(43,12),(46,19),(45,32),(48-h,45),(42,49),(39,45),(29,48),(21+h,47),(22,42),(19+h,43),(21,30),(19,23),(21,15)],2,lean,bob,1)
    line([(24,18),(22,26),(24+h,42),(22+h,46)],3,lean,bob,2)
    line([(43,22),(42,33),(45-h,44)],4,lean,bob)
    d.ellipse((23+lean,16+bob,43+lean,34+bob),fill=5,outline=1)
    line([(26,24),(26,27),(28,29)],7,lean,bob)
    d.arc((25+lean,17+bob,43+lean,33+bob),10,105,fill=6)
    p([(21,23),(21,17),(25,12),(32,10),(39,11),(44,16),(44,23),(41,20),(37,22),(37,19),(32,23),(32,20),(27,23),(26,21),(23,26)],3,lean,bob,1)
    line([(25,16),(29,13),(36,12),(40,14)],4,lean,bob)
    for x in (31,39):
        if i in (1,18):
            line([(x,26),(x+1,26)],1,lean,bob)
        else:
            d.ellipse((x+lean,24+bob,x+lean+1,26+bob),fill=1)
    line([(27,29),(29,29)],6,lean,bob)
    line([(40,29),(41,29)],6,lean,bob)
    hem = round(stride/3) if 3<=i<=8 else 0
    p([(28,33),(35,33),(39,35),(40,40),(45+hem,44),(41+hem,46),(32+hem,47),
       (24+hem,46),(22+hem,44),(27,40),(26,36)],9,0,bob,1)
    p([(32,35),(36,35),(37,41),(41+hem,43),(35+hem,46),(30+hem,45),(32,40)],10,0,bob)
    line([(25+hem,43),(31+hem,45),(38+hem,45),(42+hem,43)],11,0,bob)
    p([(29,33),(32,36),(34,35),(36,37),(38,34),(35,33)],12,0,bob,8)
    armx = 46 if 16<=i<=20 else (41+stride//3)
    army = (37 if i in (16,20) else 32 if i in (17,18,19) else 42)
    line([(27,36),(25-stride//3,41),(26-stride//3,43)],8,0,bob,4)
    line([(39,36),(40,39),(armx,army)],8,0,bob,4)
    d.ellipse((armx-1,army-1+bob,armx+2,army+2+bob),fill=5,outline=6)
    if 16<=i<=20:
        lx,ly = [(59,17),(54,22),(48,31),(49,31),(51,33)][i-16]
        p([(lx-4,ly+2),(lx-1,ly-2),(lx+3,ly-3),(lx+2,ly+1),(lx-1,ly+3)],14,outline=8)
        line([(lx-4,ly+3),(lx+1,ly)],15)
    if i == 21:
        p([(49,55),(52,53),(56,53),(54,56),(50,57)],14,outline=8)
    return bytes(im.get_flattened_data() if hasattr(im, 'get_flattened_data') else im.getdata())

def export():
    frames = [draw(i) for i in range(22)]
    assert len(set(frames)) >= 18
    assert all(f[0]==0 and max(f)<16 for f in frames)
    atlas=Image.new('RGBA',(512,192))
    for i, frame in enumerate(frames):
        rgba=bytes(v for idx in frame for v in (*palette[idx],255 if idx else 0))
        atlas.paste(Image.frombytes('RGBA',(64,64),rgba),(i%8*64,i//8*64))
    io=BytesIO(); atlas.save(io,format='PNG')
    meta=dict(character='gorjuss',frameWidth=64,frameHeight=64,columnCount=8,frameCount=22,
              facing='right',encoding='4bpp high nibble first / row-major',transparentIndex=0,
              drawnPoseCount=len(set(frames)),palette=palette,
              rawSha256=hashlib.sha256(bytes(a*16+b for f in frames for a,b in zip(f[::2],f[1::2]))).hexdigest())
    return io.getvalue(), json.dumps(meta,indent=2)+'\n'

if __name__ == '__main__':
    folder=Path(__file__).parent / 'art/gallery/gorjuss'
    folder.mkdir(parents=True,exist_ok=True)
    atlas,meta=export()
    (folder/'gorjuss-atlas-64.png').write_bytes(atlas)
    (folder/'manifest.json').write_text(meta)

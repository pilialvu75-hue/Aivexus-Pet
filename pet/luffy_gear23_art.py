"""Original transparent Gear 2 and Gear 3 cells, authored for the shared Pet stage."""
from pathlib import Path
from PIL import Image, ImageDraw
import hashlib
import json
from luffy_gear2_art import pose, PALETTE

def fist(im,x,y,s):
    if s<4:return
    d=ImageDraw.Draw(im)
    dark='#331c2d'; shadow='#b36548'; main='#f99f69'; light='#ffd596'
    def p(path):
        return [(round(x+u*s/30),round(y+v*s/30)) for u,v in path]
    outline=[(-26,23),(-31,11),(-31,-7),(-27,-15),(-25,-22),(-19,-26),(-13,-25),(-10,-31),(-3,-34),(3,-33),(8,-28),(13,-31),(20,-29),(24,-23),(29,-22),(34,-17),(35,-7),(32,4),(30,14),(24,24),(12,32),(-5,31),(-17,28)]
    d.polygon(p(outline),fill=dark)
    d.polygon(p([(-23,19),(-27,8),(-27,-8),(-22,-19),(-18,-22),(-12,-20),(-7,-28),(-2,-30),(3,-28),(7,-23),(15,-27),(20,-24),(23,-19),(29,-17),(31,-12),(31,-6),(25,12),(21,21),(11,27),(-6,27),(-17,24)]),fill=main)
    d.polygon(p([(-27,4),(-16,14),(1,19),(17,14),(27,1),(24,14),(20,21),(10,27),(-6,27),(-19,22)]),fill=shadow)
    for x0,y0 in [(-18,-20),(-4,-26),(13,-22),(26,-15)]:
        d.line(p([(x0-4,y0+3),(x0,y0),(x0+4,y0+1)]),fill=light,width=max(1,s//9))
    for (x0,y0,x1,y1) in [(-12,-22,-11,-7),(6,-25,3,-8),(23,-19,17,-4)]:
        d.line(p([(x0,y0),(x0,y0+7),(x1,y1)]),fill=dark,width=max(1,s//13))
    # The curled thumb crosses the closed fingers; no rounded mitten silhouette.
    d.polygon(p([(-28,0),(-24,-8),(-17,-11),(-12,-11),(-8,-7),(-1,-6),(7,-5),(11,0),(8,7),(-2,9),(-9,6),(-16,11),(-19,18),(-24,17),(-28,11)]),fill=dark)
    d.polygon(p([(-26,0),(-22,-6),(-16,-8),(-12,-8),(-9,-5),(-1,-4),(6,-2),(8,1),(6,4),(-2,6),(-10,3),(-17,8),(-21,14),(-25,11)]),fill=main)
    d.line(p([(-23,-2),(-17,-5),(-12,-5),(-7,-2),(-2,-1)]), fill=light,width=max(1,s//12))


# Distinct cool, warming and red skin values share one compact native palette.
HOT_COLORS = [tuple(bytes.fromhex(c)) for c in (
    '000000','231628','4b2929','b96355','f8bc90','ffd5a1','985723','e39746',
    'fad277','912e3a','dd464c','f56c63','8e252b','ff8f6c','303955','fcf1ec')]
GEAR3_COLORS = [tuple(bytes.fromhex(c)) for c in (
    '000000','331c2d','b36548','f99f69','ffd596','f8deba','f7c788','f3b566',
    '30231e','a34b38','d9423b','ed6353','594253','32425e','46638b','dab44a')]


def pack(root, name, frames, palette):
    assert len(frames) == 22 and len(palette) == 16
    atlas = Image.new('RGBA', (512, 192))
    indexed = []
    cache = {}
    for i, frame in enumerate(frames):
        indices = []
        pixels = []
        for r, g, b, a in (frame.get_flattened_data() if hasattr(frame,"get_flattened_data") else frame.getdata()):
            if a:
                rgb = (r,g,b)
                if rgb not in cache:
                    cache[rgb] = min(range(1,16), key=lambda j:
                        sum((v-w)**2 for v,w in zip(rgb,palette[j])))
                ind = cache[rgb]
            else:
                ind = 0
            indices.append(format(ind,'x'))
            pixels.append((*palette[ind], 255 if ind else 0))
        indexed.extend(indices)
        frame = Image.new('RGBA',(64,64))
        frame.putdata(pixels)
        atlas.paste(frame, (i%8*64,i//8*64))
    out = root/'art/gallery'/name
    out.mkdir(parents=True,exist_ok=True)
    atlas.save(out/f'{name}-atlas-64.png')
    (out/'manifest.json').write_text(json.dumps({
        'character':name,'frameWidth':64,'frameHeight':64,'columnCount':8,
        'frameCount':22,'facing':'right','palette':palette,
        'rawSha256':hashlib.sha256(bytes.fromhex(''.join(indexed))).hexdigest(),
        'source':'Original Pet art; no third-party frames reproduced.',
    }, indent=2)+'\n')


def gear2():
    keys = [(1,0),(2,.12),(3,.22),*[(4,t/6) for t in range(7)],
            (7,1),(8,1),(9,1),(10,1),(11,1),(12,1),(13,1),(14,1),
            (17,.8),(18,.5),(19,.25),(21,0)]
    for frame, heat in keys:
        colors = [tuple(bytes.fromhex(c)) for c in PALETTE]
        for i, target in {3:(142,37,43),4:(198,46,52),5:(247,78,73),6:(255,143,108)}.items():
            colors[i] = tuple(round(a+(b-a)*heat) for a,b in zip(colors[i],target))
        pic = pose(frame, colors)
        pic.info['transparency']=0
        yield pic.convert('RGBA')


# The original near arm is erased; its replacement extends from the SAME
# shoulder, behind the torso and into a single closed fist above the head.
# The far arm remains visible, and the final rows restore the base sprite.
ARC = (
    (51,49,3),(53,44,5),(56,40,7),(61,37,9),(65,33,12),(67,29,14),
    (68,24,16),(67,23,17),(66,22,17),(64,21,17),(61,22,17),(57,23,16),
    (55,22,14),(53,28,12),(51,33,9),(50,40,6),(49,47,3),
)


def gear3(root):
    sheet=Image.open(root/'art/gallery/luffy/luffy-atlas-64.png').convert('RGBA')
    near=sheet.crop((6*64,0,7*64,64))
    mask=near.getchannel('A')
    ImageDraw.Draw(mask).polygon([(31,35),(35,34),(40,34),(44,31),(49,29),
        (53,30),(54,42),(40,42),(33,40),(31,39)],fill=0)
    near.putalpha(mask)
    body = near.resize((74,74),Image.Resampling.NEAREST)
    for x,y,size in ARC:
        canvas=Image.new('RGBA',(96,96))
        pen=ImageDraw.Draw(canvas)
        arm=((45,63),(55,59),(x-3,y+max(2,round(size*.70))))
        width=max(4,round(size*.35)+4)
        pen.line(arm,fill='#331c2d',width=width+4,joint='curve')
        pen.line(arm,fill='#e48b59',width=width,joint='curve')
        pen.line([(a-2,b-2) for a,b in arm],fill='#ffd596',width=max(1,width//4),joint='curve')
        canvas.alpha_composite(body,(11,21))
        fist(canvas,x,y,size)
        assert canvas.getbbox()[1] > 0
        yield canvas.resize((64,64),Image.Resampling.NEAREST)
    for i in [4,0,0,0,0]:
        canvas=Image.new('RGBA',(96,96))
        pose=sheet.crop((i*64,0,(i+1)*64,64)).resize((74,74),Image.Resampling.NEAREST)
        canvas.alpha_composite(pose,(11,21))
        yield canvas.resize((64,64),Image.Resampling.NEAREST)


if __name__ == '__main__':
    root=Path(__file__).parent
    pack(root,'luffyGear2',list(gear2()),HOT_COLORS)
    pack(root,'luffyGear3',list(gear3(root)),GEAR3_COLORS)

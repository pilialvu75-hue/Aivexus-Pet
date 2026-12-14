"""Original 128px native pixel sprites for Ranma & Akane in AIVEXUS Pet.

Uses no image input, copied game pixels or interpolation. Pillow is only needed
to generate the committed outputs; the app reads their 4bpp shared PNG atlases.
"""
import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

SIDE, COLS = 128, 8
PALETTES = {
    # Transparent; ink; 3 hair; 4 skin; 3 accent cloth; 3 base cloth; gold/white trim.
    'ranma': ('000000','161522','1d1e23','303139','51535d','9c3842','cf745b','f2af79','ffdaa6',
              '7b233a','bb302f','f25841','202b43','475979','687b9a','fff1ca'),
    'ranmaGirl': ('000000','27182e','7b203b','c83f6c','f47e9e','a04249','d77965','f8b989','ffe0b7',
              '802541','ba3048','e85853','222c42','485778','687899','fff0ce'),
    'akane': ('000000','1b1b38','203355','315880','6094ba','a64355','d07c66','f4b184','ffdaad',
              '3c628a','78a4d0','9cbee0','a9b5d1','d0ddee','f0f3f6','fff9ee'),
    'akaneGi': ('000000','1c2039','203355','315780','6094ba','a04050','d37b63','f4b184','ffdaad',
                '272b45','4f5c7e','7487a2','7f9bb5','b9d1e2','eef4f7','fffaf1'),
}

# Original game slots: exact IDs and order from .171, but positions redrawn
# with separate lower/upper limbs and distinctive silhouettes.
# dx, torso bounce, rear/front foot x change, rear/front foot lift, gesture.
POSES = (
    (0,0,0,0,0,0,'rest'), (0,1,0,0,0,0,'blink'), (1,-1,0,0,0,0,'rest'),
    (0,-2,-8,8,2,0,'step'), (1,-1,-5,2,8,0,'step'),
    (0,0,8,-8,0,1,'backstep'), (-1,-2,3,-5,0,9,'backstep'),
    (0,7,-4,4,0,0,'crouch'), (-1,-4,-7,7,5,11,'up'),
    (1,-8,-3,10,14,18,'up'), (2,-6,9,-4,18,8,'jump'),
    (0,5,-2,3,0,0,'crouch'), (0,0,-1,1,0,0,'shrug'),
    (1,0,0,0,0,0,'point'), (1,-1,-2,3,0,0,'reach'),
    (-1,1,-1,1,0,0,'blush'), (0,0,-3,2,0,0,'hold'),
    (-2,-3,-5,5,0,0,'up'), (-2,2,-3,4,0,0,'startle'),
    (-1,0,-1,0,0,0,'look'), (2,-1,-4,5,0,0,'reach'), (0,0,0,0,0,0,'smile'),
)


def sprite(who, i, rgb):
    """Integer pixel rig, in 96 logical units. Art is drawn on the 128px grid."""
    fem=who=='ranmaGirl'
    ak=who.startswith('akane')
    gi=who=='akaneGi'
    dx,bounce,dl,dr,ul,ur,act=POSES[i]
    pic=Image.new('P',(SIDE,SIDE))
    pic.putpalette([x for c in rgb for x in c])
    pic.info['transparency']=0
    d=ImageDraw.Draw(pic)
    S=SIDE/96
    def P(x,y): return (round(S*x),round(S*y))
    def poly(pts,c,edge=1):
        d.polygon([P(x,y) for x,y in pts],fill=c,outline=edge,width=2 if edge==1 else 1)
    def line(pts,c,w=1):
        d.line([P(x,y) for x,y in pts],fill=c,width=max(1,round(w*S)),joint='curve')
    def dot(x,y,c):d.point(P(x,y),c)
    walk=act in ('step','backstep')
    aerial=act in ('up','jump')
    squat=act=='crouch'
    sway=(dr-dl)/4 if walk else 0
    f=1 if fem or ak else 0
    h=48+dx*.6+(-2 if act in ('look','startle') else 0)
    # Actual hip/shoulder lag and a lean on walk/contact. Foot contact and
    # trailing knee are independent; shoes are not glued to the torso.
    hipx=46+sway*.5
    hipy=57+(2 if f else 0)+bounce*.48+(3 if squat else 0)
    shoulderx=hipx+(2.2 if walk else 0)+(-1.5 if squat else 0)
    shouldery=39+bounce*.60+(1 if f else 0)
    headx=h+(1.6 if walk else 0)
    heady=28+bounce*.65+(2 if f else 0)
    if ak: headx+=1
    feet=[(hipx-8+dl*.77,80-ul*.7),(hipx+10+dr*.77,82-ur*.7)]
    if not fem and not ak and act in ('rest','blink','look','smile'):
        feet=[(35,76),(56,82)]
    if fem and act in ('rest','blink'):
        feet=[(39,77),(51,82)]
    if ak and act in ('rest','blink'):
        feet=[(46,81),(54,82)]
    pant=(13 if not ak else 12,12 if not ak else 13)
    for k,(fx,fy) in enumerate(feet):
        px=hipx+(-5 if k==0 else 5); py=hipy-2
        kx=(px+fx)/2+(-2.5 if k==0 else 2)+(sway*.25 if walk else 0)
        ky=(py+fy)/2+1
        w=3.0 if ak and not gi else (4.8 if fem else 6)
        c=(6 if k==0 else 7) if ak and not gi else pant[k]
        poly([(px-w,py),(px+w,py),(kx+w,ky),(fx+w*.61,fy-5),(fx-w*.63,fy-4),(kx-w,ky+1)],c)
        if ak and not gi:
            poly([(fx-2.7,fy-12),(fx+2.7,fy-12.5),(fx+2.4,fy-3),(fx-2.6,fy-3)],14)
            line([(fx-2,fy-11),(fx+2,fy-11)],13)
        else:
            poly([(px-w+1,py+1),(kx-1,ky-3),(kx+w-1,ky+2),
                  (fx+w*.30,fy-8),(fx-1,fy-5),(kx-w+1,ky)],14 if not ak else 14,None)
            line([(kx-2,ky+2),(fx-1,fy-8)],12 if not ak else 12,1.3)
            if not ak: line([(fx-2,fy-4),(fx+1,fy-4)],8)
        shoe=7 if gi else (2 if ak else 12)
        poly([(fx-3,fy-5),(fx+3,fy-5),(fx+5.3,fy-2.3),(fx+8 if not ak else fx+5,fy),
              (fx+4,fy+2),(fx-3.8,fy+1)],shoe)
        line([(fx-1,fy-.3),(fx+4,fy-.1)],8 if gi else (13 if not ak else 11),1)
    # Back hair goes behind the shoulder and moves with the trailing leg.
    if ak:
        ay=heady
        poly([(headx-8,ay-7),(headx+4,ay-9),(headx+9,ay-3),(headx+5,ay+7),
              (headx+2+sway*.6,ay+21),(headx-5+sway,ay+32 if not gi else ay+26),
              (headx-12+sway,ay+34 if not gi else ay+27),(headx-12+sway*.8,ay+26),
              (headx-9,ay+14),(headx-12,ay+2)],2)
        poly([(headx-10,ay+15),(headx-7,ay+7),(headx-6,ay+19),
              (headx-9+sway,ay+29),(headx-12+sway,ay+30)],3,None)
        line([(headx-7,ay+4),(headx-7+sway*.4,ay+18),(headx-11+sway,ay+29)],4)
        # Saturated ribbon is drawn clear of the hair, with its knot and tails.
        poly([(headx-11,ay+15),(headx-17,ay+10),(headx-21,ay+11),(headx-20,ay+18),
              (headx-14,ay+17),(headx-17,ay+24),(headx-12,ay+22),(headx-12,ay+19),
              (headx-8,ay+21),(headx-9,ay+16)],5)
        line([(headx-19,ay+12),(headx-13,ay+15),(headx-11,ay+15)],6,1.8)
        line([(headx-17,ay+17),(headx-14,ay+16)],8)
    sx,sy=shoulderx,shouldery
    def T(x,y):return(sx+x,sy+y)
    def body(pts,c,edge=1):poly([T(x,y) for x,y in pts],c,edge)
    def seam(pts,c,w=1):line([T(x,y) for x,y in pts],c,w)
    poses={
      'rest':((-13,10),(12,4)) if not f else ((-12,6),(10,13)),
      'blink':((-13,10),(12,4)) if not f else ((-12,6),(10,13)),
      'step':((-10+dr*.64,12+dl*.20),(12+dl*.57,10-dr*.12)),
      'backstep':((-10+dr*.65,10+dl*.14),(11+dl*.62,12-dr*.2)),
      'crouch':((-11,11),(13,9)),
      'up':((-12,-2),(14,-6)),
      'jump':((-14,3),(15,-4)),
      'shrug':((-12,7),(14,6)),
      'point':((-9,12),(24,3)),
      'reach':((-10,12),(20,6)),
      'blush':((-8,5),(11,5)),
      'hold':((-11,8),(13,8)),
      'startle':((-14,1),(15,-3)),
      'look':((-9,12),(12,9)),
      'smile':((-11,13),(13,9)),
    }
    left,right=poses[act]
    if not fem and not ak and act in ('rest','blink'):
        left,right=(-9,13),(17,-1)  # foreshortened forward fist in the lead silhouette
    if fem and act in ('rest','blink'):
        left,right=(-13,-5),(7,14)  # raised fist, open elbow and hand against sash
    if ak and act in ('rest','blink'):left,right=(-6,-7),(12,16) if not gi else (12,4)
    if fem and aerial:left,right=(-10,-6),(18,3)
    def arm(end,rear):
        hx,hy=end; ax=-6.5 if rear else 6
        ex=(ax+hx)*.5+(-2 if rear else (6 if fem and act in ('rest','blink') else 3.5))
        ey=(hy+2)*.55+(4 if hy>=4 else 3)
        nax, nay=T(ax,2); nex,ney=T(ex,ey); nx,ny=T(hx,hy)
        line([(nax,nay),(nex,ney),(nx,ny)],1,7)
        line([(nax,nay),(nex,ney),(nx,ny)],6,5)
        line([(nex,ney-.55),(nx,ny-.8)],8,2)
        cx,cy=(nax+nex)*.5,(nay+ney)*.5
        line([(nax,nay),(cx,cy)],1,9)
        line([(nax,nay-.4),(cx,cy-.5)],(14 if ak else 10),6)
        line([(nax,nay-1.6),(cx,cy-1.5)],(15 if ak else 11),2)
        if not ak or gi:
            line([(cx,cy),(cx+(nex-cx)*.6,cy+(ney-cy)*.6)],8 if not ak else 14,4)
        if not rear and not fem and not ak and act in ('rest','blink'):
            poly([(nx-5,ny-3),(nx-4,ny-5),(nx+1,ny-6),(nx+5,ny-3),
                  (nx+5,ny+2),(nx+2,ny+4),(nx-3,ny+2)],7)
            line([(nx-3.5,ny-3),(nx+1,ny-3.4),(nx+4,ny-1.6)],8,1.8)
            line([(nx-1,ny-3),(nx-1,ny-.8)],6)
            line([(nx+1.6,ny-3),(nx+1.9,ny-.3)],6)
        elif not rear and act=='point':
            poly([(nx-3,ny-2),(nx+4,ny-3),(nx+7,ny-3),(nx+7,ny-1),
                  (nx+2,ny),(nx+1,ny+2),(nx-4,ny+2)],7)
        else:
            poly([(nx-3.3,ny-2),(nx-1,ny-3.3),(nx+2,ny-2.7),
                  (nx+3.1,ny+.4),(nx+1.5,ny+2.2),(nx-2.8,ny+2)],7)
            line([(nx-1.7,ny-1.3),(nx+1.4,ny-.7)],8)
    arm(left,True)
    body([(-3,-8),(4,-8),(5,-1),(-4,-.5)],7)
    if gi:
        body([(-8,0),(-4,-2),(1,0),(7,-2),(10,3),(6,12),(8,21),
              (3,23),(0,20),(-4,23),(-9,21),(-6,13),(-10,6)],14)
        body([(-8,2),(-5,0),(2,5),(8,3),(4,10),(-1,15),(4,21),(-6,21)],15,None)
        seam([(-4,0),(3,7),(-1,13)],12,1.4)
        seam([(-6,15),(6,15)],1,3)
        body([(0,14),(3,16),(2,23),(-1,24),(0,19),(-3,22),(-4,19)],9)
    elif ak:
        hem=34+sway*.12
        body([(-8,1),(-4,-2),(0,0),(5,-2),(8,1),(10,5),(7,10),
              (5,13),(7,18),(14+sway*.5,27),(17+sway,hem-4),(12+sway,hem),
              (-1+sway*.7,hem+1),(-16+sway,hem-1),(-15+sway*.7,hem-6),(-10,22),
              (-5,15),(-6,10),(-10,5)],10)
        body([(-7,1),(-4,-2),(0,0),(5,-2),(7,.5),(6,6),(-6,6),(-8,4)],14,None)
        body([(-5,1),(-2,1),(1,4),(4,1),(6,1),(3,6),(-3,6)],15,None)
        body([(-6,5),(-3,7),(5,7),(6,14),(-6,15)],10)
        seam([(-5,15),(-1,16),(5,15)],9,1.1)
        body([(-4,18),(-1,17),(-1+sway*.5,hem-3),(-11+sway,hem-2),(-9,27)],11,None)
        body([(3,17),(5,26),(11+sway,hem-2),(7+sway,hem-1),(.8,26)],9,None)
        seam([(-10,23),(-13+sway,hem-5)],9,1.2)
        seam([(-11+sway,hem-2),(-2+sway,hem),(8+sway,hem-2)],11,1)
    else:
        narrow=1.5 if fem else 0
        body([(-9+narrow,1),(-3,-2),(1,0),(4,-2),(8-narrow,1),(9-narrow,5),
              (5-narrow,11),(5-narrow,14),(9,20),(6,23),(1,20),(-3,23),(-9,21),
              (-7,17),(-6+narrow,13),(-7+narrow,8),(-10+narrow,5)],10)
        body([(-7,1),(-3,-1),(0,1),(-1,7),(-4,11),(-7,12),(-7,8),(-9,5)],11,None)
        body([(6,2),(8,4),(4,10),(3,13),(7,20),(5,21),(1,19),(0,12),(2,7)],9,None)
        seam([(0,1),(-1,4),(0,9),(-.5,14)],9,1)
        for t in (4,8,12): seam([(-.9,t),(3.8,t-.6)],15,1)
        seam([(-6,14),(-1,15),(5,14)],12,3)
        seam([(-4,14),(3,14)],13,1)
        seam([(-5,17),(-7,20)],11,1)
    arm(right,False)
    x,y=headx,heady
    # Increase the readable portrait clusters, not the 96px drawing cell.
    def H(a,b):
        sx=1.09 if fem else 1.13
        sy=1.07 if ak else 1.11
        return(x+a*sx,y+b*sy)
    def face(pts,c,edge=1):poly([H(a,b) for a,b in pts],c,edge)
    def trace(pts,c,w=1):line([H(a,b) for a,b in pts],c,w)
    if not ak:
        if fem:
            trace([(7,2),(11,4),(13,3),(15,1)],1,4)
            trace([(8,2),(11,3.8),(13,3),(15,1.5)],3,2)
            face([(14,0),(17,-1),(17,1),(15,3)],4)
        else:
            trace([(-8,2),(-11,3),(-14,2),(-16,1)],1,4)
            trace([(-8,2),(-11,2.1),(-14,1.6)],3,1)
            face([(-15,0),(-18,1),(-18,3),(-15,2)],2)
    if fem:
        shape=[(-9,-5),(-4,-10),(3,-10),(8,-5),(9,0),(8,4),(4,9),(-2,9),(-7,6),(-10,1)]
    elif ak:
        shape=[(-8,-5),(-3,-9),(4,-9),(8,-5),(9,0),(8,4),(4,8),(-1,9),(-6,6),(-9,2)]
    else:
        shape=[(-10,-5),(-6,-9),(3,-9),(8,-6),(9,-1),(11,2),(9,4),(7,7),(3,9),(-3,8),(-8,5),(-10,1)]
    face(shape,7)
    face([(-6,-3),(-2,-6),(5,-6),(8,-3),(8,2),(6,6),(2,8),(-3,7),(-6,4)],8,None)
    face([(-9,-.6),(-7,-1),(-6,2),(-7,4),(-9,3)],6)
    if fem:
        hair=[(-11,-1),(-12,-5),(-9,-10),(-5,-12),(2,-13),(7,-11),(10,-7),(10,-3),
              (8,-1),(6,-4),(3,-2),(2,-5),(0,-2),(-3,-5),(-6,-1),(-8,-1),(-9,3)]
        face(hair,3)
        face([(-10,-6),(-6,-10),(-1,-11),(5,-10),(8,-8),(5,-7),(2,-8),(-1,-7),(-4,-8),(-8,-5)],4,None)
        trace([(-6,-9),(-2,-10),(1,-10)],15,1)
    elif ak:
        hair=[(-10,3),(-12,-3),(-10,-8),(-6,-12),(0,-13),(6,-11),(9,-8),(10,-2),
              (7,-2),(5,-5),(2,-4),(0,-6),(-3,-2),(-5,-3),(-7,2),(-7,10),(-10,12)]
        face(hair,2)
        face([(-10,-4),(-7,-9),(-3,-11),(2,-11),(7,-9),(8,-7),(5,-7),(1,-8),(-3,-7),(-6,-4),(-7,-1)],3,None)
        trace([(-8,-7),(-5,-9),(-1,-10),(3,-9),(6,-8)],4)
        face([(7,-2),(9,0),(8,9),(6,11),(6,4)],2)
    else:
        hair=[(-10,2),(-12,-2),(-11,-7),(-9,-10),(-10,-13),(-6,-12),(-3,-14),(-1,-12),
              (3,-15),(6,-12),(10,-12),(9,-9),(13,-7),(10,-5),(11,-3),(8,-2),(6,-5),
              (4,-2),(1,-5),(-1,-3),(-3,-6),(-5,-3),(-7,-3),(-8,1)]
        face(hair,2)
        face([(-11,-6),(-8,-9),(-6,-10),(-3,-11),(0,-10),(3,-12),(6,-10),(9,-9),
              (6,-8),(3,-9),(-1,-8),(-4,-8),(-7,-6)],3,None)
        trace([(-7,-8),(-4,-10),(-2,-10),(0,-9),(4,-10)],4)
    if act not in ('blink','smile'):
        if fem:
            face([(-5,.2),(-4,-1),(-1,-1.3),(0,0),(-.4,2.9),(-2,3.8),(-4,2.7)],15)
            face([(3,-.4),(4.1,-1.3),(6.1,-1.3),(7,0),(6,3),(4.5,3.4)],15)
            trace([(-2,-.6),(-2,2.5)],3,1.5);trace([(5,-.5),(5,2.2)],3,1.3)
            dot(*H(-2.2,.1),15);dot(*H(4.6,.1),15)
        else:
            trace([(-4,.4),(-2,-.4),(0,.3)],1,1.5)
            trace([(4,-.2),(6,-.6),(7,.2)],1,1.4)
            trace([(-2,.9),(-2,2.1)],15,1.2)
            dot(*H(-1.8,1.6),2);dot(*H(5.5,.9),2)
            if not ak:trace([(-4,-1),(-1,-1.7)],1,1.4)
    else:
        trace([(-4,.5),(-2,-.1),(0,.6)],1)
        trace([(4,.3),(6,0),(7,.5)],1)
    if act in ('up','startle') or (fem and act in ('rest','smile')):
        trace([(1,5),(3,5.2),(4,4.5)],5,1.6);dot(*H(3,5),15)
    else: trace([(1,5),(3,5),(4,4.8)],5,1)
    if act=='blush':
        trace([(-5,3),(-3,3)],6)
    return pic

def write_set(out, who):
    rgb=[tuple(bytes.fromhex(c)) for c in PALETTES[who]]
    atlas=Image.new('RGBA',(SIDE*COLS,SIDE*3))
    packed=[]
    for i in range(len(POSES)):
        im=sprite(who,i,rgb)
        packed.extend(im.get_flattened_data() if hasattr(im, 'get_flattened_data') else im.getdata())
        rgba=im.convert('RGBA')
        x0,y0,x1,y1=rgba.getbbox()
        assert min(x0,y0,SIDE-x1,SIDE-y1)>=2,(who,i,rgba.getbbox())
        atlas.paste(rgba,(i%COLS*SIDE,i//COLS*SIDE))
    out.mkdir(exist_ok=True,parents=True)
    atlas.save(out/f'{who}-atlas-128.png',optimize=True)
    raw=bytes((packed[i]<<4)|packed[i+1] for i in range(0,len(packed),2))
    (out/'manifest.json').write_text(json.dumps({
        'character':who, 'frameWidth':SIDE, 'frameHeight':SIDE, 'columnCount':COLS,
        'frameCount':len(POSES), 'facing':'right',
        'encoding':'4bpp high nibble first / row-major', 'transparentIndex':0,
        'palette':rgb, 'rawSha256':hashlib.sha256(raw).hexdigest(),
        'source':'Original native 128px artwork by AIVEXUS Pet; no third-party frame pixels.',
    },indent=2)+'\n',encoding='utf-8')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out',type=Path,default=Path(__file__).parent/'art'/'gallery')
    args=parser.parse_args()
    for name in PALETTES:
        write_set(args.out/name,name)

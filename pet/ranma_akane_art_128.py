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
    dx, bounce, dl, dr, ul, ur, act = POSES[i]
    female = who == 'ranmaGirl'
    akane = who.startswith('akane')
    gi = who == 'akaneGi'
    dy = max(-3, bounce + (3 if female or akane else 0))
    pic = Image.new('P', (SIDE,SIDE))
    pic.putpalette([ch for color in rgb for ch in color])
    d = ImageDraw.Draw(pic)

    def head_xy(x,y):
        # Reference-height proportions: retain an angular chin and give the
        # legs/torso substantially more of the silhouette than the head.
        return (round(63+(x-63)*(.71 if not akane else .76)),
                round(44+(y-44)*(.63 if not akane else .68)))
    drawing_head=False
    def xy(p):
        coords=[head_xy(x,y) for x,y in p] if drawing_head else p
        return [(x+dx,y+dy) for x,y in coords]
    def pol(p, fill, ink=None, n=1):
        d.polygon(xy(p), fill=fill, outline=ink, width=n)
    def line(p, fill, w=1):
        d.line(xy(p),fill=fill,width=w,joint='curve')
    def oval(box, fill, ink=None, n=1):
        x1,y1,x2,y2=box
        (a,b),(c,d1)=xy([(x1,y1),(x2,y2)])
        d.ellipse((a,b,c,d1),fill,ink,n)
    def point(p,fill):
        d.point(xy(p),fill)

    # Anchor normal poses to a common floor; knee motion, heel and toe differ.
    slim = 3 if female or akane else 0
    hips = (51+slim//2, 70-slim//2)
    if akane and not gi:
        hips = (54,68)
    if not akane and not female and act in ('rest','blink','look','smile'):
        # The user's reference shows a planted, staggered stance, not
        # parallel feet: rear foot left, lead boot angled forward.
        dl,dr,ul=-9,9,10
    legs=( (hips[0],49+dl, ul, True), (hips[1],71+dr,ur,False) )
    for hip, ankle, lift, rear in legs:
        y=114-lift-dy if act not in ('up','jump') else 110-lift-dy
        knee=(hip+ankle)//2+(-2 if rear else 2)
        w=7 if gi else 5 if akane else (9 if not female else 7)
        if akane and not gi:
            pol([(hip-4,73),(hip+6,72),(knee+4,y-15),(ankle+4,y-4),
                 (ankle-4,y-4),(knee-5,y-14)],6 if rear else 7,1,1)
            pol([(ankle-4,y-17),(ankle+4,y-18),(ankle+4,y-3),(ankle-4,y-3)],13 if rear else 14,1)
            line([(ankle-3,y-17),(ankle+3,y-18)],12)
            line([(ankle+2,y-14),(ankle+2,y-5)],15)
        else:
            c0=12 if rear else 13
            pol([(hip-w,72),(hip+w,72),(knee+w+2,y-26),(ankle+w-2,y-7),
                 (ankle-1,y-5),(ankle-w,y-7),(knee-w-1,y-24)],c0,1,2)
            pol([(hip-w+2,74),(knee-w+1,y-23),(ankle-w+1,y-9),(ankle+1,y-7),
                 (knee+1,y-26),(hip+2,79)],12 if not rear else 13)
            line([(hip+w-2,80),(knee+w-2,y-25),(ankle+w-3,y-10)],14,2)
            line([(knee-3,y-21),(knee+4,y-20)],12)
            if gi:
                line([(ankle-w+1,y-9),(ankle+w-2,y-9)],14)
        if gi: # bare foot, anchored at heel; other looks retain shoes
            pol([(ankle-6,y-8),(ankle+5,y-8),(ankle+6,y-5),(ankle+11,y-3),
                 (ankle+12,y),(ankle+9,y+1),(ankle-5,y+1)],7,1,1)
            line([(ankle+4,y-3),(ankle+9,y-2)],8,2)
            line([(ankle-4,y),(ankle+3,y)],5)
            point([(ankle+8,y-2),(ankle+10,y-2)],6)
        else:
            pol([(ankle-6,y-7),(ankle+5,y-7),(ankle+7,y-4),(ankle+12,y-2),
                 (ankle+13,y+1),(ankle+11,y+2),(ankle-6,y+2)],1)
            pol([(ankle-4,y-5),(ankle+4,y-5),(ankle+9,y-2),
                 (ankle+10,y),(ankle-4,y)],2 if akane else 12)
            line([(ankle-3,y),(ankle+10,y)],3 if akane else 13)
            line([(ankle+5,y-2),(ankle+8,y-2)],6 if akane else 14)
            if not akane:
                line([(ankle-2,y-7),(ankle+3,y-6)],8,2)

    # Akane's approved long blue-black hair and rear ruby bow. Follow the
    # walk cycle through the ends independently of the face and costume.
    if akane:
        sway = (dr-dl)//4
        end = 74 if not gi else 62
        pol([(48,20),(61,15),(72,20),(75,34),(68,47),
             (63+sway,end-9),(54+sway,end),(51+sway,end-7),
             (39+sway,end+6),(41+sway,end),(32+sway,end+2),
             (36,57),(40,47),(42,34)],2,1,2)
        pol([(47,26),(53,22),(55,38),(53,53),
             (45+sway,end-8),(38+sway,end+1),(41,58),(44,50),(45,39)],3)
        line([(49,26),(50,40),(48,53),(40+sway,end-8)],4,2)
        line([(59,37),(59,53),(57+sway,end-8)],3,3)
        ybow = 49 if not gi else 44
        pol([(48,ybow),(41,ybow-5),(36,ybow-4),(36,ybow+1),(39,ybow+5),
             (46,ybow+4),(43,ybow+10),(50,ybow+7),(52,ybow+2)],5,1,1)
        line([(38,ybow-2),(45,ybow+1),(48,ybow+1)],6,2)
        line([(40,ybow+3),(45,ybow+2)],6,1)

    # Behind-the-body arm poses cross on their own joints, never on a grid.
    hands = {
       'rest':((42,72),(82,67)), 'blink':((42,72),(82,67)),
       'step':((38+dr//2,67),(80+dl//2,69)), 'backstep':((38+dr//2,69),(80+dl//2,67)),
       'crouch':((45,70),(83,71)), 'up':((38,53),(87,42)),
       'jump':((43,57),(87,46)), 'shrug':((40,60),(88,58)),
       'point':((44,66),(102,57)), 'reach':((44,69),(92,62)),
       'blush':((47,67),(81,62)), 'hold':((46,62),(86,64)),
       'startle':((37,54),(87,49)), 'look':((44,68),(85,66)),
       'smile':((42,70),(84,65)),
    }
    if gi and i in (0,1,2):
        hands[act] = ((47,65),(89,47))

    def arm(shoulder, hand, rear):
        sx,sy=shoulder
        hx,hy=hand
        reach=act in ('point','reach') and not rear
        ex=(sx+hx)//2+(-4 if rear else 5)
        ey=(sy+hy)//2+(2 if reach else 7)
        sleevec = (13 if rear else 14) if akane else (9 if rear else 10)
        outer=12 if akane else 9
        high=15 if akane else 11
        cap=((sx+ex)//2,(sy+ey)//2) if not gi else ((ex+hx)//2,(ey+hy)//2)
        line([(sx,sy),(ex,ey),(hx,hy)],1,13 if gi else 12)
        line([(sx,sy),(ex,ey),(hx,hy)],6,9)
        line([(sx,sy),(ex,ey),(hx,hy)],7,6)
        line([(ex+1,ey-2),(hx,hy-2)],8,2)
        sleeve_joint=(ex,ey) if gi else cap
        if gi:
            line([(sx,sy),sleeve_joint,cap],sleevec,10)
            line([(sx+1,sy-2),(ex+2,ey-2),(cap[0],cap[1]-2)],high,2)
        else:
            # Rolled cream cuffs are a key feature of both red tunics.
            if not akane:
                line([(cap[0],cap[1]),((cap[0]+ex)//2,(cap[1]+ey)//2)],1,14)
                line([(cap[0],cap[1]),((cap[0]+ex)//2,(cap[1]+ey)//2)],15,10)
            line([(sx,sy),cap],outer,12)
            line([(sx,sy),cap],sleevec,9)
            line([(sx,sy-3),(cap[0],cap[1]-2)],high,3)
            line([(cap[0]-2,cap[1]+1),(cap[0]+2,cap[1]+2)],15,1)
        if reach and act=='point':
            pol([(hx-6,hy-3),(hx-2,hy-4),(hx+4,hy-5),(hx+7,hy-4),
                 (hx+7,hy-2),(hx+2,hy-1),(hx+1,hy+3),(hx-4,hy+3)],7,1)
            line([(hx-3,hy-2),(hx+4,hy-3)],8)
        else:
            pol([(hx-5,hy-2),(hx-3,hy-5),(hx+3,hy-5),(hx+5,hy-2),(hx+4,hy+3),
                 (hx+1,hy+5),(hx-4,hy+4),(hx-6,hy+1)],7,1)
            line([(hx-2,hy-3),(hx+3,hy-3)],8,2)
            line([(hx+1,hy),(hx+4,hy+1)],6)

    a, b = hands[act]
    if not akane and not female and act in ('rest','blink'):
        b=(83,55) # forward closed hand on slight bend, not a boxer shrug
    if female and act in ('rest','blink'):
        a,b=(43,55),(80,68) # raised fist with the other hand on the sash
    if akane and not gi and act in ('rest','blink'):
        a,b=(47,42),(80,79) # fingers at the cheek, other hand at skirt
    arm((52 if female else 49,49 if female else 48),a,True)

    # Neck and marked differences in wardrobe construction.
    pol([(52,35),(65,36),(74,34),(75,43),(68,47),(55,45)],7,1,2)
    pol([(64,37),(72,36),(70,44),(58,45),(55,42)],6)
    if gi:
        pol([(53,42),(63,46),(72,43),(79,45),(84,51),(79,66),(80,76),
             (75,83),(66,81),(63,74),(59,82),(47,81),(44,75),(47,63),(43,53),(46,47)],
             13,1,2)
        pol([(48,49),(55,44),(65,54),(73,58),(68,63),(55,55),(52,65),(54,74),(49,79),(47,73)],14)
        pol([(73,46),(79,48),(80,54),(70,63),(63,73),(73,72),(77,78),(77,80),
             (68,79),(63,72),(56,73),(58,67),(64,57)],14)
        line([(56,43),(62,49),(70,57)],12,2)
        line([(73,44),(70,50),(66,55),(63,62),(59,68)],12,3)
        line([(73,46),(67,52),(63,57)],15,2)
        line([(48,68),(55,68),(61,69),(68,68),(77,68)],1,6)
        line([(49,67),(77,67)],10,2)
        pol([(60,67),(66,66),(69,69),(64,71),(68,79),(65,81),(60,74),(59,81),
             (55,80),(57,74),(61,71)],9,1)
        line([(61,69),(65,68)],11,1)
    elif akane:
        hem = 99
        sway = (dr-dl)//3
        pol([(53,42),(59,44),(66,44),(71,41),(78,45),(83,50),(77,60),
             (74,67),(74,72),(79,80),(85+sway,91),(87+sway,hem-4),
             (80+sway,hem),(70+sway,hem-1),(61+sway,hem+1),(50+sway,hem),
             (40+sway,hem-3),(43+sway,88),(47,77),(51,70),(49,60),(42,53),(45,47)],10,1,2)
        pol([(46,48),(53,44),(60,44),(66,47),(72,43),(78,46),(80,51),
             (74,57),(51,57),(47,55),(45,54)],14,12,1)
        pol([(50,46),(56,44),(65,48),(62,54),(54,51)],15)
        pol([(76,46),(71,44),(65,48),(69,54),(76,51)],15)
        pol([(49,49),(54,49),(57,55),(68,55),(73,49),(77,49),(74,61),
             (74,68),(51,67),(51,60)],10,9,1)
        line([(52,68),(61,70),(73,68)],9,2)
        line([(51,71),(60,72),(74,71)],11,2)
        for x,end in ((53,47+sway),(58,55+sway),(67,75+sway),(72,82+sway)):
            line([(x,75),((x+end)//2,87),(end,hem-2)],9,2)
            line([(x+2,76),(end+2,hem-3)],11,2)
        line([(45+sway,hem-3),(55+sway,hem-2),(66+sway,hem-3),
              (79+sway,hem-2)],11,1)
    else:
        f=2 if female else 0
        pol([(51+f,42),(58,44),(66,44),(71,41),(79-f,46),(84-f,49),(80-f,56),
             (75-f,63),(77-f,72),(79,83-f),(68,84-f),(63,80-f),(59,85-f),(46,83-f),
             (44+f,78-f),(47+f,67),(47+f,61),(44+f,55),(42+f,50)],10,1,2)
        pol([(49+f,46),(55,44),(58,48),(55,54),(49,60),(51,66),(47,75),(48,80),(53,81),
             (59,74),(59,63),(62,54),(62,50),(58,46)],11)
        pol([(74,45),(79-f,48),(80-f,53),(75,60),(75,68),(77,78),(76,81),(69,81),
             (64,76),(67,69),(68,62),(69,56)],9)
        line([(53,47),(59,45),(65,46),(72,43)],15,1)
        line([(64,46),(62,52),(63,61),(62,70),(62,78)],9,2)
        for y in (54,63,72):
            line([(60,y),(62,y-1),(69,y-1),(71,y)],9,3)
            line([(60,y-1),(62,y-2),(68,y-2),(70,y-1)],15,1)
            point([(61,y),(69,y)],15)
        line([(47,72),(56,74),(64,74),(76,72)],12,4)
        line([(49,73),(58,75),(72,74)],13,1)
        line([(57,76),(55,81),(53,84)],9,2)
        line([(66,76),(68,80),(70,83)],9,2)
        line([(50,79),(57,81)],11,2)
        line([(67,78),(74,79)],11,1)
    arm((77 if not female else 73,48 if not female else 49),b,False)

    drawing_head=True
    # Short three-link braid and band are at the nape, not a long ponytail.
    if not akane:
        by=-1 if act in ('step','up') else 1 if act=='backstep' else 0
        braid=([(74,31),(79,33+by),(84,33+by),(88,31+by)] if female else
               [(47,29),(43,32+by),(38,33+by),(33,33+by)])
        line(braid,1,10)
        for x,y in braid[1:]:
            oval((x-3,y-3,x+3,y+3),3,2)
            line([(x-2,y-1),(x+1,y-2)],4)
        ex,ey=braid[-1]
        line([(ex-1,ey-2),(ex+1,ey+2)],11,2)
        pol(([(ex,ey-2),(ex+4,ey-5),(ex+5,ey-2),(ex+2,ey+2)] if female else
            [(ex-1,ey-2),(ex-6,ey-2),(ex-7,ey+1),(ex-3,ey+3),(ex,ey+1)]),2,1)

    # Face, cheeks and outline deliberately differ between both forms and Akane.
    if female:
        face=[(48,22),(55,17),(68,18),(75,22),(76,29),(81,34),(77,35),(75,41),
              (71,44),(64,45),(57,43),(50,38),(46,33)]
        lit=[(54,24),(62,21),(73,23),(73,29),(77,33),(74,37),(72,40),(68,43),
             (60,42),(56,39),(53,34)]
    elif akane:
        face=[(45,23),(49,18),(61,15),(72,17),(77,23),(78,29),(82,33),(77,36),
              (76,40),(73,43),(66,45),(57,43),(51,40),(45,33)]
        lit=[(50,22),(59,19),(73,20),(75,27),(78,32),(75,37),(71,41),
             (66,43),(57,41),(53,37),(50,30)]
    else:
        face=[(46,22),(52,16),(62,14),(72,16),(77,22),(79,27),(84,31),(80,34),
              (79,40),(75,43),(69,45),(59,43),(53,41),(46,34)]
        lit=[(52,21),(61,18),(74,18),(76,24),(79,29),(81,31),(77,36),(76,40),
             (69,43),(61,41),(54,37),(52,30)]
    pol(face,7,1,2)
    pol(lit,8)
    pol([(47,27),(50,26),(53,29),(52,34),(54,36),(50,38),(46,35),(44,31)],7,1)
    line([(46,31),(49,29),(50,32),(48,33)],6)
    line([(53,38),(58,41),(64,42),(68,43)],6,2)

    # Unique silhouette: forward black spikes (Ranma), red swept crest (girl),
    # and soft navy bangs with face-framing strands (Akane in both outfits).
    if akane:
        hair=[(41,28),(42,19),(44,15),(48,11),(54,8),(63,7),(70,8),(76,10),(80,14),
              (83,18),(83,24),(80,30),(77,26),(74,23),(70,23),(68,20),(65,25),
              (60,25),(59,22),(55,29),(51,31),(49,28),(47,35),(50,40),(54,43),
              (50,53),(46,55),(43,49),(41,36)]
        pol(hair,2,1,2)
        pol([(43,25),(45,17),(51,12),(57,10),(65,9),(72,10),(78,13),(81,18),
             (80,21),(74,19),(70,18),(64,16),(57,18),(52,22),(48,28),(45,31)],3)
        line([(46,20),(50,15),(56,12),(63,11),(70,12),(76,14),(79,18)],4,2)
        line([(43,34),(45,43),(48,51)],3,2)
        pol([(53,18),(58,16),(61,16),(58,20),(54,22)],4)
        pol([(68,16),(74,17),(77,20),(73,19)],4)
    elif female:
        hair=[(43,27),(42,20),(44,17),(46,15),(44,14),(52,12),(54,9),(60,8),(65,7),
              (73,8),(79,10),(84,15),(82,19),(86,21),(82,23),(78,22),(75,20),(74,24),
              (71,25),(69,21),(67,26),(64,25),(62,22),(58,27),(54,27),(52,32),(48,32),(47,36),(43,33)]
        pol(hair,3,1,2)
        pol([(44,24),(46,19),(51,17),(55,12),(61,10),(68,9),(76,11),(81,14),
             (78,16),(73,15),(67,15),(61,16),(58,19),(54,23),(50,28),(47,30)],4)
        pol([(47,31),(52,30),(54,25),(60,21),(63,25),(67,24),(69,20),(71,24),
             (75,23),(78,20),(82,22),(79,19),(75,18),(70,17),(66,19),(61,18),(56,20),(51,24)],2)
        line([(50,18),(55,14),(62,11),(69,11),(75,13)],15,1)
        line([(46,27),(49,23),(52,21)],5,1)
        line([(54,26),(53,31),(51,33)],4,1)
    else:
        hair=[(42,27),(43,20),(44,16),(48,12),(46,8),(53,10),(57,9),(62,5),(67,7),
              (72,6),(78,7),(83,5),(81,10),(86,11),(88,15),(84,16),(86,19),(82,23),
              (78,21),(74,19),(74,24),(69,22),(68,20),(64,24),(63,20),(59,26),(55,25),
              (53,32),(49,32),(46,34),(43,31)]
        pol(hair,2,1,2)
        pol([(45,24),(48,17),(53,14),(57,13),(64,9),(70,10),(78,9),(82,12),
             (85,14),(81,15),(77,14),(73,15),(68,13),(62,16),(58,18),(54,21),(50,27),(47,30)],3)
        line([(49,17),(55,14),(60,13),(66,11),(72,12),(78,11),(82,13)],4,2)
        line([(46,23),(45,27),(47,30)],4,1)

    # Expressions readable without using face-width square blocks.
    ey = 29 if not female else 30
    if akane: ey=28
    near=61 if female else 60 if akane else 62
    far=75 if female else 74 if akane else 77
    if act == 'look':
        near -= 1
        far -= 1
    if act in ('blink','smile'):
        line([(near-3,ey+1),(near,ey-1 if act=='smile' else ey+1),(near+4,ey+1)],1,2)
        line([(far-1,ey),(far+1,ey-1 if act=='smile' else ey),(far+3,ey+1)],1,1)
    else:
        pol([(near-4,ey),(near-2,ey-3),(near+2,ey-4),(near+5,ey-1),(near+4,ey+4),
             (near+1,ey+6),(near-2,ey+4)],15,1,1)
        pol([(far-2,ey-1),(far,ey-3),(far+2,ey-2),(far+2,ey+3),(far,ey+4),
             (far-2,ey+3)],15,1,1)
        iris=3 if not female else 5
        p=1 if act != 'look' else 0
        oval((near-1+p,ey-2,near+3+p,ey+4),iris,1)
        line([(near+1+p,ey),(near+1+p,ey+3)],1,2)
        point([(near+p,ey-2),(near+2+p,ey+2)],15)
        line([(far,ey-1),(far,ey+2)],iris,2)
        point([(far,ey-1)],15)
        if female or akane:
            line([(near+3,ey-4),(near+5,ey-5)],1)
            line([(near+4,ey-3),(near+6,ey-3)],1)
        elif act not in ('startle','up'):
            line([(near-3,ey-2),(near+4,ey-4)],1,2)
        if act in ('startle','up'):
            line([(near-3,ey-7),(near+2,ey-7)],2)
        elif not akane:
            line([(near-2,ey-6),(near+3,ey-7)],2,1)
        else:
            line([(near-3,ey-6),(near+2,ey-6)],2,1)
    point([(77,ey+4 if not akane else ey+5)],6)
    if act in ('blush','startle'):
        line([(55,ey+8),(59,ey+6)],6,2)
        line([(61,ey+8),(64,ey+6)],6,1)
    if act in ('up','jump','startle'):
        pol([(69,38),(73,37),(75,39),(74,42),(70,41)],5,1)
        point([(72,38)],15)
    elif act=='smile':
        line([(67,39),(70,41),(73,39)],5,2)
        line([(69,39),(72,39)],15)
    else:
        line([(69,39),(73,38)],5,1)
        if not (akane or female):
            point([(74,37)],5)

    # Respect 2px padding with transparency, including action gestures.
    pic.info['transparency']=0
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

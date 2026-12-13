"""Luffy Gear 2–4 skits, shared by Android, Windows and Flutter.

120 ms beats; same avatar before and after each separate transformation.
See luffy_gear23_art.py for the stay-planted pose and one-arm fist art.
"""
from math import pi, sin

GEAR234_SLOTS = (9,10,11)
BASE = (0,0,64)
# Preserve the old seven scenes and give each new form a turn.
AMBIENT_ORDER = (3,0,7,4,1,8,5,2,9,6)


def row(x, frame, y, w, h, props=()):
    assert 0<=x<=192-w and 0<=y<=96-h
    return (x,frame,0,y,w,h,*(n for p in props
        if 0<=p[0]<=192-p[2] and 0<=p[1]<=96-p[3] for n in p))


def gear234_stage(scene):
    rows = [BASE,BASE,(0,1,64)]
    if scene == 7:
        # Start planted. Color visibly warms and the steam builds for 3.12 s.
        for t in range(26):
            steam = []
            for j in range(2+t//5):
                age=(t*2+j*8)%19
                xx=39+(-1 if j%2 else 1)*(15+j)+round(3*sin(age*.42))
                yy=52-age+(j%3)*3
                if t>=2:
                    steam.append((xx,yy,2+age//5,2,0xFDF4EE if age<9 else 0xB9CCDC))
            rows.append(row(0,min(9,t//2),10,84,86,steam))
        for t,x in enumerate((0,5,17,31,47,63,79,94,104,108)):
            pose=min(17,10+t)
            trail=[(x+10-j*7,53+j*5,12,2,0xDAEAF1) for j in range(3)] if 1<=t<=8 else []
            rows.append(row(x,pose,10,84,86,trail))
        rows.extend(row(108,i,10,84,86) for i in (18,18,19,19,20,20,21,21))
        rows += [(96,12,64),(80,13,64),(56,12,64),(32,13,64),(10,12,64)]
    elif scene == 8:
        rows.extend((0,4,64) for _ in range(3))
        for i in range(17):
            props=[(83+j*4,50-j*6,2,10,0xF4C68B) for j in range(2)] if 8<=i<=12 else []
            beat=row(0,i,0,96,96,props)
            rows.extend([beat]*(4 if i==10 else 1))
        rows.extend([row(0,17,0,96,96), row(0,18,0,96,96)])
    elif scene == 9:
        rows.extend(row(0,i,14,82,82) for i in (0,1,2,3,4,5))
        for left,right,peak,period in ((0,23,7,7),(23,52,13,9),(52,93,22,11)):
            for t in range(period):
                u=t/(period-1)
                x=round(left+(right-left)*u)
                y=round(22-peak*sin(pi*u))
                frames=(13,14,16,6,7,9,10,12,13)
                pose=frames[round(u*8)]
                dust=[(x+22,92,6,2,0xE2CAA6),(x+50,93,5,2,0xF5D6A9)] if t==period-1 else []
                rows.append(row(x,pose,y,82,74,dust))
        rows.extend(row(93,i,14,82,82) for i in (17,18,19,20,21))
        rows += [(86,12,64),(70,13,64),(52,12,64),(34,13,64),(12,12,64)]
    else:
        raise ValueError(f'No Gear 2–4 stage for {scene}')
    return [*rows,BASE,BASE]

"""Approved four Gear 5 skits, one keyframe every 120 ms.

A standard Luffy row uses (x, frame, crop, ...props). A transformed row
uses (x, frame, 0, y, width, height, ...props). Props are x/y/w/h/RGB.
"""
from math import sin, pi

GEAR5_SLOT = 8
STAGE_BEATS = 28
AMBIENT_ORDER = (3, 0, 4, 1, 5, 2, 6)
BASE = (0, 0, 64)


def ease(u):
    u = min(1., max(0., u))
    return u*u*(3-2*u)


def gear5_stage(scene):
    rows = []
    for beat in range(STAGE_BEATS):
        if beat < 3 or beat >= 25:
            rows.append(BASE if beat not in (2,25) else (0, 1, 64))
            continue
        t = beat - 3
        props = []
        def rect(x, y, w, h, color):
            x, y = round(x), round(y)
            if 0 <= x and x+w <= 192 and 0 <= y and y+h <= 96:
                props.extend((x,y,w,h,color))
        x, y, w, h, pose = 11, 25, 68, 70, 0
        if scene == 3:
            # He takes off, stays airborne while laughing, then lands.
            u = t/21
            x = round(11 + 103 * sin(pi*u)**1.11)
            y = 33 - round(30 * sin(pi*u)**.73) + round(2*sin(t*.8))
            w, h = 70, 64
            pose = (10, 11, 12, 13, 14, 15, 16, 15)[(t//2)%8] if 3<=t<=18 else (0 if t<3 else 21)
            if 2 <= t <= 19:
                # Two detached wisps behind him. Nothing wraps around him.
                for k, (dx, dy) in enumerate(((11,22),(1,30),(10,32))):
                    rect(x+dx-5,y+dy+round(2*sin(t*.45+k)),7-k,3,0xCCDDEA)
                    rect(x+dx-2,y+dy-1,4,2,0xEDF7FF)
        elif scene == 4:
            # Three visible chest beats, then shoulders shake with laughter.
            pulse = next((t-b for b in (3,8,14) if 0<=t-b<=2),None)
            pose = 7 if t<3 else (17,18,19)[t%3] if t<14 else (17,18,19,21)[t%4]
            if pulse is not None:
                w, h, y = 74-2*pulse, 68, 26
                for d in (-1,1):
                    for j in range(3):
                        xmark=48+d*(24+3*pulse+j)
                        rect(xmark,54+5*j,3,2,0xFFBB94 if j%2 else 0xD2677B)
        elif scene == 5:
            # Wind flattens Luffy himself; it doesn't turn the floor to rubber.
            flat=ease((t-4)/6)*(1-ease((t-15)/5))
            w=round(68-58*flat)
            h=70+round(5*flat)
            y=94-h
            x=round(11+(68-w)*.5+24*ease((t-5)/10))
            pose=3 if t<6 else 7 if t<10 else 14 if t<15 else 2 if t<18 else 16
            if 3<=t<=16:
                for j in range(4):
                    xx=(9+8*t+j*27)%146
                    rect(xx,41+j*9,8,1,0xA6C8DE)
            if 17<=t<=19:
                rect(x+50,43,9,2,0xFFF0A6)
                rect(x+53,40,2,8,0xFFF0A6)
        elif scene == 6:
            # Feet spin in place; one overlong stride finally moves him.
            x=11+round(95*ease((t-15)/5))
            pose=(0,1,6,9)[t%4] if 4<=t<16 else 14 if t<4 or t>=20 else (3,4,6,19)[t%4]
            if 4<=t<=15:
                for j in range(5):
                    a=t*.95+j*2*pi/5
                    rect(x+33+round(16*sin(a)),84+round(4*sin(a+pi/2)),5,2,0xF5D49D)
                for j in range(3):
                    rect(max(0,x+1-j*4),91-j,5,1,0xACCDD4)
            elif 16<=t<=19:
                for j in range(3):
                    rect(x-6-j*8,85-j*2,9,2,0xFFE0AE)
        else:
            raise ValueError(f"Unknown Gear 5 skit: {scene}")
        rows.append((x,pose,0,max(0,min(y,96-h)),w,h,*props))
    return rows

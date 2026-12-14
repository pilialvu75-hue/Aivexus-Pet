"""One original stage-only guest and shared 120-ms ramen choreography."""
from pathlib import Path

SHAMPOO_SLOT = 16
PALETTE=[tuple(bytes.fromhex(c)) for c in (
 '000000','252039','49395d','744b92','b06ca5','b97c68','efad8e','ffdbb0',
 'f8eed5','8b3c58','bc4e73','ed8393','2a5561','508e8c','aac9bd','e0b565')]

def sprites():
    from PIL import Image,ImageDraw
    results=[]
    for i in range(22):
        im=Image.new('RGBA',(64,64))
        d=ImageDraw.Draw(im)
        def c(i): return (*PALETTE[i],255)
        def pol(points,k): d.polygon(points,fill=c(k),outline=c(1),width=1)
        def line(points,k,w=1): d.line(points,fill=c(k),width=w)
        def ellipse(box,k): d.ellipse(box,fill=c(k),outline=c(1),width=1)
        riding = i < 10
        brake = i in (6,7)
        lean = -2 if brake else (0 if riding else 2)
        bob = (i%2 if riding else 0)
        x,y=31+lean,16+bob
        if riding:
            for wheel in (20,43):
                d.ellipse((wheel-7,47,wheel+7,61),outline=c(1),width=3)
                d.ellipse((wheel-5,49,wheel+5,59),outline=c(14),width=1)
                for sx,sy in (((-4,0),(0,4),(4,0),(0,-4)) if i%2 else ((-3,-3),(3,3),(3,-3),(-3,3))):
                    line([(wheel,54),(wheel+sx,54+sy)],13)
            line([(20,54),(27,44),(33,54),(42,54),(36,43),(27,44),(33,54)],1,4)
            line([(20,54),(27,44),(33,54),(42,54),(36,43),(27,44),(33,54)],13,2)
            line([(22,53),(20,39),(17,38)],14,2)
            line([(32,43),(38,43)],1,3)
        else:
            line([(x-2,41),(x-4,57)],1,8)
            line([(x+3,41),(x+6,57)],1,8)
            line([(x-2,41),(x-4,56)],12,4)
            line([(x+3,41),(x+6,56)],12,4)
        # Back hair, twin purple buns and ribbons, all hand-drawn.
        pol([(x-5,y-2),(x+7,y-5),(x+10,y+6),(x+11,y+17),
             (x+16,y+25),(x+10,y+25),(x+6,y+20),(x+2,y+24),(x+2,y+12)],3)
        line([(x+7,y+6),(x+8,y+18),(x+12,y+23)],4)
        ellipse((x+4,y-10,x+12,y-2),3);ellipse((x-8,y-10,x,y-2),3)
        line([(x+9,y-4),(x+12,y-1)],15,2);line([(x-7,y-3),(x-3,y-3)],15,2)
        pol([(x-6,y+10),(x+6,y+10),(x+8,y+15),(x+5,y+22),(x+9,y+29),
             (x-6,y+29),(x-8,y+24),(x-5,y+17),(x-9,y+13)],10)
        line([(x-4,y+12),(x+2,y+14),(x+4,y+19)],15,2)
        line([(x-4,y+23),(x+5,y+23)],9,2)
        pol([(x-5,y+26),(x+5,y+24),(x+8,y+28),(x+3,y+30),(x-8,y+30)],11)
        if riding:
            pedal=1 if i%2 else -1
            line([(x, y+28),(x-4,y+33),(31+pedal*4,52)],1,6)
            line([(x, y+28),(x-4,y+33),(31+pedal*4,52)],12,3)
        hand=(17,37) if riding else (x-14, y+19-(i%3)*2)
        line([(x-5,y+13),(x-8,y+18),hand],1,6)
        line([(x-5,y+13),(x-8,y+18),hand],7,3)
        ellipse((hand[0]-2,hand[1]-2,hand[0]+2,hand[1]+2),7)
        pol([(x-8,y-3),(x+4,y-4),(x+9,y+1),(x+6,y+7),(x+2,y+11),
             (x-4,y+10),(x-8,y+6),(x-10,y+3)],7)
        pol([(x-9,y+1),(x-9,y-4),(x-5,y-7),(x+1,y-7),(x+6,y-5),
             (x+8,y),(x+5,y+7),(x+2,y+4),(x+2,y-1),(x-2,y+1),(x-4,y-1)],3)
        line([(x-6,y-4),(x-1,y-5),(x+3,y-3)],4,2)
        line([(x-6,y+3),(x-5,y+4)],1,2)
        line([(x-2,y+3),(x-1,y+4)],1,2)
        line([(x-5,y+8),(x-2,y+7 if i%4==0 else y+8)],9)
        results.append(im)
    return results

def track():
    # Columns: Ranma x/pose, Akane x/pose/flip, guest x/pose; then rect props.
    rows=[]
    for t in range(53):
        rx,rf=0,0
        ax,af,flip=48,0,1
        sx,sf=-1,0
        if t<15: sx,sf=150-4*t,t%4
        elif t<19: sx,sf=93-(t-15),6+(t%2)
        elif t<44: sx,sf=90+min(24,max(0,t-24)*4),10+(t%3)
        elif t<50: sx,sf=114+(t-44)*7,t%4
        if 19<=t<=25: af=14
        if 26<=t<33: rx,rf=8,14
        if 31<=t<45: ax,af,flip=54 if t<34 else 62,16 if t<36 else (14 if t%2 else 21),0
        if 42<=t<47: rf=12
        if t>=47: ax,af,flip=48,0,1
        rects=[]
        def rect(x,y,w,h,ink):
            if 0<=x<=192-w and 0<=y<=96-h:
                rects.extend((x,y,w,h,ink))
        if t<15:
            bx,by=sx+23,54
        elif t<19: # braking launches the bowl, short clean arc
            bx,by=116-(t-15)*6,53-(t-15)*(6-(t-15))
            for q in range(3): rect(144+q*4,85+q,3,1,0xA9BFC8)
        elif t<31:
            bx,by=94,48
        elif t<45:
            bx,by=(110 if t<35 else 119), (50 if t<36 else 40-(t%2)*2)
        else: bx,by=-10,0
        if bx>=0:
            rect(bx,by,14,2,0xF5E0BF)
            rect(bx+1,by+2,12,4,0xB53F53)
            rect(bx+3,by+6,8,2,0x632D48)
            if t<42:
                rect(bx+3,by-1,8,1,0xF1C461)
                rect(bx+2+t%3,by-4,1,2,0xF5EBD8)
                rect(bx+8+t%2,by-6,1,3,0xF5EBD8)
        if 25<=t<=32: # only Ranma gets chopsticks, never the bowl
            for j in range(7):
                rect(79+j,54-j//2,2,1,0xE2B980)
                rect(81+j,57-j//2,2,1,0xB78755)
        if 36<=t<=43:
            rect(bx+4,by-7,1,6,0xF1C461)
            if t%2: rect(bx+7,by-10,1,9,0xF1C461)
        rows.append((rx,rf,ax,af,flip,sx,sf,*rects))
    return rows

if __name__=='__main__':
    from luffy_gear23_art import pack
    pack(Path(__file__).parent,'shampooCameo',sprites(),PALETTE)

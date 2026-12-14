"""Original silent 120-ms Genma and Happosai stage choreography.

Header is (Ranma x, y, pose; Akane x, y, pose; guest x, y, pose,
face-left bool). An x of -1 hides only the guest. The rest are stage
rectangles (x,y,w,h,RGB), drawn over the actors. No roster or audio entries.
"""
ORDER = (0, 1, 2, 3)  # bucket, Shampoo, Genma, Happosai


def genma_track():
    out = []
    for t in range(54):
        rx, ry, rp = 0, 0, 0
        ax, ay, ap = 96, 0, 0
        gx, gy, gp, flip = -1, 0, 0, 1
        props = []
        def rect(x,y,w,h,c): props.extend((x,y,w,h,c))
        if 3<=t<11:
            rx = min(19, (t-2)*3)
            rp = 3 + t % 4
        if 4<=t<16:
            gx = 96-min(38,(t-3)*4)
            gp = t % 3
        if 11<=t<17:
            rx=19; rp=19; ax=93; ap=19
        if 16<=t<42:
            gx=58-min(10,(t-15)*3); gy=min(7,(t-15)*2)
            gp= 3+(t%2) if t<34 else 6
        if 17<=t<38:
            rx=19; ry=min(6,(t-17)*2)
            rp=7 if t<22 else 1 if t<34 else 18
            ax=93; ap=16 if t<24 else 21
        if 22<=t<33:
            q=(t-22)//3
            # A quiet, rising Z; no audio or speech.
            x=106+q*7; y=37-q*5
            rect(x,y,7,2,0xF5D99B)
            rect(x+3,y+2,2,2,0xF5D99B)
            rect(x+1,y+4,2,2,0xF5D99B)
            rect(x,y+6,7,2,0xF5D99B)
        if 32<=t<42:
            # Genma raises a real wooden sign: 'ZZZ' in tiny bitmap glyphs.
            rect(94,57,3,14,0x815134)
            rect(82,40,32,19,0x5C3C39)
            rect(84,42,28,15,0xF7DFAD)
            for x in (88,97,106):
                rect(x,46,5,1,0x34304A)
                rect(x+3,47,1,1,0x34304A)
                rect(x+2,48,1,1,0x34304A)
                rect(x+1,49,1,1,0x34304A)
                rect(x,50,5,1,0x34304A)
        if 38<=t<46:
            rx=max(0,19-(t-38)*4); rp=3+t%4 if rx else 21
            ax=min(96,93+(t-38)); ap=21
        if 42<=t<53:
            gx = min(96,48+(t-42)*6)
            gp=t%3
        out.append((rx,ry,rp,ax,ay,ap,gx,gy,gp,flip,*props))
    return out


def happosai_track():
    out=[]
    for t in range(59):
        rx,ry,rp=0,0,0
        ax,ay,ap=96,0,0
        gx,gy,gp,flip=-1,0,0,0
        props=[]
        def rect(x,y,w,h,c): props.extend((x,y,w,h,c))
        if 4<=t<15:
            gx=96-min(48,(t-3)*5)
            gp=t%3
        if 8<=t<37:
            rx=min(20,(t-8)*4); rp=3+t%4 if t<14 else 19
            ax=max(80,96-(t-8)*3); ap=3+t%4 if t<14 else 19
        if 15<=t<22:
            gx=48; gp=3 if t<18 else 4
            rp=18 if t>=18 else 19; ap=18 if t>=18 else 19
        if 17<=t<31:
            # Escaping sock(s) lure the pair toward the empty sack.
            for j in range(2):
                progress=max(0,t-17-j*3)
                x=105+progress*2+j*4
                y=min(82,50-progress*2+progress*progress//4+j*4)
                rect(x,y,6,9,0xC6D9EE if j==0 else 0xD6B2D2)
                rect(x+1,y,4,2,0xF9F1DF)
                rect(x+3,y+6,6,3,0xC6D9EE if j==0 else 0xD6B2D2)
            if t>=22:
                rp=14; ap=14
        if 22<=t<36:
            # The empty sack slumps. It is not a transform effect.
            rect(103,77,16,10,0x4B3B64)
            rect(106,78,11,6,0x735085)
            rect(115,75,7,3,0xB49D6E)
        if 22<=t<29:
            # A single brief trail while he is already offstage.
            q=t-22; x=100+q*5
            rect(x,61-q,8,2,0xD5C5DD)
        if 35<=t<51:
            gx=22; gy=5; gp=5+(t//2)%3
            rx=26; rp=18 if t<41 else 21
            ax=89; ap=18 if t<41 else 21
            # Steaming tea and saucer. Cup moves toward his hand as he sips.
            x=94 if t<42 or t>=47 else 87
            y=76 if t<42 or t>=47 else 68
            rect(x-3,y+8,15,2,0xCADCE4)
            rect(x+8,y+1,4,5,0xEAE6D6)
            rect(x,y,9,8,0xF9EDD5)
            rect(x+1,y+1,7,2,0xAB7756)
            rect(x+1+(t%2),y-6,2,3,0xE8DADB)
            rect(x+5,y-10,2,3,0xE8DADB)
        if 51<=t<58:
            gx=max(0,22-(t-51)*5); gp=t%3; flip=1
            rx=max(0,26-(t-51)*5); rp=3+t%4 if rx else 0
            ax=min(96,89+(t-51)*2); ap=3+t%4 if ax<96 else 0
        out.append((rx,ry,rp,ax,ay,ap,gx,gy,gp,flip,*props))
    return out

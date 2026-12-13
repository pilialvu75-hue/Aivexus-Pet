"""One original Ranma/Akane overlay skit at 120 ms per row.

Ranma enters from the left. Akane reaches for a bucket, it tips, and one
splash transforms him. She passes a steaming kettle to restore him;
they exchange embarrassed smiles and return to normal movement.
"""
RANMA_SLOT, AKANE_SLOT, RANMA_GIRL_SLOT = 12,13,14


def ranma_akane_track():
    track=[]
    for t in range(46):
        rx = min(t,7)*2 if t<34 else max(0,14-(t-34)*2)
        ax = 96-min(t,7)*2 if t<34 else min(96,82+(t-34)*2)
        ranma = 3+t%4 if 1<=t<=7 or 35<=t<=40 else 0
        akane = 3+(t+2)%4 if 1<=t<=7 or 35<=t<=40 else 0
        slot = RANMA_GIRL_SLOT if 14<=t<=26 else RANMA_SLOT
        dy = 0
        props = []
        def rect(x,y,w,h,color):
            if 0<=x<=192-w and 0<=y<=96-h:
                props.extend((x,y,w,h,color))
        if 8<=t<=12:
            akane = 14
            # The bucket rises, then tips as a short cold arc moves left.
            x=112-(t-8)*4
            y=76-(t-8)*8
            rect(x,y,15,12,0x24374E)
            rect(x+2,y+2,11,8,0x789BA8)
            rect(x-1,y-2,17,3,0xB6DCE5)
            if t>=10:
                ranma=19
        if 11<=t<=16:
            for j in range(7):
                dt=t-11
                x=96-j*4-dt*3
                y=38+(j-2)*(j-2)//3+(dt-1)*(dt-1)
                rect(x,y,4-(j%2),2+(j%3),0x6CBEE5 if j%2 else 0xC5F5FF)
        if 13<=t<=16:
            ranma=18 if t%2 else 17
            akane=18
            dy=-2 if t%2 else -4
        if 17<=t<=24:
            ranma=12 if t<20 else 19
            akane=16 if t<22 else 20
        if 22<=t<=29:
            k=106-min(21,(t-22)*4)
            rect(k+10,65,6,6,0x5E4131)
            rect(k,65,12,10,0x66514B)
            rect(k+2,66,8,5,0xD5A16B)
            for n in range(3):
                rect(k+3+n*3+(t+n)%2,59-n*5,3,2,0xE2DFD7)
            if t>=25:
                ranma=14 if t<=26 else 15
        if 30<=t<=34:
            ranma=21 if t>=32 else 15
            akane=21 if t>=32 else 15
        track.append((rx,dy,ranma,slot,ax,0,akane,*props))
    return track

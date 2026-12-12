"""Original 192×96 pixel-stage choreography based on Zoro's anime silhouette.

Source references for the dark bandana and three-sword silhouette, not tracing or footage:
https://one-piece.com/news/o20150511_2283/index.html
https://one-piece.com/character/zoro/index.html
"""
from math import cos, sin, pi


def zoro_tree_track():
    # Header: actor x, actor y, sprite frame, number of background commands.
    # Drawing commands are (x1,y1,x2,y2,stroke width, RGB); same points mean a solid circle.
    out = []
    for beat in range(40):
        bg, fg = [], []
        def line(group, xy, xy2, width, color):
            offset=-12 if group is bg else 0
            group.extend((xy[0]+offset,xy[1],xy2[0]+offset,xy2[1],width,color))

        def tree_line(p, q, width, color, angle, pivot):
            cx,cy = pivot
            def turn(point):
                x,y = point[0]-cx,point[1]-cy
                return round(cx+x*cos(angle)-y*sin(angle)),round(cy+x*sin(angle)+y*cos(angle))
            line(bg,turn(p),turn(q),width,color)

        x, y = 0,0
        frame = 0
        if 21 <= beat < 25:
            x = (18,44,66,68)[beat-21]
            y = (-3,-6,-2,0)[beat-21]
            frame = (3,9,10,6)[beat-21]
        elif 25 <= beat <= 33:
            x,frame = 68,2
        elif 34 <= beat <= 38:
            x = (59,49,35,22,9)[beat-34]
            frame = (4,5,6,7,8)[beat-34]

        if 1 <= beat <= 36:
            trunk, bark, light = 0x4F2E23,0x885134,0xBF8150
            hinge=(137,75)
            line(bg,hinge,(137,90),15,trunk)
            line(bg,(139,77),(139,88),6,bark)
            line(bg,(132,90),(143,90),4,0x714527)
            # Pause after the slash, then let the top rotate away from the stump.
            fall = 0 if beat < 25 else min(pi*.49, (max(0,beat-25)/8)**1.4*pi/2)
            if beat>=23:
                line(bg,(132,75),(142,75),4,light)
            for a,b,w,c in (
                ((137,75),(137,30),15,trunk),
                ((139,73),(139,29),6,bark),
                ((137,40),(124,27),7,bark),
                ((137,37),(150,25),7,bark),
                ((117,27),(117,27),29,0x24432C),
                ((135,22),(135,22),35,0x2F6545),
                ((151,27),(151,27),31,0x275335),
                ((125,18),(125,18),20,0x427B49),
                ((141,16),(141,16),21,0x498B4F),
                ((151,28),(151,28),12,0x547F48),
            ):
                tree_line(a,b,w,c,fall,hinge)
            if 29<=beat<=34:
                t=beat-29
                for n,(bx,by) in enumerate(((133,85),(151,87),(160,86),(145,81),(169,90))):
                    cx=bx+(n-2)*t;cy=by-(n%3+1)*t
                    line(bg,(cx,cy),(cx,cy),max(2,7-t),0xCFB08A)
        # Raises both arms and pulls the bandana over the forehead before drawing.
        if 3 <= beat <= 9:
            arm_y={3:40,4:36,5:28,6:22,7:20,8:20,9:25}[beat]
            for side in (-1,1):
                line(fg,(48+side*11,47),(48+side*16,arm_y),5,0x2D201C)
                line(fg,(48+side*15,arm_y),(48+side*10,arm_y-1),3,0xE2B385)
            if 5<=beat<=6:
                line(fg,(38,arm_y-3),(60,arm_y-3),4,0x1C1A24)
        if 7 <= beat <= 33:
            head_y=y+(12 if frame not in (9,10) else 13)
            line(fg,(x+39,head_y+6),(x+57,head_y+6),12,0x1C1A24)
            line(fg,(x+35,head_y+9),(x+60,head_y+9),5,0x1C1A24)
            line(fg,(x+39,head_y+3),(x+57,head_y+3),3,0x343340)
            line(fg,(x+36,head_y+8),(x+27,head_y+13+(beat%2)),2,0x302A39)
            line(fg,(x+35,head_y+7),(x+28,head_y+7),2,0x22232D)

        # The three blades are deliberately readable in silhouette: two low, one by the face.
        if 12 <= beat <= 31:
            if beat < 17:
                draw = (beat-11)/6
                ends = ((28,52-int(20*draw)),(72,54-int(24*draw)),(78,36))
            elif beat < 21:
                ends = ((14,32),(82,22),(84,36))
            elif beat<=24:
                ends = ((79,44),(71,22),(83,34))
            else:
                ends = ((16,59),(77,62),(83,36))
            for n,((hx,hy),(ex,ey)) in enumerate(zip(((38,52),(60,51),(58,36)),ends)):
                if n==2 and beat<15: continue
                scale = min(1.0,(beat-11)/5) if n!=2 else 1.0
                end=(round(x+hx+(ex-hx)*scale),round(y+hy+(ey-hy)*scale))
                start=(x+hx,y+hy)
                line(fg,start,end,3,0x3D4553)
                line(fg,start,(end[0],end[1]-1),1,0xEBF0F7)
                line(fg,(start[0]-2,start[1]),(start[0]+2,start[1]),3,0xFFF0CB if n==2 else 0xCC914B)
        if 21<=beat<=24:
            t=beat-21
            for i,(a,b) in enumerate((((64,57),(153,46)),((78,55),(159,55)),((88,62),(148,56)))):
                line(fg,(a[0]+t*7,a[1]),(b[0]+t*3,b[1]),max(1,3-t),0xA4E8DE if i!=1 else 0xF5FDFD)
        out.append((x,y,frame,len(bg)//6,*bg,*fg))
    return tuple(out)

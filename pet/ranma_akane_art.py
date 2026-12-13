"""Reproducible original 64px pixel art for the Dojo pair."""
from pathlib import Path
from PIL import Image, ImageDraw
from luffy_gear23_art import pack

PALETTE = [tuple(bytes.fromhex(c)) for c in (
    '000000','252039','37354f','555675','ad6455','efad84','ffd7a5','fff1d2',
    '863248','be374b','f56565','8f5d47','243f63','416793','6796ba','dee8ef')]

# Body bounce, two foot offsets, arm gesture; one sequence per selectable sprite.
POSES = (
    (0,0,0,'rest'),(0,0,0,'blink'),(-1,-1,1,'rest'),(-2,3,-3,'step'),
    (0,5,-4,'step'),(-1,-3,3,'step'),(-2,-5,4,'step'),(1,0,0,'crouch'),
    (-3,-4,-1,'up'),(-6,-1,4,'up'),(-5,3,-3,'up'),(1,1,-1,'crouch'),
    (0,0,0,'shrug'),(0,0,0,'point'),(0,-2,2,'reach'),(1,0,0,'blush'),
    (0,2,-1,'hold'),(-2,0,0,'up'),(1,-2,2,'startle'),(0,0,0,'look'),
    (-1,-2,2,'reach'),(0,0,0,'smile'),
)


def sprite(who, i):
    bounce, left, right, action = POSES[i]
    akane, redhair = who in ('akane','akaneGi'),who=='ranmaGirl'
    gi = who == 'akaneGi'
    pic=Image.new('RGBA',(64,64))
    d=ImageDraw.Draw(pic)
    c=lambda k: (*PALETTE[k],255)
    def poly(pts,k): d.polygon(pts,fill=c(k))
    def box(p,k): d.rectangle(p,fill=c(k))
    def line(p,k,w=1): d.line(p,fill=c(k),width=w)

    dx=(1 if action in ('reach','point') else -1 if action=='startle' else 0)
    y=bounce+(3 if action=='crouch' else 0)+(3 if redhair else 0)
    # Feet and legs, with deliberately separate shoes and cuff pixels.
    for sx, shift in ((26,left),(35,right)):
        foot=sx+shift
        shoe_y=58+min(0,bounce+2)-abs(shift)//3
        line([(sx+dx,42+y),(foot,shoe_y-3)],1,7)
        line([(sx+dx,42+y),(foot,shoe_y-4)],15 if gi else 12 if not akane else 5,4)
        if gi: line([(sx+dx+1,44+y),(foot+1,shoe_y-5)],14)
        if akane and not gi: box((foot-2,shoe_y-8,foot+2,shoe_y-2),15)
        poly([(foot-4,shoe_y-4),(foot+2,shoe_y-5),(foot+6,shoe_y-3),(foot+6,shoe_y),(foot-4,shoe_y)],1)
        line([(foot-3,shoe_y-1),(foot+5,shoe_y-1)],3 if not akane else 11)
    # A two-link braid at the nape, the size of an ear in either form.
    # Do not let the tail extend past the collar even in the walk cycle.
    if not akane:
        by=y+(-1 if action=='step' and left>0 else 0)
        line([(25+dx,19+by),(22+dx,21+by),(20+dx,24+by)],1,5)
        line([(24+dx,19+by),(22+dx,21+by),(21+dx,23+by)],8 if redhair else 2,3)
        box((21+dx,20+by,22+dx,21+by),10 if redhair else 3)
        box((18+dx,23+by,21+dx,24+by),7 if redhair else 10)
        poly([(18+dx,25+by),(21+dx,25+by),(18+dx,27+by)],8 if redhair else 1)
    # Torso, red frog-button tunic vs blue uniform and white blouse.
    def shifted(pts): return [(p+dx,q+y) for p,q in pts]
    poly(shifted([(25,27),(36,27),(43,32),(40,43),(42,49),(22,49),(21,34)]),1)
    poly(shifted([(25,29),(35,29),(41,33),(38,41),(40,47),(24,47),(23,34)]),13 if akane else 9)
    poly(shifted([(25,30),(32,30),(30,45),(25,46),(24,36)]),14 if akane else 10)
    if gi:
        poly(shifted([(26,29),(35,29),(40,34),(37,40),(39,47),(24,47),(25,38),(22,34)]),15)
        line(shifted([(28,29),(35,35),(30,40)]),12)
        line(shifted([(34,29),(29,34),(27,38)]),14)
        line(shifted([(24,41),(38,41)]),1,3)
        poly(shifted([(30,42),(35,42),(36,48),(33,46),(31,48)]),2)
    elif akane:
        poly(shifted([(22,41),(40,41),(44,50),(20,50)]),1)
        poly(shifted([(24,42),(38,42),(42,49),(22,49)]),13)
        line(shifted([(26,44),(25,48)]),14);line(shifted([(37,44),(39,48)]),12)
        poly(shifted([(27,29),(33,29),(37,31),(33,38),(30,34),(27,36),(24,32)]),15)
        box((30+dx,34+y,34+dx,36+y),9)
    else:
        line(shifted([(29,30),(31,33),(31,44)]),8)
        for t in (34,38,42): line(shifted([(30,t),(36,t)]),7)
    hands = {'rest':((19,43),(43,40)), 'blink':((19,43),(43,40)),
        'step':((17+right,39),(44+left,39)), 'crouch':((20,42),(44,41)),
        'up':((16,30),(46,24)), 'shrug':((17,36),(46,35)), 'point':((21,41),(52,33)),
        'reach':((20,41),(49,38)), 'blush':((22,40),(43,37)), 'hold':((20,39),(48,39)),
        'startle':((15,31),(47,29)), 'look':((21,42),(45,38)), 'smile':((20,43),(44,40))}
    for shoulder,(hx,hy) in zip((25,38),hands[action]):
        elbow=((shoulder+hx)//2-1,36 if hy>35 else 32)
        line(shifted([(shoulder,33),elbow,(hx,hy)]),1,7)
        line(shifted([(shoulder,33),elbow]),15 if akane else 10,4)
        line(shifted([elbow,(hx,hy)]),15 if gi else 5 if akane else 9,3)
        box((hx+dx-2,hy+y-2,hx+dx+2,hy+y+2),1)
        box((hx+dx-1,hy+y-1,hx+dx+2,hy+y+1),6)
    # Keep eyes readable but reduce the mass of the head, not its height
    # above the floor; using an integral transform retains hard pixel edges.
    def shifted(pts):
        return [(32+round((p-32)*.82)+dx, 7+round((q-4)*.79)+y) for p,q in pts]
    def facebox(x1,y1,x2,y2,k):
        lo,hi=shifted([(x1,y1),(x2,y2)])
        box((*lo,*hi),k)
    # Face, ear, swept fringe and side profile.
    poly(shifted([(22,11),(27,7),(39,8),(45,12),(46,23),(42,28),(35,31),(26,28),(21,22)]),1)
    poly(shifted([(23,15),(35,12),(43,16),(44,23),(41,27),(35,29),(27,27),(23,22)]),5)
    poly(shifted([(28,16),(41,15),(43,21),(40,26),(35,28),(29,26),(27,22)]),6)
    facebox(23,19,26,23,5)
    if akane:
        poly(shifted([(18,17),(19,10),(25,5),(36,4),(43,7),(46,14),(44,20),(39,13),(36,16),(30,15),(27,20),(25,24),(26,28),(21,28),(18,24)]),1)
        poly(shifted([(20,14),(23,9),(30,6),(38,6),(43,10),(42,14),(38,11),(35,14),(29,13),(25,20),(23,24),(21,23)]),12)
        line(shifted([(24,12),(29,9),(37,8),(41,10)]),14,2)
    else:
        poly(shifted([(20,18),(21,11),(23,7),(21,4),(29,6),(34,4),(39,5),(43,4),(43,8),(47,11),(44,17),(40,13),(35,17),(34,13),(29,17),(27,20),(24,17)]),1)
        poly(shifted([(22,15),(24,9),(29,8),(33,6),(41,6),(42,10),(45,11),(43,14),(39,11),(36,15),(35,11),(29,15),(27,17),(25,15)]),9 if redhair else 2)
        line(shifted([(25,11),(30,10),(34,8),(40,8)]),10 if redhair else 3,2)
    if action=='blink' or action=='smile':
        line(shifted([(32,21),(36,21)]),1);line(shifted([(40,21),(43,21)]),1)
    else:
        for xx in (33,41):
            facebox(xx-1,19,xx+2,22,7)
            facebox(xx+1,19,xx+2,22,1)
            line(shifted([(xx-1,18),(xx+2,18)]),1)
    if action in ('blush','startle'): line(shifted([(29,24),(33,24)]),10)
    line(shifted([(38,26),(40,25 if action=='smile' else 26)]),4)
    return pic


if __name__=='__main__':
    root=Path(__file__).parent
    for name in ('ranma','akane','ranmaGirl','akaneGi'):
        pack(root,name,[sprite(name,i) for i in range(len(POSES))],PALETTE)

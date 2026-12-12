"""Authored pixel silhouettes for Chopper's heavy and giant forms (64 × 96)."""
PALETTE = (0,0x231928,0x40252B,0x744932,0xA96E45,0xE9A877,0xFFD59D,
           0xFFEACD,0x8A304B,0xC8546F,0xF47D96,0xFFB7C7,0x172844,
           0x29486B,0x427B9B,0xFFF9E5)


def monster_pixels(heavy=False):
    cell = [0]*(64*96)

    def ellipse(x,y,rx,ry,c):
        for j in range(max(0,y-ry),min(96,y+ry+1)):
            for i in range(max(0,x-rx),min(64,x+rx+1)):
                if (i-x)**2*ry**2+(j-y)**2*rx**2 <= rx**2*ry**2:
                    cell[j*64+i]=c

    def poly(pts,c):
        for y in range(max(0,min(p[1] for p in pts)), min(96,max(p[1] for p in pts)+1)):
            for x in range(max(0,min(p[0] for p in pts)), min(64,max(p[0] for p in pts)+1)):
                inside=False
                for (ax,ay),(bx,by) in zip(pts,pts[1:]+pts[:1]):
                    if (ay>y+.5)!=(by>y+.5) and x+.5<(bx-ax)*(y+.5-ay)/(by-ay)+ax:
                        inside=not inside
                if inside: cell[y*64+x]=c

    def both(pts,c):
        poly(pts,c)
        poly([(64-x,y) for x,y in pts],c)

    # Broad hooves, trousers and a long shaggy torso with emphasized shoulders.
    both([(18,63),(32,64),(30,87),(28,96),(9,96),(8,91),(12,86),(13,72)],1)
    both([(18,66),(29,65),(28,87),(15,89),(15,76)],13)
    both([(18,70),(25,70),(24,85),(16,87)],14)
    both([(20,24),(27,36),(25,57),(15,68),(12,77),(3,77),(0,69),(5,47),(7,32)],1)
    both([(19,28),(24,36),(20,56),(12,65),(8,70),(4,67),(8,44),(11,34)],3)
    both([(17,32),(20,33),(15,48),(10,56),(8,54),(11,40)],4)
    poly([(19,25),(43,25),(52,38),(46,60),(51,66),(42,71),(34,69),(28,73),(13,66),(19,56),(12,40)],1)
    poly([(21,28),(41,28),(49,39),(43,56),(47,64),(40,67),(34,65),(28,69),(18,64),(22,55),(16,40)],3)
    poly([(23,36),(34,34),(44,40),(38,45),(35,52),(36,59),(30,63),(24,54),(26,48),(20,44)],4)
    # Heavy Point has wider muzzle and shorter upright antlers; Monster Point spans the frame.
    if heavy:
        both([(24,18),(14,13),(10,2),(14,0),(18,9),(20,4),(24,4),(24,13),(28,17)],1)
        both([(24,16),(15,12),(12,2),(14,2),(18,12),(21,6),(22,6),(22,14)],4)
    else:
        both([(26,17),(14,15),(4,12),(0,1),(4,0),(8,8),(12,9),(11,0),(15,0),(17,11),(22,12),(20,6),(24,5),(29,15)],1)
        both([(24,15),(14,13),(6,11),(2,2),(4,2),(6,9),(14,11),(13,0),(14,0),(16,12),(24,13),(22,7),(23,7),(27,15)],4)
    ellipse(32,26,17 if heavy else 14,12,1)
    ellipse(32,25,15 if heavy else 12,10,5)
    ellipse(32,28,12 if heavy else 9,7,6)
    ellipse(32,30,6,3,7)
    ellipse(32,30,3,2,12)
    ellipse(26,26,2,2,1);ellipse(38,26,2,2,1)
    ellipse(26,25,1,1,15);ellipse(38,25,1,1,15)
    ellipse(32,15,16,12,1);ellipse(32,15,14,10,9);ellipse(32,13,12,8,10)
    ellipse(32,19,18,4,8);ellipse(32,18,16,2,10)
    for dx in (-3,-2,-1,0,1,2,3):
        ellipse(32+dx,12+dx,1,1,15);ellipse(32+dx,12-dx,1,1,15)
    return "".join(format(v,"x") for v in cell)


# Columns: form (small, heavy, monster), target height in permille. 120 ms per beat.
TRANSFORM_BEATS = (
    (0,0),(0,0),(0,0),(1,125),(1,180),(1,225),(1,275),(1,275),(1,275),
    (2,340),(2,440),(2,560),(2,710),(2,880),(2,1000),(2,1000),(2,1000),
    (2,1000),(2,1000),(2,1000),(2,1000),(2,1000),(2,880),(2,710),
    (2,530),(2,350),(1,270),(1,180),(1,115),(0,0),(0,0),
)

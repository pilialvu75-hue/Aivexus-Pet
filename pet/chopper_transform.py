"""Authored pixel silhouettes for Chopper's heavy and giant forms (64 × 96)."""
PALETTE = (0,0x231928,0x40252B,0x744932,0xA96E45,0xE9A877,0xFFD59D,
           0xFFEACD,0x8A304B,0xC8546F,0xF47D96,0xFFB7C7,0x172844,
           0x29486B,0x427B9B,0xFFF9E5)


def monster_pixels(heavy=False, reindeer=False, pose=0):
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

    def translated(points, dx=0, dy=0):
        return [(x+dx,y+dy) for x,y in points]

    def top_hat(cx, top, crown, cap_height, brim):
        # Pink top hat with a tall, cylindrical crown and white cross.
        poly(translated([(-crown,1),(-crown+2,0),(crown-2,0),(crown,1),
                         (crown,cap_height),(-crown,cap_height)],cx,top),1)
        poly(translated([(-crown+1,2),(crown-1,2),(crown-1,cap_height),
                         (-crown+1,cap_height)],cx,top),9)
        poly(translated([(-crown+2,2),(crown-4,2),(crown-4,cap_height-1),
                         (-crown+2,cap_height-1)],cx,top),10)
        ellipse(cx,top+cap_height,brim,3,1)
        ellipse(cx,top+cap_height-1,brim-1,2,9)
        for dx in range(-2,3):
            ellipse(cx+dx,top+cap_height-5+dx,1,1,15)
            ellipse(cx+dx,top+cap_height-5-dx,1,1,15)

    if reindeer:
        # Distinct tucked / forward / contact stride silhouettes.
        rear_dx, front_dx, lift = ((0,0,0),(-8,8,2),(4,-4,9),(-3,4,0))[pose]
        # Side profile, four separate hooves and clearly branching antlers.
        poly([(16,61),(22,59),(21-rear_dx//2,88-lift),(25-rear_dx//2,96-lift),(17-rear_dx//2,96-lift),(15-rear_dx//2,88-lift)],2)
        poly([(41,60),(47,58),(51-front_dx//2,84),(55-front_dx//2,91),(47-front_dx//2,91),(44-front_dx//2,85)],2)
        ellipse(25,60,21,14,1);ellipse(25,58,19,12,4)
        ellipse(22,57,15,7,5)
        # Burgundy rear covering and a shaggy lighter ruff under the head.
        poly([(5,56),(9,50),(20,48),(19,55),(15,59),(12,68),(5,66)],8)
        poly([(8,57),(11,52),(17,51),(14,58),(11,62),(7,64)],9)
        poly([(34,55),(45,39),(52,38),(53,53),(41,70),(33,73)],1)
        poly([(38,49),(47,42),(51,43),(50,56),(47,57),(47,62),(42,61),
              (41,68),(38,65),(34,69),(33,61),(30,63),(31,55)],4)
        poly([(39,49),(44,46),(46,48),(44,54),(41,53),(40,58),(37,57),(35,62),(35,55)],5)
        poly([(9,62),(15,63),(14+rear_dx,78-lift),(10+rear_dx,87-lift),(8+rear_dx,93-lift),(1+rear_dx,93-lift),(4+rear_dx,88-lift),(7+rear_dx,79-lift)],1)
        poly([(13,66),(13+rear_dx,74-lift),(7+rear_dx,88-lift),(6+rear_dx,91-lift),(4+rear_dx,91-lift),(8+rear_dx,81-lift),(9,67)],4)
        poly([(33,63),(39,64),(35+front_dx,79-lift),(37+front_dx,88-lift),(41+front_dx,95-lift),(30+front_dx,95-lift),(31+front_dx,88-lift),(29+front_dx,78-lift)],1)
        poly([(33,68),(36,68),(33+front_dx,79-lift),(34+front_dx,88-lift),(32+front_dx,89-lift),(31+front_dx,80-lift)],4)
        poly([(10,49),(1,40),(0,44),(4,52),(8,54)],1)
        ellipse(50,41,12,12,1);ellipse(51,40,10,10,5);ellipse(56,44,7,5,6)
        ellipse(61,41,3,3,12);ellipse(50,37,2,2,1);ellipse(51,36,1,1,15)
        poly([(45,34),(37,24),(39,21),(47,29),(47,34)],3)
        poly([(49,30),(38,19),(30,18),(26,8),(29,7),(33,14),(37,15),
              (33,0),(37,0),(41,12),(45,15),(44,5),(48,4),(48,18),
              (54,25),(54,30)],1)
        poly([(48,26),(40,17),(33,16),(29,9),(31,14),(38,15),(35,0),
              (37,1),(40,14),(46,18),(46,6),(47,6),(47,18),(52,26)],4)
        top_hat(48,12,8,17,13)
        return "".join(format(v,"x") for v in cell)

    if heavy:
        # Human Point: upright, longer legs, square shoulders and raised fists.
        both([(20,55),(33,56),(31,72),(26,88),(27,96),(14,96),(12,92),(16,83),(16,69)],1)
        both([(21,59),(29,60),(28,72),(23,84),(17,83),(19,73)],8)
        both([(21,69),(25,69),(22,81),(19,83)],9)
        both([(18,85),(22,85),(22,88),(15,92),(14,90)],5)
        if not pose:
            both([(21,26),(25,35),(18,43),(14,55),(14,67),(6,69),(1,63),(3,50),(8,36)],1)
            both([(20,29),(22,34),(15,44),(12,55),(12,64),(7,66),(4,63),(5,52),(10,39)],5)
            both([(15,41),(17,42),(12,50),(8,56),(8,51)],6)
        poly([(17,26),(45,26),(49,37),(43,49),(41,58),(24,62),(22,54),(15,39)],1)
        poly([(20,30),(43,30),(45,37),(41,45),(38,57),(35,59),(25,58),(24,50),(19,38)],5)
        both([(25,39),(31,39),(31,44),(27,45),(23,43)],6)
        both([(27,48),(31,47),(31,51),(27,52)],6)
        poly([(19,27),(22,21),(43,21),(47,29),(42,29),(44,34),(39,33),(40,37),
              (35,35),(33,41),(28,36),(25,38),(23,34),(20,35),(21,30)],3)
        poly([(23,26),(29,23),(38,24),(41,29),(36,30),(34,35),(30,32),(25,33)],4)
        both([(26,16),(18,12),(15,5),(16,1),(19,1),(20,8),(22,9),(22,5),(25,5),(25,13)],1)
        both([(24,14),(20,10),(17,4),(18,3),(20,8),(24,11)],4)
        ellipse(32,23,11,11,1);ellipse(32,23,9,9,6);ellipse(32,26,6,5,7)
        ellipse(28,24,1,1,1);ellipse(36,24,1,1,1);ellipse(32,26,2,2,12)
        top_hat(32,1,9,16,14)
        # Arms reach for the barrel, push it overhead, then lower it again.
        if pose:
            barrel_y = (0,79,51,13,59)[pose]
            center = 33 if pose==4 else 36
            hand_y = barrel_y + 6
            for hand_x, shoulder_x in ((center-12,22),(center+12,42)):
                elbow_y = (34+hand_y)//2
                poly([(shoulder_x-5,25),(shoulder_x+4,25),
                      (hand_x+7,elbow_y),(hand_x+4,hand_y),(hand_x-4,hand_y),
                      (hand_x-2,elbow_y),(shoulder_x-5,37)],1)
                poly([(shoulder_x-3,27),(shoulder_x+2,27),(hand_x+4,elbow_y),
                      (hand_x+2,hand_y),(hand_x-2,hand_y),(hand_x+1,elbow_y),
                      (shoulder_x-3,34)],5)
                ellipse(hand_x,hand_y,5,4,6)
            poly(translated([(0,-8),(9,-8),(13,-5),(13,6),(10,9),(-10,9),
                             (-13,6),(-13,-5),(-9,-8)],center,barrel_y),1)
            poly(translated([(-10,-5),(10,-5),(11,5),(8,7),(-8,7),(-11,5)],center,barrel_y),4)
            poly(translated([(-11,-4),(11,-4),(11,-1),(-11,-1)],center,barrel_y),12)
            poly(translated([(-11,3),(11,3),(11,6),(-11,6)],center,barrel_y),12)
            poly(translated([(-6,-1),(-4,-1),(-4,3),(-6,3)],center,barrel_y),6)
        return "".join(format(v,"x") for v in cell)

    # Broad hooves, trousers and a long shaggy torso with emphasized shoulders.
    both([(18,63),(32,64),(30,87),(28,96),(9,96),(8,91),(12,86),(13,72)],1)
    both([(18,65),(29,64),(28,84),(15,84),(15,74)],8)
    both([(18,69),(25,69),(24,81),(16,82)],9)
    both([(16,86),(25,86),(24,91),(11,92),(13,89)],5)
    both([(20,24),(27,36),(25,57),(15,68),(12,77),(3,77),(0,69),(5,47),(7,32)],1)
    both([(19,28),(24,36),(19,59),(12,72),(7,78),(4,73),(7,58),(8,44),(11,34)],5)
    both([(17,32),(20,33),(15,52),(10,65),(8,63),(11,43)],6)
    both([(3,68),(7,70),(8,74),(11,73),(13,75),(9,81),(4,82),(1,79)],2)
    poly([(19,23),(43,23),(53,34),(47,61),(44,66),(19,68),(18,61),(11,37)],1)
    poly([(20,28),(42,28),(49,39),(43,61),(42,64),(21,65),(20,59),(16,40)],5)
    # Uneven points make the mantle read as fur, not a sweater.
    poly([(19,22),(43,22),(55,30),(56,55),(50,50),(52,59),(45,54),(45,61),
          (41,56),(36,63),(34,57),(29,61),(27,55),(23,61),(22,54),(16,58),
          (16,52),(9,57),(9,49),(4,56),(7,31)],3)
    for trail in ([(13,31),(15,30),(11,50),(9,52)],[(20,28),(22,28),(17,54),(15,55)],
                  [(26,28),(28,29),(24,56),(22,56)],[(34,29),(36,28),(34,54),(32,56)],
                  [(42,30),(44,30),(43,55),(41,54)],[(48,33),(50,34),(52,46),(50,48)]):
        poly(trail,4)
    poly([(11,31),(15,29),(15,33),(11,38)],5)
    if pose==1:
        # Raise one foot. Remove the old sole and redraw it off the ground.
        for yy in range(83,96):
            for xx in range(0,30):
                cell[yy*64+xx]=0
        poly([(16,74),(28,73),(27,81),(22,87),(9,87),(9,84),(14,81)],1)
        poly([(18,75),(25,75),(23,81),(16,83),(15,81)],8)
    elif pose in (2,3):
        # A low dust burst makes the landing visible even at the screen edges.
        for xx,yy in ((4,90),(2,84),(31,90),(60,89),(58,83)):
            if pose==2: ellipse(xx,yy,4,3,6)
            else: ellipse(xx,yy-3,2,2,5)
    # Monster Point’s antlers and hooves meet the top and bottom pixel rows.
    both([(26,17),(14,15),(4,12),(0,1),(4,0),(8,8),(12,9),(11,0),(15,0),(17,11),(22,12),(20,6),(24,5),(29,15)],1)
    both([(24,15),(14,13),(6,11),(2,2),(4,2),(6,9),(14,11),(13,0),(14,0),(16,12),(24,13),(22,7),(23,7),(27,15)],4)
    ellipse(32,27,10,14,2)
    poly([(26,24),(38,24),(36,35),(31,38),(27,34)],6)
    ellipse(32,33,3,2,12)
    ellipse(27,25,2,2,14);ellipse(37,25,2,2,14)
    ellipse(27,25,1,1,15);ellipse(37,25,1,1,15)
    top_hat(32,3,8,18,14)
    return "".join(format(v,"x") for v in cell)


# Columns: form, height in permille, horizontal shift in permille, art-frame index.
# Each separate vignette starts and ends small. Frames are sampled at 120 ms.
SMALL = (0,0,0,0)
def beat(form, height, pose=0, x=0):
    return form, height, x, (0,0,4,9)[form] + pose

REINDEER = (SMALL,SMALL, beat(1,140,x=-750),beat(1,205,x=-750)) + tuple(
    beat(1, q, (1,2,3,0)[i%4], -750+75*i)
    for i in range(21) for q in [(215,247,226,210)[i%4]]
) + (beat(1,205,x=750),beat(1,140,x=500),SMALL,SMALL)
MAN = (SMALL,SMALL,beat(2,155),beat(2,260)) + tuple(
    beat(2,310,pose) for pose in (0,0,1,1,1,2,2,3,3,3,3,3,3,2,4,4,1,1,1,0,0)
) + (beat(2,245),beat(2,140),SMALL,SMALL)
GIANT = (SMALL,SMALL) + tuple(beat(3,q) for q in (230,400,580,740,880,1000,1000,1000)) + tuple(
    beat(3,1000,pose) for pose in (0,0,1,1,1,1,2,2,3,3,0,0,0)
) + tuple(beat(3,q) for q in (1000,870,650,430,210)) + (SMALL,SMALL)
TRANSFORM_SCENES = (REINDEER, MAN, GIANT)
MAX_SCENE_BEATS = max(map(len, TRANSFORM_SCENES))
# Zero-filled end rows in native fixed-size tables are the resting pose.
TRANSFORM_BEATS = tuple(scene + (SMALL,)*(MAX_SCENE_BEATS-len(scene)) for scene in TRANSFORM_SCENES)

def transformation_frames():
    return (tuple(monster_pixels(reindeer=True,pose=i) for i in range(4)) +
            tuple(monster_pixels(heavy=True,pose=i) for i in range(5)) +
            tuple(monster_pixels(pose=i) for i in range(4)))

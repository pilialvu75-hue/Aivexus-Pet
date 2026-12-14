"""Original 64px native pixel sprites for the two render-only dojo guests."""
from pathlib import Path
from PIL import Image, ImageDraw
from luffy_gear23_art import pack

G = [tuple(bytes.fromhex(c)) for c in (
    '000000','252333','3c394a','5d5a6c','a4a8b4','e7e4d8','fff9e9','526879',
    'ddd3bc','926a48','c39361','f9e8ba','373a58','e6c6a4','4d3d53','d88c8b')]
H = [tuple(bytes.fromhex(c)) for c in (
    '000000','262138','504762','887a9e','c3b5ce','edb384','ffd7a3','fff5e0',
    'b96d58','a94a37','d27342','f6b16e','4b3b64','735085','9373a2','b49d6e')]


def sprite(name, pose):
    panda = name == 'genmaCameo'
    i = pose % 8
    palette = G if panda else H
    im = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(im)
    def c(k): return (*palette[k], 255)
    def e(b,k,ink=1):
        d.ellipse(b, fill=c(k), outline=c(ink) if ink is not None else None)
    def p(q,k,ink=1):
        d.polygon(q,fill=c(k),outline=c(ink) if ink is not None else None)
    def r(b,k):
        d.rectangle(b,fill=c(k))
    def l(q,k,n=1):
        d.line(q,fill=c(k),width=n)
    if panda:
        sleepy=i in (3,4,5)
        step = (-2,1,-1,0,0,0,1,2)[i]
        e((8,45+step,23,58+step),2)
        e((31,44-step,46,57-step),2)
        r((13,54+step,17,55+step),3)
        r((38,53-step,41,54-step),3)
        e((10,26,47 if sleepy else 44,55),2)
        e((17,30,44 if sleepy else 40,52),5)
        e((20,30,40,46),6,None)
        e((9,35,19,49),2)
        e((33 if sleepy else 38,39,45 if sleepy else 50,50),2)
        l([(11,39),(12,44),(15,45)],3)
        l([(39,43),(43,45)],3,2)
        x=10 if sleepy else 0
        y=(8+(i%2)) if sleepy else step
        def b(a):return (a[0]+x,a[1]+y,a[2]+x,a[3]+y)
        e(b((14,9,24,20)),2)
        e(b((35,9,46,20)),2)
        e(b((17,11,21,15)),3,None)
        e(b((39,11,43,15)),3,None)
        e(b((15,13,45,38)),5)
        e(b((21,15,41,32)),6,None)
        e(b((20,22,28,30)),2)
        e(b((34,20,42,29)),2)
        if sleepy:
            l([(23+x,27+y),(26+x,27+y)],5)
            l([(36+x,26+y),(39+x,25+y)],5)
        else:
            r(b((25,24,26,25)),6)
            r(b((38,23,39,24)),6)
        p([(28+x,30+y),(34+x,30+y),(31+x,33+y)],2,None)
        l([(31+x,32+y),(31+x,35+y),(28+x,35+y)],2)
        if i==5:
            e(b((28,34,32,36)),2,None)
        if i==6:
            e((31,36,49,47),2)
            l([(42,38),(46,41),(46,44)],3)
    else:
        seated=i in (5,6,7)
        y=6 if seated else (2 if i in (0,2) else 0)
        step = 0 if seated else (i%2)*2
        # An obvious empty sack in the first half; the seated tea pose has none.
        if not seated:
            e((10,30+y,27,48+y),12)
            e((13,30+y,24,41+y),13,None)
            p([(17,33+y),(16,28+y),(21,26+y),(24,30+y),(22,33+y)],14)
            l([(14,35+y),(16,32+y),(19,31+y)],14)
            l([(18,37+y),(16,42+y),(17,45+y)],13)
        p([(23,48+y),(29,48+y),(29,55+step),(23,57+step),(20,55+step)],2)
        p([(34,48+y),(40,47+y),(39,53-step),(44,55-step),(41,58-step),(34,57-step)],2)
        p([(22,39+y),(31,36+y),(38,37+y),(44,43+y),(40,50+y),
           (28,51+y),(21,47+y)],10)
        p([(26,39+y),(31,39+y),(33,46+y),(29,49+y),(24,47+y)],11,None)
        l([(23,45+y),(31,46+y),(40,44+y)],9,2)
        if seated:
            e((37,45+y,48,53+y),5)
            l([(39,49+y),(45,48+y)],6,2)
        else:
            e((41,40+y-step,49,47+y-step),5)
        # Compact bald head, side tufts and broad white moustache.
        e((21,15+y,46,40+y),5)
        e((24,16+y,43,33+y),6,None)
        p([(24,21+y),(21,18+y),(15,21+y),(20,25+y),(17,28+y),(24,29+y)],4)
        l([(18,21+y),(22,22+y),(23,25+y)],7,2)
        p([(42,23+y),(47,19+y),(50,22+y),(48,26+y),(48,29+y),(43,30+y)],4)
        l([(44,24+y),(47,22+y),(47,25+y)],7,2)
        l([(27,26+y),(31,24+y),(33,25+y)],2)
        l([(38,25+y),(41,24+y),(43,26+y)],2)
        r((29,27+y,30,28+y),1)
        r((40,27+y,41,28+y),1)
        p([(31,31+y),(33,28+y),(36,29+y),(39,32+y),(36,34+y)],8,None)
        p([(23,32+y),(29,31+y),(35,33+y),(40,31+y),(45,33+y),
           (44,37+y),(38,36+y),(35,35+y),(32,37+y),(26,37+y)],7)
        if i==2:
            l([(28,28+y),(31,28+y)],1)
        if i==4:
            l([(36,37+y),(39,38+y),(40,37+y)],1)
        if i==6:
            l([(39,50+y),(43,49+y),(47,50+y)],6)
        if i==7:
            r((37,40+y,38,41+y),8)
        if i==3:
            r((35,37+y,38,38+y),1)
        elif seated:
            l([(32,38+y),(36,39+y),(39,38+y)],2)
    return im

if __name__ == '__main__':
    root=Path(__file__).parent
    for name,palette in (('genmaCameo',G),('happosaiCameo',H)):
        pack(root,name,[sprite(name,i) for i in range(22)],palette)

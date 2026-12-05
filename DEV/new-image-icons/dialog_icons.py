import sys
from PIL import Image
W,H=11,10
def mk(pts):
    im=Image.new('RGBA',(W,H),(0,0,0,0))
    for x,y in pts: im.putpixel((x,y),(255,255,255,255))
    o=Image.new('RGBA',(W,H),(0,0,0,0))
    for y in range(H):
        for x in range(W):
            if im.getpixel((x,y))[3]==0 and any(0<=x+dx<W and 0<=y+dy<H and im.getpixel((x+dx,y+dy))[3] for dx,dy in((1,0),(-1,0),(0,1),(0,-1))):
                o.putpixel((x,y),(0,0,0,255))
    o.alpha_composite(im); return o
def ring(x0,y0,x1,y1):
    p=[(x,y0) for x in range(x0+1,x1)]+[(x,y1) for x in range(x0+1,x1)]+[(x0,y) for y in range(y0+1,y1)]+[(x1,y) for y in range(y0+1,y1)]
    return p
link=ring(1,2,6,5)+ring(4,4,9,7)
off=ring(1,2,4,5)+ring(6,4,9,7)
swap=[(3,y) for y in range(2,9)]+[(2,3),(4,3),(1,4),(5,4)]+[(7,y) for y in range(1,8)]+[(6,6),(8,6),(5,5),(9,5)]
swap=[(3,y) for y in range(2,9)]+[(2,3),(4,3)]+[(7,y) for y in range(1,8)]+[(6,6),(8,6)]
out=sys.argv[1]
for n,p in (('link',link),('link-off',off),('swap',swap)):
    im=mk(p); im.save(f'{out}/{n}.png')
    print(n)
    for y in range(H): print(''.join('#' if im.getpixel((x,y))[3] and im.getpixel((x,y))[0]>128 else ('o' if im.getpixel((x,y))[3] else '.') for x in range(W)))

"""EP10.07: a sunset in the EXPORT window: C=64, dithering, the ZX SPECTRUM's clashes and CLASH LAYER, APPLE ][, GAME BOY; a disk image that starts; a .koa opened."""
import math, os, random, subprocess
from PIL import Image, ImageDraw
from film import ROOT
TITLE = '10.07 - Art for old computers'
TOP = (380, 1190)
LEARN = ['Pick the machine', 'Its few colors', 'Dither or not', 'Clashes and marks', 'A disk that starts', 'Open such files']
NEXT = ['Paint by the rules of a machine', 'Commodore 64 screens with PETSCII', 'EXPORT, one window for all']
COLORS = dict(K='#1c1c30', B='#a0957a', b='#786e5a', S='#26265a', P='#a0508c', O='#f0965a', Y='#fff0a0', D='#3c3c50', L='#c8beaa')
ART = """
................
..KKKKKKKKKKKK..
..KBBBBBBBBBBK..
..KBKKKKKKKKBK..
..KBKSSSSSSKBK..
..KBKPPPPPPKBK..
..KBKPPYYPPKBK..
..KBKOYYYYOKBK..
..KBKSSYYSSKBK..
..KBKSYYYYSKBK..
..KBKKKKKKKKBK..
..KbbbbbbbbbbK..
.KKKKKKKKKKKKKK.
KBLDLDLDLDLDLDBK
KBDLDLDLDLDLDLBK
KKKKKKKKKKKKKKKK""".split()


def sunset(w=320,h=200):
    im=Image.new('RGB',(w,h)); px=im.load(); hz=128
    stops=[(0,(38,28,92)),(.35,(122,44,128)),(.62,(226,84,92)),(.85,(255,168,76)),(1,(255,226,140))]
    def g(t):
        for (a,c),(b,e) in zip(stops,stops[1:]):
            if t<=b: k=(t-a)/(b-a); return tuple(round(c[i]+(e[i]-c[i])*k) for i in range(3))
        return stops[-1][1]
    for y in range(hz):
        c=g(y/hz)
        for x in range(w): px[x,y]=c
    d=ImageDraw.Draw(im); d.fontmode='1'
    d.ellipse([196,78,244,126],fill=(255,248,196))
    r=random.Random(5)
    for _ in range(40): d.point((r.randrange(w),r.randrange(45)),fill=(255,255,220))
    for cx,cy,s in ((70,44,1.0),(262,34,.8),(140,66,.6)):
        for dx,rr in ((-26,7),(-12,11),(4,13),(20,9),(32,6)): d.ellipse([cx+dx*s-rr*s*1.5,cy-rr*s*.6,cx+dx*s+rr*s*1.5,cy+rr*s*.5],fill=(255,190,150))
    def ridge(base,amp,seed,c,step):
        q=random.Random(seed); ph=[q.random()*6 for _ in range(4)]
        d.polygon([(0,hz)]+[(x,base-amp*(.5*math.sin(x/47+ph[0])+.3*math.sin(x/19+ph[1])+.2*math.sin(x/7+ph[2]))) for x in range(0,w+1,step)]+[(w,hz)],fill=c)
    ridge(104,20,3,(150,78,140),4); ridge(114,14,9,(92,48,116),3); ridge(122,8,4,(48,36,84),2)
    for y in range(hz,h):
        sy=hz-1-int((y-hz)*1.5)
        for x in range(w):
            c=px[max(0,min(w-1,x+int(2*math.sin(y*1.1)))),max(0,sy)]; px[x,y]=(c[0]*3//5,c[1]*3//5+12,min(255,c[2]*3//5+50))
    for y in range(hz+2,h,4):
        half=5+(y-hz)//3; k=r.randrange(-4,4); d.line([(220-half+k,y),(220+half+k,y)],fill=(255,224,150))
    d.polygon([(0,h),(0,168),(30,164),(74,172),(110,186),(136,h)],fill=(22,48,36))
    d.polygon([(0,h),(0,178),(40,176),(90,190),(108,h)],fill=(34,84,44))
    for x,b,hh in ((18,172,96),(46,174,72),(72,178,50)):
        d.rectangle([x-2,b-10,x+1,b+4],fill=(88,48,36))
        for i in range(hh//8):
            ww=3+i*2.1*hh/96; yy=b-hh+i*8*.9; d.polygon([(x,yy-6),(x-ww-3,yy+9),(x+ww+3,yy+9)],fill=(20,62,44) if i%2 else (30,92,52))
    return im


def before(d):
    d.picture(sunset(), 'sunset'); os.makedirs(d.home + '/c64', exist_ok=True); d.move((1500, 1350))


def film(d):
    p = d.px; w = d.win; up = (380, 60)
    pick = lambda n, k: (d.click(w(n, .3)), d.wait(.7), d.click(w(n, .3, 1.65 + .95 * k)), d.wait(1.6))
    d.say('A sunset with hundreds of colors. What would a *Commodore 64* make of it?', at=p(200, 100), box=TOP); d.wait(1)
    d.say('FILE > ==EXPORT==, the tab ==SYSTEMS==, and a machine. Left of the line it is *yours*, right of it the *C=64*: 16 colors, and no more.', box=up, tail=False); d.menu('file', 'EXPORT...'); d.wait(1.4); d.click(w('TAB_SYSTEMS')); d.wait(.8); d.click(d.tile('C=64 MULTICOLOR')); d.wait(2.4)
    d.say('SIDE BY SIDE shows both of them whole.', at=w('VIEW'), box=up); d.click(w('VIEW', .3)); d.wait(.7); d.click(w('VIEW', .3, -1.5)); d.wait(2.2)
    d.say('The sky has turned to stripes. ==DITHER== mixes the few colors in small patterns: BAYER 4 X 4.', at=w('DITHER'), box=up); pick('DITHER', 2); d.wait(1)
    d.say('Too much? ==STRENGTH== at the half: the sky is soft, the rest stays calm.', at=w('DITHER'), box=up); d.click(w('DITHER', .5, 1.72)); d.wait(2.4)
    with d.near((1795, 720), 2.6): d.wait(2.6)
    d.say('C=64 *HIRES* is sharper, but harder: two colors in a cell of 8 x 8. ==MARKS== shows each cell where yours has more.', at=d.tile('C=64 HIRES'), box=up); d.click(d.tile('C=64 HIRES')); d.wait(2.4)
    with d.near((1795, 720), 2.6): d.wait(2.6)
    d.say('==CLASH LAYER== puts these marks on a layer over your picture. So you see where to paint again.', at=w('CLASHES'), box=up); d.click(w('CLASHES')); d.wait(2.6); d.hush()
    with d.cut(): d.key('ctrl+z'); d.wait(.6); d.menu('file', 'EXPORT...'); d.wait(1.6)
    d.say('More machines? A click each: the *ZX SPECTRUM* ...', at=d.tile('ZX SPECTRUM'), box=up); d.click(d.tile('ZX SPECTRUM')); d.wait(2.4)
    d.say('... the *APPLE ][* ...', at=d.tile('APPLE ][ HIRES'), box=up); d.click(d.tile('APPLE ][ HIRES')); d.wait(2.2)
    d.say('... and the *GAME BOY*, with four shades of green.', at=d.tile('GAME BOY'), box=up); d.click(d.tile('GAME BOY')); d.wait(2.2)
    d.say('Back to the C=64. FORMAT: a ==PROGRAM THAT SHOWS IT==. INTO: a ==DISK IMAGE==.', at=w('FMT', .5, .345), box=up); d.click(d.tile('C=64 MULTICOLOR')); d.wait(1); d.click(w('FMT', .3, .345)); d.wait(1); pick('INTO', 1)
    d.say('EXPORT ... and there is a disk for it.', at=w('OK'), box=up); d.click(w('OK')); d.save_as(d.home + '/c64/sunset.d64', 20); d.wait(1.6); d.hush()
    with d.cut(): shot = c64(d)
    d.say('In an emulator, or on the *real* one: `LOAD"*",8,1` and RUN.', box=TOP, tail=False); d.show(shot, 5); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.5); d.open_one('SAMPLES/SYSTEMS/C64/WATERFALL.koa'); d.move((1500, 1350)); d.wait(1)
    d.say('It goes the other way, too. `Ctrl+O` opens such old files: this is a *Koala* picture of the C=64, ready to paint on.', at=p(160, 100), box=TOP); d.wait(3)


def c64(d):
    """The disk of the film in an emulator (retro-lab, an invisible screen): a still of the machine's picture."""
    out = d.home + '/still/c64.png'; os.makedirs(d.home + '/still', exist_ok=True)
    subprocess.run([os.path.expanduser('~/git/retro-lab/bin/retro-shot'), 'c64', '34', d.home + '/c64.png', d.home + '/c64/sunset.d64'], check=True, stdout=subprocess.DEVNULL, timeout=90, env={**os.environ, 'RETRO_ARGS': '+sound'})
    Image.open(d.home + '/c64.png').convert('RGB').crop((288, 221, 1008, 765)).save(out); return out

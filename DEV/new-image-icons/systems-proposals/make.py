import subprocess,re,os
ROOT=os.path.dirname(os.path.abspath(__file__))+"/../../../";SYS=ROOT+"ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/"
OUT=os.path.dirname(os.path.abspath(__file__))+"/"
pal=[]
for l in open(ROOT+"ASSETS/PALETTES/ANSI32 (32).GPL"):
    m=re.match(r"\s*(\d+)\s+(\d+)\s+(\d+)",l)
    if m: pal.append(tuple(map(int,m.groups())))
CH="0123456789abcdefghijklmnopqrstuv"
def near(c): return min(range(32),key=lambda i:sum((a-b)**2 for a,b in zip(pal[i],c)))
def load(n):
    f=SYS+n+".png";w,h=map(int,subprocess.check_output(["magick","identify","-format","%w %h",f]).split())
    b=subprocess.check_output(["magick",f,"-depth","8","rgba:-"])
    return [["." if b[(y*w+x)*4+3]<128 else CH[near(b[(y*w+x)*4:(y*w+x)*4+3])] for x in range(w)] for y in range(h)]
F={"U":"5.5 5.5 5.5 5.5 555","T":"555 .5. .5. .5. .5.","F":"555 5.. 55. 5.. 5..","-":"... ... 555 ... ...","8":"555 5.5 555 5.5 555","3":"555 ..5 .55 ..5 555","6":"555 5.. 555 5.5 555","1":".5. 55. .5. .5. 555","5":"555 5.. 555 ..5 555","R":"55. 5.5 55. 5.5 5.5","I":"555 .5. .5. .5. 555","P":"555 5.5 555 5.. 5..",">":"5.. .5. ..5 .5. 5..","+":"... .5. 555 .5. ...","L":"5.. 5.. 5.. 5.. 555","O":"555 5.5 5.5 5.5 555","K":"5.5 5.5 55. 5.5 5.5"}
class G:
    def __init__(s,w=32,h=32): s.w,s.h=w,h;s.g=[["."]*w for _ in range(h)]
    def p(s,x,y,c):
        if 0<=x<s.w and 0<=y<s.h: s.g[y][x]=c
    def R(s,x,y,w,h,c):
        for j in range(h):
            for i in range(w): s.p(x+i,y+j,c[(i+j)%len(c)])
    def S(s,x,y,*rows):
        for j,r in enumerate(rows):
            for i,c in enumerate(r):
                if c!=".": s.p(x+i,y+j,"." if c=="_" else c)
    def T(s,x,y,t,c):
        for ch in t:
            for j,r in enumerate(F[ch].split()):
                for i,q in enumerate(r):
                    if q=="5": s.p(x+i,y+j,c)
            x+=4
    def paste(s,n,x,y,box=None,m={}):
        g=load(n);X,Y,W,H=box or (0,0,len(g[0]),len(g))
        for j in range(H):
            for i in range(W):
                c=g[Y+j][X+i]
                if c!=".": s.p(x+i,y+j,m.get(c,c))
    def trap(s,x,y,w,rows): # colours a row, each row 1 px wider on both sides
        for j,c in enumerate(rows): s.R(x-j,y+j,w+2*j,1,c)
    def save(s,n):
        ys=[y for y in range(s.h) if any(c!="." for c in s.g[y])];xs=[x for x in range(s.w) if any(r[x]!="." for r in s.g)]
        g=[r[xs[0]:xs[-1]+1] for r in s.g[ys[0]:ys[-1]+1]]
        b=b"".join(bytes(pal[CH.index(c)]+(255,)) if c!="." else b"\0\0\0\0" for r in g for c in r)
        subprocess.run(["magick","-size",f"{len(g[0])}x{len(g)}","-depth","8","rgba:-","PNG32:"+OUT+n+".png"],input=b,check=True)
def mon(g,x,y,w,h,scr="0",top="v",body="e",bez="h",side="f",led=None):
    "a monitor: light top, screen in a bezel; returns the screen's corner"
    g.R(x+1,y,w-2,1,top);g.R(x,y+1,w,h-2,body);g.R(x+w-1,y+1,1,h-2,side);g.R(x+1,y+h-1,w-2,1,side)
    g.R(x+2,y+2,w-4,h-5,bez);g.R(x+3,y+3,w-6,h-7,scr)
    if led: g.p(x+w-4,y+h-2,led)
    return x+3,y+3,w-6,h-7
D={}
def icon(n):
    def f(fn): D[n]=fn;return fn
    return f

@icon("C=128")
def _(g):
    x,y,w,h=mon(g,5,0,21,16,led="b")
    g.S(x+1,y+1,"55.555.55555","............","55555.555.5.","555.55......","............","5")
    g.R(9,16,13,1,"h")
    g.trap(4,17,24,"vdd");g.S(5,18,"mkub");g.S(17,18,"f.f.f.f.f")
    for j in range(5): g.R(1,20+j,30,1,"d")
    g.R(3,20,18,5,"g");g.R(23,20,7,5,"g")
    for j,r in enumerate(["u.u.u.u.u.u.u.u.u",".u.u.u.u.u.u.u.u.","u.u.u.u.u.u.u.u.f"]): g.S(3,20+j,"f"+r);
    g.S(3,23,"ff.u.u.u.u.u.u.uff");g.S(7,24,"uuuuuuuuu")
    for j in range(5): g.S(23,20+j,"u.u.u.f" if j%2==0 else ".......")
    g.R(0,25,32,1,"v");g.R(0,26,32,1,"f");g.R(1,27,30,1,"i")

def win(g,h=27):
    g.R(1,0,30,1,"f");g.R(0,1,32,h-2,"f");g.R(1,h-1,30,1,"h");g.R(1,1,30,3,"g");g.R(1,1,30,1,"e")
    g.S(3,2,"m.u.b");g.R(1,4,30,h-6,"0");g.R(0,h-2,32,1,"g")
@icon("Unicode")
def _(g):
    win(g)
    g.S(4,6,"vv...vv","vv...vv","vv...vv","vv...vv","vv...vv","vvvvvvv",".vvvvv.")
    g.S(13,7,"..vv..","..vv..","vvvvvv","vvvvvv","..vv..","..vv..")
    # what the characters are made of: a half, a quadrant, a sextant, Braille
    g.S(22,6,"5.5","...","5..","...","5.5","...","..5")
    g.S(26,6,"5.5","...","..5","...","5..","...","5.5")
    g.S(4,16,"33333.....mmm...uuu....bbb","33333.....mmm...uuu....bbb","33333.....mmm...uuu....bbb","33333..mmm......uuuuuu....","33333..mmm.........uuubbb.","33333..mmm.........uuubbb.") if 0 else None
    A=[("3",["22","22","11","11"]),("m",["12","12","21","21"]),("l",["21","22","12","12"]),("b",["12","21","12","21"])]
    g.R(4,16,5,3,"3");g.R(4,19,5,4,"1")
    g.R(11,16,5,7,"o");g.R(11,16,2,3,"m");g.R(13,19,3,4,"m")
    g.R(18,16,5,7,"j");g.R(18,16,5,2,"l");g.R(20,18,3,3,"l");g.R(18,21,2,2,"l")
    g.R(25,16,5,7,"b9")
@icon("UTF-8 ANSI")
def _(g):
    win(g);g.T(6,6,"UTF-8","v")
    for i,(a,b) in enumerate(zip("on7jp a".replace(" ","")+"f","mm5uqb3v")): pass
    for i,(a,b) in enumerate([("n","m"),("j","u"),("a","b"),("7","5"),("1","3"),("p","r"),("g","v")]):
        g.R(2+i*4,13,4,5,a);g.R(2+i*4,18,4,5,b)
    g.R(2,18,28,1,"0");g.R(2,13,28,1,"0")
    for i in range(7): g.R(5+i*4,13,1,10,"0")
@icon("Sixel")
def _(g):
    win(g)
    # a picture that comes in six rows at a time: two bands done, the third half way
    g.R(5,5,25,6,"2");g.R(5,11,25,6,"3");g.R(5,17,14,6,"a")
    g.S(21,6,".uuu.","uuuuu","uuuuu","uuuuu",".uuu.")
    for j,r in enumerate(["......vv","....vveff","...fffffff","..ffffffggg",".fffffffgggg","ffffffffgggggg","fffffffggggggggg"]): g.S(7,10+j,r)
    g.R(5,16,25,1,"a");g.R(7,16,16,1,"9");g.R(5,17,14,6,"a");g.S(5,18,"..b...b...b..","b...b...b...b.","............","..b...b...b...","b...b...b...b.")
    g.R(19,17,1,6,"v")
    for k,c in enumerate("mum"):
        g.R(2,5+k*6,1,6,c if k<2 else "b");g.R(3,5+k*6,1,1,c if k<2 else "b")
    g.R(2,5,1,6,"m");g.R(2,11,1,6,"u");g.R(2,17,1,6,"b")
@icon("RIPscrip")
def _(g):
    x,y,w,h=mon(g,5,0,21,15,led="b")
    # EGA vector lines: a circle, a triangle, a fill, a point being drawn
    g.R(x,y+h-1,w,1,"a")
    g.S(x+1,y+1,"..rrr....u...",".r...r..u.u..","r.....r.u.u..","r.....ru...u.","r.....ru...u.",".r...ruuuuuuu","..rrr........")
    g.R(x+3,y+3,3,3,"q");g.p(x+13,y,"v");g.p(x+12,y+1,"5");g.p(x+11,y+2,"5") if 0 else None
    g.R(10,15,12,1,"h")
    # the modem
    g.R(1,17,28,1,"v");g.R(1,18,28,6,"e");g.R(28,18,1,6,"f");g.R(3,19,16,4,"i");g.S(4,20,"m.m.g.b.b.g.m");g.R(4,21,13,1,"h")
    g.R(21,20,5,1,"g");g.R(21,22,5,1,"g");g.R(1,24,28,1,"f");g.R(3,25,24,1,"i")
    g.S(29,20,"hh.","..h","..h","..h",".h.")
@icon("Atari TT")
def _(g):
    x,y,w,h=mon(g,6,0,20,15,led="b");g.R(x,y,w,h,"v");g.R(x,y,w,1,"e");g.S(x+1,y+2,"aaaaaaa","a.....a","aaaaaaa") if 0 else None
    g.R(x+1,y+2,8,5,"a");g.R(x+2,y+3,6,3,"v");g.S(x+11,y+2,"h","h",".","h","h")
    g.R(10,15,12,1,"h")
    g.R(2,16,28,1,"v");g.R(1,17,30,5,"d");g.R(1,20,30,2,"e");g.R(30,17,1,5,"f")
    for i in range(6): g.R(3+i*2,17,1,3,"f")
    g.R(18,18,9,1,"h");g.R(24,19,2,1,"f");g.p(28,20,"b");g.p(3,21,"m")
    g.R(1,22,30,1,"i")
    g.R(4,24,25,1,"v");g.R(3,25,27,4,"d");g.S(4,25,"ffffffffffffff.f.f.f.fff") if 0 else None
    for j in range(3): g.R(5,25+j,16,1,"fv" if j%2 else "vf");g.R(23,25+j,5,1,"vf" if j%2 else "fv")
    g.R(9,28,8,1,"f");g.R(2,29,29,1,"g");g.R(3,30,27,1,"i");g.S(30,23,".","") ;g.p(1,24,"h");g.p(1,23,"h");g.p(2,25,"h")
@icon("Atari Falcon")
def _(g):
    x,y,w,h=mon(g,5,0,20,15,led="b")
    for i,c in enumerate("nmklubb53"): 
        pass
    for i in range(w): g.R(x+i,y,1,h,"onmklubb5732p"[i%13])
    g.R(x,y+h-3,w,3,"1");g.S(x+2,y+3,"..0.....0...",".000...000..","0000000000000"[:w-2])  # a picture in many colours
    for j in range(3): g.R(x,y+5+j,w,1,"0")
    g.R(9,15,12,1,"h")
    g.R(3,16,24,1,"v");g.R(2,17,26,3,"e")
    for i in range(12): g.R(4+i*2,17,1,2,"g")
    g.R(1,20,28,1,"v");g.R(1,21,28,5,"e")
    for i in range(9): g.S(3+i*2,20,"hi")
    for j in range(4): g.R(3,21+j,16,1,"ih" if j%2 else "hi");g.R(21,21+j,3,1,"ih" if j%2 else "hi");g.R(25,21+j,3,1,"hi" if j%2 else "ih")
    g.R(7,25,8,1,"h");g.R(3,25,4,1,"e");g.R(15,25,4,1,"e")
    g.R(0,26,30,1,"f");g.R(1,27,28,1,"i");g.p(26,20,"b")
    g.S(29,19,"h..",".h.",".h.")
@icon("Amstrad Plus")
def _(g):
    M={"h":"d","g":"v","i":"g","f":"e"}
    g.paste("Amstrad 464",0,0,(6,0,18,15),M)
    g.R(1,2,16,0,"d")
    g.R(4,15,10,1,"g");g.R(0,16,32,1,"v");g.R(0,17,32,6,"d");g.R(0,23,32,1,"e");g.R(0,24,32,1,"f");g.R(1,25,30,1,"i")
    for j in range(4): g.R(1,18+j,20,1,"vg" if j%2 else "gv")
    g.R(1,18,3,1,"m");g.R(1,20,2,1,"a");g.R(18,21,3,1,"3");g.R(6,22,9,1,"g")
    g.R(22,18,9,5,"g");g.R(23,19,7,1,"0");g.R(23,20,7,1,"h");g.p(24,21,"m");g.R(27,21,3,1,"i")
    g.S(1,17,"3.m.b")
@icon("SEGA Master System")
def _(g):
    g.R(3,0,26,1,"g");g.R(2,1,28,3,"i");g.R(1,4,30,5,"i");g.R(0,9,32,2,"0");g.R(0,11,32,1,"h");g.R(1,12,30,1,"0")
    # the red lines
    g.S(4,2,"mmmmmmmmmmm","","mmmmmmmmm","","mmmmmmm","","mmmmm")
    g.R(17,2,11,5,"0");g.R(17,2,11,1,"h");g.R(19,4,7,1,"g");g.R(18,7,9,1,"h")
    g.p(26,9,"m");g.R(3,10,6,1,"h");g.S(12,10,"h.h")
    # the pad
    g.S(8,13,"i",".i","..i","...i")
    g.R(6,17,21,1,"g");g.R(5,18,23,7,"i");g.R(5,25,23,1,"h");g.R(6,26,21,1,"0")
    g.R(7,19,7,5,"h");g.R(9,19,3,5,"f");g.R(8,20,5,3,"f");g.R(10,21,1,1,"i")
    g.R(16,19,4,1,"m");g.S(17,22,"hhh..hhh");g.S(17,21,"mm...mm","mm...mm") if 0 else None
    g.S(17,21,".ff...ff.","ffff.ffff","ffff.ffff",".ff...ff.")
@icon("ColecoVision")
def _(g):
    # the console: black, a silver band, the cartridge door
    g.R(1,5,19,1,"h");g.R(0,6,21,16,"i");g.R(2,7,17,4,"0");g.R(3,8,15,1,"h");g.R(6,9,9,1,"g")
    g.R(0,12,21,1,"v");g.R(0,13,21,3,"e");g.S(2,14,"m.k.u.b.3.q");g.R(0,16,21,1,"g")
    g.R(2,18,10,2,"0");g.R(2,18,10,1,"h");g.R(14,18,2,2,"g");g.R(17,18,2,2,"m")
    g.R(0,22,21,1,"0");g.R(1,23,19,1,"i")
    # the hand controller: a knob over twelve keys
    g.R(23,0,8,1,"g");g.R(22,1,10,28,"h");g.R(31,1,1,28,"i");g.R(23,29,8,1,"0")
    g.S(24,2,".vffg.","vffffg","ffffgg","ffffgg","gfgggi",".gggi.");g.R(25,8,4,1,"0")
    g.R(23,10,8,12,"0")
    for j in range(4):
        for i in range(3): g.R(23+i*3,10+j*3,2,2,"v" if j<3 else "mv3"[i]);
    g.R(24,24,6,1,"i");g.R(24,26,6,1,"i")
    g.S(21,18,"g") ;g.S(19,24,"h..",".hh")
@icon("PC-98")
def _(g):
    x,y,w,h=mon(g,5,0,21,15,top="v",body="d",led="b")
    g.R(x,y,w,h,"3");g.R(x,y,w,2,"4")
    g.S(x+3,y,".ppppppp.","ppqqqqppp","pqtttttqp","pt0ttt0tp","pt0ttt0tp","pptttttpp")
    g.R(x,y+6,w,2,"0");g.S(x+1,y+6,"vv.vvvv.vv.vv");
    g.R(9,15,13,1,"g");g.R(1,16,30,1,"v");g.R(1,17,30,7,"d");g.R(30,17,1,7,"f")
    for a in (3,14):
        g.R(a,17,10,5,"f");g.R(a+1,18,8,1,"0");g.R(a+1,19,8,1,"h");g.R(a+3,18,3,2,"g");g.p(a+1,21,"m");g.R(a+6,20,2,1,"i")
    g.S(26,18,"f.f","","f.f","","b")
    g.R(1,23,30,1,"e");g.R(1,24,30,1,"i")
    g.R(3,26,26,1,"v");g.R(2,27,28,3,"d")
    for j in range(3): g.R(4,27+j,17,1,"fv" if j%2 else "vf");g.R(23,27+j,5,1,"vf" if j%2 else "fv")
    g.R(9,29,8,1,"f");g.R(1,30,30,1,"g");g.R(2,31,28,1,"i")
@icon("X68000")
def _(g):
    for a in (4,17):
        g.R(a+1,1,10,1,"f");g.R(a,2,12,25,"h");g.R(a,2,1,25,"g");g.R(a+11,2,1,25,"i");g.R(a,27,12,1,"0")
    g.R(12,0,8,2,"g");g.R(12,0,8,1,"e");g.R(15,2,2,26,"0");g.R(14,3,4,1,"h")   # the handle between the towers
    for k in (4,8): g.R(6,k,8,3,"i");g.R(7,k+1,6,1,"0");g.p(12,k+2,"b" if k==4 else "g")
    g.R(7,5,4,1,"f")
    for k in range(6): g.R(6,14+k*2,8,1,"i")
    g.R(19,4,8,3,"i");g.S(20,5,"m.k.b.5")
    for k in range(5): g.R(19,9+k*2,8,1,"i")
    g.R(19,20,8,5,"i");g.R(20,21,2,2,"g");g.R(23,21,3,1,"g");g.p(25,23,"m")
    g.R(3,28,27,1,"i");g.R(2,29,29,1,"0")
@icon("SAM Coupe")
def _(g):
    x,y,w,h=mon(g,6,0,20,14,led="b")
    for i,c in enumerate("vu5bqm3"): g.R(x+i*2,y,2,h-2,c)
    g.R(x,y+h-2,w,2,"0");g.S(x+1,y+h-2,"vvv.vv.v")
    g.R(10,14,12,1,"h")
    g.R(3,15,26,1,"v");g.R(2,16,28,2,"v");g.R(1,18,30,6,"v");g.R(1,24,30,2,"d")
    for j in range(5): g.R(4,17+j,24,1,"fd" if j%2 else "df");
    g.R(9,22,13,1,"f");g.R(3,17,1,5,"e");g.R(28,17,1,5,"e")
    g.R(5,24,9,1,"h");g.R(18,24,9,1,"h");g.S(11,25,"f");g.p(29,24,"m")
    g.R(1,26,30,1,"f");g.R(2,27,5,2,"3");g.R(25,27,5,2,"3");g.R(2,29,5,1,"1");g.R(25,29,5,1,"1");g.R(7,27,18,1,"i")
@icon("Oric")
def _(g):
    x,y,w,h=mon(g,6,0,20,15,body="f",top="e",side="g",led="m")
    g.R(x,y,w,h,"v");g.R(x,y,w,1,"0");g.S(x+1,y+2,"000.00.000");g.S(x+1,y+4,"mmmm.aa.333") ;g.S(x+1,y+6,"00")
    g.R(10,15,12,1,"h")
    g.R(4,16,24,1,"h");g.R(3,17,26,2,"0");g.S(5,17,"m.m.m") if 0 else None
    g.R(6,17,8,1,"m");g.R(2,19,28,6,"0");g.R(3,19,26,6,"n")
    for j in range(5): g.R(4,19+j,24,1,"0m" if j%2 else "m0")
    for j in range(5): 
        for i in range(24): 
            if g.g[19+j][4+i]=="m": g.p(4+i,19+j,"n")
    for j in range(5):
        for i in range(4+(j%2),28,2): g.p(i,19+j,"h")
    g.R(8,23,14,1,"g");g.R(26,19,2,1,"m");g.R(26,21,2,1,"m");g.R(4,22,2,1,"m")
    g.R(1,25,30,1,"m");g.R(1,26,30,1,"0");g.R(2,27,28,1,"i")
@icon("Archimedes")
def _(g):
    x,y,w,h=mon(g,5,0,21,15,led="b")
    g.R(x,y,w,h,"g");g.R(x,y+h-2,w,2,"e");g.S(x+1,y+h-2,"a.k..3","a.k..3") ;g.p(x+13,y+h-2,"a");g.p(x+13,y+h-1,"a")
    g.R(x+3,y+1,8,4,"v");g.R(x+3,y+1,8,1,"u");g.S(x+4,y+3,"333.mm")
    g.R(9,15,13,1,"h")
    g.R(2,16,28,1,"v");g.R(1,17,30,2,"d");g.S(20,17,"hhhhhhh");g.p(28,18,"b")
    g.R(1,19,30,1,"e");g.R(1,20,30,6,"d")
    g.R(3,20,18,1,"m");
    for i in (7,12,17): g.p(i,20,"d")
    for j in range(4): g.R(3,21+j,18,1,"vf" if j%2 else "fv");g.R(23,21+j,3,1,"fv" if j%2 else "vf");g.R(27,21+j,3,1,"vf" if j%2 else "fv")
    g.R(22,20,8,1,"f");g.R(8,24,9,1,"v");g.R(3,24,5,1,"f") 
    g.R(0,26,32,1,"f");g.R(1,27,30,1,"i")
@icon("Thomson")
def _(g):
    x,y,w,h=mon(g,3,0,21,16,body="f",top="e",side="g",led="m")
    g.R(x,y,w,h,"3");g.R(x+1,y+1,w-2,h-2,"6");g.S(x+2,y+2,"1.1.111","111.1.1","1.1.111") if 0 else None
    g.S(x+2,y+2,"111.11.1");g.S(x+2,y+4,"11.111");g.p(x+2,y+6,"1")
    g.R(8,16,12,1,"h")
    g.R(3,18,20,1,"g");g.R(2,19,22,6,"i");g.R(2,19,22,1,"h")
    for j in range(4): g.R(4,20+j,15,1,"ie" if j%2 else "ei")
    g.R(7,23,8,1,"e");g.S(20,20,"mm.","","kk.","kk.") ;g.R(1,25,24,1,"0");g.R(2,26,22,1,"h")
    # the light pen on the screen, its lead back to the machine
    g.S(17,9,"v","hvv",".hdd","..hdd","...hdd","....hdd",".....hdd","......hmm",".......hgg","........hh",".........h",".........h",".........h","........h",".......h")
@icon("Timex 2048")
def _(g):
    g.paste("ZX Spectrum",4,0,(0,0,23,17),{"k":"i","j":"i","l":"i"})
    for i in range(23):
        for j in range(3):
            if g.g[j][4+i]!=".": g.p(4+i,j,"ghi"[j])
    g.R(5,4,15,9,"0");g.R(6,5,13,7,"1");g.S(6,5,"55.555.5555..",".............","m5m5m.uu.rrr.","m5m5m.uu.r.r.","m5m5m.uu.rrr.",".............","vvvv.vv.vv...")
    g.R(9,17,13,1,"h")
    g.R(3,19,26,1,"v");g.R(2,20,28,8,"e");g.R(29,20,1,8,"f");g.R(3,20,26,1,"f");g.S(4,20,"iiiiiiii")
    for j in range(4): g.R(4+(j%2),22+j,20,1,"hf")
    g.R(8,26,12,1,"h");g.R(26,22,3,4,"h");g.S(26,24,"mub")
    g.R(2,28,28,1,"g");g.R(3,29,26,1,"i")
@icon("Minitel")
def _(g):
    g.R(5,0,20,1,"u");g.R(4,1,22,16,"t");g.R(4,1,1,16,"u");g.R(25,1,1,16,"j")
    g.R(6,2,16,12,"j");g.R(7,3,14,10,"0")
    g.S(8,4,"vvv","e.e") if 0 else None
    for k,c in enumerate("3615"): pass
    g.S(7,4,"vv.vv.v.vvv.",".v.v..v.v...","vv.vv.v.vv..",".v.vv.v...v.","vv.vv.v.vv..") if 0 else None
    g.R(6,2,18,12,"j");g.R(7,3,16,10,"0");g.T(8,4,"3615","v")
    g.R(8,10,14,1,"g");g.R(8,11,9,1,"e")
    g.R(5,15,20,1,"j");g.p(23,15,"b");g.R(6,17,18,1,"j")
    g.trap(4,18,22,"utttttt")
    for j in range(5): g.R(4-j//2,19+j,21+(j//2)*2,1,"jv" if j%2 else "vj")
    for j in range(5): g.R(20,19+j,2,1,"t")
    g.R(22,19,3,1,"a");g.R(8,23,9,1,"v")
    g.R(-1,25,33,0,"0");g.R(0,25,30,1,"j");g.R(1,26,28,1,"i")
@icon("ZX81")
def _(g):
    # a small black and white set: white screen, the K cursor
    g.S(9,0,"f.....f",".f...f.","..f.f..")
    g.R(4,3,22,1,"g");g.R(3,4,24,14,"h");g.R(3,17,24,1,"i");g.R(5,5,16,11,"i");g.R(6,6,14,9,"v")
    g.R(7,9,5,5,"0") if 0 else None
    g.R(6,8,7,7,"0");g.S(7,9,"v..v","v.v.","vv..","v.v.","v..v")
    g.S(23,6,"ff","ff","","gg","","gg") ;g.R(6,18,3,1,"i");g.R(21,18,3,1,"i")
    g.trap(9,20,14,"hii")
    g.R(6,22,20,6,"i");g.R(7,22,3,1,"m") if 0 else None;g.R(18,21,5,1,"m")
    g.R(7,23,18,4,"0")
    for j in range(4):
        for i in range(9): g.p(7+i*2+(j%2),23+j,"f")
    g.R(5,28,22,1,"h");g.R(6,29,20,1,"0")
@icon("TRS-80")
def _(g):
    g.R(6,0,20,1,"v");g.R(5,1,22,15,"f");g.R(5,1,1,15,"e");g.R(26,1,1,15,"g");g.R(6,2,17,12,"i");g.R(7,3,15,10,"0")
    g.S(8,4,"vvv.vv.vv","","v.......","","vvvv..vv","vv..vvvv","vvvv..vv","") 
    g.S(24,3,"h","h",".","h","h",".",".","m");g.R(5,15,22,1,"g");g.R(10,16,12,1,"h")
    g.trap(3,17,26,"vef");g.R(1,19,30,6,"f");g.R(2,19,28,5,"i")
    for j in range(4): g.R(3,20+j,18,1,"0g" if j%2 else "g0");g.R(23,20+j,6,1,"g0" if j%2 else "0g")
    g.R(8,23,9,1,"g");g.p(28,18,"m");g.R(4,18,8,1,"h")
    g.R(0,25,32,1,"e");g.R(0,26,32,1,"g");g.R(1,27,30,1,"i")
def scr(g,h=28):
    g.R(1,0,30,1,"g");g.R(0,1,32,h-2,"h");g.R(1,h-1,30,1,"i");g.R(1,1,30,h-2,"0")
@icon("AGI")
def _(g):
    scr(g)
    P=["555555555555555","5555555555m5555","5vv5555555mm555","vvvv5m5555g5555","55555mm55fff5m5","55555g5555f55mm","5555fff5ffffff5","bb555f5gf0ff0fb","bbbbbffffffffff","bbbbbf0ffnnff0f","bb9bbffffnnffff","bbbbbbbbbuubbbb","b9bbbbbbuuubb9b"]
    for j,r in enumerate(P):
        for i,c in enumerate(r[:15]): g.R(1+i*2,1+j,2,1,c)
    g.R(1,14,30,2,"b");g.R(15,14,6,1,"u");g.R(11,15,8,1,"u")
    g.R(1,16,30,10,"0");g.T(3,19,">","v");g.T(8,19,"LOOK","v");g.R(25,19,3,5,"v")
@icon("SCI")
def _(g):
    scr(g,30);g.R(1,1,30,2,"v");g.S(3,1,"mm.00.000","mm.00.000")
    ramp=["1","1p","p","pn","n","nm","m","mk","k","kl","l","lu"]
    for j,c in enumerate(ramp): g.R(1,3+j,30,1,c if (j%2==0 or len(c)==1) else c)
    for j in range(12):
        for i in range(30):
            c=ramp[j];g.p(1+i,3+j,c[(i+j)%len(c)])
    g.S(11,9,"...uuuu...",".uuuuuuuu.","uuuuvvuuuu","uuuvvvvuuu","uuuvvvvuuu","uuuvvvvuuu")
    for j in range(13):
        for i in range(30): g.p(1+i,15+j,"1" if (i+j)%2 else ("2" if j<7 else "0"))
    for j,(a,b) in enumerate([(11,10),(12,8),(10,9),(13,6),(12,8),(14,4),(13,6),(15,3)]):
        for i in range(b):
            if (i+j)%2==0: g.p(a+i,15+j,"l" if j<4 else "k")
    for j,r in enumerate(["o","ooo","oooo.o","oooooooo","oooooooooo"]): g.S(1,10+j,r.replace("o","0"))
    for j,r in enumerate([".....0",".0..000","000000000"]): g.S(31-len(r),12+j,r)
@icon("SCUMM")
def _(g):
    scr(g,30);g.R(1,1,30,14,"1")
    g.S(3,2,"4....4........4......","","......4..........4","","4")
    g.S(20,3,".uuuu.","uuuuuu","uuuuuu","uuuuuu",".uuuu.")
    g.R(1,11,30,4,"2");g.S(20,11,"u.uuuu.u","..uuuu","...uu.u")
    for j,r in enumerate(["....h....","...hh.....",".hhhhh.....","hhihhhhh....","hiihhhhhhh..","iiihhhihhhhh","iiiihhiihhhhhhh"]): g.S(1,7+j,r)
    g.S(5,5,"mkk","kkk",) ;g.S(5,4,".u");g.R(6,6,1,1,"u")
    g.R(1,14,14,1,"i");g.R(1,15,30,1,"0")
    g.R(4,16,24,1,"5")
    for j in range(3):
        for i,w in enumerate([(5,4),(6,5),(4,6)][j] if 0 else (5,5)): g.R(2+i*8,19+j*3,[[6,4],[4,6],[5,5]][j][i],2,"q")
    g.R(10,19,4,2,"r")
    for i in range(3):
        for j in range(2): g.R(18+i*4,19+j*4,3,3,"p")
    g.S(18,19,".u.","uku",".u.");g.S(22,19,"..v",".v.","j..");g.S(26,19,"bb.","bbb",".b.") 
for n,f in D.items():
    g=G();f(g);g.save(n)
print(len(D))

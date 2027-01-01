"""EP10.10: the sunset of 10.07 as a sixel picture: the EXPORT window (COLORS, DITHER %, SCALE), cat in a real terminal (xterm as a VT340), the .six opened again and over the modem, the command line."""
import importlib.util, os, subprocess
from PIL import Image
from cards import code, window
TITLE = '10.10 - Sixel, pixels in a terminal'
TOP = (380, 1190)
LEARN = ['What sixel is', '16 colors or 256', 'Dither and scale', 'See it in a terminal', 'At modem speed']
NEXT = ['Over the modem', 'Art for old computers', 'EXPORT, one window for all']
COLORS = dict(K='#14141c', G='#50506e', O='#f0965a', P='#a0508c', Y='#fff0a0', S='#26265a', W='#e0e4ec')
ART = """
GGGGGGGGGGGGGGGG
GKKKKKKKKKKKKKKG
GKWKWWKKKKKKKKKG
GKKKKKKKKKKKKKKG
GKSSSSSSSSSSSKKG
GKPPPPPPPPPPPKKG
GKPPPPYYYPPPPKKG
GKOOOYYYYYOOOKKG
GKOOOYYYYYOOOKKG
GKSSSSYYYSSSSKKG
GKSSSYYYYYSSSKKG
GKKKKKKKKKKKKKKG
GKWKWKKKKKKKKKKG
GKKKKKKKKKKKKKKG
GGGGGGGGGGGGGGGG
................""".split()


def sunset():
    s = importlib.util.spec_from_file_location('ep1007', os.path.join(os.path.dirname(os.path.abspath(__file__)), '10.07.py')); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m.sunset()


def before(d):
    d.picture(sunset(), 'sunset'); os.makedirs(d.home + '/six', exist_ok=True); d.move((1500, 1350))


def terminal(d, six, out):
    """What xterm shows of it, as the VT340 it can be, on a screen of its own."""
    run = ('xterm -ti vt340 -xrm "XTerm*decTerminalID: vt340" -xrm "XTerm*numColorRegisters: 256" -fn "-misc-fixed-medium-r-normal--15-140-75-75-c-90-iso10646-1" -bg "#14161c" -fg "#e0e4ec" -cr "#e0e4ec" -geometry 62x18+0+0 -b 4 -bw 0 '
           '-e bash -c \'echo "$ cat $(basename "$1")"; cat "$1"; echo; printf "$ "; sleep 20\' x "$1" & P=$!; sleep 3; scrot -o "$2"; kill $P')
    subprocess.run(['xvfb-run', '-a', '-s', '-screen 0 620x320x24', 'bash', '-c', run, 'x', six, d.home + '/term.png'], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    window(out, 'xterm', Image.open(d.home + '/term.png').convert('RGB').crop((0, 0, 566, 278)), 1); return out


def film(d):
    p = d.px; w = d.win; up = (380, 60)
    def put(name, n): d.click(w(name, .2)); d.wait(.3); d.key('ctrl+a'); d.type(str(n), 160); d.key('Tab'); d.wait(1.6)
    d.say('A terminal shows letters. But some can show *pictures* as well: real pixels, sent as text. That is ==sixel==.', at=p(200, 100), box=TOP); d.wait(2)
    d.say('The DEC VT340 did it in 1987. Each letter is six pixels, one above the other. Six pixels: a *sixel*.', box=TOP, tail=False); d.wait(3)
    d.say('FILE > MORE EXPORTS > ==EXPORT SIXEL==. The window says how large the file will be.', box=up, tail=False); d.run('EXPORT SIXEL'); d.wait(3)
    d.say('256 colors at most. The old VT340 had *16*: COLORS 16. The file is much smaller, and the sky gets stripes.', at=w('COLORS'), box=up); put('COLORS', 16); d.wait(2)
    d.say('==DITHER %== mixes the 16 in small dots, as much as you say. 60: the sky is soft again.', at=w('SIXDITHER'), box=up); put('SIXDITHER', 60); d.wait(2.4)
    d.say('But look at the *size*: three times as large. A row of equal pixels is packed into one short code (RLE), dots are not. Small file? Few colors, no dither.', at=w('RESET', 2.4, 1), box=(1240, 1235)); d.wait(3)
    d.say('Too small on your screen? ==SCALE== makes each pixel 2, 3, up to 8 times as large.', at=w('SCALE'), box=up); d.wait(3)
    d.say('EXPORT. The name ends in *.six*.', at=w('OK'), box=up); d.click(w('OK')); d.save_as(d.home + '/six/sunset.six', 60); d.wait(1.6); d.hush()
    with d.cut(): shot = terminal(d, d.home + '/six/sunset.six', d.home + '/cards/term/term.png')
    d.say('Now a real terminal, xterm. `cat sunset.six`, and there it is, between the lines.', box=(1300, 1130), tail=False); d.show(shot, 6); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.4); d.open(d.home + '/six/sunset.six'); d.move((1500, 1350)); d.wait(1)
    d.say('DRAW opens a .six like any picture. And `.` on the number pad sends it over a *modem*: one color after the other, in bands of six rows.', box=TOP, tail=False); d.key('KP_Decimal'); d.wait(4); d.say('At 2400 baud a picture takes its time. `Up` is a faster modem.', at=d.modem('SPEED'), box=TOP); d.key('Up', 2, .4); d.wait(7); d.hush(); d.wait(3)
    with d.cut(): d.key('Escape'); d.wait(.5); c = d.home + '/cards/cmd/cmd.png'; code(c, 'A TERMINAL', ['$ DRAW sunset.png --export sunset.six \\', '      --export-set COLORS=16 --export-set DITHER=60', '$ cat sunset.six'], app='')
    d.say('Many pictures? The *command line* does it too, without a window.', box=(1300, 1130), tail=False); d.show(c, 5)

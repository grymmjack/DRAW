"""EP6.08: a UNICODE page: halves to dots, any color, symbols two cells wide, a .utf8ans that a terminal shows (xterm, for real, on the film's own display)."""
import os, subprocess, time
from PIL import Image
TITLE = '6.08 - Unicode art for your terminal'
TOP = (1000, 170)
LOW = (1400, 1160)
LEARN = ['Any color in a cell', 'Finer parts of a cell', 'Thousands of symbols', 'Find one by number', 'Show it in a terminal']
NEXT = ['A picture becomes text', 'ANSI art, your first screen', 'Shade like an ANSI artist']
SKY = ('2a1e5c', '6a2a78', 'b83a78', 'f0605a', 'ffa050')
COLORS = dict(A='#2a1e5c', B='#6a2a78', C='#b83a78', D='#f0605a', E='#ffa050', S='#ffe890', N='#dce8ff', W='#ffffff', K='#1c2848')
ART = """
AAAAAAAAAAAAAAAA
AAWAAAAAAAAAWAAA
AAAAAAAAAAAAAAAA
BBBBBBBBBBBBBBBB
BBBBBBWBBBBBBBBB
BBBBBBBBBBBBBBBB
CCCCCCCCCCCCCCCC
CCCCCCSSSSCCCCCC
CCCCCSSSSSSCCCCC
DDDDSSSSSSSSDDDD
DDDDSSSSSSSSDDDD
EEEESSSSSSSSEEEE
NNNNNNNNNNNNNNNN
NNKNNNNNNNNNNKNN
NNNNNNNNNNNNNNNN
NNNNNNNNNNNNNNNN""".split()


def before(d): d.picture(Image.new('RGBA', (320, 200), '#101028'), 'PAGE')


def terminal(d, f):
    "The file in xterm, as a picture (the program xterm runs on the display DRAW has here: nobody sees it)."
    q = subprocess.Popen(['xterm', '-fa', 'DejaVu Sans Mono', '-fs', '18', '-geometry', '80x28+0+0', '-bg', 'black', '-fg', '#c0c0c0', '-e', 'bash', '-c',
                          f'printf "$ cat sunset.utf8ans\\n"; cat "{f}"; printf "\\033[0m\\n$ "; sleep 7'], env=d.env)
    time.sleep(3); at = os.path.join(d.home, 'terminal'); os.makedirs(at, exist_ok=True); png = os.path.join(at, 'terminal.png')
    subprocess.run(['scrot', '-o', '-u', png], env=d.env, check=True); q.wait(); return png


def film(d):
    c = d.cell; t = d.txp; w = d.win; sheet = lambda i: t('SHEET', fx=(i % 8 + .5) / 8, fy=(i // 8 + .5) / 9)
    def color(code, gap=60): d.right_click(d.swatch()); d.wait(1); d.click(w('HEX')); d.key('ctrl+a'); d.type(code, gap); d.wait(.4); d.click(w('OK')); d.wait(.4)
    def band(a, b, spd=.6): d.stroke([d.px(0, a * 16 + 3), d.px(639, b * 16 + 13)], spd)
    def arch(y): d.stroke([c(8, y + 4, 1), c(24, y + 1), c(40, y), c(56, y + 1), c(72, y + 4, 1)], 1.1)
    d.say('A terminal of *today* can do more than old DOS: 16 million colors, thousands of characters. `Ctrl+N`, SYSTEMS, ==UNICODE==.', box=(420, 130), tail=False); d.key('ctrl+n'); d.wait(1.2)
    with d.cut(): d._dont_save()
    d.click(d.field('TAB1')); d.wait(1); d.double_click(d.system('UNICODE 80X25')); d.wait(2.4); d.hush()
    with d.cut(): d.click((2136, 723)); d.wait(.6); d.key('ctrl+m'); d.wait(.5); d.key('Escape', 2); d.move((1500, 760)); d.wheel(True, 2); d.wait(.6); d.key('b'); d.click(t('PAL12')); d.wait(.4)
    d.say('DRAW BY says how fine the brush is. HALF: two parts in a cell.', at=t('RES'), box=TOP); d.pick(t('RES'), 0); d.wait(.4); arch(1); d.wait(.6)
    d.say('QUAD has four, OCTANT eight. The same curve, smoother each time.', at=t('RES'), box=TOP); d.pick(t('RES'), 1); d.wait(.3); arch(6); d.pick(t('RES'), 3); d.wait(.3); arch(11); d.wait(.6)
    d.say('BRAILLE makes it of dots. HALF, QUAD and BRAILLE show *everywhere*, OCTANT only with the newest fonts.', at=t('RES'), box=TOP); d.pick(t('RES'), 4); d.wait(.3); arch(16); d.wait(1.6)
    d.say('Back with `Ctrl+Z`, and QUAD, for a sunset. A right-click on the color in the status bar: any color there is.', at=d.swatch(), box=LOW); d.key('ctrl+z', 4, gap=.3); d.pick(t('RES'), 1); d.wait(.4); color(SKY[0], 110); d.key('shift+r'); d.wait(.4); band(0, 4, .7); d.wait(.4)
    d.say('Violet, pink, red, orange. ANSI has none of them.', at=c(60, 8), box=LOW)
    with d.fast(3):
        for i, (a, b) in enumerate(((5, 8), (9, 11), (12, 14), (15, 17))): color(SKY[i + 1]); band(a, b)
    d.wait(.5)
    d.say('`Shift+C`, a sun, and snow in front of it.', at=c(40, 13), box=LOW); color('ffe890'); d.key('shift+c'); d.wait(.4); d.stroke([c(28, 9, 0), c(52, 20, 1)], .9); color('dce8ff'); d.key('shift+r'); d.wait(.3); band(18, 24, .8); d.wait(.6)
    d.say('Now symbols, on a layer of their own: the PAGE tab, + LAYER. No color behind them, so the sky stays.', at=t('TAB:PAGE'), box=TOP); d.click(t('NEWLAYER', tab='PAGE')); d.wait(1); color('ffffff'); d.right_click(d.clear_chip()); d.wait(.5)
    d.say('On the DRAW tab PAGE lists every kind of character: DINGBATS.', at=t('TAB:DRAW'), box=TOP); d.click(t('TAB:DRAW')); d.click(c(10, 2)); d.wait(.4); d.pick(t('PAGE'), 15); d.wait(1)
    d.say('A ==snowflake==. A click types it. It is as wide as two letters.', at=sheet(68), box=TOP)
    for a, b in ((10, 2), (30, 5), (62, 1), (70, 6), (20, 8)): d.click(c(a, b)); d.wait(.2); d.click(sheet(68)); d.wait(.3)
    d.wait(.4)
    d.say('Or by its number: U+..., 2603, and there is the *snowman*.', at=t('CODE'), box=TOP); d.click(c(18, 20)); d.wait(.3); d.click(t('CODE')); d.wait(.9); d.type('2603', 160); d.key('Return'); d.wait(1); color('1c2848')
    for a in (18, 58): d.click(c(a, 20)); d.wait(.2); d.click(sheet(3)); d.wait(.4)
    d.wait(.6)
    d.hush(); d.move(c(30, 23))
    with d.near(c(18, 20), 3): d.wait(1.6)
    d.say('File > SAVE AS, and the name ends in ==.utf8ans==.', box=TOP, tail=False); at = os.path.join(d.home, 'unicode'); os.makedirs(at, exist_ok=True); f = os.path.join(at, 'sunset.utf8ans'); d.key('ctrl+shift+s'); d.save_as(f, 14); d.wait(1.2); d.hush()
    with d.cut(): d.picture(Image.open(terminal(d, f)).convert('RGB'), 'terminal')
    d.say('And this is a terminal. `cat sunset.utf8ans`, nothing more. *No picture file, only text.*', box=(420, 110), tail=False); d.move((2300, 1000)); d.wait(4)

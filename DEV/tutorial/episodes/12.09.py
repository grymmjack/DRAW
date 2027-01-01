"""EP12.09: what was made in the STYLE MAP becomes a theme of its own: the line in DRAW.cfg, a folder with a THEME.CFG of a few lines, and there it is among the looks."""
import os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import ok, into, PIC, LOW, TOP, OFF
import style
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
TITLE = '12.09 - A theme to give away'
LEARN = ['Make your colors', 'Find them in a file', 'A theme in four lines', 'Choose it', 'Give it to a friend']
NEXT = ['DRAW in your own colors', 'Workspaces', 'Where to go from here']
COLORS = dict(k='#1e1e28', r='#e6503c', R='#a03228', y='#ffd250', o='#dc9628', w='#e6e6f0')
ART = """
....yy....yy....
...yooy..yooy...
...yo.yyyy.oy...
....yyyooyyy....
.kkkkkkyykkkkkk.
.krrrrryyrrrrrk.
.krrrrryyrrrrrk.
.kkkkkkyykkkkkk.
..kRRRRyyRRRRk..
..kRRRRyyRRRRk..
..kyyyyyyyyyyk..
..kyyyyyyyyyyk..
..kRRRRyyRRRRk..
..kRRRRyyRRRRk..
..kRRRRyyRRRRk..
..kkkkkkkkkkkk..""".split()
MINE = os.path.join(ROOT, 'ASSETS/THEMES/OCEAN')
LINE = 'BACKGROUND=10303C,ACCENT=FFB45A'


def before(d):  # (made by this film, and gone when it is over; DRAW looks for themes once, so it has to be there now)
    if os.path.isdir(MINE): shutil.rmtree(MINE)
    os.mkdir(MINE); open(MINE + '/THEME.CFG', 'w').write('# OCEAN: deep water and lamps\n\nBASE=DARK\nCOLORS=' + LINE + '\n'); style.before(d)


def film(d):
    import cards
    m = d.smap
    try:
        d.say('You made a look that others should have, too? Make it a *theme*. First the colors: STYLE MAP, EVERYTHING.', box=TOP, tail=False); into(d, 1, 2)
        d.say('Two are enough for a start. BACKGROUND: 10303C. ACCENT: FFB45A. And ==OK==.', at=m('color:BACKGROUND'), box=PIC); d.paint('BACKGROUND', '10303C'); d.wait(1); d.paint('ACCENT', 'FFB45A'); d.wait(1.8); ok(d); d.hush()
        with d.cut(): f = d.home + '/c1/cfg.png'; secs = cards.code(f, 'DRAW.cfg', ['THEME=DEFAULT', 'THEME_COLORS=DEFAULT:' + LINE], new=(1,), top=210)
        d.say('DRAW keeps them in its settings file, ==DRAW.cfg==: the name of the theme, then your colors.', box=(1000, 900), tail=False); d.show(f, secs + 2.5); d.hush()
        with d.cut(): f = d.home + '/c2/theme.png'; secs = cards.code(f, 'ASSETS/THEMES/OCEAN/THEME.CFG', ['# OCEAN: deep water and lamps', '', 'BASE=DARK', 'COLORS=' + LINE], new=(2, 3), each=1.4)
        d.say('A theme is a *folder* in ASSETS/THEMES with a file ==THEME.CFG==. BASE: the theme it starts from. COLORS: what you just saw. That is all!', box=(1000, 900), tail=False); d.show(f, secs + 3.5); d.hush()
        with d.cut(): d.key('Escape'); d.wait(.6); style.before(d); into(d, 4, 2); d.click(m('look:DARK')); d.wait(1.5); ok(d)
        d.say('Start DRAW again. STYLE MAP, EVERYTHING, LOOKS: there is *OCEAN*, between the others.', box=TOP, tail=False); into(d, 4, 2)
        d.say('A click, and it is on. On DARK, with your two colors.', at=m('look:OCEAN'), box=PIC); d.click(m('look:OCEAN')); d.wait(3); ok(d); d.wait(1)
        d.hush(); d.card('Give it away', ['Zip the folder OCEAN', 'Your friend puts it into ASSETS/THEMES', 'DRAW again, and choose it'])
    finally:
        with d.cut(): d.key('Escape'); d.wait(.4); into(d, 4, 2); d.click(m('look:DEFAULT')); d.wait(1); ok(d); shutil.rmtree(MINE)

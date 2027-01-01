"""EP13.04: colors: the color window, typed, from the palette, from the screen, copied; and a family of eight in one line of THEME.CFG."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.04 - Warm colors'
LEARN = ['Pick a color', 'Take it from your palette', 'Take it from the screen', 'Copy a value', 'A family of eight']
NEXT = ['Draw your first icon', 'Eight icons, one style', 'Save, and go back in time']
BOX = (760, 560)
ROWS = ['# CAMPFIRE: a warm night outside', '', "#  (the next two rows are one long line)", 'COLORS=BACKGROUND=241A2C,BUTTON=5A3A2C,FIELD=17101C,LINE=7E5540,', '       TEXT=FFF4DC,ACCENT=FFB43C,SELECTED=8C3A1E,MENU_BAR=3A2430,ICONS=1', '', '[WINDOW]']


def first(home): camp.theme()


def before(d): camp.scene(d); camp.on(d); d.click(camp.node(d, 'MENU BAR', .7)); d.wait(1); camp.row(d, 'MENU_BAR_BG'); d.move(OFF)


def film(d):
    v = lambda n, part='swatch': camp.val(d, n, part)
    d.say('The menu bar is picked. A color has a little square. Click it, and the *color window* opens.', at=v('MENU_BAR_BG'), box=(700, 290)); d.click(v('MENU_BAR_BG')); d.wait(2)
    d.click(d.win('HEX', of='.clw')); d.key('ctrl+a'); d.type('3A2430', 130); d.wait(1); d.key('Return'); d.wait(.8); d.click(d.win('OK', of='.clw')); d.wait(1.5)
    d.say('Or type it: a double-click on the numbers, then `#FFD75A`, and `Enter`. The names of the menus are gold.', at=v('MENU_BAR_FG', 0), box=BOX); camp.typed(d, 'MENU_BAR_FG', '#FFD75A'); d.wait(2)
    d.say('Your *palette* works, too. Take orange, then `Shift` and a click on the square: the line under the menu bar.', at=d.chip(21), box=(560, 1000)); d.click(d.chip(21)); d.wait(.6)
    d.move(v('MENU_BAR_BORDER')); d.hold('Shift_L'); d.click(v('MENU_BAR_BORDER')); d.let_go('Shift_L'); d.wait(2)
    d.say('Now the bar at the bottom. At the end of each row is a *pipette*: it takes a color from anywhere on the screen. From the tent!', at=camp.node(d, 'STATUS BAR', .62), box=(760, 760)); d.click(camp.btn(d, 'INSPECT')); d.wait(.4); d.click(camp.node(d, 'STATUS BAR', .62)); d.wait(1)
    d.click(v('STATUS_BG_COLOR', 'dropper')); d.wait(.8); d.move(d.px(107, 91)); d.wait(1); d.click(d.px(107, 91)); d.wait(2)
    d.say('The same color for another part: click the row, `Ctrl+C`. Pick the other part, click its row, `Ctrl+V`.', at=camp.row(d, 'STATUS_BG_COLOR'), box=BOX); d.click(camp.row(d, 'STATUS_BG_COLOR')); d.key('ctrl+c'); d.wait(1)
    d.click(camp.btn(d, 'INSPECT')); d.wait(.4); d.click(camp.node(d, 'EDIT BAR', .5, .985)); d.wait(1); d.click(camp.row(d, 'ICON_BAR_BG')); d.key('ctrl+v'); d.wait(2.5)
    d.say('But 400 colors, one by one? No. Most of them come from *eight*. A theme can name these eight in one line, and DRAW mixes the others.', box=MID, tail=False); d.move(OFF); d.wait(3)
    with d.cut(): d.hush(); camp.on(d, False); f = d.home + '/c1/cfg.png'; secs = cards.code(f, 'ASSETS/THEMES/CAMPFIRE/THEME.CFG', ROWS, new=(0, 2, 3, 4), each=1.3)
    d.say('==CFG== opens the file THEME.CFG. Write this line above the first section. Background, button, field, line, text, accent, selected, and the menu bar. ICONS=1 warms the gray icons as well.', box=(1000, 820), tail=False); d.show(f, secs + 5); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); camp.scene(d); camp.on(d); d.wait(.5)
    d.say('Save the file, and watch. DRAW sees it, and reads it again.', at=camp.btn(d, 'CFG'), box=(760, 200)); d.move(camp.btn(d, 'CFG')); d.wait(1)
    t = open(camp.CFG, encoding='latin-1').read(); open(camp.CFG, 'w', encoding='latin-1').write('# CAMPFIRE: a warm night outside\n\nCOLORS=' + campart.COLORS + '\n\n' + t); d.wait(5)
    d.say('That is a campfire. And what you set by hand stays as you set it: first the eight, then the exceptions.', box=MID, tail=False); d.move(OFF); d.wait(3.5)
    d.say('You can find your eight with the mouse, too: in EDIT > STYLE MAP. DRAW keeps them in DRAW.cfg, after THEME_COLORS. Copy that line from there.', box=MID, tail=False); d.wait(3)
    d.hush()
    with d.cut(): camp.on(d, False)


import cards

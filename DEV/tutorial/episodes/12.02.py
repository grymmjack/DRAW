"""EP12.02: a part of DRAW is clicked in the STYLE MAP and gets colors: the menu bar, the area around the canvas; readable text, X, UNDO."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, PIC, LOW, TOP, OFF
TITLE = '12.02 - Click a part, give it a color'
LEARN = ['Click what you mean', 'Give it a color', 'Text stays readable', 'Around your picture', 'Let a color go']
NEXT = ['One part, a group, all', 'Turn all colors at once', 'Buttons, lists, windows']
COLORS = dict(k='#1e1e28', b='#1e50a0', B='#3c78dc', w='#e6e6f0', g='#8c8c96', y='#ffd250', o='#dc8c28')
ART = """
kkkkkkkkkkkkkkkk
kbbbbbbbbbbbbbbk
kbwwbwwbwwbbbbbk
kkkkkkkkkkkkkkkk
kgkwwwwwwwwwwkgk
kgkwwwwwwwwwwkgk
kgkwwyywwwwwwkgk
kgkwyyyywwwwwkgk
kgkwyyyywkwwwkgk
kgkwwyywwkkwwkgk
kgkwwwwwwkykwkgk
kgkwwwwwwkyykkgk
kkkkkkkkkkyyykkk
.........kykk...
.........kk.k...
................""".split()


def film(d):
    m = d.smap
    d.say('Only *one* part of DRAW in another color? EDIT > ==STYLE MAP==.', box=TOP, tail=False); into(d)
    d.say('The names stand at the picture. Go over it ... and click what you mean: the ==MENU BAR==.', at=m('part:MENU BAR', .7), box=PIC); d.glide([m('part:TOOLBOX'), m('part:LAYERS'), m('part:MENU BAR', .7)], 2.6); d.wait(.6); d.click(m('part:MENU BAR', .7)); d.wait(1.6)
    d.say('At the right are its colors. A click on the one beside ==BACKGROUND==.', at=m('color:BACKGROUND'), box=PIC); d.click(m('color:BACKGROUND')); d.wait(1.6)
    d.say('The color window. Choose one, or type it: 1E50A0, a blue. *Enter*.', box=(300, 1000), tail=False); d.click(d.win('HEX', of='.clw')); d.key('ctrl+a'); d.type('1E50A0', 160); d.wait(1.6); d.key('Return'); d.wait(.8)
    if d._up('.clw', 'CLW 1'): d.key('Return')
    d.wait(1.6)
    d.say('The menu bar is blue, and its row says ==OWN COLOR==. All the rest is as it was.', at=m('part:MENU BAR', .5), box=PIC); d.wait(2.4)
    d.say('Now very light: FFE9A0. The letters turn *dark* by themselves. Text stays readable, whatever you take.', at=m('part:MENU BAR', .3), box=PIC); d.paint('BACKGROUND', 'FFE9A0'); d.wait(2.4)
    d.say('Not that one. ==UNDO==, or `Ctrl+Z`, goes back a step.', at=m('UNDO'), box=PIC); d.click(m('UNDO')); d.wait(2)
    d.say('What is around your picture is a part, too: ==AROUND CANVAS==, in the list. A calm dark blue: 182030.', at=m('list:AROUND CANVAS'), box=PIC); d.click(m('list:AROUND CANVAS')); d.wait(1.4); d.paint('BACKGROUND', '182030'); d.wait(2)
    d.say('Too much? ==X== lets a color go: the part looks as before.', at=m('let go:BACKGROUND'), box=PIC); d.click(m('let go:BACKGROUND')); d.wait(2)
    d.say('==OK== keeps it. CANCEL would drop it all.', at=m('OK'), box=PIC); ok(d)
    d.say('There it is, your blue menu bar. DRAW remembers it.', at=(1500, 14), box=TOP)
    with d.near((640, 120), 2): d.wait(2.6)

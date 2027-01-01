"""EP12.01: the twelve themes in the STYLE MAP (EVERYTHING, LOOKS), HOLD: BEFORE, OK, and the same in SETTINGS."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, PIC, LOW, TOP, OFF
TITLE = '12.01 - A new look with one click'
LEARN = ['Open the style map', 'Twelve ready looks', 'Large and clear', 'Compare with before', 'The way back']
NEXT = ['Click a part, color it', 'Turn all colors at once', 'Borrow a look']
COLORS = dict(k='#1e1e28', p='#e0218a', m='#c9f2e6', b='#0055aa', o='#ff8800', g='#33ff66', d='#0a1e0e', v='#7a3cc8', c='#50dcf0')
ART = """
kkkkkkk..kkkkkkk
kpppppk..koooook
kmmmmmk..kbbbbbk
kmpmpmk..kbobobk
kmmmmmk..kbbbbbk
kmmmmmk..kbbbbbk
kkkkkkk..kkkkkkk
................
................
kkkkkkk..kkkkkkk
kgggggk..kccccck
kdddddk..kvvvvvk
kdgdgdk..kvcvcvk
kdddddk..kvvvvvk
kdddddk..kvvvvvk
kkkkkkk..kkkkkkk""".split()


def film(d):
    m = d.smap
    d.say('DRAW is gray, so that your colors look right. But it can look as *you* like it. EDIT > ==STYLE MAP==.', box=TOP, tail=False); into(d)
    d.say('That is DRAW itself, as a large picture. At the right you choose its look. First ==EVERYTHING==.', at=m('LEV_2'), box=PIC); d.click(m('LEV_2')); d.wait(1.6)
    d.say('The tab ==LOOKS==: *twelve* themes. A click, and all of DRAW has it.', at=m('TAB_4'), box=PIC); d.click(m('TAB_4')); d.wait(1.6)
    for look, words in (('CANDY', '*CANDY*: pink, mint and lilac.'), ('WORKBENCH', '*WORKBENCH*: a desktop of 1985.'), ('GREEN-SCREEN', '*GREEN-SCREEN*: an old terminal.'), ('SYNTHWAVE', '*SYNTHWAVE*: neon at night.')):
        d.say(words, at=m('look:' + look), box=PIC); d.click(m('look:' + look)); d.wait(2.6)
    d.say('Hard to read? *HIGH-CONTRAST*: white on black, with bright lines. And *PAPER* is good by day.', at=m('look:HIGH-CONTRAST'), box=PIC); d.click(m('look:HIGH-CONTRAST')); d.wait(3); d.click(m('look:PAPER')); d.wait(2.6)
    d.say('How was it? Hold ==HOLD: BEFORE== down, and let go.', at=m('BEFORE'), box=PIC); d.held(m('BEFORE'), 2.4); d.wait(1)
    d.say('I take SYNTHWAVE, and ==OK==.', at=m('OK'), box=PIC); d.click(m('look:SYNTHWAVE')); d.wait(1.8); ok(d)
    d.say('The menus, the toolbox, the panels: all new. And your picture? Just as it was. Only DRAW changes.', at=d.px(64, 60), box=TOP); d.menu('layer'); d.wait(2); d.key('Escape'); d.move(OFF); d.wait(1)
    d.say('The way back is the same: STYLE MAP, EVERYTHING, LOOKS, *DEFAULT*.', box=TOP, tail=False); into(d, 4, 2); d.click(m('look:DEFAULT')); d.wait(2); ok(d)

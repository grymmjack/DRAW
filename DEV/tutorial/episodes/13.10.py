"""EP13.10: the finished theme given away: what goes into the zip, a friend's DRAW, and what a newer DRAW does with it."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart, cards, style
from camp import ART, COLORS, MID, LOW, OFF
from style import into, ok, PIC, TOP
TITLE = '13.10 - Give your theme away'
LEARN = ['What belongs in it', 'Pack the folder', 'Try it as a stranger', 'Choose it', 'When DRAW gets newer']
NEXT = ['Windows for your BASIC program', 'DRAW in your own colors', 'Where to go from here']


def first(home): camp.theme(colors=True, icons=campart.ICONS, pointer=True, splash=True)  # (the friend has unpacked it; DRAW still is in DEFAULT)


def before(d): camp.scene(d)


def film(d):
    m = d.smap
    with d.cut(): f = d.home + '/c1/dir.png'; secs = cards.code(f, 'ASSETS/THEMES/CAMPFIRE', ['#  THEME.CFG     colors and sizes', '#  IMAGES        eight icons are new, the others are DEFAULT\'s', '#  CURSORS       the pointer of fire', '#  FONTS SOUNDS MUSIC', '#  splash.png    the first picture', '', '#  .history      your old versions: leave them out'], new=(0, 1, 2, 3, 4, 6), each=.9, app='A FOLDER')
    d.say('CAMPFIRE is done. To give it away, give the *folder*. Only .history stays at home.', box=(1000, 900), tail=False); d.show(f, secs + 2); d.hush()
    d.card('Pack it', ['Make a zip of the folder CAMPFIRE', 'Write a line: who made it, for which DRAW', 'Send it, or put it on the web'])
    with d.cut(): camp.scene(d)
    d.say('Now be a *stranger*. This is another DRAW, as it comes. I have unpacked CAMPFIRE into ASSETS/THEMES, and then started it.', box=MID, tail=False); d.wait(3.5)
    d.say('EDIT > STYLE MAP, ==EVERYTHING==, ==LOOKS==: there it is, between the others.', box=TOP, tail=False); into(d, 4, 2); d.wait(1)
    d.say('A click, and ==OK==.', at=m('look:CAMPFIRE'), box=PIC); d.click(m('look:CAMPFIRE')); d.wait(3); ok(d)
    d.say('Wood, fire and a warm night, in a DRAW that has never seen your computer. Try the tools, open a window: is all of it there?', box=MID, tail=False); d.move(d.tool('fill')); d.wait(1.4); d.move(d.tool('spray')); d.wait(1.4); d.move(OFF); d.wait(1)
    d.say('A *newer* DRAW may have new buttons and new colors. What your theme doesn\'t have, it takes from DEFAULT. Nothing to do for you.', box=MID, tail=False); d.wait(3.5)
    d.hush(); d.card('You made a theme', ['Its own colors', 'Its own icons and a pointer', 'Its own first picture', 'Now make one that is *you*'.replace('*', '')])
    with d.cut(): into(d, 4, 2); d.click(m('look:DEFAULT')); d.wait(1); ok(d)

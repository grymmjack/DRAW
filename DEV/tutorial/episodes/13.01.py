"""EP13.01: a copy of DEFAULT to break without fear: the line that starts THEME EDIT, what it makes, what it can't touch."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.01 - A theme of your own'
LEARN = ['Start the theme editor', 'A copy you can break', 'A name for it', 'Where its files are', 'Back to DEFAULT']
NEXT = ['Look inside DRAW', 'Change it while you watch', 'Draw your first icon']
LINE = 'DRAW --theme-edit --theme-name CAMPFIRE --theme-edit-base DEFAULT'


def first(home): camp.clear()


def before(d): camp.scene(d)


def film(d):
    import cards
    d.say('A theme is the whole look of DRAW: its colors, sizes, pictures, fonts and sounds. In this chapter we make one: *CAMPFIRE*.', box=MID, tail=False); d.wait(3)
    with d.cut(): d.hush(); f = d.home + '/c1/term.png'; secs = cards.code(f, 'A TERMINAL - IN THE FOLDER OF DRAW', [LINE, '', "#  --theme-edit        start with the theme editor", "#  --theme-name        what your theme is called", "#  --theme-edit-base   the theme it starts from, as a copy"], new=(0, 2, 3, 4), each=1.5, app='')
    d.say('Start DRAW with this line. On Windows it is DRAW.exe, on Linux and a Mac ./DRAW.', box=(1000, 800), tail=False); d.show(f, secs + 3); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); camp.scene(d); camp.on(d, pick=False)
    d.say('The picture is the same. But there is something new at the right: the *inspector*. It shows what DRAW is made of.', at=camp.btn(d, 'SCALE'), box=(760, 200)); d.wait(3)
    d.say('Its title says what you edit: CAMPFIRE. A name that is not there yet is made from the base. Next time it is opened again, as you left it.', at=(1930, 50), box=(760, 200)); d.wait(4)
    with d.cut(): d.hush(); camp.on(d, False); f = d.home + '/c2/dir.png'; secs = cards.code(f, 'ASSETS/THEMES/CAMPFIRE', ["#  THEME.CFG      every color and every size, with a comment", "#  IMAGES         the icons of all bars and windows", "#  CURSORS        the pointers", "#  FONTS          the letters", "#  SOUNDS MUSIC   what you hear", "#  splash.png     the picture when DRAW starts"], new=range(6), each=.9, app='A FOLDER')
    d.say('It is a folder beside the others, ASSETS/THEMES/CAMPFIRE. All of it is yours: text and PNG pictures.', box=(1000, 860), tail=False); d.show(f, secs + 2); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); camp.scene(d); camp.on(d, pick=False)
    d.say('==DIR== in the inspector opens that folder. DEFAULT is not touched, whatever you do here. So be brave!', at=camp.btn(d, 'DIR'), box=(760, 260)); d.move(camp.btn(d, 'DIR')); d.wait(3.5)
    d.say('And back? Start DRAW as always, without that line: it comes up in the theme from your settings.', box=MID, tail=False); d.move(OFF); d.wait(3)
    d.hush()
    with d.cut(): camp.on(d, False)

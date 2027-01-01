"""EP14.04: the first form: planet.html with a title and a button, and the 20 lines of BASIC that show it."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.04 - Your first form'
LEARN = ['A form is a web page', 'Load it with one line', 'The loop', 'The two lines at the end', 'When it says 0']
NEXT = ['Sliders move a planet', 'Buttons do something', 'Rows that line up']
GRAB = True
B = bas(4); SAY = (370, 1130)


def before(d): d.desk = Desk(d); d.desk.show(full('planet.html', html(4).rstrip().split('\n'), 'html', k=6)); d.move((2200, 1270))


def film(d):
    k = d.desk; h = html(4).rstrip().split('\n'); code = lambda *new: full('planet.bas', B.rstrip().split('\n'), new=new)
    d.say('In this film we make our first window: *PLANET MAKER*. It starts as a web page, in a file called planet.html.', box=SAY, tail=False); d.wait(3)
    k.show(full('planet.html', h, 'html', k=6, new=(0, 4))); d.say('A form is everything between ==<form>== and ==</form>==. It has an id and a title.', box=SAY, tail=False); d.wait(3)
    k.show(full('planet.html', h, 'html', k=6, new=(1, 2, 3))); d.say('In it: a heading, a line of text and a button. The button has a *name*. We need that name later.', box=SAY, tail=False); d.wait(3)
    k.show(code(1)); d.say('Now the program, planet.bas. At the top, one line brings in the library: ==UX.BI==.', box=(1670, 280), tail=False); d.wait(3)
    k.show(code(6, 7)); d.say('==UX_load%== loads the page. It gives you a number for the form. If that is 0, something went wrong, and UX_LAST_ERROR says what.', box=(1670, 280), tail=False); d.wait(3.5)
    k.show(code(8)); d.say('Where is it, and how large? 640 pixels from the left, 320 wide, 480 high: the right side of the window.', box=(1670, 280), tail=False); d.wait(3)
    k.show(code(10, 11, 12, 13, 14, 15)); d.say('The *loop*: clear the screen, then ==UX_frame==. It reads the mouse and the keys, and draws the form. Then _DISPLAY, 60 times a second.', box=(1670, 280), tail=False); d.wait(3.5)
    k.show(code(19, 20)); d.say('And two lines at the very *end*: UX.BM and UX-HOST-DEFAULT.BM. Without them nothing works. They belong after everything else.', box=(1670, 280), tail=False); d.wait(3.5)
    d.hush()
    with d.cut(): p = k.start('p04', win(3)); k.show()
    d.say('F5, and there it is. On the left is room for your own picture.', box=(370, 1000), tail=False); d.move(p.raw(300, 200)); d.wait(2.5)
    d.say('The button answers to the mouse: it gets lighter, and it goes down. You wrote no code for that.', at=p.at('ANOTHER'), box=(600, 1000)); d.move(p.at('ANOTHER')); d.wait(1); d.click(p.at('ANOTHER')); d.wait(.6); d.click(p.at('ANOTHER')); d.wait(1.5)
    d.hush()
    with d.cut(): k.quit(); k.show(full('planet.bas', B.replace('planet.html', 'plant.html').rstrip().split('\n'), new=(6,))); d.move((2200, 1270))
    d.say('And when it goes *wrong*? I type the name of the file wrong: plant.html.', box=(1670, 280), tail=False); d.wait(3)
    d.hush()
    with d.cut(): p = k.start('p04x', win(3)); k.show()
    d.say('No form. But UX_LAST_ERROR tells you the file it was looking for. Read that line first, it is nearly always the answer.', at=p.raw(200, 20), box=(870, 730)); d.move(p.raw(330, 60)); d.wait(4)
    d.say('That is the whole frame: 21 lines, and the same ones in each program. The rest of this chapter goes between them.', box=(870, 1000), tail=False); d.wait(3)
    d.hush()
    with d.cut(): k.close()

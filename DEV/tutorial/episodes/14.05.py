"""EP14.05: sliders and colors with names, read by the program, and the planet that follows them."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.05 - Sliders move a planet'
LEARN = ['A name makes a value', 'Read it as a number', 'A color', 'Show the number', 'Draw first, then form']
NEXT = ['Buttons do something', 'Rows that line up', 'No code for that']
GRAB = True
AT = win(3, 640); SAY = (370, 1160)


def before(d): d.desk = Desk(d); d.desk.show(full('planet.html', html(5).rstrip().split('\n'), 'html', new=(2,))); d.move((2200, 1270))


def film(d):
    k = d.desk; h = html(5).rstrip().split('\n'); draw = planet.draw(5).split('\n'); first = bas(5).split('\n').index('SUB draw_planet') + 1
    d.say('A slider is an ==input== of the type *range*, from 15 to 50. And it has a name: SIZE. That name makes a *value*.', box=SAY, tail=False); d.wait(3.5)
    k.show(full('planet.html', h, 'html', new=(3,))); d.say('STARS is another one, from 0 to 200. It begins with 90.', box=SAY, tail=False); d.wait(2.5)
    k.show(full('planet.html', h, 'html', new=(4, 5))); d.say('And two *colors*: SEA is blue, GROUND is green.', box=SAY, tail=False); d.wait(2.5)
    code = lambda *new: full('planet.bas', draw, new=new, first=first, k=3); R = (1800, 730)
    k.show(code(4)); d.say('In the program: ==UX_num#("SIZE")== is that value as a number. That is all.', box=R, tail=False); d.wait(3)
    k.show(code(5, 6)); d.say('A color is text, such as #2f6fb0. ==UX_get$== gives the text, and ==UX_color~&== makes a QB64 color of it.', box=R, tail=False); d.wait(3.5)
    k.show(code(10, 11, 12)); d.say('As many stars as the slider says. They always fall in the same places, because of RANDOMIZE USING.', box=R, tail=False); d.wait(3)
    k.show(code(*range(13, 26))); d.say('And a ball, pixel by pixel: waves decide where there is land, and light comes from the upper left. You don\'t have to follow that part.', box=R, tail=False); d.wait(4)
    l, n = part(bas(5), 'DO', 'LOOP UNTIL'); k.show(full('planet.bas', l, first=n, k=6, new=(1, 2, 3))); d.say('The order in the loop: *first* draw the planet, then the form on top of it with UX_frame.', box=(930, 1000), tail=False); d.wait(3.5)
    d.hush()
    with d.cut(): p = k.start('p05', AT); k.show(top('planet.bas', [draw[4]], first=first + 4, new=(0,)))
    d.say('SIZE. The planet grows while I drag.', at=p.at('SIZE'), box=(600, 1130)); p.slide('SIZE', .6, .05, 1.6); p.slide('SIZE', .05, 1, 2); p.slide('SIZE', 1, .55); d.wait(.8)
    with d.cut(): k.show(top('planet.bas', draw[10:13], first=first + 10, new=(0,)))
    d.say('STARS: none at all, or a whole sky of them.', at=p.at('STARS'), box=(600, 1130)); p.slide('STARS', .45, 0, 1.2); d.wait(.5); p.slide('STARS', 0, 1, 1.8); d.wait(.8)
    with d.cut(): k.show(top('planet.bas', draw[5:7], first=first + 5, new=(0, 1)))
    d.say('A color can be typed. I want a red sea: #b04030.', at=p.at('SEA'), box=(600, 1130)); d.double_click(p.at('SEA', .7)); d.key('ctrl+a'); d.type('#b04030'); d.key('Return'); d.wait(1.5)
    with d.cut(): k.show(top('planet.html', [h[2].strip()], 'html', first=3, new=(0,), k=3))
    d.say('And the number beside the slider? That is =={SIZE}== in the page. Curly brackets show a value, and it is always right.', at=p.at('SIZE', 1), box=(600, 1130)); p.slide('SIZE', .55, .2); p.slide('SIZE', .2, .75); d.wait(2)
    d.say('The rows are still ragged. We make them tidy soon. First, buttons!', box=(600, 1130), tail=False); d.move(p.raw(300, 120)); d.wait(2.5)
    d.hush()
    with d.cut(): k.close()

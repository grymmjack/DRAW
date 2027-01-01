"""EP14.07: a tidy panel: rows that are flex boxes, a column for the labels, a fixed width for the numbers; the page in a browser; ux-check."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.07 - Rows that line up'
LEARN = ['One row, one line', 'A column for labels', 'Numbers that stay put', 'Try it in the browser', 'What UX leaves out']
NEXT = ['No code for that', 'A look for your program', 'Look inside, then give it away']
GRAB = True
AT = win(3, 640)


def before(d): d.desk = Desk(d); d.p = d.desk.start('p06', AT); d.desk.show(top('planet.html', [l.strip() for l in html(6).split('\n')[2:4]], 'html', first=3, k=3)); d.move((2200, 1420))


def film(d):
    k = d.desk; p = d.p; h = html(7, '').rstrip().split('\n'); S = (370, 1170); code = lambda *new: full('planet.html', [l if len(l) < 89 else l[:84] + ' ...' for l in h], 'html', new=new, k=3)
    d.say('It works, but look at it: every slider begins somewhere else.', at=p.at('SIZE', .1), box=(600, 1130)); d.move(p.at('SIZE', .05)); d.move(p.at('STARS', .05)); d.move(p.at('SEA', .05)); d.wait(1.5)
    d.say('And when 9 becomes 10, the slider jumps.', at=p.at('STARS', 1), box=(600, 1130)); p.slide('STARS', .45, .02); p.slide('STARS', .02, .7); d.wait(1.2)
    d.hush()
    with d.cut(): k.quit(); k.show(code(3, *range(9, 13))); d.move((2200, 1400))
    d.say('Each line of the form gets a box of its own, with the class *row*. ==display: flex== puts everything in it side by side.', box=(1670, 280), tail=False); d.wait(4)
    k.show(code(4)); d.say('The label is always 64 pixels wide. So the sliders all begin at the same place.', box=(1670, 280), tail=False); d.wait(3.5)
    k.show(code(5)); d.say('The slider takes the room that is left: ==flex: 1==.', box=(1670, 280), tail=False); d.wait(3)
    k.show(code(6)); d.say('And the number is always 32 pixels wide, at the right. Nothing jumps any more.', box=(1670, 280), tail=False); d.wait(3.5)
    d.hush()
    with d.cut(): p = k.start('p07', AT); k.show(top('planet.html', [l.strip() for l in h[3:7]], 'html', first=4))
    d.say('That is a *column*. There is a new slider as well: LAND.', at=p.at('LAND', .1), box=(600, 1130)); p.slide('LAND', .48, .9, 1.5); p.slide('LAND', .9, .2, 1.5); p.slide('LAND', .2, .5); d.wait(1)
    p.slide('STARS', .45, .02); p.slide('STARS', .02, .7); d.wait(1)
    d.hush()
    with d.cut(): k.quit(); k.browser(h, (670, 130, 1230, 1000))
    d.say('The same file in a *browser*, with two lines more for the look. Change a number, press F5 there, and see it, without compiling.', box=(930, 1160), tail=False); d.wait(5)
    d.hush()
    with d.cut(): k.unbrowse(); k.show(full('A TERMINAL', uxfilm.checked(k), 'term', k=4, app=' ')); d.click((2200, 1270))
    d.say('A browser can do more than UX. ==ux-check== reads your page, and names everything that UX would leave out.', box=(370, 1130), tail=False); d.wait(4)
    d.say('Here, a shadow and a grid. It also says what to use instead.', box=(370, 1130), tail=False); d.wait(4)
    d.hush()
    with d.cut(): k.close()

"""EP14.11: the inspector of the sandbox on planet.html, a name typed wrong, $EMBED, and the program alone in an empty folder."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.11 - Look inside, then give it away'
LEARN = ['Point at any part', 'Change it live', 'A name typed wrong', 'Pages in the program', 'One file to send']
NEXT = ['Windows for your BASIC program', 'Your art as a QB64 program', 'Where to go from here']
GRAB = True
AT = win(3, 640); S = (600, 1130)


def before(d):
    k = d.desk = Desk(d); k.files('p11'); d.q = k.start('sandbox', uxfilm.SANDBOX, 'UX SANDBOX', [k.home + '/planet.html'], dict(UX_SCALE='2')); uxfilm.sandbox(d.q); k.show(); d.move((2200, 1420))


def film(d):
    k = d.desk; q = d.q
    d.say('My page planet.html, opened in the sandbox. ==INSPECT==, or `F12`, looks inside of it.', at=q.at('.ux-tab', form=1, nth=3), box=(200, 1040)); d.key('F12'); d.wait(2)
    d.say('Now I can point at any part of the form. A click picks it: this is the button ANOTHER PLANET.', at=q.on('ANOTHER'), box=(200, 1040)); d.click(q.on('ANOTHER')); d.wait(2.5)
    i = uxfilm.inspect(d, q)
    d.say('Below are its *styles*. I give it another one: background-color, red, and ==SET==. The form changes at once.', at=i('PNAME'), box=(200, 1040)); d.click(i('PNAME')); d.type('background-color'); d.click(i('PVAL')); d.type('#c04030'); d.wait(.5); d.click(i('#SET')); d.wait(3)
    d.say('This is only to try things out: planet.html stays as it is. What you like, you write into the page.', box=(200, 1040), tail=False); d.wait(3)
    d.hush()
    with d.cut(): k.quit(); l, n = part(bas(9, typo=True), 'FOR i = 1 TO', 'NEXT'); p = k.start('p11x', AT); k.show(top('planet.bas', l, first=n, new=()))
    d.say('A puzzle. STARS is at 90, but there are no stars. And no error, either.', at=p.at('STARS'), box=S); p.slide('STARS', .45, .9); d.wait(2)
    with d.cut(): k.show(top('planet.bas', l, first=n, new=(0,)))
    d.say('I typed STRAS. A name that isn\'t there is simply 0. So when a slider does nothing, look at its name first.', at=(1000, 100), box=S); d.wait(3)
    with d.cut(): k.show(top('planet.bas', ['PRINT UX_values$     \' every name, with its value', 'PRINT UX_report$     \' what UX left out of your page'], new=(0, 1)))
    d.say('Two helpers: ==UX_values$== lists all names, and ==UX_report$== says what UX could not use.', at=(1000, 100), box=S); d.wait(3.5)
    d.hush()
    with d.cut(): k.quit(); l, n = part(bas(9, embed=True), '_TITLE', 'IF form = 0'); k.show(full('planet.bas', l, first=n, k=6, new=(2, 3))); d.move((2200, 1270))
    d.say('The last step. ==$EMBED== puts both pages *into* the program when it is compiled.', box=(930, 1000), tail=False); d.wait(3.5)
    k.show(full('planet.bas', l, first=n, k=6, new=(4,))); d.say('And ==UX_load_string%== takes the page from there, and not from a file.', box=(930, 1000), tail=False); d.wait(3.5)
    d.hush(); empty = os.path.join(d.home, 'EMPTY'); size = os.path.getsize(os.path.join(planet.MADE, 'p11', 'prog')) / 1e6
    with d.cut(): os.makedirs(empty, exist_ok=True); k.show(full('A TERMINAL', ['$ cd EMPTY', '$ ls', f'planet     {size:.0f} MB', '', '$ ./planet'], 'term', k=6, app=' '))
    d.say(f'An empty folder, with only the program in it. {size:.0f} megabytes, and nothing else is needed.', box=(930, 1000), tail=False); d.wait(4)
    d.hush()
    with d.cut(): p = k.start('p11', AT, cwd=empty, files=False); k.show()
    d.say('And it runs. Give *that file* to a friend. For Windows or a Mac, compile it there: the source is the same.', at=p.at('ANOTHER'), box=S); d.click(p.at('ANOTHER')); d.wait(.6); d.click(p.at('button', nth=2)); d.wait(.6); d.click(p.at('RING')); d.wait(2)
    d.say('You have made a program with windows, in BASIC. And everything in this chapter is open source: take it, and make something!', box=S, tail=False); d.click(p.at('ANOTHER')); d.wait(1); d.click(p.at('ANOTHER')); d.wait(2.5)
    d.hush()
    with d.cut(): k.close()

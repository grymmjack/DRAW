"""EP14.01: what UX is: DRAW's own windows, the sandbox with its tree, values, events and the page to change; PLANET MAKER, the goal."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.01 - Windows for your BASIC program'
LEARN = ['What UX is', 'Every control to try', 'Values and events', 'Change the page', 'What you will build']
NEXT = ['Get it running', 'Your first form', 'Sliders move a planet']
GRAB = True
OPTIONS = dict(TOOLTIPS_DISABLED='TRUE', HELP_CARD_ENABLED='FALSE')


def before(d): d.fit(); d.key('ctrl+comma'); d.wait(1.5)


def film(d):
    d.say('DRAW is written in BASIC, in QB64-PE. So where do windows such as SETTINGS come from? With sliders, lists and tabs?', box=(200, 1000), tail=False); d.move((1270, 600)); d.wait(3)
    d.say('From *UX*. I made it for DRAW, and it is a library of its own: free, for every QB64-PE program. Yours, too.', box=(200, 1000), tail=False); d.wait(3)
    d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); k = d.desk = Desk(d); q = k.start('sandbox', uxfilm.SANDBOX, 'UX SANDBOX', [], dict(UX_SCALE='2')); uxfilm.sandbox(q); k.show()
    d.say('This is the *sandbox*, a program that comes with UX. On the left is every control there is, 33 of them. In the middle you can use them.', box=(730, 1040), tail=False); d.move(q.raw(400, 200)); d.wait(3.5)
    d.say('SLIDER, please.', at=q.at('#LEFT', .3, .3, form=1), box=(730, 1040)); uxfilm.node(d, q, 'slider'); d.wait(1.5)
    d.say('I drag SPEED. On the right, under ==VALUES==, is what a program sees of it: a name and a number.', at=q.on('SPEED'), box=(670, 1040)); f = lambda t: q.on('SPEED', .04 + .92 * t); d.stroke([f(.4), f(.9)], 1.6); d.stroke([f(.9), f(.2)], 1.6); d.wait(1.5)
    d.say('==EVENTS== is what happened, the newest at the top: INPUT while I drag, CHANGE when I let go.', at=q.at('.ux-tab', form=1, nth=1), box=(670, 1040)); uxfilm.tab(d, q, 'EVENTS'); d.stroke([f(.2), f(.7)], 1.6); d.wait(2.5)
    d.say('And ==HTML== is the page itself. A form is written like a page on the web. You can change it here ...', at=q.at('.ux-tab', form=1, nth=2), box=(670, 1040)); uxfilm.tab(d, q, 'HTML'); d.wait(2)
    new = uxfilm.page(q).replace('<label>SPEED</label>', '<label>WARP</label>').replace('value="40"', 'value="90"')
    d.say('... I call SPEED *WARP*, and let it begin with 90. ==APPLY==!', at=q.at('HTML', form=1), box=(670, 1040)); uxfilm.paste(d, q, new); d.wait(.8); d.click(q.at('APPLYIT', form=1)); d.wait(3)
    d.hush()
    with d.cut(): k.quit(); p = k.start('p09', win(3)); k.show()
    n = len([l for l in bas(9).split('\n') if l.strip()])
    d.say('And this is what we build in this chapter: *PLANET MAKER*. Sliders, colors, buttons, and a picture of your own.', at=p.at('ANOTHER'), box=(370, 1000)); d.click(p.at('ANOTHER')); d.wait(.5); p.slide('SIZE', .6, .95, 1.2); d.click(p.at('RING')); d.click(p.at('button', nth=1)); d.wait(.6); p.slide('RINGW', .45, .9, 1); d.wait(1)
    d.say(f'The program has {n} lines, and half of them draw the planet. You need to know a little BASIC. HTML you learn on the way.', box=(370, 1000), tail=False); d.click(p.at('ANOTHER')); d.wait(1); d.click(p.at('button', nth=2)); d.wait(2)
    d.hush()
    with d.cut(): k.close()

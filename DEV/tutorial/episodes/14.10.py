"""EP14.10: looks: four of the nine themes, colors of one's own in the page, and everything larger."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.10 - A look for your program'
LEARN = ['One line changes it', 'Nine themes', 'Your own colors', 'Larger for tired eyes']
NEXT = ['Look inside, then give it away', 'A theme of your own', 'Where to go from here']
GRAB = True
AT = win(3, 640); S = (600, 1130)
line = lambda t, **kw: top('planet.bas', [f'IF UX_theme%("{t}") = 0 THEN PRINT UX_LAST_ERROR'], first=8, new=(0,), **kw)


def before(d): d.desk = Desk(d); d.p = d.desk.start('p09', AT); d.desk.show(); d.move((2200, 1420))


def film(d):
    k = d.desk; p = d.p
    d.say('PLANET MAKER as it is: dark gray and orange. That is the look a UX program has when you say nothing.', box=S, tail=False); d.move(p.at('SIZE')); d.wait(3)
    for t, words in (('light', 'One line more, before the form is loaded: ==UX_theme%("light")==. White and blue.'), ('c64', '"c64": you know where you are, don\'t you?'), ('amber', '"amber": a monitor from 1983.'), ('contrast', '"contrast": black, white and yellow. Good for eyes that don\'t see well.')):
        d.hush()
        with d.cut(): k.quit(); p = k.start('p10' + t, AT); k.show(line(t))
        d.say(words, box=S, tail=False); p.slide('SIZE', .6, .9, 1); p.slide('SIZE', .9, .5, 1); d.click(p.at('RING')); d.wait(1.6)
    d.hush()
    with d.cut(): k.quit(); q = k.start('sandbox', uxfilm.SANDBOX, 'UX SANDBOX', ['all-controls'], dict(UX_SCALE='2')); uxfilm.sandbox(q); k.show()
    d.say('There are nine. In the sandbox you see them on every control: ==THEME==, at the top. This is "midnight" ...', at=q.at('THEME', form=1), box=(870, 930)); d.click(q.at('THEME', form=1)); d.wait(.5); uxfilm.choose(d, q, 'midnight'); d.wait(2)
    d.say('... and this is "paper". A theme is a small text file with colors. Copy one, and make your own.', at=q.at('THEME', form=1), box=(870, 930)); d.click(q.at('THEME', form=1)); d.wait(.5); uxfilm.choose(d, q, 'paper'); d.wait(3)
    d.hush()
    with d.cut(): k.quit(); h = html(9).split('\n'); open(k.home + '/planet.html', 'w').write(html(9)); k.files('p09'); open(k.home + '/planet.html', 'w').write(html(9)); p = k.start('p09', AT, files=False); k.show(top('planet.html', [h[2].strip()], 'html', first=3, new=(0,), k=3, x=200, w=2160))
    d.say('Or a color only for this program, in its page. ==--ux-accent== is the color of knobs, checks and frames. Here it is a warm gold.', box=S, tail=False); d.click(p.at('RING')); p.slide('SIZE', .6, .9, 1.2); d.wait(2)
    d.hush()
    with d.cut(): k.quit(); p = k.start('p10big', AT); k.show(top('planet.bas', ['UX_set_scale 1.5'], first=8, new=(0,)))
    d.say('Too small? ==UX_set_scale== makes everything in the form larger: 1.5, 2, 3. Leave the form enough room for it.', box=S, tail=False); d.move(p.at('SIZE')); d.wait(4)
    d.hush()
    with d.cut(): k.close()

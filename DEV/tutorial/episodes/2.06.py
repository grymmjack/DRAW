"""EP2.06: the anti-aliasing button: crisp, soft, PALETTE ONLY: one badge three times, side by side."""
TITLE = '2.06 - Smooth or crisp edges'
WHITE, BLUE, NAVY, GOLD = 31, 2, 1, 21
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['What the AA button does', 'When to leave it off', 'Soft edges, few colors']
NEXT = ['Steady lines', 'Thick and thin lines']
COLORS = dict(B='#0000aa', L='#5555ff', P='#aaaaff', W='#ffffff')
ART = """
................
....BBB..PBBBP..
..BBBBB..BBBBBP.
.BBB.....PLP.LBP
.BB...........BB
BBB..WWW.WWP..LB
BB..WWWW.WWWP.PB
BB..WWWW.WWWW..B
BB..WWWW.WWWW..B
BB..WWWW.WWWP.PB
BBB..WWW.WWP..LB
.BB...........BB
.BBB.....PLP.LBP
..BBBBB..BBBBBP.
....BBB..PBBBP..
................""".split()


def before(d):
    d.new_image('64'); d.key('b'); d.click(d.bar(26))


def film(d):
    p = d.px
    def badge(x, quick=False):
        t = .5 if quick else 1
        d.click(d.chip(NAVY)); d.key('c'); d.stroke([p(x, 10), p(x + 17, 27)], t); d.wait(.3); d.key('l'); d.stroke([p(x + 1, 34), p(x + 16, 41)], t); d.wait(.4)
        d.key('f'); d.click(d.chip(GOLD)); d.click(p(x + 8, 18)); d.wait(.5)
    d.move(p(32, 34)); d.key(']', 1)
    d.say('A round shape out of square pixels: that needs a trick, or it has steps. *You* choose which.', box=TOP, tail=False); d.wait(2)
    d.say('First without it: a circle and a sloping line.', box=TOP, tail=False); badge(2); d.wait(.4)
    d.say('Close by there are *steps*. Every pixel is one color or the other. That is [pixel art]{gold}.', box=TOP, tail=False)
    with d.near(p(11, 24), 3): d.wait(2.6)
    d.say('Now the AA button, for *anti-aliasing*. EDIT > ANTI-ALIASING is the same.', at=d.tool('cmd:958'), box=(380, 420)); d.click(d.tool('cmd:958')); d.wait(1.4)
    d.say('The same circle, the same line.', box=TOP, tail=False); badge(23); d.wait(.4)
    d.say('The edge has pixels in between, half blue, half nothing. The eye sees a **smooth** line.', box=TOP, tail=False)
    with d.near(p(32, 24), 3): d.wait(2.6)
    d.say('And the bucket runs in under the soft edge: there is no pale rim.', box=TOP, tail=False)
    with d.near(p(32, 18), 3.4): d.wait(2.2)

    d.say('But every shade in between is a new color. An old computer, a small GIF or a strict palette has none to spare.', box=TOP, tail=False); d.wait(2.4)
    d.say('So there is EDIT > ANTI-ALIASING: PALETTE ONLY. Three small chips on the button say that it is on.', at=d.tool('cmd:958'), box=(380, 420)); d.menu('edit'); d.wait(.6); d.click(d.box('ANTI-ALIASING: PALETTE')); d.wait(.8); d.key('Escape', 2, .3); d.wait(1)
    d.say('Soft where a color of your palette fits, crisp where none does.', box=TOP, tail=False); badge(44); d.wait(.4)
    d.say('OFF, ON, PALETTE ONLY.', box=TOP, tail=False); d.move(p(60, 56)); d.wait(2.6)
    d.say('In small pictures leave it off. For logos, big letters and photos turn it on.', box=TOP, tail=False); d.wait(2.2)
    d.say('`F6`, *Pixel Perfect*, wants clean steps: it turns AA off, and AA turns it off.', at=d.tool('cmd:958'), box=(380, 420)); d.key('b'); d.key('F6'); d.wait(1.6); d.key('F6'); d.wait(.6)
    d.say('One button, and you can press it before every stroke.', box=SIDE, tail=False); d.move(p(32, 50)); d.wait(3)

"""EP11.11: the canvas recording: a small bird is finished, then played from its first pixel; FPS, the two markers, 4X, EXPORT GIF, VIDEO, START HERE, the REC badge."""
import os
GRAB = True  # (the badge lies under DRAW's own REC PAUSE STOP)
TITLE = '11.11 - Time-lapse of your picture'
TOP = (380, 100)
KEYS_AT = 0  # (top left: at the bottom they would lie over the buttons)
LEARN = ['It records by itself', 'Watch it grow', 'Only a part of it', 'Save it as a GIF', 'Or as a video', 'Pause it, or forget']
NEXT = ['Record a walkthrough', 'Undo and the history', 'Save it as a GIF']
COLORS = dict(k='#1e1e28', w='#dcdce6', r='#eb3c3c', b='#5a8ce6', y='#ffd250', o='#be7832', n='#6e4628', g='#50b45a')
ART = """
................
.kkkkkkkkkkkkkk.
.kwkwkwkwkwkwkk.
.kkkkkkkkkkkkkk.
.kbbbbbbbbbbbbk.
.kbbbrrrbbbbbbk.
.kbbrrkrrbbbbbk.
.kbyrrrrrbbbbbk.
.kbbbrrrrrrbbbk.
.kbbboorrrrrbbk.
.kbbbbooorbrrbk.
.knnnnnnnnnnnnk.
.kkkkkkkkkkkkkk.
.kwkwkwkwkwkwkk.
.kkkkkkkkkkkkkk.
................""".split()


def parts():
    """The bird, part by part as one would draw it: (color, its pixels)."""
    def oval(x, y, rx, ry): return {(a, b) for a in range(32) for b in range(32) if ((a - x) / rx) ** 2 + ((b - y) / ry) ** 2 <= 1}
    def rows(y, *spans): return {(a, y + i) for i, (p, q) in enumerate(spans) for a in range(p, q + 1)}
    body = oval(16.5, 17, 6.6, 5.4); head = oval(11.5, 10.5, 4.6, 4.4)
    return [(19, rows(23, (0, 31), (0, 31)) | {(a, 25) for a in range(6, 20)}), (9, rows(20, (3, 4), (2, 5), (3, 4))), (10, rows(25, (21, 24), (22, 25), (23, 24))),
            (24, rows(18, (22, 25), (23, 27), (24, 29), (26, 30))), (22, body | head), (31, oval(12.8, 18.6, 3.6, 3.4) & body), (24, rows(14, (17, 20), (16, 22), (16, 23), (17, 23), (18, 23), (20, 22))), (19, {(14, 22), (18, 22)})]


def before(d):
    d.new_image('32'); d.fit(); d.key('b'); d.click(d.chip(4)); d.key('f'); d.click(d.px(3, 3)); d.wait(.6); d.key('b')
    for color, at in parts():
        d.click(d.chip(color))
        for y in sorted({b for a, b in at}):
            xs = sorted(a for a, b in at if b == y); runs = []
            for x in xs:
                if runs and x == runs[-1][1] + 1: runs[-1][1] = x
                else: runs.append([x, x])
            for a, b in runs: d.stroke([d.px(a, y), d.px(b, y)], .12) if b > a else d.click(d.px(a, y)); d.wait(.28)
    d.move((1500, 1350)); d.wait(.6)


def film(d):
    p = d.px; c = d.crec; low = (1710, 640)
    def dab(color, *at):
        d.click(d.chip(color))
        for a in at: d.click(p(*a)); d.wait(.35)
    d.say('A small bird, almost done. See the red ==REC== down there? DRAW has kept every step, since the picture was new.', at=d.badge(), box=(1500, 1130)); d.move(d.badge()); d.wait(2)
    d.say('So let us finish it: the beak, the eye, a stripe on the wing.', box=TOP, tail=False)
    d.click(d.chip(30)); d.stroke([p(5, 11), p(7, 11)], .3); d.wait(.3); d.stroke([p(6, 12), p(7, 12)], .3); dab(0, (10, 9)); d.click(d.chip(29)); d.stroke([p(18, 15), p(21, 16)], .4); d.wait(.6)
    d.say('Now VIEW > ==CANVAS RECORDING==.', box=TOP, tail=False); d.menu('view', 'CANVAS RECORDING...'); d.wait(1)
    d.say('`Space`: and it grows, from the empty canvas on.', at=c('PLAY'), box=low); d.key('Home'); d.key('space'); d.wait(5.5)
    d.say('Faster: ==FPS==, frames a second. 24.', at=c('FPS'), box=low); d.click(c('FPS')); d.key('ctrl+a'); d.type('24'); d.key('Return'); d.wait(.4); d.key('Home'); d.key('space'); d.wait(3.6)
    n = int(d.state('CREC')[2])
    d.say('Or look for yourself: drag the bar, there and back.', at=c('SEEK', .5), box=low); d.stroke([c('SEEK', .98), c('SEEK', .2), c('SEEK', .7)], 3); d.wait(.6)
    d.say('Only a part of it? *Drag* the two markers over the bar, or press `I` and `O`. What is outside does not get into the file.', at=c('IN'), box=low); d.stroke([c('IN'), c('FRAME', 12)], 1); d.wait(.6); d.stroke([c('OUT'), c('FRAME', n - 8)], 1); d.wait(1)
    d.say('A click with the *middle* button there, and it is all of it again.', at=c('FRAME', n // 2), box=low); d.click(c('FRAME', n // 2), 2); d.wait(1.2)
    d.say('Now a file. This picture is small, so ==4X==: every pixel 4 by 4, and sharp.', at=c('4X'), box=low); d.click(c('4X')); d.wait(1)
    d.say('==LOOP==, FOREVER: it starts again at the end. And ==EXPORT GIF==.', at=c('GIF'), box=low); d.click(c('LOOP')); d.wait(.5); d.click(c('FOREVER')); d.wait(.7); d.click(c('GIF')); d.file_window(); d.wait(.4)
    gif = d.home + '/bird/bird.gif'; os.makedirs(os.path.dirname(gif), exist_ok=True); d.save_as(gif); d.wait(1.5)
    d.say('A *video* goes the same way: ==EXPORT VIDEO==. On Linux it needs a program called `ffmpeg`.', at=c('VIDEO'), box=low); d.click(c('VIDEO')); d.save_as(d.home + '/bird/bird.mp4'); d.wait(3)
    d.say('==START HERE== throws away what was before this picture. For good, so it asks.', at=c('START'), box=low); d.click(c('SEEK', .3)); d.wait(.6); d.click(c('START')); d.wait(2.4); d.key('Escape'); d.wait(1); d.click(c('CLOSE')); d.wait(.8)
    d.say('Something that nobody has to see? *Click* ==REC==, and it waits. Once more, and it goes on. A right-click opens the player.', at=d.badge(), box=(1500, 1130)); d.click(d.badge()); d.wait(2); d.click(d.badge()); d.wait(1.4)
    d.say('It is all in your `.draw`. SAVE AS asks if the copy gets it, too. And who wants none of it: EDIT > CANVAS RECORDING > ==RECORD CANVAS==.', box=TOP, tail=False); d.menu('edit', 'CANVAS RECORDING', 'RECORD CANVAS', point=True); d.wait(2.4); d.key('Escape', 2)
    d.say('Your GIF: from the first stroke on, again and again.', box=(300, 1130), tail=False); d.show(gif, 8)

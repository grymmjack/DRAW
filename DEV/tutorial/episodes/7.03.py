"""EP7.03: keyframe lanes: one ball drawn once and held, Y keys with eases, squash with PIVOT Y + SCALE Y, a shadow with OPACITY keys."""
TITLE = '7.03 - One drawing that moves'
SIDE = (1560, 760)
LEFT = (380, 760)
RED, BLACK = 22, 0
LEARN = ['Move without drawing', 'What a key is', 'Slow in, slow out', 'Squash and stretch', 'Fade a shadow']
NEXT = ['Wobble without keys', 'Record with your tools', 'Keys on a code layer']
COLORS = dict(R='#ff5555', D='#aa0000', W='#ffffff', S='#222222', G='#55555f', y='#ffff55')
ART = """
.....RRRRR......
....RWWRRRR.....
....RWRRRRR.....
....RRRRRRD.....
.....RRRDD......
................
.y.........y....
..y.......y.....
...y.....y......
....y...y.......
.....y.y........
...RRRyRRRR.....
..RWWRRRRRRR....
..RRRRRRRRDD....
...SSSSSSSS.....
GGGGGGGGGGGGGGGG""".split()


def film(d):
    x, q, L = d.xcell, d.pane, d.xlane
    d.say('A ball that bounces, *drawn once*. FILE > NEW ANIMATION: `64x64 12 @12`.', box=(380, 84), tail=False); d.menu('file', 'NEW ANIMATION'); d.wait(.8); d.key('ctrl+a'); d.type('64x64 12 @12', 110); d.wait(.6); d.key('Return'); d.wait(1.4)
    d.hush()
    with d.cut():
        d.key('KP_Insert'); d.wait(.6)
        if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
        for n in ('SHADOW', 'BALL'): d.key('ctrl+shift+n'); d.wait(.6); d.rename('', n)
        d.click(d.layer('SHADOW')); d.key('KP_End'); d.key('Shift_L+c'); d.wait(.4)
    d.say('Num `0`: the big frame and the ==X-sheet==. Frame 1, two layers: a shadow, and a red ball at the top.', at=q(32, 12), box=SIDE); d.click(d.chip(BLACK)); d.stroke([q(23, 59), q(41, 62)], .7); d.wait(.4); d.click(d.layer('BALL')); d.click(d.chip(RED)); d.stroke([q(24, 4), q(40, 20)], .8); d.wait(.6)
    d.say('Drag the right end of each cell to frame 12: *one* drawing, held for all of them.', at=x('BALL', 6), box=SIDE); d.stroke([x('BALL', 1, .96), x('BALL', 12, .8)], 1.3); d.wait(.5); d.stroke([x('SHADOW', 1, .96), x('SHADOW', 12, .8)], 1); d.wait(.8)
    d.say('The small arrow before BALL opens its ==lanes==. + LANE, ==Y==: up and down. The dot is a ==key==: a value on a frame.', at=d.xname('BALL', 'arrow'), box=SIDE); d.click(d.xname('BALL', 'arrow')); d.wait(.8); d.lane('BALL', 'Y', 1); d.wait(1.2)
    d.say('Double-click frame 7: a new key. Double-click it again and type 40: *40 pixels down*.', at=L('BALL', 'Y', 7), box=SIDE); d.xkey('BALL', 'Y', 7, 40); d.wait(1)
    d.say('Frame 12: 0, up again.', at=L('BALL', 'Y', 12), box=SIDE); d.xkey('BALL', 'Y', 12, 0); d.wait(.8)
    d.say('`Enter` on the number pad. It moves, and you drew it *once*. But it has no weight.', box=SIDE, tail=False); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.4)
    d.say('A right-click on the first key, ==EASE IN==: slow first, then faster and faster.', at=L('BALL', 'Y', 1), box=SIDE); d.xkey('BALL', 'Y', 1, menu='EASE_IN'); d.wait(1)
    d.say('Frame 7, ==EASE OUT==: fast from the floor, slow at the top. The line bends.', at=L('BALL', 'Y', 7), box=SIDE); d.xkey('BALL', 'Y', 7, menu='EASE_OUT'); d.wait(.6); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.4)
    d.say('Now it squashes. ==PIVOT Y== first, the point that stays where it is: 20, the foot of the ball as you drew it.', at=d.xname('BALL'), box=SIDE); d.lane('BALL', 'PIVOTY', 1); d.xkey('BALL', 'PIVOTY', 1, 20); d.wait(.6)
    d.say('==SCALE Y==: 100 on frame 6, 70 on frame 7, 100 on 8. Each one a HOLD, a step: flat for one moment.', at=d.xname('BALL'), box=SIDE); d.lane('BALL', 'SCALEY', 6); d.xkey('BALL', 'SCALEY', 6, menu='STEP'); d.xkey('BALL', 'SCALEY', 7, 70, 'STEP'); d.xkey('BALL', 'SCALEY', 8, 100); d.wait(.6); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.4)
    d.hush()
    with d.cut(): d.click(d.xname('BALL', 'arrow')); d.wait(.5)
    d.say('The shadow: ==OPACITY==, 30 when the ball is high, 100 when it is down.', at=d.xname('SHADOW'), box=SIDE)
    d.click(d.xname('SHADOW', 'arrow')); d.wait(.6); d.lane('SHADOW', 'OPACITY', 1); d.xkey('SHADOW', 'OPACITY', 1, 30); d.xkey('SHADOW', 'OPACITY', 7, 100); d.xkey('SHADOW', 'OPACITY', 12, 30); d.wait(.8)
    d.say('A key can be dragged: sideways is *when*, up and down is *how much*.', at=L('SHADOW', 'OPACITY', 7), box=SIDE); at = L('SHADOW', 'OPACITY', 7, .5); d.stroke([(at[0], at[1] - 12), (L('SHADOW', 'OPACITY', 9)[0], at[1] - 12)], 1.2); d.wait(1); d.key('ctrl+z'); d.wait(.8)
    d.say('And `.` for the whole window. The pixels of your ball have *never* changed: take the lanes away, and it stands still.', box=SIDE, tail=False); d.wait(1.6); d.hush(); d.key('KP_Delete'); d.wait(6); d.key('Escape'); d.wait(.6)

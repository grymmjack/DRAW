"""EP7.10: sound: SOUNDTRACK on the bouncing ball, moved, a second track, the SOUND menu; the reef's clips with sounds, VOLUME and PAN lanes; BAS PLAYER. (The film is silent: it shows the waves.)"""
import os
TITLE = '7.10 - Sound for your animation'
SIDE = (1500, 760)
TOP = (380, 84)
LEARN = ['Add a sound', 'Put it on its frame', 'Several tracks', 'A sound on a clip', 'What a file keeps']
NEXT = ['The X-sheet', 'Clips that keep playing', 'Save it as a GIF']
COLORS = dict(K='#14141e', O='#ff8c1e', o='#aa5a14', W='#ffffff', G='#55aa55', g='#2c5a2c', B='#5555ff', b='#8c8cff')
ART = """
KKKKKKKKKKKKKKKK
KKKKKOOOOOKKKKKK
KKKKOWWOOOOKKKKK
KKKKOWOOOOOKKKKK
KKKKOOOOOOoKKKKK
KKKKOOOOOooKKKKK
KKKKKoooooKKKKKK
KKKKKKKKKKKKKKKK
KKKKKKBKKKKKKKKK
KKBKKKBKKKKKBKKK
KKBKBKBKBKBKBKKK
bBBBBBBBBBBBBBBb
KKBKBKBKBKBKBKKK
KKBKKKBKKKKKBKKK
KKKKKKBKKKKKKKKK
KKKKKKKKKKKKKKKK""".split()


def before(d):
    d.open(d.copy('SAMPLES/ANIMATION/bounce-ball.png')); d.wait(1); d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.key('KP_End'); d.wait(.3); d.move((2000, 1150))


def film(d):
    x = d.xcell; snd = d.copy('SAMPLES/ANIMATION/bounce-tick.wav'); blub = d.copy('SAMPLES/ANIMPROJECTS/reef/blub.wav')
    def play(s=4): d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('A ball that bounces, 8 frames. It lands on frame 5, and you hear *nothing*. (This film is silent, too: watch the waves.)', box=SIDE, tail=False); play()
    d.say('ANIM > ==SOUNDTRACK==, and a short tick.', box=SIDE, tail=False); d.menu('anim', 'SOUNDTRACK'); d.wait(.6); d.pick_file(snd); d.wait(1.4)
    d.say('The SOUND row has its *wave*. The column runs over it, and the tick is where the ball lands.', at=x('SOUND', 5), box=SIDE); play()
    d.say('A sound is a bar like any other. Two frames to the right, and the tick comes too *late*. You feel it at once.', at=x('SOUND', 3), box=SIDE); d.stroke([x('SOUND', 3), x('SOUND', 5)], 1.1); d.wait(.8); play(); d.key('ctrl+z'); d.wait(.8)
    d.say('A second sound: right-click the row, ==ADD SOUND ON A NEW TRACK==. Both are mixed as it plays.', at=x('SOUND', 6), box=SIDE); a = x('SOUND', 6); d.right_click(a); d.wait(1); d.click((a[0] + 160, a[1] + 62)); d.wait(.6); d.pick_file(blub); d.wait(1.4); play()
    a = x('SOUND', 3); d.say('In the same menu: ==SPLIT HERE== cuts a sound in two, DELETE CLIP takes a piece away. A file on the disk is never changed.', at=a, box=SIDE); d.right_click(a); d.wait(.6); d.move((a[0] + 160, a[1] + 306)); d.wait(2.2); d.key('Escape'); d.wait(.4); d.hush()
    with d.cut(): d.open(d.copy('SAMPLES/ANIMPROJECTS/reef/reef.draw')); d.wait(2.5); d.move((2000, 1150)); d.wait(.6)
    d.say('A reef with 25 layers, music on one track and noises on the other.', box=SIDE, tail=False); d.key('KP_Enter'); d.wait(6); d.key('KP_Enter'); d.key('KP_End'); d.wait(.5)
    d.say('Its animals have sounds of *their own*. The jellyfish is a clip layer; ANIM > ==ANIMATION PANEL==.', at=d.layer('jellyfish'), box=SIDE); d.click(d.layer('jellyfish')); d.wait(.5); d.menu('anim', 'ANIMATION PANEL'); d.wait(1)
    d.say('SOUND: ==LOOP== is a bubble each time its cels start over. START is once, as it comes in. CEL is on one drawing: a foot on the floor.', at=d.mrow('SOUND', chip=2), box=SIDE); d.move(d.mrow('SOUND', chip=2)); d.wait(1.6); d.move(d.mrow('SOUND', chip=1)); d.wait(.8); d.move(d.mrow('SOUND', chip=0)); d.wait(1.2)
    d.say('The shark: a rumble as it comes in. Close the panel, and open its lanes.', at=d.layer('shark'), box=SIDE); d.click(d.layer('shark')); d.wait(1.4); d.menu('anim', 'ANIMATION PANEL'); d.wait(.8)
    d.taller(6); d.click(d.xname('shark', 'arrow')); d.wait(.6); d.click(x('#', 26)); d.wait(.3); d.key('KP_Enter'); d.wait(1.2); d.key('KP_Enter'); d.wait(.5); d.click(x('#', 34)); d.wait(.5)
    d.say('==VOLUME==: far away, close, far away. ==PAN==: from the left ear to the right one. Lanes, as for X and Y.', at=d.xlane('shark', 'VOLUME', 34), box=SIDE); d.move(d.xlane('shark', 'VOLUME', 34)); d.wait(1.5); d.move(d.xlane('shark', 'PAN', 34)); d.wait(2.4)
    d.say('And out of DRAW? A GIF has *no* sound. ANIM > EXPORT > ==BAS PLAYER==: a QB64-PE program with the pictures and all the sounds in it.', box=SIDE, tail=False); out = os.path.join(d.home, 'player'); os.makedirs(out, exist_ok=True); d.menu('anim', 'EXPORT', 'BAS PLAYER (DATA)'); d.wait(1); d.save_as(os.path.join(out, 'reef.bas'), 14); d.wait(3)
    d.say('`Enter` on the number pad, and listen to your own.', box=SIDE, tail=False); d.key('KP_End'); d.key('KP_Enter'); d.wait(5.6); d.key('KP_Enter'); d.wait(.4)

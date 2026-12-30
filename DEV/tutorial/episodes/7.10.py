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
    print(d._lines('ANIMXSS'), d._lines('ANIMXSC'), d._lines('ANIMXSF'))
    d.say('The SOUND row has its *wave*. The column runs over it, and the tick is where the ball lands.', at=x('SOUND', 5), box=SIDE); play()

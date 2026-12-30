"""EP9.02: KALEIDO.draw.bas over 24 frames: a key on HUE at both ends loops with no jump, ZOOM keyed three times breathes, a GIF."""
import os
TITLE = '9.02 - A code layer that moves'
TOP = (380, 84)
SIDE = (400, 1090)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['Give it frames', 'Key a slider', 'Loop with no jump', 'Two at once', 'Save the GIF']
NEXT = ['Keys on a code layer', 'The X-sheet', 'Write your own code layer']
COLORS = dict(k='#140a28', B='#78e6c8', M='#e650b4', P='#8c50dc', Y='#ffe678', O='#ff9650', C='#50b4ff')
ART = """
kkkkkkkMMkkkkkkk
kkMkkkMYYMkkkMkk
kMYMkkMYYMkkMYMk
kkMPPkkMMkkPPMkk
kkkPCPkPPkPCPkkk
kkkkPCPOOPCPkkkk
kMMkkPOBBOPkkMMk
MYYMPOBYYBOPMYYM
MYYMPOBYYBOPMYYM
kMMkkPOBBOPkkMMk
kkkkPCPOOPCPkkkk
kkkPCPkPPkPCPkkk
kkMPPkkMMkkPPMkk
kMYMkkMYYMkkMYMk
kkMkkkMYYMkkkMkk
kkkkkkkMMkkkkkkk""".split()


def before(d): d.new_image('128'); d.wait(.6); d.move((2000, 1150))


def film(d):
    o = d.props
    def tab(i): a = list(map(int, d._lines('LPP')[0][2:4])); return (a[0] + (30, 76, 125)[i]) * d.k, (a[1] + 105) * d.k
    def ready():
        d.hush()
        with d.cut(): d.drawn()
    d.say('A code layer can move, when the document has *frames*. FILE > NEW ANIMATION: `128x128 24 @12`.', box=TOP, tail=False); d.menu('file', 'NEW ANIMATION'); d.wait(1); d._dont_save(); d.wait(.4); d.key('ctrl+a'); d.type('128x128 24 @12', 60); d.wait(.5); d.key('Return'); d.wait(1.5)
    d.say('LAYER > NEW LAYER OF KIND > ==NEW CODE LAYER==: `KALEIDO.draw.bas`.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.pick_name('SAMPLES/CODE-LAYERS', 'KALEIDO.draw.bas'); ready()
    with d.cut(): d.key('KP_Insert'); d.wait(1); d.key('KP_Up') if d.state('ANIMXS')[1] != '0' else None; d.wait(.8); d.move(d.head('PRESET')); d.wheel(False, 2); d.drawn()
    d.say('A kaleidoscope. But it is one picture, cut over all the frames: here is just its corner.', at=d.pane(40, 40), box=TOP); d.wait(1.4)
    d.say('The tab COLOR. HUE turns all the colors round a circle, from -180 to 180. Pull it to -180.', at=tab(1), box=TOP); d.click(tab(1)); d.wait(.7); d.slide('HUE', -180, -180, 180, step=5); d.wait(.8)
    d.say('Now the small ==diamond== beside it: a key on frame 1. From here on DRAW runs the program once for *each* frame.', at=d.diamond('HUE'), box=TOP); d.click(d.diamond('HUE')); d.wait(3); ready()
    d.say('Num `9`, the last frame. -180 and 180 are the same color, so stop *one step before* it: 165.', at=o('HUE'), box=TOP); d.key('KP_Prior'); d.wait(.8); d.slide('HUE', 165, -180, 180, step=5); d.wait(.6); ready()
    d.say('Enter on the number pad. Round and round, and *no jump*.', box=TOP, tail=False); d.key('KP_End'); d.key('KP_Enter'); d.wait(6); d.key('KP_Enter'); d.wait(.3)
    d.say('A second one. Frame 1, the tab MIRROR: ZOOM is 100, and a click on its diamond keeps it.', at=tab(2), box=TOP); d.key('KP_End'); d.wait(.5); d.click(tab(2)); d.wait(.7); d.click(d.diamond('ZOOM')); d.wait(1.5); ready()
    d.say('Frame 13, the middle: 200. And on the last frame back to 105.', at=o('ZOOM'), box=TOP); d.key('KP_Begin', 12, .12); d.wait(.6); d.slide('ZOOM', 200, 50, 300, step=5); d.wait(.6); d.key('KP_Prior'); d.wait(.6); d.slide('ZOOM', 105, 50, 300, step=5); d.wait(.6); ready()
    d.say('Now it *breathes*, too.', box=TOP, tail=False); d.key('KP_End'); d.key('KP_Enter'); d.wait(6); d.key('KP_Enter'); d.wait(.3)
    d.say('Another seed, another flower. The keys stay as they are.', at=o('SEED'), box=TOP); d.move(o('SEED')); d.wheel(True, 3, .5); d.wait(1); ready()
    with d.cut(): d.key('KP_End'); d.wait(.3)
    d.say('ANIM > EXPORT > ==ANIMATED GIF==.', box=TOP, tail=False); f = os.path.join(d.home, 'kaleido'); os.makedirs(f, exist_ok=True); g = os.path.join(f, 'kaleido.gif'); d.menu('anim', 'EXPORT', 'ANIMATED GIF'); d.wait(1); d.save_as(g, 40); d.wait(1.5); d.hush(); d.show(g, 5)

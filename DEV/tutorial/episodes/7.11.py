"""EP7.11: export: EXPORT SCALE, a GIF (all, then only a tag), APNG, sprite sheet + frame data; a GIF opened as frames; DETECT FRAMES on a sheet from somewhere else."""
import os
TITLE = '7.11 - Save it as a GIF'
SIDE = (1500, 760)
TOP = (380, 84)
LEARN = ['An animated GIF', 'Bigger pixels', 'Only one part', 'APNG and sheets', 'Frames from files']
NEXT = ['EXPORT, one window for all', 'Your first animation', 'Cut a sheet into sprites']
COLORS = dict(M='#aaaaaa', D='#55555f', Y='#ffff55', R='#ff5555', W='#ffffff', P='#8c8cff', K='#1e1e32')
ART = """
KKKKKKKKKKKKKKKK
KWKWKWKWKWKWKWKW
KKKKKKKKKKKKKKKK
PPPPPPPPPPPPPPPP
PKKKKKKPPKKKKKKP
PKMMMMKPPKMMMMKP
PKYMMYKPPKYMMYKP
PKMMMMKPPKMMMMKP
PKKDDKKPPKKDDKKP
PKMMMMKPPKMMMMKP
PKRKKRKPPKKRRKKP
PKKKKKKPPKKKKKKP
PPPPPPPPPPPPPPPP
KKKKKKKKKKKKKKKK
KWKWKWKWKWKWKWKW
KKKKKKKKKKKKKKKK""".split()


def tag(d, a, b, n): d.click(d.xcell('#', a)); d.hold('shift'); d.click(d.xcell('#', b)); d.let_go('shift'); d.wait(.4); d.menu('anim', 'SET UP', 'TAG FRAMES'); d.wait(.8); d.type(n); d.key('Return'); d.wait(.8)


def before(d):
    d.episode('7.02')['before'](d); d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    tag(d, 1, 6, 'WALK'); tag(d, 7, 12, 'JUMP'); d.click(d.xcell('#', 1)); d.wait(.4)
    at = os.path.join(d.home, 'robot'); os.makedirs(at, exist_ok=True); d.key('ctrl+shift+s'); d.save_as(os.path.join(at, 'robot.draw')); d.wait(1); d.move((2000, 1150))


def film(d):
    x = d.xcell; out = os.path.join(d.home, 'out'); os.makedirs(out, exist_ok=True)
    def export(row, name, secs=2): d.menu('anim', 'EXPORT', row); d.wait(1); d.save_as(os.path.join(out, name), 14); d.wait(secs)
    d.say('The robot of the X-sheet. It walks and it jumps, but only in DRAW. Let it *out*.', box=SIDE, tail=False); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.3)
    d.say('48 pixels are small. ANIM > EXPORT > ==EXPORT SCALE==: two clicks, and it says 4X.', box=TOP, tail=False)
    for _ in range(2): d.menu('anim', 'EXPORT', 'EXPORT SCALE'); d.wait(.5)
    d.say('Then ==ANIMATED GIF==, and a name.', box=TOP, tail=False); export('ANIMATED GIF', 'robot.gif'); d.hush()
    d.show(os.path.join(out, 'robot.gif'), 5)
    d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); d.open(os.path.join(d.home, 'robot', 'robot.draw')); d.wait(1.2)
    d.say('Only the jump? A click on its tag, and export again. The GIF has just these *six* frames.', at=x('TAGS', 9), box=SIDE); d.click(x('TAGS', 9)); d.wait(.6); export('ANIMATED GIF', 'jump.gif')
    d.say('A GIF has 256 colors, and a pixel is there or not. ==ANIMATED PNG== has all colors, and glass and smoke stay soft.', box=SIDE, tail=False); export('ANIMATED PNG', 'jump.png')
    d.say('For a game: ==SPRITE SHEET + FRAME DATA==. One picture with all the frames, and a .json that says where each one is.', box=SIDE, tail=False); export('SPRITE SHEET', 'jump-sheet.png')
    d.hush(); g = d.copy('SAMPLES/ANIMATION/bounce.gif')
    with d.cut(): d.key('KP_Insert'); d.wait(.6); d.open(g); d.wait(1); d.fit()
    d.say('And the other way: FILE > OPEN a GIF, and you have its *frames*, and its speed.', box=SIDE, tail=False)
    d.wait(1); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.4); d.hush()
    with d.cut(): d.open(d.copy('SAMPLES/ANIMATION/sheet-for-detect-frames.png')); d.wait(1); d.fit()
    d.say('A sheet from somewhere else, and nobody says how big a frame is. ANIM > SET UP > ==DETECT FRAMES== looks for the gaps.', box=SIDE, tail=False); d.wait(1); d.menu('anim', 'SET UP', 'DETECT FRAMES'); d.wait(2)
    d.say('Found. `Enter` on the number pad.', box=SIDE, tail=False); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.6)

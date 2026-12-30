"""EP03: what is where, a tool and its options, showing, hiding and moving panels, everything away, the list of commands."""
import os
TITLE = '03 - A tour of the window'
TOP = (380, 84)
MID = (760, 560)
LEARN = ['What is where', 'Tools and their options', 'Show and hide panels', 'Hide everything', 'Find any command']
NEXT = ['Brush, Dot and Freehand', 'Find any command', 'Zoom and move around']
COLORS = dict(K='#000000', G='#55555f', L='#a8a8a8', B='#5555ff', W='#ffffff', R='#ff5555', Y='#ffa800', E='#55ff55')
ART = """
................
KKKKKKKKKKKKKKKK
KLLLLLLLLLLLLLLK
KKKKKKKKKKKKKKKK
KGGKWWWWWWWWKLLK
KGGKWWWWWWWWKBBK
KGGKWWWRRWWWKLLK
KGGKWWRRRRWWKLLK
KGGKWWRRRRWWKLLK
KGGKWWWRRWWWKLLK
KGGKWWWWWWWWKLLK
KGGKWWWWWWWWKLLK
KKKKKKKKKKKKKKKK
KRRYYEEBBWWGGLLK
KKKKKKKKKKKKKKKK
................""".split()


def before(d):
    d.open_one('SAMPLES/Ship.png'); d.hold('z'); d.key('5'); d.let_go('z'); d.key('b')


def film(d):
    c = d.k
    d.move((1100, 700)); d.wait(.3)
    d.say('This is DRAW. A look around, so you know where things are.', box=TOP, tail=False); d.wait(2)
    d.say('In the middle: your picture.', at=(1100, 700), box=TOP); d.wait(1.6)
    d.say('At the left: the ==toolbox==. A click takes a tool.', at=d.tool('brush'), box=(420, 300)); d.move(d.tool('rect')); d.wait(1.2)
    d.say('Rest on a button, and it tells you its name and its **key**.', at=d.tool('fill'), box=(620, 300)); d.move(d.tool('fill')); d.wait(3)
    d.say('Above the picture: ==Tool Options==. Every tool has its own.', at=(1000, 54), box=(700, 300)); d.move((1000, 100))
    for t, n in (('b', 'BRUSH'), ('l', 'LINE'), ('f', 'FILL'), ('b', 'BRUSH')): d.key(t); d.wait(1)
    d.say('Below the tools: brush sizes, the grid and symmetry, and a drawer for brushes, patterns and gradients.', at=d.organizer(2), box=(420, 640)); d.move(d.organizer(2)); d.wait(2)
    d.say('At the right: the ==layers== of your picture.', at=(2300, 120), box=(1300, 300)); d.move((2300, 120)); d.wait(1.8)
    d.say('At the bottom: your colors, and a line that says what is going on.', at=d.chip(12), box=(700, 1000)); d.move(d.chip(12)); d.wait(1.8)
    d.say('And at the top the menus. Everything DRAW can do is in there.', at=(1000, 18), box=(700, 200)); d.move((1000, 18)); d.wait(1.6)

    d.say('There are more panels. `F4` is the ==Preview==: what is round the pointer, in a window of its own.', box=TOP, tail=False); d.move((1000, 600)); d.key('F4'); d.wait(.4); d.move((1240, 470), 1.2); d.wait(1); d.key('F4'); d.wait(.6)
    d.say('All of them are under VIEW > [PANELS]{gold}. The Color Mixer, for example.', box=(1300, 900), tail=False); d.menu('view', 'PANELS', 'COLOR MIXER'); d.wait(2.2)
    d.say('The same again, and it is gone.', box=(1300, 900), tail=False); d.menu('view', 'PANELS', 'COLOR MIXER'); d.wait(1)

    d.say('More room? `Tab` puts the toolbox away ...', box=MID, tail=False); d.key('Tab'); d.wait(1.6); d.key('Tab'); d.wait(.6)
    d.say('... and `F11` puts **everything** away. Once more, and it is all back.', box=MID, tail=False); d.key('F11'); d.wait(2.2); d.key('F11'); d.wait(1)
    d.say('One key to remember: `?`. All commands, by name. Type a word of it.', box=(380, 1000), tail=False); d.key('question'); d.wait(1); d.type('flip', 200); d.wait(2); d.key('Escape'); d.wait(.6)
    d.say('That is the window. Now let us draw something.', box=TOP, tail=False); d.move((1100, 700)); d.wait(3)

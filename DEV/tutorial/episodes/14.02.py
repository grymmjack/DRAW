"""EP14.02: the library downloaded, built once, the example compiled and started, and what to do when it does not start.
The terminal's text is what the commands really said (said.json, from planet.py said: a fresh clone, built and compiled)."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.02 - Get it running'
LEARN = ['Get the library', 'Build it once', 'Compile the example', "If it doesn't start"]
NEXT = ['A tour of the samples', 'Your first form', 'Sliders move a planet']
GRAB = True
SAID = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'said.json')))
for _n in ('compile', 'missing'): SAID[_n] = [l.replace('\x01', '') for l in SAID[_n] if not l.startswith('[') or l.endswith('100%')]
WHERE = ['QB64-PE, version 4.8 or newer', '    https://www.qb64phoenix.com', '', 'The library', '    https://github.com/grymmjack/QB64_GJ_LIB', '    the green button CODE, then DOWNLOAD ZIP']
TREE = ['MY PROGRAMS', '    planet.bas              your program', '    QB64_GJ_LIB             the library', '        UX                  this part of it', '            native          the part in C++', '            SAMPLES', '            UX-EXAMPLE.BAS']


def before(d): d.desk = Desk(d); d.desk.show(full('YOU NEED TWO THINGS', WHERE, 'text', k=6)); d.move((2200, 1270))


def film(d):
    k = d.desk; B = (930, 1040); term = lambda rows, **kw: full('A TERMINAL', rows, 'term', app=' ', **kw)
    d.say('You need two things, and both are free. QB64-PE, version 4.8 or newer. And the library: on its page, click the green button ==CODE==, then DOWNLOAD ZIP.', box=B, tail=False); d.wait(5)
    k.show(full('WHERE TO PUT IT', TREE, 'text', k=5, new=(2,))); d.say('Unpack it *beside* your own programs. If the folder is called QB64_GJ_LIB-main, take the "-main" away.', box=B, tail=False); d.wait(4.5)
    k.show(term(['$ git clone https://github.com/grymmjack/QB64_GJ_LIB'], k=5)); d.say('Do you know git? Then this is the same, in one line.', box=B, tail=False); d.wait(3)
    k.show(term(['$ cd QB64_GJ_LIB/UX', '$ native/build.sh', *SAID['build']], k=4, new=(1,))); d.say(f'A part of UX is written in C++. Build it *once*, on Linux and on a Mac with build.sh. Here it took {SAID["seconds"]} seconds. An old computer needs some minutes.', box=B, tail=False); d.wait(5)
    k.show(term(['C:\\MY PROGRAMS> cd QB64_GJ_LIB\\UX', 'C:\\MY PROGRAMS\\QB64_GJ_LIB\\UX> native\\build.bat C:\\qb64pe'], k=4, new=(1,))); d.say('On *Windows* it is build.bat, and the folder where your QB64-PE is. It uses the compiler in there. Nothing else to install.', box=B, tail=False); d.wait(5)
    k.show(term(['$ qb64pe -x -o "$PWD/ux-example" UX-EXAMPLE.BAS', *SAID['compile'], '', '$ ./ux-example'], k=4, new=(0,))); d.say('Now compile the example. Or open UX-EXAMPLE.BAS in the editor of QB64-PE, and press ==F5==.', box=B, tail=False); d.wait(4.5)
    d.hush()
    with d.cut(): p = k.start('example', win(4, None, 720, 400), 'UX EXAMPLE'); p.size = (720, 400); p.place = {1: (400, 0)}; k.show()
    d.say('There it is! A circle, and a form beside it. SIZE ...', at=p.at('SIZE'), box=(370, 1040)); p.slide('SIZE', .47, .95, 1.5); p.slide('SIZE', .95, .3, 1.5); d.wait(1)
    d.say('... and FILLED. It works, so your computer is ready for everything in this chapter.', at=p.at('FILLED', .1), box=(370, 1040)); d.click(p.at('FILLED')); d.wait(1); d.click(p.at('FILLED')); d.wait(2)
    d.hush()
    with d.cut(): k.quit(); k.show(term(['$ qb64pe -x -o "$PWD/ux-example" UX-EXAMPLE.BAS', *SAID['missing']], k=4)); d.move((2200, 1270))
    d.say('And *if not*? This is the one that everybody meets: ux_link.bi is not found.', box=B, tail=False); d.wait(4)
    k.show(term(['$ native/build.sh'], k=6, new=(0,))); d.say('It means: not built yet. That file is made by build.sh, or build.bat. Run it again, too, when you have *moved* the folder, or got a newer version.', box=B, tail=False); d.wait(5)
    d.hush()
    with d.cut(): k.close()

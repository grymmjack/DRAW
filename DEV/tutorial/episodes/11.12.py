"""EP11.12: a walkthrough of a mushroom: Ctrl+Alt+W, its window, PAUSE and STOP, a place for a bubble, the player: Space, Left / Right, what is on top, OPEN."""
from PIL import Image
GRAB = True  # (DRAW's own recorder is what is shown)
TITLE = '11.12 - Record a walkthrough'
TOP = (380, 100)
KEYS_AT = 3  # (bottom right: at the left they would lie over the time line)
LEARN = ['What a walkthrough is', 'Record what you do', 'Keep names private', 'Pause and stop', 'Play it back', 'Keys and pointer']
NEXT = ['Edit a walkthrough and save it', 'Time-lapse of your picture']
COLORS = dict(k='#1e1e28', w='#e6e6f0', r='#eb3c3c', b='#5a8ce6', g='#50b45a', y='#ffd250')
ART = """
................
kkkkkkkkkkkkkkkk
kbbbbbbbbbbbbbbk
kbbbbrrrrrbbbbbk
kbbbrwrrrwrbbbbk
kbbrrrrwrrrrbbbk
kbbrwrrrrrwrbbbk
kbbbbbwwwbbbbbbk
kbbbbbwwwkbbbbbk
kbbbbbwwwkkbbbbk
kgggggwwwkwkgggk
kggggggggkwwkggk
kkkkkkkkkkwwwkkk
.........kwwwwk.
.kkkyykk.kwwkk..
..........kkwk..""".split()


def before(d):
    im = Image.new('RGB', (64, 64), '#91a4f0'); im.paste((0, 119, 1), (0, 50, 64, 64)); im.paste((0, 170, 0), (0, 50, 64, 52)); d.picture(im, 'meadow'); d.wait(.5); d.move((1500, 1350)); d.wait(.4)


def film(d):
    p = d.px; w = d.win; low = (1000, 1130); side = (1700, 880)
    def drag(key, c, a, b, secs=.7): d.click(d.chip(c)); d.key(key); d.stroke([p(*a), p(*b)], secs); d.wait(.4)
    d.say('A canvas recording keeps your *picture*. A ==walkthrough== keeps how you *did* it: the whole window, the pointer, your keys. These films are made with it.', box=TOP, tail=False); d.wait(1)
    d.say('`Ctrl+Alt+W`. ==WHOLE WINDOW==, or only the canvas?', box=TOP, tail=False); d.key('ctrl+alt+w'); d.wait(1.2); d.click(w('AREA_1')); d.wait(1); d.click(w('AREA_0')); d.wait(.8)
    d.say('==COUNT DOWN==: three seconds to get ready.', at=w('COUNTD_3'), box=low); d.move(w('COUNTD_3')); d.wait(1)
    d.say('==HOLD THE PICTURE==: while OPEN or SAVE is up, nothing is recorded. Your folders and file names stay *yours*.', at=w('FILES_1'), box=low); d.move(w('FILES_1')); d.wait(1.4)
    d.say('RECORD. Three, two, one ...', at=w('OK'), box=low); d.click(w('OK')); d.wait(4)
    d.say('... and draw. A mushroom: the stem, the hat, three dots.', box=TOP, tail=False); drag('shift+r', 31, (26, 32), (37, 54)); drag('shift+c', 22, (10, 12), (53, 36), 1)
    for a, b in (((16, 20), (22, 26)), ((29, 14), (36, 20)), ((41, 21), (47, 27))): drag('shift+c', 31, a, b, .4)
    d.say('Down here: the time, ==PAUSE== and ==STOP==. You see them, the video does not. The phone rings? PAUSE. And on.', at=d.walk('PAUSE'), box=(1700, 1130)); d.click(d.walk('PAUSE')); d.wait(2); d.click(d.walk('PAUSE')); d.wait(1)
    d.say('Is there something to explain? `Ctrl+Alt+B` keeps a place for a *speech bubble*, where the pointer is. Its words come later.', at=p(29, 41), box=(1700, 760)); d.move(p(29, 41)); d.key('ctrl+alt+b'); d.wait(1)
    d.say('A face for the mushroom ...', box=TOP, tail=False); d.click(d.chip(0)); d.key('b'); d.click(p(29, 41)); d.wait(.3); d.click(p(34, 41)); d.wait(.3); d.stroke([p(29, 45), p(30, 46), p(33, 46), p(34, 45)], .7); d.wait(.8)
    d.say('... and `Ctrl+Alt+W` again. It *stops*, and the player opens. It plays at once.', box=side, tail=False); d.key('ctrl+alt+w'); d.wait(9)
    d.say('`Space` stops it, and lets it go on. `Left` and `Right` go picture by picture.', box=side, tail=False); d.key('Home'); d.key('space'); d.wait(2.5); d.key('space'); d.wait(.8); d.key('Right', 5, .5); d.key('Left', 3, .5)
    d.say('The pointer, the keys, the mouse lie *on top* of the picture, not in it. So you can still turn them off, or on.', at=w('S_KEYS'), box=side); d.click(w('S_MOUSE')); d.wait(1); d.click(w('S_KEYS')); d.wait(1); d.click(w('S_KEYS')); d.wait(.4); d.click(w('S_MOUSE')); d.wait(.8)
    d.say('And look: where you draw, it moves *in* by itself, and out again.', box=side, tail=False); d.key('Home'); d.key('space'); d.wait(8)
    d.say('It is kept already: DONE.', at=w('OK'), box=side); d.click(w('OK')); d.wait(1)
    d.say('VIEW > WALKTHROUGH > ==OPEN== plays it another day.', box=side, tail=False); d.menu('view', 'WALKTHROUGH', 'OPEN...'); d.file_window(); d.wait(1); d.click(d.newest()); d.wait(.6); d.key('Return'); d.wait(5)

"""EP11.15: AI is off; switched on in SETTINGS, its program named, a tree made from words into a box of the farm (pixelmon), painted on, made again, and an old tyre painted out.
Needs pixelmon (github.com/grymmjack/pixelmon) with a ComfyUI it can reach; the waiting is cut."""
import math, os, time
from PIL import ImageDraw
TITLE = '11.15 - AI pictures, only if you want'
TOP = (380, 100)
LEARN = ['It is off at first', 'What runs, and where', 'A picture from words', 'As large as a box', 'Another one', 'Paint something out']
NEXT = ['Workspaces', 'Layers, the basics', 'Selecting, boxes']
COLORS = dict(k='#1e1e28', b='#5a8ce6', g='#3c9646', l='#6ec85a', r='#eb3c3c', n='#8c5a32', y='#ffd250', w='#ffffff')
ART = """
bbbbbbbbbbbbbbbb
bybbbbggggbbbbbb
yyybbggllggbbwbb
bybbggrlllggbbbb
bbbggllllrlggbbb
bbbgllrllllggbbb
bwbgglllllrggbbb
bbbbggrlllggbbyb
bbbbbggnnggbbyyy
bbbbbbbnnbbbbbyb
bbbbbbbnnbbbbbbb
bbbbbbbnnbbbbbbb
lllllllnnlllllll
llllllnnnnllllll
gggggggggggggggg
gggggggggggggggg""".split()
TREE = (80, 25, 124, 87)  # the box for it
WORDS = 'one round apple tree with red apples, side view, full tree with trunk, plain background'
NAME = 'ONE ROUND APPLE TREE ...'  # (its row in the Layers panel)


def first(home):
    at = '/tmp/pixelmon'; os.makedirs(at, exist_ok=True); exe = at + '/pixelmon'  # (DRAW runs with a home of its own here, pixelmon with the real one)
    home0 = os.environ['HOME']; real = home0 + '/.local/bin/pixelmon'
    open(exe, 'w').write(f'''#!/bin/bash
export HOME={home0}
[[ $1 == --paint* ]] || exec {real} "$@" --engine klein
while [[ $# -gt 0 ]]; do A+=("$1"); [[ $1 == --output-to ]] && dir=$2; [[ $1 == --name ]] && name=$2; shift; done
for n in 0 1 2 3 4 5 6 7; do  # (klein now and then gives the hole back as it was, or paints a new tyre into it: a dark pixel tells)
    X=(); (( n )) && X=(--seed $n)
    {real} "${{A[@]}}" "${{X[@]}}" || continue
    new=$(ls -t "$dir/$name"*.png | head -n1); low=$(magick "$new" -background '#64be5a' -flatten -colorspace gray -format '%[fx:100*minima]' info:); echo "try $n: darkest $low" >> {at}/tries.log
    [[ ${{low%.*}} -ge 40 ]] && exit 0
    mv "$new" {at}/bad-$n.png
done
exit 1
'''); os.chmod(exe, 0o755)
    cfg = os.path.join(home, '.config/DRAW'); os.makedirs(cfg, exist_ok=True)
    open(cfg + '/DRAW.ai.cfg', 'w').write(f'[TOOL]\nNAME=pixelmon\nEXE={exe}\nDIR={at}\nARGS="{{prompt}}" --cutout --size {{sw}}x{{sh}} --seed {{seed}} --output-to {{outdir}} --name {{outname}} --no-open\n\n'
        '[STYLE]\nNAME=clean pixel art\nTOOL=\nPREFIX=\nSUFFIX=clean pixel art, crisp pixels, clear outlines, flat shading\nARGS=\nDESC=Sharp, readable\nSEED=0\n')


def before(d):
    farm = d.episode('11.01')['farm'](); D = ImageDraw.Draw(farm[1][1])
    D.ellipse((6, 108, 20, 122), fill='#28282f'); D.ellipse((8, 109, 18, 119), fill='#46464f'); D.ellipse((10, 112, 16, 118), fill='#4f9c4b')
    d.layers('128', *farm); d.fit(); d.move((2000, 1150)); d.wait(.4)


def made(d):
    """Waits until the job is done (its line in ai.log)."""
    log = os.path.join(d.home, '.config/DRAW/ai.log'); n = open(log).read().count('RESULT') if os.path.exists(log) else 0
    def until(secs=200):
        for _ in range(secs * 2):
            if os.path.exists(log) and open(log).read().count('RESULT') > n: time.sleep(1.2); return
            time.sleep(.5)
        raise SystemExit('film: the generator is not done')
    return until


def film(d):
    p = d.px; s = d.setting; w = d.win; low = (1700, 1130); side = (1640, 200)
    d.say('A picture from words: DRAW can ask an ==AI== for it. But only if *you* want that. It is switched off.', box=TOP, tail=False); d.wait(1.5)
    d.say('EDIT > SETTINGS, GENERAL, ==ENABLE AI FEATURES==. Off again, and all of it is gone again.', box=low, tail=False); d.key('ctrl+comma'); d.wait(1.4); d.click(s('tab:GENERAL')); d.wait(.5); d.click(s('AI_ENABLED', .05)); d.wait(1.2); d.click(s('btn:OK')); d.wait(1.4)
    d.say('There is a new menu: AI. First ==TOOLS...==', box=low, tail=False); d.menu('ai', 'TOOLS'); d.wait(1.6)
    d.say('DRAW has no AI of its own. It starts a *program* that you choose. This one, pixelmon, runs at home. Others may send your words away: look before you choose.', at=w('TEXE'), box=low); d.move(w('TNAME')); d.wait(1); d.move(w('TEXE')); d.wait(2.4); d.key('Escape'); d.wait(1)
    d.say('A tree would be nice here. The layer HILLS, `M`, and a *box* where it goes.', box=low, tail=False); d.click(d.layer('HILLS')); d.key('m'); d.stroke([p(TREE[0], TREE[1]), p(TREE[2], TREE[3])], 1.4); d.wait(1)
    d.say('AI > ==NEW AI LAYER...== Say what you want to see, simply.', box=low, tail=False); d.menu('ai', 'NEW AI'); d.wait(1.4); d.click(w('PROMPT', .5, .3)); d.type(WORDS, 45); d.wait(1)
    d.say('SIZE is the size of your box. And ==GENERATE==.', at=w('GW'), box=low); d.move(w('GW')); d.wait(2); until = made(d); d.click(w('GENERATE')); d.wait(1.2)
    d.say('It works in the *background*; the bar down there counts the seconds. Go on painting: some flowers.', at=(1700, 1428), box=(700, 1010)); d.key('ctrl+d'); d.click(d.layer('HILLS')); d.key('b'); d.key(']'); d.click(d.chip(30))
    for x, y in ((74, 104), (92, 116), (104, 106), (58, 122), (118, 120)): d.click(p(x, y)); d.wait(.3)
    d.hush()
    with d.cut(): until()
    d.say('And there is a *tree*, on a layer of its own, behind the sheep. The AI in its row says where it came from.', at=d.layer(NAME, 'opacity'), box=side); d.wait(3)
    d.say('Too long? `Ctrl+Alt+K` stops it.', box=side, tail=False); d.wait(1)
    d.say('Another tree? *Right*-click its row, ==REGENERATE==. The words are still there.', box=low, tail=False); d.right_click(d.layer(NAME)); d.wait(1.6); d.pop(0, 93); d.wait(2)
    d.say('==RANDOM== is another seed: another picture. The same words and the same seed give the same one again.', at=w('RANDOM'), box=low); d.click(w('RANDOM')); d.wait(2.4); d.hush(); until = made(d); d.click(w('GENERATE')); d.wait(2.5)
    with d.cut(): until()
    d.say('It is a layer like all others: erase in it, shade it, *paint* on it. Some blossoms.', box=side, tail=False); d.click(d.layer(NAME)); d.key('b'); d.click(d.chip(29))
    for x, y in ((92, 43), (98, 35), (106, 39), (112, 47), (100, 49)): d.click(p(x, y)); d.wait(.35)
    d.wait(1)
    d.say('That old tyre? It is *painted on the hill*. The layer HILLS, and a *lasso* around it, not too close.', box=side, tail=False); d.click(d.layer('HILLS')); d.click(d.tool('marquee-free')); d.wait(.4)
    d.stroke([p(13 + 12.4 * math.cos(a * math.pi / 12), 114.6 + 11.6 * math.sin(a * math.pi / 12)) for a in range(25)], 2); d.wait(1)
    d.say('AI > ==PAINT OUT SELECTION==. No words needed.', box=side, tail=False); until = made(d); d.menu('ai', 'PAINT OUT'); d.wait(2.5); d.hush()
    with d.cut(): until()
    d.key('ctrl+d'); d.move(p(60, 60))
    d.say('Gone, and grass where it was. It is on a *new layer*: hide it, and the tyre is back.', at=d.layer('PAINT OUT', 'eye'), box=side); d.wait(1); d.click(d.layer('PAINT OUT', 'eye')); d.wait(1.6); d.click(d.layer('PAINT OUT', 'eye')); d.wait(2)
    d.say('Use it, or never. DRAW draws just as well without.', box=side, tail=False); d.move(p(60, 60)); d.wait(3)

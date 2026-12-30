"""EP11.08: the AUDIO menu, with sound: music on, next tune, louder, SOUND FX, own tunes, a soundfont; then a cassette is drawn to the music.
The film is made with a theme of its own (gone at the end) that has two carols of ASSETS/MUSIC only: their tunes are old, their arrangements DRAW's own.
Their sound is DRAW's own as well: a film's export with --walkthrough-sound TUNE.mid, its sound taken out into $FILM_TUNES/Greensleeves.wav and '... Synthwave.wav'."""
import os, shutil, time
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
MINE = os.path.join(ROOT, 'ASSETS/THEMES/MINE'); CAROLS = os.path.join(ROOT, 'ASSETS/MUSIC/SEASONS/CHRISTMAS/2026'); FX = os.path.join(ROOT, 'ASSETS/THEMES/DEFAULT/SOUNDS'); TUNES = os.environ.get('FILM_TUNES', '')
SLOW, FAST = 'Greensleeves', 'Deck the Halls - Synthwave'
TITLE = '11.08 - Music and sounds'
TOP = (380, 100)
LEARN = ['Turn on the music', 'Next and random tune', 'Set how loud', 'Sounds for actions', 'Add your own tunes']
NEXT = ['Themes and sizes', 'Settings that matter first', 'Actions, record and replay']
COLORS = dict(k='#1e1e28', b='#3c5fa5', w='#f0f0f5', y='#ffd250', r='#eb3c3c', g='#6e6e78')
ART = """
................
................
.kkkkkkkkkkkkkk.
.kbbbbbbbbbbbbk.
.kbwwwwwwwwwwbk.
.kbyyyyyyyyyybk.
.kbrrrrrrrrrrbk.
.kbwkkwwwwkkwbk.
.kbkwwkggkwwkbk.
.kbkwwkggkwwkbk.
.kbwkkwwwwkkwbk.
.kbbbbbbbbbbbbk.
.kbbbkkkkkkbbbk.
.kkkkkkkkkkkkkk.
................
................""".split()


def before(d):
    if os.path.isdir(MINE): shutil.rmtree(MINE)
    shutil.copytree(os.path.join(ROOT, 'ASSETS/THEMES/DEFAULT'), MINE, ignore=shutil.ignore_patterns('MUSIC')); os.makedirs(MINE + '/MUSIC')
    shutil.copy(CAROLS + '/What Child Is This - Orchestral.mid', f'{MINE}/MUSIC/{SLOW}.mid')  # (the same tune)
    s = d.setting; d.key('ctrl+comma'); d.wait(1.4); d.click(s('tab:APPEARANCE')); d.wait(.6); d.move(s('THEME', .3))
    for _ in range(6):
        if 'THEME=MINE\n' in open(d.dump + '.settings', encoding='latin-1').read().replace('\r', ''): break
        d.wheel(_ > 2); d.wait(.5)
    else: raise SystemExit('film: no theme MINE')
    d.click(s('btn:OK')); d.wait(1.6)
    d.layers('64', ('PAPER', Image.new('RGBA', (64, 64), '#c8dcf0')), ('CASSETTE', Image.new('RGBA', (64, 64)))); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    p = d.px; at = d.snd = {}; d.fx = []; now = lambda k: at.__setitem__(k, time.time()); fx = lambda name, wait=0: d.fx.append((time.time() + wait, name)); low = (1000, 1100)
    def look(n, secs=2): d.menu('audio'); d.wait(.6); d.move(d.menu_row(n)); d.wait(secs)
    try:
        d.say('DRAW can play *music* while you draw, and make small *sounds* for what you do. When it is new, both are off.', box=TOP, tail=False); d.wait(.6)
        d.say('The ==AUDIO== menu, at the right end. A click on ==MUSIC== ...', box=TOP, tail=False); d.menu('audio', 'MUSIC'); now('slow'); d.key('Escape'); d.wait(2.4)
        shutil.copy(CAROLS + '/' + FAST + '.mid', f'{MINE}/MUSIC/{FAST}.mid')
        d.say('... and there it is. The *last row* says what plays.', box=TOP, tail=False); look('NOW', 3); d.key('Escape'); d.wait(1)
        d.say('`}` is the ==next== tune, `{` the one before.', box=TOP, tail=False); d.key('braceright'); now('fast'); d.wait(3.4)
        d.say('==RANDOM TRACK==: any one, or only one kind. ==LOOP TRACK== plays this one again and again.', box=low, tail=False); look('RANDOM TRACK', 2.2); d.move(d.menu_row('LOOP TRACK')); d.wait(1.6); d.key('Escape', 2); d.wait(.4)
        d.say('A bit louder? ==MUSIC VOL UP==. It starts at 10 percent, so there is much room.', box=low, tail=False)
        for k in ('up1', 'up2'): d.menu('audio', 'MUSIC VOL UP'); now(k); d.key('Escape'); d.wait(.9)
        d.say('And ==SOUND FX==: the tools, a fill, the menus, each has a sound of its own.', box=low, tail=False); d.menu('audio', 'SOUND FX'); d.key('Escape'); d.wait(.6)
        for t in ('rect', 'fill', 'brush'): d.move(d.tool(t)); d.wait(.2); fx('tool-select'); d.click(d.tool(t)); d.wait(.7)
        d.say('==EXPLORE MUSIC== opens the folder with all the tunes. Put your own beside them: .MOD, .XM, .IT, .S3M or .MID.', box=low, tail=False); fx('menu-open', .3); look('EXPLORE MUSIC', 2.6); d.key('Escape'); d.wait(.6)
        d.say('.MID tunes sound like an old sound card. With a ==soundfont==, a .SF2 file, they get real instruments: SETTINGS, AUDIO.', box=(1560, 1130), tail=False); d.key('ctrl+comma'); d.wait(1.2); d.click(d.setting('tab:AUDIO')); d.wait(.6); d.move(d.setting('MIDI_SF2_FILE')); d.wait(2.6); d.click(d.setting('btn:CANCEL')); d.wait(.6)
        d.say('And now, to the music: a small *cassette*.', box=TOP, tail=False); d.wait(.6); d.hush()
        def box(c, a, b, key='shift+r'): d.click(d.chip(c)); d.key(key); fx('point', .15); d.stroke([p(*a), p(*b)], .7); fx('drag-drop'); d.wait(.25)
        box(1, (8, 16), (55, 47)); box(31, (12, 20), (51, 35)); box(30, (12, 25), (51, 26)); box(22, (12, 28), (51, 29))
        with d.fast(2):
            for x in (21, 42): box(0, (x - 4, 30), (x + 4, 38), 'shift+c'); box(31, (x - 2, 32), (x + 2, 36), 'shift+c'); box(16, (x, 34), (x, 34))
            box(16, (28, 31), (35, 37)); box(0, (18, 43), (45, 47)); box(13, (22, 45), (22, 45)); box(13, (41, 45), (41, 45)); box(13, (31, 45), (32, 45))
            for a in ((9, 17), (54, 17), (9, 46), (54, 46)): box(13, a, a)
        d.move((2000, 1350)); d.wait(3)
    finally: shutil.rmtree(MINE, ignore_errors=True)


def sound(d, at, path):
    from film import mix
    t = {k: at(v) for k, v in d.snd.items()}; end = at(time.time() + 9999); f = os.path.join(TUNES, '{}.wav').format
    parts = [(t['slow'], f(SLOW), 0, t['fast'] - t['slow'] + .15, '0.9', .05, .15),
             (t['fast'], f(FAST), 0, min(131, end - t['fast']), f"if(lt(t,{t['up1']:.2f}),0.4,if(lt(t,{t['up2']:.2f}),0.6,0.85))", .05, 3)]
    if end - t['fast'] > 133: parts.append((t['fast'] + 130, f(SLOW), 0, end - t['fast'] - 130, '0.85', 1, 3))  # (the tune is over before the last card is)
    return mix(parts + [(at(a), f'{FX}/{n}.wav', 0, 1.2, '0.6', 0, .05) for a, n in d.fx], path)

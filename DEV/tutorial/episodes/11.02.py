"""EP11.02: themes and sizes: DARK, the checks behind the art, one panel's SCALE, SET ALL, the Preview, a copied theme with one changed color and Ctrl+Shift+F5."""
import os, re, shutil, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, 'DEV/tutorial'))
TITLE = '11.02 - Themes and sizes'
TOP = (380, 84)
LEARN = ['Dark or light', 'Checks behind the art', 'Size of one panel', 'All panels at once', 'A look of your own']
NEXT = ['Settings that matter first', 'Workspaces', 'Customize the toolbars']
COLORS = dict(k='#1e1e28', g='#8c8c96', w='#dcdce6', d='#3c3c46', b='#5a8ce6', y='#ffd250', r='#e6503c')
ART = """
kkkkkkkkkkkkkkkk
kwwwwwwwkddddddk
kwgggggwkdkkkkdk
kwgwwwgwkdkddkdk
kwgwwwgwkdkddkdk
kwgggggwkdkkkkdk
kwwwwwwwkddddddk
kwbwrwywkdbdrdyk
kwbwrwywkdbdrdyk
kwwwwwwwkddddddk
kwgggwwwkdkkkddk
kwwwwwwwkddddddk
kwgggggwkdkkkkdk
kwwwwwwwkddddddk
kwwwwwwwkddddddk
kkkkkkkkkkkkkkkk""".split()
MINE = os.path.join(ROOT, 'ASSETS/THEMES/MINE')


def before(d):
    if os.path.isdir(MINE): shutil.rmtree(MINE)  # (made by this film, and gone when it is over; DRAW looks for themes once, so it has to be there now)
    shutil.copytree(os.path.join(ROOT, 'ASSETS/THEMES/DEFAULT'), MINE); blue(d, '60,110,190')
    d.layers('128', *d.episode('11.01')['farm'](False)); d.fit(); d.move((2000, 1150)); d.wait(.4)


def blue(d, color):
    f = MINE + '/THEME.CFG'; t = open(f, encoding='latin-1', newline='').read(); t = re.sub(r'(?m)^(MENU_BAR_BG +=).*?(\r?)$', rf'\1 {color},255\2', t); open(f, 'w', encoding='latin-1', newline='').write(t)


def film(d):
    import cards
    s = d.setting; low = (1560, 1130)
    pick = lambda key, k: (d.click(s(key, .3)), d.wait(.7), d.click(s(key, .3, 1.66 + .88 * k)), d.wait(.8))
    def theme(name):
        d.key('ctrl+comma'); d.wait(1.4); d.click(s('tab:APPEARANCE')); d.wait(.6); d.move(s('THEME', .3)); now = lambda: f'THEME={name}\n' in open(d.dump + '.settings', encoding='latin-1').read().replace('\r', '')
        for up in [False] * 3 + [True] * 6:
            if now(): break
            d.wheel(up); d.wait(.5)
        assert now(), name
        d.wait(.6); d.click(s('btn:OK')); d.wait(1.6)
    d.say('Is it too bright around your picture? `Ctrl+,`, the tab ==APPEARANCE==, THEME. A click or the wheel: *DARK*.', box=TOP, tail=False); theme('DARK'); d.move((2000, 1350)); d.wait(2)
    d.say('Colors, icons, pointers: all of it at once, and the picture is as it was. *DEFAULT* is the one DRAW comes with.', box=TOP, tail=False); d.wait(1.4); theme('DEFAULT'); d.wait(1)
    d.say('Behind the see-through parts: gray, or ==SHOW CHECKS==. With CHECK STRENGTH you make them calm.', at=d.px(64, 30), box=TOP); d.key('ctrl+comma'); d.wait(1.4); d.click(s('tab:APPEARANCE')); d.wait(.6)
    if 'TRANSPARENCY_SHOW=0' in open(d.dump + '.settings', encoding='latin-1').read(): d.click(s('TRANSPARENCY_SHOW', .1))
    d.wait(.6); d.click(s('TRANSPARENCY_OPACITY', .3)); d.wait(.6); d.click(s('btn:OK')); d.wait(3)
    d.say('Every panel has a size of its own. A right-click on the title of the Layers: ==SCALE== 4x.', at=d.title('layers'), box=(1000, 1000)); d.right_click(d.title('layers')); d.wait(1); d.click(d.panel_menu(24)); d.wait(2.6)
    d.say('And back: ==AUTO==, the same size as all the rest.', at=d.title('layers'), box=(1000, 1000)); d.right_click(d.title('layers')); d.wait(.8); d.click(d.panel_menu(20)); d.wait(1.6)
    d.say('All of them in one go? SETTINGS, PANELS, PANEL SCALE: ==SET ALL==. And AUTO is good after too many tries.', box=low, tail=False); d.key('ctrl+comma'); d.wait(1.4); d.click(s('tab:PANELS')); d.wait(.6); x, y = s('PSCALE_ALL', 0); d.move((x - 300, y)); d.wheel(False, 4, .3); d.wait(.4); d.click(s('PSCALE_ALL', .3)); d.wait(1);
    d.click(s('PSCALE_ALL', .3, 1.66 + .88 * 4)); d.wait(.8); d.click(s('btn:OK')); d.wait(3)
    d.hush()
    with d.cut(): d.key('ctrl+comma'); d.wait(1.4); d.click(s('tab:PANELS')); d.wait(.6); x, y = s('PSCALE_ALL', 0); d.move((x - 300, y)); d.wheel(False, 4, .3); d.wait(.4)
    d.say('2 makes them small, with much room for the picture. *AUTO* again.', at=s('PSCALE_ALL'), box=low); pick('PSCALE_ALL', 1); d.click(s('btn:OK')); d.wait(3); d.hush()
    with d.cut():
        L = open(MINE + '/THEME.CFG', encoding='latin-1').read().splitlines(); n = next(i for i, l in enumerate(L) if l.startswith('MENU_BAR_BG')); f = d.home + '/card/theme.png'
        rows = [l.split(';')[0].rstrip() for l in L[n - 6:n + 12]]; secs = cards.code(f, 'ASSETS/THEMES/MINE/THEME.CFG', rows, new=(6,), top=n - 5)
    d.say('A look of your own? A theme is a *folder* in ASSETS/THEMES. Copy one, name it, and change a color in its ==THEME.CFG==: red, green, blue.', box=(1300, 1130), tail=False); d.show(f, secs + 2); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); d.layers('128', *d.episode('11.01')['farm'](False)); d.fit(); d.move((2000, 1350)); d.wait(.5)
    d.say('Start DRAW again, and THEME has *MINE*, too.', box=TOP, tail=False); theme('MINE'); d.move((2000, 1350)); d.wait(2)
    d.say('A blue menu bar! Another color in the file, and `Ctrl+Shift+F5` reads it again. No restart.', at=(1300, 18), box=TOP); blue(d, '190,80,120'); d.wait(1.5); d.key('ctrl+shift+F5'); d.wait(3)
    with d.near((900, 100), 2): d.wait(2.4)
    d.hush()
    with d.cut(): theme('DEFAULT'); shutil.rmtree(MINE)

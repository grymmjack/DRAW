"""EP13.09: SAVE, a backup of every save, saving by the clock, THEME.CFG itself, and an older one put back."""
import os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart, cards
from camp import ART, COLORS, MID, LOW, OFF
TITLE = '13.09 - Save, and go back in time'
LEARN = ['Save', 'Every save is kept', 'Save by the clock', 'Look at the file', 'Undo a bad day']
NEXT = ['Give your theme away', 'A theme of your own', 'Workspaces']
ARGS = camp.ARGS + ['--theme-edit-keep-num-backups', '10', '--theme-edit-autosave-mins', '5']
BOX = (760, 560)
HIST = camp.MINE + '/.history/'


def first(home): camp.theme(colors=True, icons=campart.ICONS, pointer=True, splash=True)


def before(d): camp.scene(d); camp.on(d); d.click(camp.node(d, 'MENU BAR', .7)); d.wait(1); camp.row(d, 'MENU_BAR_BG'); d.move(OFF)


def film(d):
    v = lambda n, part='swatch': camp.val(d, n, part)
    d.say('A change in the inspector is not in the file yet. A star in the title says so, and ==SAVE== is lit.', at=camp.btn(d, 'SAVE'), box=(760, 200)); camp.typed(d, 'MENU_BAR_BG', '#4A2C34'); d.wait(2)
    d.say('SAVE writes it into THEME.CFG. Don\'t forget it: DRAW does not ask when you close it.', at=camp.btn(d, 'SAVE'), box=(760, 200)); d.click(camp.btn(d, 'SAVE')); d.wait(3)
    with d.cut(): d.hush(); camp.on(d, False); f = d.home + '/c1/term.png'; secs = cards.code(f, 'A TERMINAL - IN THE FOLDER OF DRAW', ['DRAW --theme-edit --theme-name CAMPFIRE --theme-edit-keep-num-backups 10', '', '#  --theme-edit-keep-num-backups 10    keeps the last ten versions', '', '#  and if you forget to save:', '#  --theme-edit-autosave-mins 5        saves by itself, every 5 minutes'], new=(0, 2, 4, 5), each=1.6, app='')
    d.say('Two more words for the start. One keeps the *last ten* versions of the file. The other saves by the clock.', box=(1000, 800), tail=False); d.show(f, secs + 3); d.hush()
    with d.cut():
        d.key('Escape'); d.wait(.6); camp.scene(d); rows = open(camp.CFG, encoding='latin-1').read().split('\n'); n = next(i for i, l in enumerate(rows) if l.startswith('MENU_BAR_BG ') or l.startswith('MENU_BAR_BG=')); a = n - 5
        f = d.home + '/c2/cfg.png'; secs = cards.code(f, 'ASSETS/THEMES/CAMPFIRE/THEME.CFG', [l[:73] for l in rows[a:a + 14]], new=(5,), top=a + 1, each=1)
    d.say('The file itself. Only this one line is another. All comments are still there, and the word *EXACT*: the eight colors leave it alone.', box=(1000, 900), tail=False); d.show(f, secs + 3); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); camp.scene(d); camp.on(d); d.click(camp.node(d, 'MENU BAR', .7)); d.wait(1)
    d.say('Now a bad day. Green? Pink? It looked good last night...', at=v('MENU_BAR_BG', 0), box=BOX); camp.typed(d, 'MENU_BAR_BG', '#30E030'); camp.typed(d, 'MENU_BAR_FG', '#FF40C0'); d.click(camp.btn(d, 'SAVE')); d.wait(3); d.hush()
    with d.cut(): camp.on(d, False); old = sorted(os.listdir(HIST)); f = d.home + '/c3/hist.png'; secs = cards.code(f, 'ASSETS/THEMES/CAMPFIRE/.history', old + ['', '#  copy one of them over THEME.CFG'], new=[len(old) + 1], each=1.5, app='A FOLDER')
    d.say('Each version is in the folder *.history*, its name is the day and the time. Take the one you liked, and copy it over THEME.CFG.', box=(1000, 800), tail=False); d.show(f, secs + 3); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.6); camp.scene(d); camp.on(d, pick=False)
    d.say('DRAW sees the file change, and here they are again: *yesterday\'s colors*.', box=MID, tail=False); d.wait(2); shutil.copyfile(HIST + old[-1], camp.CFG); d.wait(5)
    d.hush()
    with d.cut(): camp.on(d, False)

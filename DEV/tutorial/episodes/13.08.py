"""EP13.08: windows while the inspector is open: a button, a field, the rows of a list, readable text, and what can't be picked."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.08 - Windows, too'
LEARN = ['Open a window to inspect', 'Buttons in windows', 'Lists and fields', 'Readable text', 'What it cannot reach']
NEXT = ['Save, and go back in time', 'Give your theme away', 'Click a part, give it a color']
GRAB = True
W = '.dialog'  # (while a window is open, the inspector writes there)
BOX = (760, 640)


def first(home): camp.theme(colors=True, icons=campart.ICONS, pointer=True, splash=True)


def before(d): camp.scene(d); camp.on(d); d.move(OFF)


def film(d):
    b = lambda n: camp.btn(d, n, W)
    d.say('Most of DRAW is always on the screen. Its windows are not. ==DIALOGS== opens one while you edit: SETTINGS.', at=camp.btn(d, 'DIALOGS'), box=(760, 260)); d.click(camp.btn(d, 'DIALOGS')); d.wait(1.5); d.click(camp.item(d, 'SETTINGS')); d.wait(2.5)
    d.say('Now the window answers, too. Point at a button, and click: APPLY.', at=camp.node(d, 'BUTTON APPLY', ext=W), box=BOX); d.move(camp.node(d, 'BUTTON APPLY', ext=W)); d.wait(1.5); d.click(camp.node(d, 'BUTTON APPLY', ext=W)); d.wait(2)
    d.say('Buttons of windows have values of their own. This one is a bit dark: a lighter wood.', at=camp.row(d, 'DIALOG_BUTTON_BG', ext=W), box=BOX); d.wait(1.5); camp.typed(d, 'DIALOG_BUTTON_BG', '#7A4A30', 0, W); d.wait(2.5)
    d.say('The *tabs* at the left, the same way: ==INSPECT==, click one, and change it.', at=camp.node(d, 'TAB PALETTE', ext=W), box=BOX); d.click(b('INSPECT')); d.wait(.5); d.click(camp.node(d, 'TAB PALETTE', ext=W)); d.wait(3)
    d.hush()
    with d.cut(): d.key('Escape'); d.wait(1); d.key('Escape'); d.wait(1); camp.on(d, False)

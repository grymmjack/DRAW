"""EP13.08: windows: one opened with DIALOGS, its frame picked, its buttons and tabs found with FILTER, the same color in the next window."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.08 - Windows, too'
LEARN = ['Open a window to inspect', 'Its frame and its title', 'Buttons, found by name', 'Tabs and sliders, too', 'One color, every window']
NEXT = ['Save, and go back in time', 'Give your theme away', 'Click a part, give it a color']
GRAB = True
W = '.dialog'  # (while a window is open, the inspector writes there)
BOX = (760, 640)


def first(home): camp.theme(colors=True, icons=campart.ICONS, pointer=True, splash=True)


def before(d): camp.scene(d); camp.on(d); d.move(OFF)


def part(d, name):
    """A button or a tab of SETTINGS."""
    return camp.find(d, lambda: next((camp.mid(l.split()[-4:]) for l in camp.lines(d, name.split()[0], '.settings') if l.startswith(name + ' ')), None), name)


def film(d):
    b = lambda n: camp.btn(d, n, W)
    d.say('Most of DRAW is always on the screen. Its windows are not. ==DIALOGS== opens one while you edit: SETTINGS.', at=camp.btn(d, 'DIALOGS'), box=(760, 260)); d.click(camp.btn(d, 'DIALOGS')); d.wait(1.5); d.click(camp.item(d, 'SETTINGS')); d.wait(2.5)
    t = camp.node(d, 'TITLE BAR', .4, ext=W)
    d.say('The window answers, too. Click its *title bar*, and its frame, its background and its title are in the list.', at=t, box=BOX); d.move(t); d.wait(1.5); d.click(t); d.wait(3)
    d.say('What is *in* it can\'t be picked. Look for it by name: ==ALL==, a click on FILTER, and write *panel_button*. Panels and windows share their buttons.', at=b('ALL'), box=BOX); d.click(b('ALL')); d.wait(1); d.click(b('FILTER')); d.type('panel_button'); d.wait(2.5)
    d.say('BUTTON_BG is the color of every plain button. A lighter wood, and APPLY has it at once.', at=camp.row(d, 'PANEL_BUTTON_BG', ext=W), box=BOX); camp.typed(d, 'PANEL_BUTTON_BG', '#8A5836', 0, W); d.wait(1)
    with d.near(part(d, 'SETBTN APPLY'), 2): d.wait(3)
    d.say('The *tabs* at the left: *dialog_tab*. SEL_BG is the one you are on. Here it glows.', at=part(d, 'SETTAB 0'), box=BOX); d.click(b('FILTER')); d.key('ctrl+a'); d.type('dialog_tab'); d.wait(1.5); camp.typed(d, 'DIALOG_TAB_SEL_BG', '#B4501E', 0, W); d.wait(3)
    d.say('Fields and sliders work like the buttons: *panel_field*, *panel_slider*.', at=b('FILTER'), box=BOX); d.click(b('FILTER')); d.key('ctrl+a'); d.type('panel_slider'); d.wait(3)
    d.hush()
    with d.cut(): d.click(b('FILTER')); d.key('ctrl+a'); d.key('Delete'); d.key('Return'); d.wait(.5); d.key('Escape'); d.wait(1.5)
    d.say('Another window: BRIGHTNESS. Nothing to do here. The same button has the same wood, in *every* window.', at=camp.btn(d, 'DIALOGS'), box=(760, 260)); d.click(camp.btn(d, 'DIALOGS')); d.wait(1.5); d.click(camp.item(d, 'BRIGHTNESS')); d.wait(4)
    d.say('Questions, and OPEN and SAVE, are not in this menu. They take the same colors, so they match, too.', box=LOW, tail=False); d.wait(3)
    d.hush()
    with d.cut(): d.key('Escape'); d.wait(1); d.key('Escape'); d.wait(1); camp.on(d, False)

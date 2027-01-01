"""EP12.05: the SAMPLE: OK, CANCEL, headings and lists of windows that are not open; the pipette; the new OK button in a real window."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, PIC, LOW, TOP, OFF
TITLE = '12.05 - Buttons, lists and windows'
LEARN = ['Parts that are not open', 'Click a piece', 'OK in your color', 'Take a color with a pipette', 'See it at work']
NEXT = ['Sliders and their ticks', 'The pictures on the buttons', 'Borrow a look']
COLORS = dict(k='#1e1e28', g='#3c3c46', w='#e6e6f0', G='#28a05a', R='#a03232', b='#3c78dc', y='#ffd250')
ART = """
kkkkkkkkkkkkkkkk
kbbbbbbbbbbbbbbk
kbwwwwbbbbbbbRbk
kkkkkkkkkkkkkkkk
kggggggggggggggk
kgwwwwgggggggggk
kggggggggggggggk
kgwwwwwwggyyyygk
kggggggggggggggk
kgwwwwggyyyyyygk
kggggggggggggggk
kggggggggggggggk
kgGGGGGggRRRRRgk
kgGwwGGggRwwRRgk
kgGGGGGggRRRRRgk
kkkkkkkkkkkkkkkk""".split()


def film(d):
    m = d.smap
    d.say('Menus, questions, effect windows: they are not on the screen now. How do you color them?', box=TOP, tail=False); into(d, 1, 2)
    d.say('With ==SAMPLE==: one of each kind. A button, a field, a list, a menu ...', at=m('VIEW_1'), box=LOW); d.click(m('VIEW_1')); d.wait(2)
    d.say('Click what you mean: the ==OK== button. The page CONTROLS opens at its row.', at=m('piece:OK BUTTON'), box=LOW); d.click(m('piece:OK BUTTON')); d.wait(2)
    d.say('A teal for it: 0E8C8C. Every OK in DRAW has it from now on.', at=m('color:OK BUTTON'), box=LOW); d.paint('OK BUTTON', '0E8C8C'); d.wait(2)
    d.say('The same color for the ==HEADING==? The *pipette* beside it takes the next color you click. The OK button!', at=m('pipette:HEADING'), box=LOW); d.click(m('pipette:HEADING')); d.wait(1.2); d.click(m('piece:OK BUTTON', .1)); d.wait(2.2)
    d.say('The ==CHOSEN ROW== of a list: 2A5C6E.', at=m('piece:CHOSEN ROW'), box=LOW); d.click(m('piece:CHOSEN ROW')); d.wait(1); d.paint('CHOSEN ROW', '2A5C6E'); d.wait(1.8)
    d.say('One kind of window alone: ==QUESTIONS==, in the list below. Its DELETE button, a loud red: E02020.', at=m('list:QUESTIONS'), box=LOW); d.click(m('list:QUESTIONS')); d.wait(1.4); d.click(m('piece:DELETE BUTTON')); d.wait(1); d.paint('DELETE BUTTON', 'E02020'); d.wait(1.8)
    d.say('==OK==, and now a real window: `Ctrl+,`, the settings.', box=LOW, tail=False); ok(d); d.key('ctrl+comma'); d.wait(2)
    d.say('There is the teal button, and there are the headings.', at=d.setting('btn:OK'), box=(1000, 1000))
    with d.near(d.setting('btn:OK'), 2): d.wait(2.4)
    d.hush(); d.key('Escape'); d.wait(1)

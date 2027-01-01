"""EP12.03: THIS PART, ALL BARS, EVERYTHING: how far a color goes, who wins, the star, RESET THIS and RESET ALL."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, PIC, LOW, TOP, OFF
TITLE = '12.03 - One part, a group, all of it'
LEARN = ['Only this part', 'All the bars', 'All of DRAW', 'Who wins?', 'Stars show the way', 'Start over']
NEXT = ['Turn all colors at once', 'Buttons, lists, windows', 'Borrow a look']
COLORS = dict(k='#1e1e28', g='#6e6e78', d='#3c3c46', G='#206040', L='#50b478', p='#a03c78', w='#e6e6f0')
ART = """
kkkkkkkkkkkkkkkk
kGGGGGGGGGGGGGGk
kkkkkkkkkkkkkkkk
kppppppppppppppk
kkkkkkkkkkkkkkkk
kgkddddddddddkgk
kgkdwwddddwwdkgk
kgkdwddddddwdkgk
kgkddddddddddkgk
kgkddddddddddkgk
kgkdwddddddwdkgk
kgkdwwddddwwdkgk
kgkddddddddddkgk
kkkkkkkkkkkkkkkk
kGGGGGGGGGGGGGGk
kkkkkkkkkkkkkkkk""".split()


def film(d):
    m = d.smap
    d.say('A color can be for one part, for a *group* of parts, or for all of DRAW.', box=TOP, tail=False); into(d)
    d.say('The ==EDIT BAR==, in the list. Above its colors stands ==THIS PART==.', at=m('list:EDIT BAR'), box=PIC); d.click(m('list:EDIT BAR')); d.wait(1.6)
    d.say('BACKGROUND: A03C78. Only the edit bar has it.', at=m('color:BACKGROUND'), box=PIC); d.paint('BACKGROUND', 'A03C78'); d.wait(2)
    d.say('Now ==ALL BARS==, and a green: 206040. The menu bar, the status bar, all of them go along.', at=m('LEV_1'), box=PIC); d.click(m('LEV_1')); d.wait(1); d.paint('BACKGROUND', '206040'); d.wait(2.4)
    d.say('But not the edit bar! What a part has of *its own* wins over its group.', at=m('part:EDIT BAR'), box=PIC); d.wait(2.6)
    d.say('And ==EVERYTHING==: an ACCENT of FFB43C. Pressed buttons, sliders and checks are orange, in every window.', at=m('LEV_2'), box=PIC); d.click(m('LEV_2')); d.wait(1); d.paint('ACCENT', 'FFB43C'); d.wait(1); d.click(m('VIEW_1')); d.wait(2.6)
    d.say('The ==*== beside a name: here is something of its own. So you find what you changed.', at=m('list:EDIT BAR', .9), box=PIC); d.click(m('VIEW_0')); d.wait(2.4)
    d.say('Only the edit bar as before? Click it, ==RESET THIS==. Now it is green like its group.', at=m('R1'), box=PIC); d.click(m('list:EDIT BAR')); d.wait(1); d.click(m('R1')); d.wait(2.4)
    d.say('==RESET ALL== takes every change away. Too much? UNDO brings it back.', at=m('RA'), box=PIC); d.click(m('RA')); d.wait(2); d.click(m('UNDO')); d.wait(1.8)
    d.say('OK. Green bars and orange accents: one color for a group, one for all of DRAW.', box=TOP, tail=False); ok(d); d.wait(1.4)

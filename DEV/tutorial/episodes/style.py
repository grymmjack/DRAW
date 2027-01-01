"""What the films of chapter 12 share: the farm as the picture, and the way into the STYLE MAP."""
import time
PIC = (640, 660)    # a bubble's corner: over the map's picture
LOW = (760, 860)    # lower, where the SAMPLE is empty
TOP = (380, 100)    # on DRAW itself
OFF = (1500, 1350)  # the pointer out of the way


def before(d, sky=False): d.layers('128', *d.episode('11.01')['farm'](sky)); d.fit(); d.move(OFF); d.wait(.4)


def into(d, page=None, level=None, sample=False, hidden=False):
    """EDIT > STYLE MAP..., and there a page (1 COLORS 2 CONTROLS 3 PICTURES 4 LOOKS), a level (0 part 1 group 2 everything), the SAMPLE."""
    d.menu('edit', 'STYLE MAP')
    for _ in range(60):
        if d._up('.smap', 'SMAP 1'): break
        time.sleep(.2)
    d.wait(1.4)
    if sample: d.click(d.smap('VIEW_1')); d.wait(.8)
    if level is not None: d.click(d.smap(f'LEV_{level}')); d.wait(.8)
    if page: d.click(d.smap(f'TAB_{page}')); d.wait(.8)


def ok(d):
    d.click(d.smap('OK')); d.wait(1.8); d.move(OFF); d.wait(1)


def pull(d, name, a, b, secs=1.6):
    """A slider, dragged from a to b (0 .. 1)."""
    d.stroke([d.smap(name, a), d.smap(name, b)], secs); d.wait(.8)

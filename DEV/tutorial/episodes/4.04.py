"""EP4.04: a robot in nine layers: a group of three, fold, move, opacity, a layer dragged into it, MERGE GROUP."""
from PIL import Image, ImageDraw
TITLE = '4.04 - Layer groups'
BLACK = 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Pick several layers', 'Put them in a group', 'Fold it, move it', 'Fade it as one', 'Merge what is done']
NEXT = ['Line up and spread layers', 'Symbols, draw once, use often']
COLORS = dict(G='#a0a8b8', D='#505868', Y='#ffcc40', R='#e04040', B='#282838')
ART = """
......RR........
......DD........
...GGGGGGGG.....
...GYYGGYYG..DD.
...GYYGGYYG..GG.
...GGGGGGGG..GG.
...GGDDDDGG..GG.
.....DDDD....GG.
..GGGGGGGGGGGGG.
..GDGGGGGGDGGG..
..GDGGRRGGD.....
..GDGGGGGGD.....
..GGGGGGGGG.....
...DDD..DDD.....
...GGG..GGG.....
..DDDD..DDDD....""".split()


def parts():
    def im(*rects):
        i = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(i)
        for x, y, x2, y2, c in rects: g.rectangle((x, y, x2, y2), fill=c, outline='#282838')
        return i
    A, D = '#a0a8b8', '#606878'
    return [('BACK', Image.new('RGBA', (128, 128), '#405878')), ('LEGS', im((42, 92, 54, 116, D), (66, 92, 78, 116, D), (38, 112, 56, 119, A), (64, 112, 82, 119, A))),
            ('BODY', im((36, 58, 84, 94, A), (52, 70, 68, 82, '#e04040'))), ('HEAD', im((40, 26, 80, 54, A), (56, 54, 64, 58, D), (59, 16, 61, 26, D))),
            ('EYES', im((46, 34, 56, 44, '#ffcc40'), (64, 34, 74, 44, '#ffcc40'))), ('ARM', im((84, 62, 98, 72, A), (92, 72, 100, 90, D))),
            ('HAND', im((88, 90, 104, 98, A))), ('WRENCH', im((94, 98, 98, 114, '#ffcc40'), (90, 114, 102, 119, '#ffcc40')))]


def before(d):
    d.layers(*parts()); d.fit()


def film(d):
    p = d.px; L = d.layer
    d.move(p(20, 110))
    d.say('A robot in eight layers. That is a long list, and a hand is no use without its arm.', box=TOP, tail=False); d.wait(2.2)
    d.say('Click ARM, then __hold__ `Ctrl` and click HAND and WRENCH.', at=L('ARM'), box=ROW); d.click(L('ARM')); d.hold('Control_L'); d.click(L('HAND')); d.wait(.3); d.click(L('WRENCH')); d.let_go('Control_L'); d.wait(1.2)
    d.say('`Ctrl+Shift+G`: the three are in a [group]{gold}.', box=ROW, tail=False); d.key('ctrl+shift+g'); d.wait(1.4); d.hush(); d.rename('', 'RIGHT ARM'); d.wait(1)
    d.say('Click the group, `V`, and drag: the whole arm goes along.', at=L('RIGHT ARM'), box=ROW); d.click(L('RIGHT ARM')); d.key('v'); d.wait(.3); d.stroke([p(96, 80), p(100, 52)], 1.4); d.key('Return'); d.wait(1.2)
    d.say('One layer in it still moves alone.', at=L('WRENCH'), box=ROW); d.click(L('WRENCH')); d.stroke([p(100, 78), p(100, 74)], .9); d.key('Return'); d.wait(1.2)
    d.say('The group has an *opacity* of its own, and an *eye*.', at=L('RIGHT ARM', 'geye'), box=ROW); d.click(L('RIGHT ARM', 'geye')); d.wait(1.2); d.click(L('RIGHT ARM', 'geye')); d.wait(1)
    d.say('Finished with the arm? The triangle folds it to one row.', at=L('RIGHT ARM', 'fold'), box=ROW); d.click(L('RIGHT ARM', 'fold')); d.wait(1.6); d.folded = 3
    d.say('The head: EYES and HEAD, `Ctrl+Shift+G`.', at=L('EYES'), box=ROW); d.click(L('EYES')); d.hold('Control_L'); d.click(L('HEAD')); d.let_go('Control_L'); d.wait(.4); d.key('ctrl+shift+g'); d.wait(1.4)
    d.say('This one is done for good. LAYER > MERGE GROUP: *one* layer, and it looks the same.', box=TOP, tail=False); d.menu('layer', 'MERGE GROUP'); d.wait(2.2)
    d.say('`Ctrl+G` makes an empty group, `Ctrl+Shift+U` takes one apart. The layers stay.', box=TOP, tail=False); d.wait(2.4)
    d.say('Few rows, good names: you will thank yourself next week.', box=TOP, tail=False); d.key('b'); d.move(p(20, 110)); d.wait(3)

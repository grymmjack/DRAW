"""EP4.07: a night street in layers and groups: solo, Shift+click, a group's opacity, PASS THROUGH, a live effect on a group, DISTRIBUTE, copies by Alt+drag."""
from PIL import Image, ImageDraw
TITLE = '4.07 - Layers, the fine tricks'
BLACK = 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['One layer alone', 'Find a layer by clicking', 'Light through a group', 'An effect on a group', 'Copies by dragging']
NEXT = ['Transform, five ways to bend', 'Fade things out']
COLORS = dict(N='#181830', H='#584868', R='#803838', Y='#ffd860', K='#303040', G='#303038', M='#f0f0d0')
ART = """
NNNNNNNNNNNNNNNN
NNNNNNNNNNNNMMNN
NNNRRRRRNNNNMMNN
NNRRRRRRRNNNNNNN
NRRRRRRRRRNNNNNN
NHHHHHHHHHNNNNNN
NHYYHHYYHHNNYYNN
NHYYHHYYHHNYYYYN
NHYYHHYYHHNYYYYN
NHHHHHHHHHNNYYNN
NHHHYYYHHHNNKKNN
NHHHYYYHHHNNKKNN
NHHHYYYHHHNNKKNN
GGGGGGGGGGGGKKGG
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG""".split()


def parts():
    def new(fill=None):
        i = Image.new('RGBA', (192, 128), fill); return i, ImageDraw.Draw(i)
    sky, g = new('#181830'); g.ellipse((150, 12, 170, 32), fill='#f0f0d0'); g.rectangle((0, 104, 191, 127), fill='#34343e')
    for i in range(30): g.point(((i * 53) % 192, (i * 29) % 70), fill='#8088b0')
    wall, g = new(); g.rectangle((20, 50, 84, 104), fill='#584868'); g.rectangle((46, 82, 58, 104), fill='#302838')
    roof, g = new(); g.polygon(((12, 50), (52, 22), (92, 50)), fill='#803838')
    win, g = new(); [g.rectangle((x, 60, x + 12, 74), fill='#ffd860') for x in (28, 64)]
    light, g = new(); g.polygon(((26, 60), (78, 60), (112, 127), (0, 127)), fill='#604818')
    out = [('SKY', sky), ('WALL', wall), ('ROOF', roof), ('WINDOWS', win), ('LIGHT', light)]
    for n, x in enumerate((108, 122, 168)):
        l, g = new(); g.rectangle((x, 70, x + 1, 110), fill='#50505c'); g.rectangle((x - 3, 62, x + 4, 70), fill='#ffe890'); out.append((f'LAMP {n + 1}', l))
    return out


def before(d):
    d.layers(*parts()); d.fit(); d.click(d.layer('WALL')); d.hold('Control_L'); [d.click(d.layer(n)) for n in ('ROOF', 'WINDOWS', 'LIGHT')]; d.let_go('Control_L'); d.key('ctrl+shift+g'); d.wait(1); d.rename('', 'HOUSE'); d.click(d.layer('LAMP 1')); d.wait(.4)


def film(d):
    p = d.px; L = d.layer; q = d.props
    d.move(p(100, 122))
    d.say('A night with nine layers and a group. Five tricks for pictures like this.', box=TOP, tail=False); d.wait(2)
    d.say('**One.** `Alt`+click an eye: only that layer. The same again: all are back.', at=L('ROOF', 'eye'), box=ROW); d.hold('Alt_L'); d.click(L('ROOF', 'eye')); d.wait(1.8); d.click(L('ROOF', 'eye')); d.let_go('Alt_L'); d.wait(1.2)
    d.say('**Two.** Which layer is that lamp on? `V`, and `Shift`+click it in the picture.', at=p(169, 66), box=(1880, 300)); d.key('v'); d.hold('Shift_L'); d.click(p(169, 66)); d.let_go('Shift_L'); d.wait(1.6)
    d.say('**Three.** The LIGHT of the windows, on ADD. It leaves the house and falls on the *street*: a group lets it PASS THROUGH.', at=L('LIGHT'), box=ROW); d.click(L('LIGHT')); d.wait(.4); d.move(d.layer_bar('blend')); d.wheel(False, 4, .3); d.wait(2)
    d.say('Set the group to NORMAL, and the light stays inside.', at=L('HOUSE'), box=ROW); d.click(L('HOUSE')); d.wait(.4); d.move(d.layer_bar('blend')); d.wheel(False, 1); d.wait(2); d.wheel(True, 1); d.wait(1.2)
    d.say('**Four.** A live effect on a group changes everything in it. EFFECTS > LIVE EFFECTS: HUE SATURATION.', box=TOP, tail=False); d.menu('effects', 'LIVE EFFECTS...'); d.wait(1); d.effect('HUE SATURATION'); d.wait(1)
    d.say('Pull HUE: walls, roof, door and light turn together.', at=d.props('I_HUE'), box=TOP); d.stroke([d.props('I_HUE', .5), d.props('I_HUE', .12), d.props('I_HUE', .7)], 2.6); d.wait(1.8)
    d.say('**Five.** `Alt`+drag a row: a *copy* of that lamp.', at=L('LAMP 3'), box=ROW); d.click(L('LAMP 3')); a = L('LAMP 3'); b = L('LAMP 1'); d.stroke([a, (b[0], b[1] + 8)], 1.2, holding=('Alt_L',)); d.wait(1.6)
    d.say('It lies exactly on the first one. `V`, and drag it to its own place.', box=TOP, tail=False); d.key('v'); d.stroke([p(168, 66), p(146, 66)], 1.2); d.wait(1.4)
    d.say('Small tricks. In a picture with forty layers, they are the whole difference.', box=TOP, tail=False); d.key('b'); d.move(p(100, 122)); d.wait(3)

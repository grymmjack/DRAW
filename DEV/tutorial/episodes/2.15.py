"""EP2.15: HEAL (specks, a scratch, OUTLINE round a post) and CLONE (READS ALL LAYERS, FLIP H, SCALE, STAMP) on a photo (CC0, Bonnie Moreland)."""
from PIL import Image, ImageDraw
TITLE = '2.15 - Repair a photo'
TOP = (700, 420)
SIDE = (1880, 760)
LEARN = ['Take out specks', 'Heal a scratch', 'Remove a whole thing', 'Paint with the picture', 'Leave the photo as it is']
NEXT = ['Lighten, darken, sharpen, blur', 'Layers, the basics']
COLORS = dict(R='#ff5555', Y='#ffff55', B='#5555ff', W='#ffffff', K='#000000', S='#aaaaff', G='#00aa00')
ART = """
WWWWWWWWWWWWWWWW
WSSSSSSSSSSSSSSW
WSSSRRYYRRSSSSSW
WSSRRRYYRRRSSSSW
WSSBBRYYRBBSSSSW
WSSBBBYYBBBSSSSW
WSSSRRYYRRSSSSSW
WSSSSRYYRSSSSSSW
WSSSSSYYSSSSSSSW
WSSSSSKKSSSSSSSW
WGGGGGGGGGGGGGGW
WGGGGGGGGGGGGGGW
WBBBBBBBBBBBBBBW
WBBBBBBBBBBBBBBW
WWWWWWWWWWWWWWWW
................""".split()


def photo(root):
    im = Image.open(root + '/SAMPLES/COLOR-TEST/PHOTOS/LANDSCAPE-BALLOON.jpg').convert('RGB').resize((320, 213), Image.LANCZOS); g = ImageDraw.Draw(im)
    for x, y, r in ((44, 34, 2), (72, 62, 1), (214, 30, 2), (286, 58, 1), (60, 176, 2), (196, 188, 1)): g.ellipse((x - r, y - r, x + r, y + r), fill='#fff8e8')
    g.line((176, 12, 196, 40, 206, 74), fill='#fff8f0', width=1)                                    # the scratch
    g.rectangle((250, 66, 253, 152), fill='#2c2018'); g.rectangle((240, 71, 263, 73), fill='#2c2018')  # the post
    return im.convert('RGBA')


def before(d):
    from film import ROOT
    d.picture(photo(ROOT), 'balloon'); d.click(d.tool('cmd:4021')); d.wait(.4)


def film(d):
    p = d.px; b = d.bar
    d.move(p(110, 160))
    d.say('An old photo, with specks and a scratch. Eight [RETOUCH]{gold} tools stand in the toolbox. This one is HEAL.', at=d.tool('cmd:4021'), box=TOP); d.wait(2.4)
    d.say('Rest on a speck. What it takes for the spot turns *red* ...', box=SIDE, tail=False); d.move(p(44, 34), .8); d.wait(1.6)
    d.say('... and a click takes it out.', box=SIDE, tail=False); d.click(p(44, 34)); d.wait(.6)
    for q in ((72, 62), (214, 30), (286, 58), (60, 176), (196, 188)): d.move(p(*q), .5); d.wait(.3); d.click(p(*q)); d.wait(.3)
    d.wait(.6)
    d.say('A scratch: drag along it.', box=SIDE, tail=False); d.stroke([p(176, 12), p(196, 40), p(206, 74)], 2); d.wait(1.4)
    d.say('A bigger thing? MODE: OUTLINE.', at=b('S3'), box=TOP); d.click(b('S3')); d.wait(1)
    d.say('A line round the post, once about. Let go, and it is gone.', box=SIDE, tail=False); d.stroke([p(*q) for q in ((236, 66), (238, 60), (252, 60), (267, 64), (267, 78), (258, 84), (258, 154), (252, 158), (246, 154), (246, 84), (237, 78), (236, 68))], 3.4); d.wait(2)
    d.click(b('S0')); d.wait(.3)
    d.say('Now a second balloon, with CLONE. First a new layer, and READS on ALL LAYERS: the photo itself is not touched.', at=b('S0'), box=TOP); d.click(d.tool('cmd:4020')); d.key('ctrl+shift+n'); d.wait(.6); d.click(b('R1')); d.wait(1.4)
    d.say('`Alt`+click: *copy from here*.', box=SIDE, tail=False); d.move(p(128, 82), .8); d.hold('Alt_L'); d.click(p(128, 82)); d.let_go('Alt_L'); d.wait(1)
    d.say('SOURCE: smaller, and mirrored. STAMP puts down one whole copy with each click.', at=b('X1'), box=TOP); d.click(b('A2')); d.wait(.3); d.click(b('X1')); d.wait(.3); d.click(b('XC', .067)); d.wait(.3); d.click(b('RA', .36)); d.wait(.8)
    d.say('The brush shows what will come. Click.', box=SIDE, tail=False); d.move(p(238, 44), 1.2); d.wait(1); d.click(p(238, 44)); d.wait(1.6)
    d.say('Its *eye* off and on: the photo, and the photo with a guest.', at=d.layer('', 'eye'), box=(1180, 420)); d.click(d.layer('', 'eye')); d.wait(1.2); d.click(d.layer('', 'eye')); d.wait(1.4)
    d.say('HEAL takes things out, CLONE brings them in.', box=SIDE, tail=False); d.move(p(300, 190)); d.wait(3)

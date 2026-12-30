"""EP8.08: an SVG file opened, recolored, a node pulled, a circle added, read as text in the INSPECTOR, copied as SVG, exported as SVG and as PDF, opened again."""
import os, subprocess
TITLE = '8.08 - SVG files, in and out'
TOP = (380, 84)
LOW = (400, 1180)
LEARN = ['Open an SVG', 'Change the drawing', 'Look at its text', 'Write an SVG', 'Write a PDF']
NEXT = ['Vector layers, shapes that stay shapes', 'Trace a picture into shapes', 'Slices, many files from one picture']
COLORS = dict(n='#1e2446', B='#91a4f0', O='#ffa000', k='#0f1432', G='#6478d2')
ART = """
kkkkkkkkkkkkkkkk
knnnnnBBnnnnnnnk
knnnBBBBBnnnnnnk
knnBBnnBBnnBnnnk
knnBBnnnnBBBnnnk
knnBBnnBBBBBnnnk
knnBBnBBnnBBnnnk
knnBBnnBBnBBnnnk
knnBBnnBBnBBnnnk
knnBBBBBBnBBnnnk
knnnnBBnnnBBnnnk
knnnnnnnBBBnnOOk
knnnnnBBBnnnOOOO
knnnnBBnnnnnOOOO
knnnnnnnnnnnnOOk
kkkkkkkkkkkkkkkk""".split()


def before(d):
    if d._lines('CODEV') and d.state('CODEV')[0] != '0': d.menu('view', 'PANELS', 'INSPECTOR'); d.wait(.6)
    d.new_image('128'); d.wait(.6); d.move((2000, 1150))


def film(d):
    p = d.px
    def row(t):  # the line of the text that holds t
        v = [int(x) for x in d.state('CODEV')]
        n = next(int(l.split()[1]) for l in open(d.dump, encoding='latin-1') if l.startswith('CODEVR ') and t in l)
        return (v[1] + 150) * d.k, (v[11] + 5 + (n - 1 - v[8]) * v[5]) * d.k
    d.say('SVG is the format for shapes: logos, icons, maps. `Ctrl+O` opens one like a picture.', box=TOP, tail=False); d.open_one('SAMPLES/SVG/GJ 2024 Logo.svg'); d.wait(1.2)
    d.say('It comes in as a ==vector layer==. Nothing was turned into pixels: `V`, click it, and right-click a color.', at=d.layer('GJ 2024 LOGO.SVG'), box=(1300, 500)); d.key('v'); d.wait(.3); d.click(p(1580, 900)); d.wait(.8); d.right_click(d.chip(4)); d.wait(1); d.key('Escape'); d.wait(.4)
    d.say('`A` shows its corners. Two of them, with `Shift`: the foot gets longer.', at=p(1720, 1880), box=LOW); d.key('a'); d.wait(.3); d.click(p(1580, 900)); d.wait(.8); a, b = d.node(3, 4), d.node(3, 5); d.click(a); d.wait(.4); d._key('keydown', 'shift'); d.wait(.2); d.click(b); d._key('keyup', 'shift'); d.wait(.5); d.stroke([a, (a[0] - 84, a[1] + 48)], 1); d.wait(.9); d.key('Escape'); d.key('v'); d.wait(.3); d.click(p(-300, 1000)); d.wait(.4)
    d.say('A dot beside it: `C`.', at=p(2680, 1660), box=LOW); d.right_click(d.chip(21)); d.click(d.clear_chip()); d.key('c'); d.wait(.3); d.stroke([p(2480, 1400), p(3000, 1920)], .8, holding=('shift',)); d.wait(.9); d.key('v'); d.wait(.4)
    d.say('An SVG is *text*. VIEW > PANELS > ==INSPECTOR==: the same picture, in words.', box=TOP, tail=False); d.menu('view', 'PANELS', 'INSPECTOR'); d.wait(1.4)
    d.say('Click a line, and its shape is selected.', at=row('<path'), box=TOP); d.click(row('<path')); d.wait(1.5); d.key('Escape', 4, .3)
    d.say('And the other way: a click on the dot, and there is its line.', at=p(2740, 1660), box=TOP); d.click(p(2740, 1660)); d.wait(1.8)
    d.say('COPY takes all of it for a text editor or a web page. `Ctrl+C` does the same with the shape you selected.', at=d.px(2740, 1660), box=TOP); d.key('ctrl+c'); d.wait(1.6); d.hush(); d.key('Escape')
    o = os.path.join(d.home, 'out'); os.makedirs(o, exist_ok=True); svg, pdf = os.path.join(o, 'logo.svg'), os.path.join(o, 'logo.pdf')
    d.say('Out again: FILE > ==EXPORT SVG==. All the vector layers you can see go into it.', box=TOP, tail=False); d.menu('file', 'EXPORT SVG'); d.wait(1); d.save_as(svg, 40); d.wait(1)
    d.say('For paper: FILE > ==EXPORT PDF==. The whole picture, and the shapes stay shapes.', box=TOP, tail=False); d.menu('file', 'EXPORT PDF'); d.wait(1); d.save_as(pdf, 40); d.wait(1); d.hush()
    big = os.path.join(o, 'big'); os.makedirs(big, exist_ok=True); big = os.path.join(big, 'big.png'); subprocess.run(['magick', '-background', '#1e2446', '-density', '288', svg, '-gravity', 'center', '-crop', '2560x1440+900+1400', '+repage', big], check=True); d.show(big, 1)
    d.say('Our new file, drawn by *another* program and three times as big. Sharp, at every size.', box=TOP, tail=False); d.wait(2.5)

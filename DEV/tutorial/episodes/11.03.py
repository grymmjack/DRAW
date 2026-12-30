"""EP11.03: move and dock the panels: SWATCHES under the Layers, as a tab, floating; wider toolbox, folded, F11, Tab, the lock, back AS SHIPPED."""
TITLE = '11.03 - Move and dock the panels'
TOP = (380, 84)
LEARN = ['Open a panel', 'Below, or as a tab', 'Let one float', 'Wider, or folded', 'Only the picture', 'Back to the start']
NEXT = ['Workspaces', 'Customize the toolbars', 'Themes and sizes']
COLORS = dict(k='#1e1e28', g='#5a5a64', w='#dcdce6', b='#5a8ce6', B='#96beff', y='#ffd250')
ART = """
kkkkkkkkkkkkkkkk
kgkwwwwwwwkggggk
kgkwwwwwwwkggggk
kgkwwwwwwwkggggk
kgkwwwwwwwkggggk
kgkwwwwwwwkkkkkk
kgkwwwwwyykbbbbk
kgkwwwwwyykBBBBk
kgkwwwwwwykbbbbk
kgkwwwwwwwybbbbk
kgkwwwwwwwkybbbk
kgkwwwwwwwkbybyk
kgkwwwwwwwkbbyyk
kgkwwwwwwwkbyyyk
kgkwwwwwwwkbbbbk
kkkkkkkkkkkkkkkk""".split()


def before(d): d.layers('128', *d.episode('11.01')['farm']()); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    k = d.k; box = (1000, 1000)
    def mid(n, fy=.5): a = d._panel(n); return ((a[0] + a[2] * .5) * k, (a[1] + a[3] * fy) * k)
    def drag(a, b, hold=1.6): d.move(a); d._button(1, True); d.wait(.4); d.glide([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 60), b], 1.6); d.wait(hold); d._button(1, False); d.wait(1.2)
    d.say('VIEW > ==PANELS== has every panel of DRAW. SWATCHES, say: thousands of colors in sets.', box=TOP, tail=False); d.menu('view', 'PANELS', 'SWATCHES'); d.wait(1.6)
    d.say('Drag it by its *title* onto the Layers, low down. The blue box shows where it will land.', at=d.title('swatches'), box=box); drag(d.title('swatches'), mid('layers', .88))
    d.say('Below the Layers, and they share the room. Now up, onto the *middle*.', at=d.title('swatches'), box=box); d.wait(1); drag(d.title('swatches'), mid('layers'))
    tab = d.dock_tab
    d.say('Two *tabs* in one place. A click on LAYERS, a click on SWATCHES.', at=tab('layers'), box=box); d.click(tab('layers')); d.wait(1.4); d.click(tab('swatches')); d.wait(1.4)
    d.say('A ==double-click== on this line folds it all away. Another one opens it again.', at=tab('layers+'), box=box); d.double_click(tab('layers+')); d.wait(2); d.double_click(tab('layers+')); d.wait(1.4)
    d.say('Drop a panel on the *picture*, and it floats there, wherever you want it.', at=tab('swatches'), box=box); drag(tab('swatches'), (1300, 260), .6)
    d.say('And onto the Layers again. It is as easy as that.', at=d.title('swatches'), box=box); drag(d.title('swatches'), mid('layers'), .8)
    x = d._panel('toolbox'); x = (x[0] + x[2]) * k
    d.say('Grab the *edge* of a panel: a toolbox with six columns ...', at=(x, 500), box=box); d.stroke([(x, 500), (x + 48 * k, 500)], 1.6); d.wait(1.6)
    x = d._panel('toolbox'); x = (x[0] + x[2]) * k
    d.say('... or with four again.', at=(x, 500), box=box); d.stroke([(x, 500), (x - 48 * k, 500)], 1.4); d.wait(1)
    d.say('`F11`: only the *picture*. And `F11` again: all of it is back.', box=TOP, tail=False); d.key('F11'); d.wait(2.6); d.key('F11'); d.wait(1.6)
    d.say('`Tab` hides the toolbox, `Ctrl+L` the Layers.', box=(1000, 100), tail=False); d.key('Tab'); d.wait(1.6); d.key('ctrl+l'); d.wait(1.8); d.key('ctrl+l'); d.wait(.6); d.key('Tab'); d.wait(1)
    d.say('Do you move them by mistake, with a pen? `Ctrl+Shift+L` *locks* them all.', box=TOP, tail=False); d.key('ctrl+shift+l'); d.wait(1); drag(tab('swatches'), mid('swatches', .8), .8); d.key('ctrl+shift+l'); d.wait(1)
    d.say('DRAW keeps your order. The one it came with: VIEW > WORKSPACE > ==CONFIGURE WORKSPACES==, and ==AS SHIPPED==.', box=(1560, 1130), tail=False); d.menu('view', 'WORKSPACE', 'CONFIGURE WORKSPACES'); d.wait(1.6); d.click(d.win('DEL')); d.wait(1.6); d.click(d.win('A_DEL')); d.wait(1.4); d.key('Escape'); d.wait(2)

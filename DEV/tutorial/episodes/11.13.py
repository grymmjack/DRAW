"""EP11.13: the walkthrough player's editing: a bubble typed and dragged, HOLD, a pause, CUT, FASTER, a zoom moved, the looks, Ctrl+Z, SAVE VIDEO."""
GRAB = True  # (DRAW's own recorder is what is shown)
KEYS_AT = 3  # (bottom right: at the left they would lie over the time line)
TITLE = '11.13 - Edit a walkthrough and save it'
TOP = (380, 100)
LEARN = ['Write speech bubbles', 'Hold the picture', 'Cut and speed up', 'Point the zoom', 'Change the look', 'Save the video']
NEXT = ['Record a walkthrough', 'Time-lapse of your picture', 'Capture and mark up the screen']
COLORS = dict(k='#1e1e28', w='#e6e6f0', r='#eb3c3c', b='#5a8ce6', g='#50b45a', y='#ffd250', m='#8c8c96')
ART = """
................
.yyyyyyyyyyy....
.ykkkkkkkkky....
.ykwwkwwwkky....
.ykkkkkkkkky....
.yyyyyyyyyyy....
....yy..........
....y...........
kkkkkkkkkkkkkkkk
kbbbbkkkrrkkbbbk
kbbbbkkkrrkkbbbk
kkkkkkkkkkkkkkkk
kkgggggkkkkkgggk
kkgggggkkkkkgggk
kkkkkkkkkkkkkkkk
................""".split()


def before(d):
    """The recording that is edited: a mushroom, and a while where nothing useful happens."""
    d.episode('11.12')['before'](d); p = d.px
    def drag(key, c, a, b, secs=.7): d.click(d.chip(c)); d.key(key); d.stroke([p(*a), p(*b)], secs); d.wait(.3)
    d.key('ctrl+alt+w'); d.wait(1); d.click(d.win('COUNTD_0')); d.click(d.win('OK')); d.wait(1.2)
    drag('shift+r', 31, (26, 32), (37, 54)); drag('shift+c', 22, (10, 12), (53, 36), 1)
    d.move((700, 1000)); d.wait(.4); d.move((1500, 200)); d.wait(.5); d.move((900, 300)); d.wait(.6)  # (the dull part)
    for a, b in (((16, 20), (22, 26)), ((29, 14), (36, 20)), ((41, 21), (47, 27))): drag('shift+c', 31, a, b, .4)
    d.click(d.chip(0)); d.key('b'); d.click(p(29, 41)); d.wait(.3); d.click(p(34, 41)); d.wait(.3); d.stroke([p(29, 45), p(30, 46), p(33, 46), p(34, 45)], .7); d.wait(.8)
    d.key('ctrl+alt+w'); d.wait(2); d.click(d.win('OK')); d.wait(1); d.move((1500, 1350)); d.wait(.4)


def film(d):
    w = d.win; side = (1700, 880); up = (1720, 860); tl = d.tline; it = d.witem
    def go(sec): d.click(tl('TIME', sec)); d.wait(.5)
    d.say('A walkthrough of a mushroom, just recorded. VIEW > WALKTHROUGH > ==OPEN==. Now it gets words.', box=TOP, tail=False); d.menu('view', 'WALKTHROUGH', 'OPEN...'); d.file_window(); d.wait(.8); d.click(d.newest()); d.wait(.5); d.key('Return'); d.wait(4); d.key('space')
    d.say('Below the picture is its ==time line==: your keys, the mouse, the zooms. A click in it goes there.', at=tl('MOUSE', 3), box=side); go(2); d.wait(.6)
    d.say('`+ BUBBLE`, and type. `Marks` as in these films work, too.', at=w('ADDB'), box=side); d.click(w('ADDB')); d.wait(.6); d.type('First the stem: `Shift+R` makes a **filled** box.', 60); d.wait(1)
    b = it('bubble'); d.say('*Drag* it out of the way, and its yellow point to what it is about.', at=b[3], box=side); at = (b[3][0] + 40, b[3][1] + 25); d.stroke([at, (at[0] - 60, at[1] - 330)], 1); d.wait(.6); d.stroke([it('bubble')[2], (806, 522)], .8); d.wait(1)
    d.say('HOLD: ==TYPING==. The picture *waits* until the words are there. ALWAYS: as long as the bubble shows.', at=w('HOLDS_1'), box=side); d.click(w('HOLDS_2')); d.wait(1); d.click(w('HOLDS_1')); d.wait(.8)
    d.say('`+ PAUSE`: here it stands still for a moment.', at=w('ADDP'), box=side); go(7.5); d.click(w('ADDP')); d.wait(1.4)
    a, b = it('zoom', 2), it('zoom', 3); a, b = a[0] + a[1] + .3, b[0] - 1.5
    d.say('Here nothing happens. Drag in the TIME row to *mark* it ...', at=tl('TIME', (a + b) / 2), box=side); d.stroke([tl('TIME', a), tl('TIME', b)], 1); d.wait(1)
    d.say('... and ==CUT==. It is gone. A thin red line shows where, and brings it back.', at=w('ADDC'), box=side); d.click(w('ADDC')); d.wait(1.4)
    d.say('The three dots take long. Mark them, ==FASTER==, 8 X.', at=w('ADDF'), box=side); z = it('zoom', 3); d.stroke([tl('TIME', z[0]), tl('TIME', z[0] + z[1] - 1)], 1); d.wait(.5); d.click(w('ADDF')); d.wait(.6); d.click(w('SPEED_8')); d.wait(1)
    d.say('The green blocks are the ==zooms==. Press one. ALL OF IT shows the frame: drag it to what matters.', at=it('zoom')[4], box=(1700, 1070)); d.click(it('zoom')[4]); d.wait(.6); d.click(w('ZVIEW_1')); d.wait(1); z = it('zoom')[2]; d.stroke([z, (z[0] - 40, z[1] + 60)], 1); d.wait(1); d.click(w('ZVIEW_0')); d.wait(.8)
    d.say('The tab ==LOOK==. STYLE: PAPER ... COMIC ... and back to DRAW.', at=w('TAB_1'), box=(1020, 520)); d.click(it('bubble')[4]); d.wait(.5); d.click(w('TAB_1')); d.wait(.6); d.click(w('ST1_PAPER')); d.wait(1.6); d.click(w('ST2_COMIC')); d.wait(1.6); d.click(w('ST1_DRAW')); d.wait(1)
    d.say('`Ctrl+Z` takes back whatever you did here. The recording itself is *never* changed.', box=side, tail=False); d.move((1500, 1180)); d.key('ctrl+z', 2, .9); d.wait(.5); d.click(w('ST1_DRAW')); d.wait(.5)
    d.say('From the start: that is your film.', box=side, tail=False); d.click(w('TAB_0')); d.key('Home'); d.key('space'); d.wait(17); d.key('space'); go(1)
    d.say('==SAVE VIDEO==: an MP4 plays everywhere.', at=w('VIDEO'), box=side); d.click(w('VIDEO')); d.wait(3)
    d.say('SHARP keeps the small letters crisp. ==SHORTEN==: no long waits. FADES: out of black, and into it.', at=w('SIZE_3'), box=side); d.click(w('SIZE_3')); d.wait(.7); d.click(w('STILL_1')); d.wait(.7); d.click(w('FADES_1')); d.wait(3)
    d.say('Below, it says how large it gets. SAVE, a name, and the bar runs. Three notes: *done*.', at=w('OK'), box=side); d.click(w('OK')); d.save_as(d.home + '/mushroom.mp4'); d.wait(2)
    with d.fast(4):
        for _ in range(240):
            if any(l.startswith('ARTWV WORKING=2') for l in open(d.dump + '.artw', encoding='latin-1')): break
            d.wait(.5)
    d.wait(2)

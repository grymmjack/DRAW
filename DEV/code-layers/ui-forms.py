#!/usr/bin/env python3
"""The forms of the UI samples (SAMPLES/CODE-LAYERS/UI/UI-*.draw.bas), written from one table.

    DEV/code-layers/ui-forms.py          writes SAMPLES/CODE-LAYERS/UI/UI-<NAME>.html for each

Every UI sample's form has the same last two tabs - STYLE (look, state, zoom, corners, colours)
and MORE (shadow, font, where it sits) - read by UI_begin in UI-KIT.BM. The first tab is the
widget's own: its fields are below. Edit here, run this, never edit the .html by hand.

A field: (type, NAME, LABEL, ...) + optional keywords status= show= enable=
    ('range', NAME, LABEL, min, max, value[, step])      ('number', NAME, LABEL, min, max, value)
    ('text', NAME, LABEL, value)                          ('area', NAME, LABEL, value, rows)
    ('check', NAME, LABEL, on)                            ('color', NAME, LABEL, '#RRGGBB')
    ('select', NAME, LABEL, [choices], value)             ('seg', NAME, [choices], value)
    ('icon', NAME, LABEL, value)                          a select of UI-KIT's icons
    ('head', TITLE)                                       a new section
"""
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
OUT = os.path.join(ROOT, 'SAMPLES', 'CODE-LAYERS', 'UI')
ICONS = ("NONE|CLOSE|CHECK|PLUS|MINUS|UP|DOWN|LEFT|RIGHT|MENU|SEARCH|HOME|GEAR|HEART|STAR|PLAY|PAUSE|STOP|"
         "FOLDER|OPEN|FILE|NEW|SAVE|TRASH|INFO|WARN|ERROR|QUESTION|USER|BELL|PENCIL|LOCK|EYE|CUT|COPY|PASTE|UNDO|REDO|"
         "BRUSH|ZOOM|GRID|LAYERS|MAIL|DOWNLOAD|UPLOAD|LINK|CLOCK|MIN|MAX|RESTORE").split('|')
LOOKS = ['FLAT', 'ROUNDED', 'BEVEL', 'PIXEL', 'GLASS', 'NEON']
STATES = ['NORMAL', 'HOVER', 'PRESSED', 'DISABLED', 'FOCUSED']
ANCHORS = ['CENTER', 'TOP LEFT', 'TOP', 'TOP RIGHT', 'LEFT', 'RIGHT', 'BOTTOM LEFT', 'BOTTOM', 'BOTTOM RIGHT', 'FILL']
TONES = ['ACCENT', 'INFO', 'SUCCESS', 'WARN', 'DANGER', 'NEUTRAL']


def F(*a, **k):
    return (a, k)


# the STYLE + MORE tabs; a widget may change a default with style={NAME: value}
def common(over):
    d = {'LOOK': 'ROUNDED', 'STATE': 'NORMAL', 'ZOOM': 1, 'RADIUS': 6, 'BORDER': 1,
         'FACE': '#3A4150', 'INK': '#F0F2F5', 'ACCENT': '#4A9EFF', 'EDGE': '#1C2028',
         'BACK': '#202020', 'BACKA': 0, 'SHADOW': True, 'SHX': 0, 'SHY': 3, 'SHSOFT': 4, 'SHA': 110,
         'FONT': '8X16', 'FONTSIZE': 16, 'ANCHOR': 'CENTER', 'MARGIN': 8}
    d.update(over)
    style = [
        F('head', 'LOOK'),
        F('select', 'LOOK', 'LOOK', LOOKS, d['LOOK'], status='FLAT, ROUNDED (A SOFT GRADIENT), BEVEL (OLD-SCHOOL), PIXEL (HARD EDGES), GLASS (GLOSSY), NEON (GLOWING)'),
        F('select', 'STATE', 'STATE', STATES, d['STATE'], status='HOW THE WIDGET IS DRAWN: AS IF THE MOUSE IS OVER IT, PRESSED, GREYED OUT, OR HAS THE KEYBOARD'),
        F('range', 'ZOOM', 'ZOOM', 1, 6, d['ZOOM'], status='DRAWN AT 1/ZOOM OF THE LAYER, THEN SCALED UP: CHUNKY PIXELS'),
        F('range', 'RADIUS', 'CORNERS', 0, 24, d['RADIUS'], status='HOW ROUND THE CORNERS ARE (BEVEL IS ALWAYS SQUARE)'),
        F('range', 'BORDER', 'BORDER', 0, 4, d['BORDER'], status='THE OUTLINE\'S WIDTH (0 = NONE)'),
        F('head', 'COLORS'),
        F('color', 'FACE', 'FACE', d['FACE'], status='THE SURFACE OF BUTTONS, PANELS, WINDOWS'),
        F('color', 'INK', 'TEXT', d['INK'], status='THE TEXT AND ICONS ON IT'),
        F('color', 'ACCENT', 'ACCENT', d['ACCENT'], status='THE DEFAULT BUTTON, A SELECTION, A FILLED TRACK, THE FOCUS RING, NEON\'S GLOW'),
        F('color', 'EDGE', 'EDGE', d['EDGE'], status='THE OUTLINES'),
        F('color', 'BACK', 'BEHIND', d['BACK'], status='THE LAYER BEHIND THE WIDGET'),
        F('range', 'BACKA', 'ALPHA', 0, 255, d['BACKA'], status='HOW MUCH OF IT SHOWS: 0 = SEE-THROUGH'),
    ]
    more = [
        F('head', 'SHADOW'),
        F('check', 'SHADOW', 'DROP SHADOW', d['SHADOW']),
        F('range', 'SHX', 'ACROSS', -12, 12, d['SHX'], enable='SHADOW'),
        F('range', 'SHY', 'DOWN', -12, 12, d['SHY'], enable='SHADOW'),
        F('range', 'SHSOFT', 'SOFT', 0, 20, d['SHSOFT'], enable='SHADOW', status='HOW BLURRED (PIXEL: ALWAYS HARD)'),
        F('range', 'SHA', 'DARK', 0, 255, d['SHA'], enable='SHADOW'),
        F('head', 'FONT'),
        F('fontsel', 'FONT', 'FONT', d['FONT']),
        F('number', 'FONTSIZE', 'SIZE', 6, 96, d['FONTSIZE'], enable="FONT <> '8X8' AND FONT <> '8X16' OR LEN(FONTFILE) > 0",
          status='A TTF FONT\'S SIZE IN PIXELS (PIXEL FONTS ARE SHARP AT THEIR OWN SIZE AND ITS MULTIPLES)'),
        F('file', 'FONTFILE', 'FILE', '.ttf,.otf', status='ANY FONT FILE: IT WINS OVER FONT'),
        F('head', 'PLACE'),
        F('select', 'ANCHOR', 'ANCHOR', ANCHORS, d['ANCHOR'], status='WHERE ON THE LAYER IT SITS; FILL STRETCHES IT TO THE EDGES'),
        F('range', 'MARGIN', 'MARGIN', 0, 64, d['MARGIN'], status='THE GAP TO THE LAYER\'S EDGE'),
    ]
    return style, more


W = {}

W['UI-BUTTON'] = dict(tab='BUTTON', about='A button: its text, an icon, what kind of button, its size.', fields=[
    F('text', 'LABEL', 'TEXT', 'OK'),
    F('seg', 'KIND', ['BUTTON', 'PRIMARY', 'DANGER', 'GHOST'], 'PRIMARY', status='BUTTON, THE DEFAULT ONE (ACCENT), A RED ONE, AN OUTLINE ONLY'),
    F('icon', 'ICON', 'ICON', 'CHECK'),
    F('seg', 'ICONPOS', ['LEFT', 'RIGHT', 'TOP', 'ONLY'], 'LEFT', enable="ICON <> 'NONE'", status='THE ICON BEFORE THE TEXT, AFTER IT, ABOVE IT, OR ALONE'),
    F('range', 'ICONSIZE', 'ICON SIZE', 8, 48, 16, enable="ICON <> 'NONE'"),
    F('head', 'SIZE'),
    F('range', 'W', 'WIDTH', 16, 400, 120),
    F('range', 'H', 'HEIGHT', 12, 200, 32),
], size=(240, 96))

W['UI-TOOLBAR'] = dict(tab='TOOLBAR', about='A row (or column) of icon buttons with dividers.', fields=[
    F('text', 'ITEMS', 'ICONS', 'NEW OPEN SAVE | CUT COPY PASTE | UNDO REDO', status='ICON NAMES, SPACE BETWEEN; | DRAWS A DIVIDER'),
    F('text', 'ON', 'PRESSED', 'SAVE', status='ICONS DRAWN PRESSED (ON), SPACE BETWEEN'),
    F('text', 'OVER', 'MOUSE OVER', 'COPY', status='THE ICON THE MOUSE IS OVER'),
    F('text', 'OFF', 'GREYED', 'REDO', status='ICONS DRAWN DISABLED'),
    F('head', 'LAYOUT'),
    F('seg', 'ORIENT', ['ACROSS', 'DOWN'], 'ACROSS'),
    F('range', 'BTN', 'BUTTON', 12, 64, 28, status='EACH BUTTON\'S SIZE'),
    F('range', 'ICONSIZE', 'ICON SIZE', 8, 48, 16),
    F('range', 'GAP', 'GAP', 0, 16, 2),
    F('check', 'LABELS', 'NAMES UNDER THE ICONS', False),
    F('check', 'BAR', 'A BAR BEHIND', True),
    F('check', 'QUIET', 'ONLY ON / OVER BUTTONS SHOW', True, status='A MODERN TOOLBAR: A BUTTON\'S BODY ONLY WHEN IT IS PRESSED OR THE MOUSE IS OVER IT'),
], size=(320, 160), style={'RADIUS': 4})

W['UI-PANEL'] = dict(tab='PANEL', about='A panel: a header with a title, and rows of text or properties.', fields=[
    F('text', 'TITLE', 'TITLE', 'PROPERTIES'),
    F('icon', 'ICON', 'ICON', 'LAYERS'),
    F('seg', 'HEADER', ['BAR', 'LINE', 'NONE'], 'BAR', status='A TITLE BAR, A TITLE OVER A LINE, OR NO HEADER'),
    F('check', 'TWISTY', 'A FOLD ARROW', True),
    F('check', 'OPEN', 'OPEN', True, status='OFF: FOLDED TO ITS HEADER'),
    F('check', 'CLOSEBTN', 'A CLOSE BUTTON', False),
    F('head', 'BODY'),
    F('seg', 'ROWS', ['TEXT', 'PROPERTIES'], 'PROPERTIES', status='PROPERTIES: EACH LINE NAME: VALUE, IN TWO COLUMNS'),
    F('area', 'BODY', 'BODY', 'NAME: LAYER 1\nOPACITY: 100%\nBLEND: NORMAL\nVISIBLE: YES\nLOCKED: NO', 5),
    F('range', 'ROWH', 'ROW', 10, 40, 18),
    F('head', 'SIZE'),
    F('range', 'W', 'WIDTH', 40, 500, 220),
    F('range', 'H', 'HEIGHT', 30, 400, 140),
], size=(260, 180))

W['UI-WINDOW'] = dict(tab='WINDOW', about='A window: title bar, buttons, menu bar, content, status bar.', fields=[
    F('text', 'TITLE', 'TITLE', 'UNTITLED - PAINT'),
    F('icon', 'ICON', 'ICON', 'BRUSH'),
    F('select', 'BUTTONS', 'BUTTONS', ['MIN MAX CLOSE', 'CLOSE', 'DOTS', 'NONE'], 'MIN MAX CLOSE', status='DOTS: THREE COLOURED CIRCLES ON THE LEFT'),
    F('seg', 'TALIGN', ['LEFT', 'CENTER'], 'LEFT', status='THE TITLE\'S PLACE'),
    F('check', 'ACTIVE', 'ACTIVE', True, status='OFF: THE GREYED TITLE OF A WINDOW IN THE BACK'),
    F('range', 'TITLEH', 'TITLE BAR', 12, 40, 20),
    F('head', 'INSIDE'),
    F('text', 'MENUBAR', 'MENUS', 'FILE EDIT VIEW HELP', status='EMPTY: NO MENU BAR'),
    F('select', 'CONTENT', 'CONTENT', ['EMPTY', 'TEXT', 'LIST', 'GRID', 'CANVAS'], 'CANVAS'),
    F('text', 'STATUS', 'STATUS', 'READY', status='EMPTY: NO STATUS BAR'),
    F('check', 'GRIP', 'A SIZE GRIP', True),
    F('head', 'SIZE'),
    F('range', 'W', 'WIDTH', 80, 600, 320),
    F('range', 'H', 'HEIGHT', 60, 400, 220),
], size=(360, 260))

W['UI-DIALOG'] = dict(tab='DIALOG', about='A message box: icon, title, message, a check box, buttons.', fields=[
    F('select', 'KIND', 'ICON', ['NONE', 'INFO', 'WARN', 'ERROR', 'QUESTION'], 'WARN'),
    F('text', 'TITLE', 'TITLE', 'SAVE CHANGES?'),
    F('area', 'MESSAGE', 'MESSAGE', 'YOUR PICTURE HAS CHANGES THAT ARE NOT SAVED. SAVE THEM BEFORE CLOSING?', 3),
    F('text', 'BUTTONS', 'BUTTONS', 'SAVE|DON\'T SAVE|CANCEL', status='THE BUTTONS, | BETWEEN'),
    F('number', 'DEFAULT', 'DEFAULT', 0, 6, 1, status='WHICH BUTTON IS THE DEFAULT (ACCENT) ONE; 0 = NONE'),
    F('seg', 'BALIGN', ['LEFT', 'CENTER', 'RIGHT', 'FILL'], 'RIGHT', status='WHERE THE BUTTONS SIT'),
    F('text', 'CHECK', 'CHECK BOX', 'DON\'T ASK AGAIN', status='A CHECK BOX OVER THE BUTTONS; EMPTY = NONE'),
    F('check', 'CHECKED', 'TICKED', False, enable='LEN(CHECK) > 0'),
    F('head', 'FRAME'),
    F('check', 'TITLEBAR', 'A TITLE BAR', True, status='OFF: A CARD, THE TITLE IN BIG TEXT INSIDE'),
    F('range', 'DIM', 'DIM BEHIND', 0, 255, 0, status='DARKENS THE LAYER BEHIND THE DIALOG (A MODAL BACKDROP)'),
    F('range', 'W', 'WIDTH', 120, 600, 320),
    F('range', 'H', 'HEIGHT', 60, 400, 150),
], size=(360, 200))

W['UI-CHECK'] = dict(tab='CHECKS', about='Check boxes, radio buttons, switches or toggle buttons, one per line.', fields=[
    F('seg', 'KIND', ['CHECK', 'RADIO', 'SWITCH', 'TOGGLE'], 'CHECK'),
    F('area', 'ITEMS', 'ITEMS', '*WI-FI\nBLUETOOTH\n*SOUND\n-AIRPLANE MODE', 4, status='ONE PER LINE: *ON  -GREYED  (BOTH: *-)'),
    F('select', 'MARK', 'MARK', ['CHECK', 'CROSS', 'DOT', 'FILL'], 'CHECK', show="KIND = 'CHECK'"),
    F('number', 'OVER', 'MOUSE OVER', 0, 20, 0, status='THE LINE THE MOUSE IS OVER (0 = NONE)'),
    F('number', 'FOCUS', 'FOCUS', 0, 20, 0, status='THE LINE WITH THE KEYBOARD (0 = NONE)'),
    F('head', 'LAYOUT'),
    F('text', 'GROUP', 'GROUP', 'OPTIONS', status='A BOX AROUND THEM WITH THIS TITLE; EMPTY = NONE'),
    F('seg', 'ORIENT', ['DOWN', 'ACROSS'], 'DOWN'),
    F('seg', 'SIDE', ['TEXT RIGHT', 'TEXT LEFT'], 'TEXT RIGHT', show="KIND <> 'TOGGLE'"),
    F('range', 'BOX', 'SIZE', 8, 40, 14),
    F('range', 'GAP', 'GAP', 0, 30, 6),
], size=(260, 150))

W['UI-SLIDER'] = dict(tab='SLIDER', about='A slider: track, fill, knob, ticks, a value; one or two knobs.', fields=[
    F('range', 'VALUE', 'VALUE', 0, 100, 40),
    F('check', 'TWO', 'TWO KNOBS (A RANGE)', False),
    F('range', 'VALUE2', 'TO', 0, 100, 80, enable='TWO'),
    F('text', 'LABEL', 'LABEL', 'VOLUME'),
    F('seg', 'SHOW', ['NONE', 'VALUE', 'TIP'], 'VALUE', status='THE NUMBER BESIDE THE SLIDER, IN A TIP OVER THE KNOB, OR NOT AT ALL'),
    F('text', 'UNITS', 'UNITS', '%'),
    F('head', 'SHAPE'),
    F('seg', 'ORIENT', ['ACROSS', 'UP'], 'ACROSS'),
    F('seg', 'KNOB', ['ROUND', 'SQUARE', 'BAR', 'ARROW'], 'ROUND'),
    F('range', 'KNOBSIZE', 'KNOB', 6, 40, 16),
    F('range', 'TRACK', 'TRACK', 2, 20, 6),
    F('range', 'TICKS', 'TICKS', 0, 20, 0, status='MARKS ALONG THE TRACK (0 = NONE)'),
    F('check', 'FILLED', 'FILL UP TO THE KNOB', True),
    F('range', 'LENGTH', 'LENGTH', 40, 500, 200),
], size=(280, 160))

W['UI-SCROLLBAR'] = dict(tab='SCROLLBAR', about='A scroll bar, alone or beside the list it scrolls.', fields=[
    F('range', 'POS', 'POSITION', 0, 100, 30),
    F('range', 'THUMB', 'THUMB', 5, 100, 25, status='HOW MUCH OF THE CONTENT SHOWS (THE THUMB\'S SHARE OF THE TRACK)'),
    F('seg', 'ORIENT', ['UP', 'ACROSS'], 'UP'),
    F('check', 'ARROWS', 'ARROW BUTTONS', True),
    F('check', 'THIN', 'THIN (NO TRACK)', False, status='A THIN BAR OVER THE CONTENT, AS PHONES DRAW IT'),
    F('select', 'OVER', 'MOUSE OVER', ['NONE', 'THUMB', 'ARROW 1', 'ARROW 2', 'TRACK'], 'THUMB'),
    F('head', 'SIZE'),
    F('range', 'THICK', 'THICKNESS', 4, 40, 14),
    F('range', 'LENGTH', 'LENGTH', 30, 500, 160),
    F('check', 'CONTENT', 'A LIST BESIDE IT', True, status='A BOX OF NUMBERED LINES, SCROLLED TO THE POSITION'),
], size=(240, 180))

W['UI-TABS'] = dict(tab='TABS', about='A row of tabs over a page.', fields=[
    F('text', 'TABS', 'TABS', 'HOME|VIEW|SOUND|ABOUT', status='THE TABS, | BETWEEN'),
    F('text', 'ICONS', 'ICONS', 'HOME EYE BELL INFO', status='AN ICON PER TAB, SPACE BETWEEN (NONE = NO ICON)'),
    F('number', 'ACTIVE', 'ACTIVE', 1, 12, 1),
    F('number', 'OVER', 'MOUSE OVER', 0, 12, 3),
    F('seg', 'STYLE', ['FOLDER', 'PILLS', 'LINE', 'JOINED'], 'FOLDER'),
    F('seg', 'SIDE', ['TOP', 'BOTTOM'], 'TOP'),
    F('check', 'CLOSEX', 'A CLOSE X ON EACH', False),
    F('check', 'SHARE', 'TABS SHARE THE WIDTH', False),
    F('head', 'PAGE'),
    F('check', 'PAGE', 'A PAGE UNDER THEM', True),
    F('area', 'PAGETEXT', 'PAGE TEXT', 'THE PAGE OF THE ACTIVE TAB.', 2, enable='PAGE'),
    F('range', 'W', 'WIDTH', 60, 600, 300),
    F('range', 'H', 'HEIGHT', 20, 400, 150),
    F('range', 'TABH', 'TAB HEIGHT', 12, 40, 22),
], size=(320, 180))

W['UI-PROGRESS'] = dict(tab='PROGRESS', about='Progress: a bar, stripes, blocks, a ring, a spinner or steps.', fields=[
    F('seg', 'KIND', ['BAR', 'STRIPES', 'BLOCKS', 'RING', 'SPIN', 'STEPS'], 'BAR'),
    F('range', 'VALUE', 'DONE', 0, 100, 65, show="KIND <> 'STEPS' AND KIND <> 'SPIN'"),
    F('text', 'LABEL', 'LABEL', 'DOWNLOADING...'),
    F('check', 'PCT', 'SHOW THE PERCENT', True, show="KIND <> 'STEPS' AND KIND <> 'SPIN'"),
    F('text', 'STEPS', 'STEPS', 'CART|ADDRESS|PAYMENT|DONE', show="KIND = 'STEPS'"),
    F('number', 'STEP', 'AT STEP', 1, 12, 3, show="KIND = 'STEPS'"),
    F('check', 'MOVE', 'MOVE WITH THE FRAMES', True, status='STRIPES SLIDE, THE SPINNER TURNS (ON AN ANIMATED SHEET)'),
    F('head', 'SIZE'),
    F('range', 'W', 'LENGTH', 30, 500, 240, show="KIND <> 'RING' AND KIND <> 'SPIN'"),
    F('range', 'H', 'THICKNESS', 4, 60, 14),
    F('range', 'SIZE', 'SIZE', 16, 300, 64, show="KIND = 'RING' OR KIND = 'SPIN'"),
], size=(300, 100))

W['UI-TEXTFIELD'] = dict(tab='FIELD', about='A text field: text, search, password, number, dropdown or a text area.', fields=[
    F('seg', 'KIND', ['TEXT', 'SEARCH', 'PASSWORD', 'NUMBER', 'DROPDOWN', 'AREA'], 'TEXT'),
    F('text', 'VALUE', 'VALUE', 'GRYMMJACK', show="KIND <> 'AREA'"),
    F('area', 'AREA', 'TEXT', 'DEAR DIARY,\nTODAY I DREW A PICTURE WITH CODE.', 3, show="KIND = 'AREA'"),
    F('text', 'PLACEHOLDER', 'EMPTY TEXT', 'TYPE HERE...', status='THE GREY HINT IN AN EMPTY FIELD'),
    F('text', 'LABEL', 'LABEL', 'USER NAME'),
    F('seg', 'LABELPOS', ['ABOVE', 'LEFT', 'NONE'], 'ABOVE'),
    F('text', 'HINT', 'HINT', 'LETTERS AND NUMBERS', status='A LINE UNDER THE FIELD; EMPTY = NONE'),
    F('check', 'ERR', 'AN ERROR (RED)', False),
    F('check', 'CARET', 'THE TEXT CURSOR', True),
    F('check', 'SEL', 'TEXT SELECTED', False),
    F('icon', 'ICON', 'ICON', 'USER', show="KIND = 'TEXT'"),
    F('check', 'OPEN', 'THE LIST OPEN', True, show="KIND = 'DROPDOWN'"),
    F('text', 'OPTIONS', 'CHOICES', 'GRYMMJACK|RICK|GUEST', show="KIND = 'DROPDOWN'"),
    F('head', 'SIZE'),
    F('range', 'W', 'WIDTH', 40, 500, 200),
    F('range', 'H', 'HEIGHT', 14, 200, 26),
], size=(280, 130))

W['UI-MENU'] = dict(tab='MENU', about='A menu bar, a drop-down or a right-click menu, with checks, shortcuts and submenus.', fields=[
    F('seg', 'KIND', ['MENUBAR', 'DROPDOWN', 'CONTEXT'], 'MENUBAR'),
    F('text', 'BAR', 'MENUS', 'FILE EDIT VIEW HELP', show="KIND = 'MENUBAR'"),
    F('number', 'OPENED', 'OPEN MENU', 0, 12, 1, show="KIND = 'MENUBAR'", status='WHICH MENU OF THE BAR IS OPEN (0 = NONE)'),
    F('text', 'BUTTON', 'BUTTON', 'OPTIONS', show="KIND = 'DROPDOWN'"),
    F('area', 'ITEMS', 'ITEMS', 'NEW|CTRL+N\nOPEN...|CTRL+O\nSAVE|CTRL+S\n-\n*SHOW GRID|G\n~PRINT|CTRL+P\n>EXPORT AS\n-\nQUIT|CTRL+Q', 6,
      status='ONE PER LINE: TEXT|SHORTCUT  - A LINE  *TICKED  ~GREYED  >SUBMENU'),
    F('text', 'ICONS', 'ICONS', 'NEW OPEN SAVE - GRID NONE DOWNLOAD - CLOSE', status='AN ICON PER ITEM (- FOR A LINE, NONE FOR NO ICON)'),
    F('number', 'OVER', 'MOUSE OVER', 0, 30, 7, status='THE ITEM THE MOUSE IS ON'),
    F('text', 'SUB', 'SUBMENU', 'PNG|GIF|BMP|QB64 SOURCE', status='THE ITEMS OF THE SUBMENU (SHOWN WHEN THE MOUSE IS ON A > ITEM)'),
    F('head', 'SIZE'),
    F('range', 'W', 'WIDTH', 60, 400, 170, status='THE NARROWEST A MENU IS'),
    F('range', 'ROWH', 'ROW', 12, 40, 20),
], size=(360, 240), style={'ANCHOR': 'TOP LEFT', 'RADIUS': 4})

W['UI-TOOLTIP'] = dict(tab='TIP', about='A tool tip, a toast, a speech bubble or a notice.', fields=[
    F('seg', 'KIND', ['TIP', 'TOAST', 'BUBBLE', 'NOTICE'], 'TIP'),
    F('area', 'TEXT', 'TEXT', 'SAVE THE PICTURE (CTRL+S)', 3),
    F('text', 'TITLE', 'TITLE', 'SAVED', show="KIND = 'NOTICE' OR KIND = 'TOAST'"),
    F('icon', 'ICON', 'ICON', 'SAVE'),
    F('seg', 'TONE', TONES, 'ACCENT', status='THE COLOUR OF A TOAST\'S OR NOTICE\'S STRIPE AND ICON'),
    F('check', 'CLOSEX', 'A CLOSE X', False),
    F('head', 'POINTER'),
    F('seg', 'ARROW', ['NONE', 'UP', 'DOWN', 'LEFT', 'RIGHT'], 'DOWN', status='A POINTER ON ONE SIDE, TOWARD WHAT IT IS ABOUT'),
    F('range', 'ARROWAT', 'AT', 0, 100, 30, enable="ARROW <> 'NONE'", status='WHERE ALONG THAT SIDE (%)'),
    F('range', 'ARROWS', 'SIZE', 3, 30, 7, enable="ARROW <> 'NONE'"),
    F('head', 'SIZE'),
    F('range', 'W', 'WIDTH', 30, 400, 220, status='THE WIDEST IT GETS: THE TEXT WRAPS'),
    F('range', 'PAD', 'PADDING', 2, 24, 6),
], size=(300, 140))

W['UI-BADGE'] = dict(tab='BADGE', about='Badges, chips, tags, a dot, an avatar, a counter.', fields=[
    F('seg', 'KIND', ['BADGE', 'CHIP', 'TAG', 'AVATAR', 'COUNTER'], 'CHIP'),
    F('text', 'TEXT', 'TEXT', 'PIXEL ART|RETRO|8-BIT|QB64', status='| BETWEEN: SEVERAL IN A ROW'),
    F('icon', 'ICON', 'ICON', 'NONE'),
    F('seg', 'TONE', TONES, 'ACCENT'),
    F('check', 'OUTLINE', 'OUTLINE ONLY', False),
    F('check', 'CLOSEX', 'A CLOSE X', True, show="KIND = 'CHIP'"),
    F('number', 'COUNT', 'COUNT', 0, 999, 7, show="KIND = 'COUNTER'"),
    F('icon', 'ON', 'COUNTER ON', 'BELL', show="KIND = 'COUNTER'"),
    F('seg', 'STATUS', ['NONE', 'ONLINE', 'AWAY', 'BUSY', 'OFF'], 'ONLINE', show="KIND = 'AVATAR'"),
    F('head', 'SIZE'),
    F('range', 'H', 'HEIGHT', 8, 64, 20),
    F('range', 'GAP', 'GAP', 0, 20, 4),
    F('check', 'WRAP', 'WRAP TO MORE ROWS', True),
], size=(300, 100), style={'RADIUS': 10})


def esc(s):
    # plain, as the hand-written forms are: only & " < > need it (inside "..." an ' is fine,
    # and the expression's <> reads well either way)
    return str(s).replace('&', '&amp;').replace('"', '&quot;').replace('<', '&lt;').replace('>', '&gt;')


def esca(s):  # an attribute: <> stays as written (show-if="KIND <> 'A'")
    return str(s).replace('&', '&amp;').replace('"', '&quot;')


def attrs(k):
    a = ''
    if 'show' in k:
        a += f' show-if="{esca(k["show"])}"'
    if 'enable' in k:
        a += f' enable-if="{esca(k["enable"])}"'
    if 'status' in k:
        a += f' status="{esca(k["status"])}"'
    return a


FONTS = [('BUILT IN', ['8X8', '8X16']),
         ('PIXEL', ['MINECRAFTIA', 'PRESS START', '04B', 'PUBLIC PIXEL', 'TINY5', 'PICO-8', 'C64', 'DPAINT']),
         ('FANCY', ['ALAGARD', 'HYPERSPACE', 'VECTREX'])]


def field(a, k, ind):
    t = a[0]
    p = '  ' * ind
    if t == 'head':
        return None
    if t == 'seg':
        _, n, ch, v = a
        b = ''.join(f'<button value="{esc(c)}"{" checked" if c == v else ""}>{esc(c)}</button>' for c in ch)
        return f'{p}<div class="row"{attrs(k)}><div role="segmented" name="{n}">{b}</div></div>'
    n, lab = a[1], a[2]
    L = f'<label>{esc(lab)}</label>'
    if t == 'range':
        mn, mx, v = a[3], a[4], a[5]
        st = f' step="{a[6]}"' if len(a) > 6 else ''
        return f'{p}<div class="row"{attrs(k)}>{L}<input type="range" name="{n}" min="{mn}" max="{mx}"{st} value="{v}"><output>{{{n}}}</output></div>'
    if t == 'number':
        return f'{p}<div class="row"{attrs(k)}>{L}<input type="number" name="{n}" min="{a[3]}" max="{a[4]}" value="{a[5]}"></div>'
    if t == 'text':
        return f'{p}<div class="row"{attrs(k)}>{L}<input type="text" name="{n}" value="{esc(a[3])}"></div>'
    if t == 'area':
        return f'{p}<div class="row"{attrs(k)}>{L}<textarea name="{n}" rows="{a[4]}">{esc(a[3])}</textarea></div>'
    if t == 'check':
        return f'{p}<div class="row"{attrs(k)}><label class="check"><input type="checkbox" name="{n}"{" checked" if a[3] else ""}> {esc(lab)}</label></div>'
    if t == 'color':
        return f'{p}<div class="row"{attrs(k)}>{L}<input type="color" name="{n}" value="{a[3].lower()}"></div>'
    if t == 'file':
        return f'{p}<div class="row"{attrs(k)}>{L}<input type="file" name="{n}" accept="{a[3]}"></div>'
    if t in ('select', 'icon', 'fontsel'):
        if t == 'select':
            ch, v = a[3], a[4]
            o = ''.join(f'<option{" selected" if c == v else ""}>{esc(c)}</option>' for c in ch)
        elif t == 'icon':
            v = a[3]
            o = ''.join(f'<option{" selected" if c == v else ""}>{esc(c)}</option>' for c in ICONS)
        else:
            v = a[3]
            o = ''.join(f'<optgroup label="{g}">' + ''.join(f'<option{" selected" if c == v else ""}>{c}</option>' for c in cs) + '</optgroup>' for g, cs in FONTS)
        return f'{p}<div class="row"{attrs(k)}>{L}<select name="{n}">{o}</select></div>'
    raise SystemExit(f'unknown field type {t}')


def section_list(fields, ind):
    out, open_ = [], False
    p = '  ' * ind
    for a, k in fields:
        if a[0] == 'head':
            if open_:
                out.append(f'{p}</details>')
            out.append(f'{p}<details open>')
            out.append(f'{p}  <summary>{esc(a[1])}</summary>')
            open_ = True
        else:
            out.append(field(a, k, ind + (1 if open_ else 0)))
    if open_:
        out.append(f'{p}</details>')
    return out


def page(wid, d):
    style, more = common(d.get('style', {}))
    lines = ['<!DOCTYPE html>', '<!--',
             f'  {wid}.html - the form of {wid}.draw.bas. {d["about"]}',
             '  WRITTEN BY DEV/code-layers/ui-forms.py - edit the table there and run it, not this file.',
             '  The first tab is the widget\'s own; STYLE and MORE are the same in every UI sample',
             '  (UI_begin in UI-KIT.BM reads them).',
             '-->',
             f'<html><head><meta charset="utf-8"><title>{d["tab"]}</title>',
             '<link rel="stylesheet" href="UI.css">',
             '</head><body>',
             f'<form id="{wid}">',
             '  <tabs>',
             f'    <tab label="{d["tab"]}">']
    lines += section_list(d['fields'], 3)
    lines += ['    </tab>', '    <tab label="STYLE">']
    lines += section_list(style, 3)
    lines += ['    </tab>', '    <tab label="MORE">']
    lines += section_list(more, 3)
    lines += ['    </tab>', '  </tabs>', '</form>', '</body></html>', '']
    return '\n'.join(lines)


CSS = """/* UI.css - the look the UI samples' forms share (UI-*.html link it; DRAW adds UI-<NAME>.css
   after it when there is one). var(--ux-...) are DRAW's theme colours and sizes.
   WRITTEN BY DEV/code-layers/ui-forms.py. */

form { display: block; padding: 2px 4px; }

.row { display: flex; align-items: center; gap: var(--ux-gap); margin: 2px 0; }
.row > label { flex: 0 0 auto; width: 34%; overflow: hidden; white-space: nowrap; }
.row > input.range, .row > select, .row > input.text, .row > .ux-color, .row > .ux-file,
.row > .ux-number, .row > textarea { flex: 1 1 0; width: 1px; min-width: 2em; }
.row > .ux-output { display: block; flex: 0 0 auto; width: 2.6em; text-align: right; white-space: nowrap; }
.row > label.check { width: auto; }

.row > .ux-segmented { display: flex; flex: 1 1 auto; }
.ux-segmented > button { flex: 1 1 0; width: 1px; padding: 1px 2px; }

.ux-summary { color: var(--ux-dim); }
"""

if __name__ == '__main__':
    for wid, d in W.items():
        with open(os.path.join(OUT, wid + '.html'), 'w') as fh:
            fh.write(page(wid, d))
    with open(os.path.join(OUT, 'UI.css'), 'w') as fh:
        fh.write(CSS)
    print(f'{len(W)} forms -> {os.path.relpath(OUT, ROOT)}')

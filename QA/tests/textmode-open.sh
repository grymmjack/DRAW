#!/bin/bash
# =============================================================================
# textmode-open.sh — QA test: text art opens as TEXTMODE, and the file dialog /
# Browser show it (R4-44 / R4-45, Rick 2026-12-08: "i would like to be able to
# open .ans, .xb, .bin, .xbin, .tnd, .asc, .nfo, .diz, .txt files in draw as text
# - so basically open shows them as TEXTMODE category in the dropdown - and i
# would also like to add to the file browser previews preview support for these
# ... it should always render as antialiased thumbs" + "max rows to render can
# be the top 100 rows").
#
#   1 each format opened from the command line: a TEXTMODE layer, its cells
#     (cols x rows) and kind (.txt / .nfo / .diz / .asc: ASCII, .ans: ANSI);
#     a TundraDraw file keeps rows past 25; a 300,000-line .txt comes in capped
#   2 File > Open: a file named in the dialog opens as TEXTMODE too
#   3 the Browser in thumbnail view: every text-art file gets a thumbnail
#   4 its preview pane: the picture is the top 100 rows at most (a 300,000-line
#     .txt: 1600 px tall), shrunk smooth (antialiased: in-between colours)
#
# Dumps: TMG slot cols rows cellW cellH kind ... | BROWSERSC ... loaded |
# BROWSERPV ... picW picH name.
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== text art opens as TEXTMODE; thumbnails + preview ==="
TO_DIR="/tmp/draw-qa-tmopen-$$"
mkdir -p "$TO_DIR"
python3 - "$TO_DIR" <<'PY'
import sys, struct, os
d = sys.argv[1]
w = lambda n, b: open(os.path.join(d, n), 'wb').write(b)
# ANSI: 30 rows of bright red text
w('a-art.ans', b''.join(b'\x1b[0;1;31mHELLO WORLD %02d \xdb\xdb\xdb\xb2\xb1\xb0\r\n' % i for i in range(30)))
# plain text, LF lines
txt = b''.join(b'Line %d of the plain text file\n' % i for i in range(40))
w('b-plain.txt', txt); w('f-art.nfo', txt); w('g-art.diz', txt); w('h-art.asc', txt)
# BIN: 1600 bytes - with no SAUCE a .bin is 160 columns, so 160 x 5 cells
w('c-art.bin', (b'B\x1e' * 80) * 10)
# XBIN: 40 x 12, no palette / font / compression
w('d-art.xb', b'XBIN\x1a' + struct.pack('<HHBB', 40, 12, 16, 0) + (b'X\x4f' * 40 * 12))
# TundraDraw: white on blue from the first glyph, 80 x 30 cells
w('i-art.tnd', b'\x18TUNDRA24' + bytes([6, 84, 0, 255, 255, 255, 0, 0, 0, 170]) + b'T' * (80 * 30 - 1))
# a long text file: 300,000 lines
w('e-big.txt', b''.join(b'%06d the quick brown fox jumps over the lazy dog\n' % i for i in range(300000)))
PY

tmg() { read -r _ TG_S TG_C TG_R TG_CW TG_CH TG_K _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
open_cli() { # FILE: DRAW launched with it
    draw_quit; draw_settle
    rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="$TO_DIR/$1"; draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "opened $1"
    # (a file longer than a TEXTMODE layer holds says so in an alert first)
    [[ "${2:-}" == alert ]] && { key Return; wait_for 0.8 "alert closed"; }
    # (no dk_begin: its Escape would end the TEXTMODE editing the open starts, and TMG goes with it)
    local n=0; while [[ ! -f "$DK_DUMP" && $n -lt 20 ]]; do sleep 0.2; n=$((n + 1)); done
    dk_park; dk_settle; tmg
}
expect() { # FILE COLS ROWS KIND [alert]
    open_cli "$1" "${5:-}"
    if [[ -z "$TG_S" ]]; then fail "$1: no TEXTMODE layer after opening"; return; fi
    (( TG_C == $2 && TG_R == $3 && TG_K == $4 )) && pass "$1: a TEXTMODE layer, ${TG_C} x ${TG_R} cells, kind $TG_K" || fail "$1: ${TG_C} x ${TG_R} kind $TG_K (want $2 x $3 kind $4)"
}

# 1 the command line
expect a-art.ans 80 30 1
expect b-plain.txt 80 40 0
expect f-art.nfo 80 40 0
expect g-art.diz 80 40 0
expect h-art.asc 80 40 0
expect c-art.bin 160 5 1 # (a .bin with no SAUCE is 160 columns wide)
expect d-art.xb 40 12 1
expect i-art.tnd 80 30 1
open_cli e-big.txt alert
(( TG_C == 80 && TG_R >= 1000 && TG_R <= 2000 )) && pass "e-big.txt (300,000 lines): capped at ${TG_R} rows" || fail "e-big.txt: ${TG_C:-?} x ${TG_R:-?}"
assert_no_crash

# 2 File > Open: Ctrl+L, the folder, Enter; the file selected, Enter
draw_quit; draw_settle; rm -f "$DK_DUMP"; draw_launch 15; wait_for 1.5 "a fresh DRAW"
dk_begin
grep -q '^TMG ' "$DK_DUMP" && info "(a TEXTMODE layer before File > Open?)"
key ctrl+o; wait_for 1.5 "the Open dialog"
key ctrl+l; wait_for 0.4 "the path field"; type_text "$TO_DIR"; key Return; wait_for 0.8 "in $TO_DIR"
# (by name: a-art.ans b-plain.txt c-art.bin d-art.xb ...)
key Home; key Down; key Down; key Down; wait_for 0.4 "d-art.xb selected"
screenshot "textmode-open-dialog"; key Return; wait_for 1.5 "opened from the dialog"
dk_park; dk_settle; tmg
(( TG_C == 40 && TG_R == 12 )) && pass "File > Open d-art.xb: a TEXTMODE layer, 40 x 12" || fail "File > Open: $(grep -m1 '^TMG ' "$DK_DUMP" || echo 'no TMG')"
assert_no_crash

# 2b the menu's File > OPEN... (Alt+O, DRW_open_dialog - Rick 2026-12-08: "file -> open
#    doesn't show textmode files?"): TEXTMODE listed, the file opens as TEXTMODE
draw_quit; draw_settle; rm -f "$DK_DUMP"; draw_launch 15; wait_for 1.5 "a fresh DRAW"
dk_begin
key alt+o; wait_for 1.5 "the OPEN DRAW PROJECT dialog"
key ctrl+l; wait_for 0.4 "the path field"; type_text "$TO_DIR"; key Return; wait_for 0.8 "in $TO_DIR"
key Home; key Down; key Down; key Down; wait_for 0.4 "d-art.xb selected"
screenshot "textmode-open-menu-dialog"; key Return; wait_for 1.5 "opened from the menu's dialog"
dk_park; dk_settle; tmg
(( TG_C == 40 && TG_R == 12 )) && pass "File > OPEN... (Alt+O) d-art.xb: a TEXTMODE layer, 40 x 12" || fail "Alt+O: $(grep -m1 '^TMG ' "$DK_DUMP" || echo 'no TMG')"
assert_no_crash

# 3 the Browser, thumbnail view: every file a thumbnail
draw_quit; draw_settle; rm -f "$DK_DUMP"
SAVED_OPTS=$DRAW_TEST_OPTIONS
DRAW_TEST_OPTIONS+=" --option BROWSER_VISIBLE=1 --option BROWSER_DEFAULT_FOLDER=$TO_DIR --option BROWSER_POS_X=40 --option BROWSER_POS_Y=40 --option BROWSER_WIDTH=560 --option BROWSER_HEIGHT=400 --option BROWSER_DEFAULT_VIEW_MODE=2 --option BROWSER_DEFAULT_PREVIEW_OPEN=0"
draw_launch 15; wait_for 1.5 "the Browser at $TO_DIR"
dk_begin
N=0; LOADED=0
for t in $(seq 1 20); do
    dk_settle
    read -r _ BS_VIS _ _ _ _ _ N _ <<< "$(grep -m1 '^BROWSERS ' "$DK_DUMP")"
    read -r _ _ _ _ _ _ LOADED _ <<< "$(grep -m1 '^BROWSERSC ' "$DK_DUMP")"
    (( N > 0 && LOADED >= N )) && break
    wait_for 0.5 "thumbnails loading ($LOADED of $N)"
done
(( N == 9 && LOADED >= N )) && pass "the Browser: $LOADED thumbnails for the $N text-art files" || fail "the Browser: $LOADED thumbnails of $N entries"
screenshot "textmode-open-thumbs"
DRAW_TEST_OPTIONS=$SAVED_OPTS

# 4 the preview pane: the top 100 rows, shrunk smooth
draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_TEST_OPTIONS+=" --option BROWSER_VISIBLE=1 --option BROWSER_DEFAULT_FOLDER=$TO_DIR --option BROWSER_POS_X=40 --option BROWSER_POS_Y=40 --option BROWSER_WIDTH=560 --option BROWSER_HEIGHT=400 --option BROWSER_DEFAULT_VIEW_MODE=0 --option BROWSER_DEFAULT_PREVIEW_OPEN=1"
draw_launch 15; wait_for 1.5 "the Browser, list + preview"
dk_begin
bs() { read -r _ BS_VIS BS_SEL _ BS_ROWH BS_TOP BS_SCROLL BS_N _ <<< "$(grep -m1 '^BROWSERS ' "$DK_DUMP")"; }
bwin() { read -r _ _ WX WY WW WH _ <<< "$(grep -m1 '^WIN browser ' "$DK_DUMP")"; read -r _ _ LX _ _ _ _ DW _ <<< "$(grep -m1 '^BROWSERL' "$DK_DUMP")"; }
pv() { read -r _ PV_N PV_K PV_PLAY PV_SEEK PV_BX PV_BY PV_BS PV_TX PV_TW PV_PW PV_PH PV_NAME <<< "$(grep -m1 '^BROWSERPV ' "$DK_DUMP")"; }
vx() { echo $(( WX + $1 * WW / DW )); }
vy() { echo $(( WY + $1 * WW / DW )); }
pick() {
    local i fy
    dk_settle; bs; bwin
    for (( i = 0; i < BS_N; i++ )); do
        fy=$(( BS_TOP + i * BS_ROWH - BS_SCROLL + BS_ROWH / 2 ))
        click "$(vx $(( LX + 30 )))" "$(vy "$fy")"; wait_for 0.6 "row $i"; dk_settle; pv
        [[ "$PV_NAME" == "$1" ]] && return 0
    done
    fail "no entry $1 in the list ($BS_N entries)"; return 1
}
pick e-big.txt && { (( PV_PW == 640 && PV_PH == 1600 )) && pass "e-big.txt preview: ${PV_PW} x ${PV_PH} - the top 100 rows" || fail "e-big.txt preview: ${PV_PW} x ${PV_PH} (want 640 x 1600)"; }
pick a-art.ans && {
    (( PV_PW == 640 && PV_PH == 480 )) && pass "a-art.ans preview: ${PV_PW} x ${PV_PH}" || fail "a-art.ans preview: ${PV_PW} x ${PV_PH} (want 640 x 480)"
    # the picture in the pane is shrunk smooth: red text on black gives in-between reds
    # (the picture fills the pane's width from its left edge: previewX + padding;
    #  the red text is the left quarter of the 80 columns, its top rows first)
    read -r _ _ _ _ PVX PVW _ <<< "$(grep -m1 '^BROWSERL' "$DK_DUMP")"
    screenshot "textmode-open-preview"
    snap_region "$(vx $(( PVX + 8 )))" "$(vy $(( BS_TOP + 8 )))" $(( PVW * WW / DW / 5 )) 40 "pvpic"
    NC=$(magick "$SNAP_RESULT" -format '%k' info: 2>/dev/null)
    (( NC >= 6 )) && pass "the preview is antialiased ($NC colours in a patch of it)" || fail "the preview: only $NC colours in a patch (nearest-pixel?)"
}
DRAW_TEST_OPTIONS=$SAVED_OPTS

assert_no_crash
assert_window_exists
draw_quit; draw_settle
rm -rf "${TO_DIR:?}"
info "=== text art opens as TEXTMODE done ==="

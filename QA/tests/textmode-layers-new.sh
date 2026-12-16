#!/bin/bash
# =============================================================================
# textmode-layers-new.sh — QA test: more than one TEXTMODE layer, stacked as a
# file can hold them (Rick 2026-12-10: "the only way i could create multiple
# textmode layer was duplicate in layer panel"; "you should never create an
# illegal export"; a shade drawn on a layer above showed the layer below
# through its holes - "that should not be possible").
#
# TOOLS/TEXTMODE-EDIT TM_add_layer% (Layer > NEW TEXTMODE LAYER, action 2823,
# the Text bar's + LAYER, Layer > NEW TEXT LAYER while TEXTMODE is on),
# TM_current_at% (a click types on the current layer), TM_stack_follow /
# TM_draw_cells (a cell with a clear BG over other TEXTMODE layers draws the one
# cell they make: TOOLS/TEXTMODE TM_comp_cell$, Icy Draw's rule - the colour of
# the lower half below).
#
#   art.ans: row 0 HELLO WORLD 00 (red), row 1 lower half blocks (grey on black)
#   - NEW TEXTMODE LAYER: one more layer, TEXTMODE 2, current, empty, being
#     edited, on the same grid (columns, rows, cell)
#   - a click on the grid types on it (the current layer), "." at (2, 1) over a
#     lower half block: the screen shows the cell's top half GREY (one BG - the
#     lower half's colour), not black over grey as the two layers' pixels would
#   - Ctrl+S while still editing saves (DRAW's Ctrl keys reach DRAW - the text
#     systems now open being edited): the .ans holds HELLO WORLD 00 (row 0
#     through the empty cells) and row 1's "." on BG 7 (SGR 47)
#   - the lower layer picked in the Layers panel, a click on the grid: it is
#     the one edited (the current layer wins over the topmost)
#   - Layer > NEW TEXT LAYER with TEXTMODE on: a TEXTMODE layer (TEXTMODE 3),
#     not a plain text box; the Text bar's + LAYER: one more (TEXTMODE 4)
#
# Dumps: the dock dump's LAYER / LAYERN, TMB / TMG / TMR / TMBC.
#
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: a second layer, stacked as a file holds it ==="
NL_DIR="/tmp/draw-qa-tmnew-$$"
mkdir -p "$NL_DIR"
python3 - "$NL_DIR/art.ans" <<'PY'
import sys
rows = [b"\x1b[0;31mHELLO WORLD 00\x1b[0m", b"\x1b[0;37m" + bytes([220]) * 6 + b"\x1b[0m", b"PLAIN 02"]
open(sys.argv[1], "wb").write(b"\r\n".join(rows) + b"\r\n")
PY
NL_F="$NL_DIR/art.ans"

settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { key Escape; wait_for 0.4 "editing done (? would be typed)"; park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
tb_read() { read -r _ _ _ _ _ _ _ _ TB_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
n_layers() { grep -c '^LAYERN ' "$DK_DUMP"; }
cur_name() { grep '^LAYERN [0-9]* -1 ' "$DK_DUMP" | head -1 | cut -d' ' -f4-; }
cv_read() {
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
}
edit_at() { # COL ROW: click that cell of the grid (8 x 16 cells at the canvas origin)
    cv_read
    local cx=$(( $1 * 8 + 4 )) cy=$(( $2 * 16 + 8 ))
    click $(( CV_X + cx * CV_W / CAN_W )) $(( CV_Y + cy * CV_H / CAN_H )); settle "editing at $1, $2"
}
cell_top_rgb() { # COL ROW: the mean colour of the cell's top half on screen (inside its edges) -> "R G B"
    cv_read
    local x1=$(( CV_X + ($1 * 8) * CV_W / CAN_W )) y1=$(( CV_Y + ($2 * 16) * CV_H / CAN_H ))
    local x2=$(( CV_X + ($1 * 8 + 8) * CV_W / CAN_W )) y2=$(( CV_Y + ($2 * 16 + 7) * CV_H / CAN_H ))
    snap_region $(( x1 + 1 )) $(( y1 + 1 )) $(( x2 - x1 - 2 )) $(( y2 - y1 - 2 )) "cell-$1-$2"
    convert "$SNAP_RESULT" -resize '1x1!' -depth 8 -format '%[fx:int(255*r)] %[fx:int(255*g)] %[fx:int(255*b)]' info: 2>/dev/null
}
row_of() { # LAYER SLOT -> its row in the Layers panel (0 = the top)
    local z; z=$(awk -v l="$1" '$1=="LAYER" && $2==l {print $3; exit}' "$DK_DUMP")
    awk -v z="$z" '$1=="LAYER" && $3>z {n++} END {print n+0}' "$DK_DUMP"
}
layer_of_name() { grep -m1 "^LAYERN [0-9]* -*[01] $1\$" "$DK_DUMP" | awk '{print $2}'; }

draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$NL_F"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
grep -q '^TMG ' "$DK_DUMP" || { key t; settle "the Text tool"; }
tg_read; S1=$G_SLOT; C1="$G_COLS $G_ROWS $G_CW $G_CH"
L1=$(grep -m1 '^LAYERN [0-9]* -1 ' "$DK_DUMP" | awk '{print $2}')
N0=$(n_layers)
[[ "${S1:-0}" -gt 0 ]] && pass "art.ans: a TEXTMODE layer, being edited (slot $S1, $C1)" || { fail "no TMG: [$(grep -m1 '^TMB ' "$DK_DUMP")]"; assert_no_crash; exit 0; }

# --- Layer > NEW TEXTMODE LAYER ---
pal_cmd "new textmode layer"; settle "a new TEXTMODE layer"
tg_read; S2=$G_SLOT
[[ "$(n_layers)" == $(( N0 + 1 )) && "$(cur_name)" == "TEXTMODE 2" ]] && pass "NEW TEXTMODE LAYER: one more layer, TEXTMODE 2, current" || fail "new layer: $(n_layers) layers (was $N0), current [$(cur_name)]"
[[ "${S2:-0}" -gt 0 && "$S2" != "$S1" && "$G_COLS $G_ROWS $G_CW $G_CH" == "$C1" ]] && pass "... being edited, on the same grid ($C1)" || fail "new layer grid: slot $S2 (first $S1) $G_COLS $G_ROWS $G_CW $G_CH"
R0=$(grep -m1 '^TMR 0 ' "$DK_DUMP" | sed 's/^[^|]*|//')
[[ "$R0" =~ ^\.+$ ]] && pass "... and empty (the layer below shows through)" || fail "new layer row 0: [$R0]"
L2=$(layer_of_name "TEXTMODE 2")

# --- typing on it: a clear-BG "." over a lower half block shows ONE BG ---
B_RGB=$(cell_top_rgb 3 1) # a lower half block alone: its top half is black
edit_at 2 1; tb_read
[[ "$TB_SLOT" == "$S2" ]] && pass "a click on the grid edits the current layer (TEXTMODE 2)" || fail "click: editing slot $TB_SLOT (TEXTMODE 2 is $S2)"
type_text "."; settle "typed ."
M0=$(stat -c %Y "$NL_F"); sleep 1.1
key ctrl+s; settle "Ctrl+S while editing"; tb_read
[[ "$(stat -c %Y "$NL_F")" != "$M0" && "$TB_SLOT" == "$S2" ]] && pass "Ctrl+S while the layer is being edited: saved, still editing (DRAW's Ctrl keys are not text)" || fail "Ctrl+S while editing: file $(stat -c %Y "$NL_F") (was $M0), editing slot $TB_SLOT"
key Escape; settle "editing done"
read -r TR TG TB <<< "$(cell_top_rgb 2 1)"
info "cell (2, 1) top half: $TR $TG $TB; a lone lower half block's: $B_RGB"
(( TR > 140 && TG > 140 && TB > 140 )) && pass "the screen: the '.' cell's top half is grey - one BG, the lower half's colour (Icy Draw's rule), as a file can hold it" \
    || fail "the '.' cell's top half is [$TR $TG $TB] (black = the layers' pixels through it: not one cell)"
screenshot "textmode-layers-new-stack"

# --- the file holds the same (saved above) ---
R=$(python3 - "$NL_F" <<'PY'
import sys, re
b = open(sys.argv[1], 'rb').read().split(b'\x1a')[0]
bad = []
if b'HELLO WORLD 00' not in b: bad.append('no HELLO WORLD 00')
rows = b.split(b'\r\n')
sgr = []; got = None
if len(rows) > 1:
    i = 0; r = rows[1]
    while i < len(r):
        m = re.match(rb'\x1b\[([0-9;]*)m', r[i:])
        if m: sgr = m.group(1).split(b';'); i += m.end(); continue
        if r[i:i + 1] == b'.': got = sgr; break
        i += 1
if got is None: bad.append('no . on row 1')
elif b'47' not in got: bad.append('the . on SGR %r (want BG 47)' % b';'.join(got))
print('OK' if not bad else '; '.join(bad))
PY
)
[[ "$R" == OK ]] && pass "Ctrl+S: the .ans holds row 0's HELLO WORLD 00 and row 1's '.' on grey (BG 7) - what the screen shows" || fail "the .ans: $R"

# --- the current layer wins: the lower one picked in the Layers panel ---
RW=$(row_of "$L1")
click $(( LP_X + 60 )) $(( LP_Y + 16 + RW * 20 + 10 )); settle "the lower layer picked (row $RW)"
key t; settle "the Text tool"
edit_at 8 2; tb_read
[[ "$TB_SLOT" == "$S1" ]] && pass "the lower layer current, a click on the grid edits IT (not TEXTMODE 2 on top)" || fail "current layer click: editing slot $TB_SLOT (the lower is $S1, TEXTMODE 2 $S2)"
key Escape; settle "editing done"

# --- Layer > NEW TEXT LAYER with TEXTMODE on; the Text bar's + LAYER ---
N1=$(n_layers)
pal_cmd "new text layer"; settle "NEW TEXT LAYER"
tg_read
[[ "$(n_layers)" == $(( N1 + 1 )) && "$(cur_name)" == "TEXTMODE 3" && "${G_SLOT:-0}" -gt 0 ]] && pass "NEW TEXT LAYER with TEXTMODE on: a TEXTMODE layer (TEXTMODE 3), being edited" || fail "NEW TEXT LAYER: $(n_layers) layers (was $N1), current [$(cur_name)], TMG slot $G_SLOT"
read -r _ _ PX PY PW _ <<< "$(grep -m1 '^TMBC 16 ' "$DK_DUMP")"
if [[ -n "$PW" ]]; then
    click $(( PX + PW / 2 )) $(( PY + 6 )); settle "+ LAYER"
    [[ "$(n_layers)" == $(( N1 + 2 )) && "$(cur_name)" == "TEXTMODE 4" ]] && pass "the Text bar's + LAYER: TEXTMODE 4" || fail "+ LAYER: $(n_layers) layers, current [$(cur_name)]"
else
    fail "no + LAYER on the Text bar: [$(grep '^TMBC' "$DK_DUMP" | tr '\n' ' ')]"
fi
screenshot "textmode-layers-new-four"
assert_no_crash

draw_quit; draw_settle
rm -rf -- "${NL_DIR:?}"
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== TEXTMODE new layers: done ==="

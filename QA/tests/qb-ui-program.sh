#!/bin/bash
# =============================================================================
# qb-ui-program.sh — QA test: File > QUICKBASIC > EXPORT SCREEN + WINDOWS
# (PLANS/QB-HERITAGE.md stage 4: "a screen with its windows as save/restore code,
# so a designed UI runs, not just shows").
#   1. a .bin page; two windows, each on its own TEXTMODE layer (a DOUBLE frame +
#      Alt+W shadow, a SINGLE frame)
#   2. the export: a QuickBASIC program - 80 x 25, two windows in DATA, CR LF
#      lines under 255 characters
#   3. it compiles (QB64-PE) and runs offscreen with its main part swapped for a
#      script that dumps the text screen (SCREEN()): the page as drawn; window 1
#      open (its frame, the page dimmed under its shadow); window 2 open (its
#      frame, the page through its middle); both closed = the page again
#   4. its EXPLODE steps 3 and 5 are DRAW's: ANIM > TRANSITION TO FRAMES (EXPLODE,
#      OPENING, 8 steps) on window 2 makes the same cells
#   5. --export NAME.ui.bas from the command line (a page alone: no windows)
# QA-TIMEOUT: 320
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=BLOCK ANTIALIAS=FALSE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== EXPORT SCREEN + WINDOWS: a text UI as a QuickBASIC program ==="

QU="/tmp/draw-qa-qbui-$$"; mkdir -p "$QU/home"
QU_QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
python3 - "$QU/page.bin" <<'PY'
import struct, sys
body = b"".join(bytes([65 + (c + r) % 26, 0x17]) for r in range(25) for c in range(80))
sauce = b"SAUCE00" + b" " * 75 + b"20261221" + struct.pack("<I", len(body)) + bytes([5, 40]) + bytes(8) + bytes([0, 0]) + bytes(22)
open(sys.argv[1], "wb").write(body + b"\x1a" + sauce[:128])
PY
TR_D="$DK_DUMP.trfx"
draw_quit; draw_settle; rm -f "$TR_D"
export DRAW_EXTRA_ARGS="$QU/page.bin"
draw_launch 15; wait_for 1.5 "a page opened"; DRAW_EXTRA_ARGS=""

DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() { dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
txc() { local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP"); [[ -n "$l" ]] || return 1; read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$l"; }
txp_click() { # CODE: scrolled into view, clicked
    txp_read; txc "$1" || { fail "no control $1"; return 1; }
    local n=0 dir
    while [[ "$C_VIS" != -1 && $n -lt 30 ]]; do
        if (( C_Y > T_VY )); then dir=down; else dir=up; fi
        "scroll_$dir" "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.2; txp_read; txc "$1"; n=$(( n + 1 ))
    done
    [[ "$C_DIS" == 0 ]] || { fail "$1 is greyed"; return 1; }
    click "$(vx $(( C_X + C_W / 2 )))" "$(vy $(( C_Y + C_H / 2 )))"; wait_for 0.5 "click $1"; dk_settle
}
cell_px() { # COL ROW -> CX CY the middle of that 8 x 16 cell on screen
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 16 + 8) * CR_H / CV_H ))
}
mark() { local x y; cell_px "$1" "$2"; x=$CX; y=$CY; cell_px "$3" "$4"; drag "$x" "$y" "$CX" "$CY"; wait_for 0.4 "a block marked"; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return; wait_for 1.5 "$1"; }
d_click() { # DUMP PREFIX CONTROL: click it in the open dialog
    local x y w h
    read -r _ _ x y w h _ <<< "$(grep -m1 "^$2 $3 " "$1" | tr -d '\r')"
    [[ -n "$h" ]] || { fail "control $3 not shown"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.5 "click $3"
}

# --- 1. two windows ------------------------------------------------------------------
dk_begin
key t; wait_for 0.5 "text tool"; dk_park; dk_settle
cell_px 14 2; click "$CX" "$CY"; wait_for 0.6 "the page is edited"; dk_park; dk_settle
txp_click NEWLAYER
mark 14 3 23 6 # (columns under 9 lie under the LAYERS panel)
txp_click FRAME2
key alt+w; wait_for 0.4 "shadow"; key Escape; wait_for 0.3 "let go"
txp_click NEWLAYER
mark 30 10 45 13
txp_click FRAME1
key Escape; wait_for 0.3 "let go"; key Escape; wait_for 0.4 "editing done"; dk_settle

# --- 2. the export ---------------------------------------------------------------------
pal_cmd "export screen + windows"; type_path "$QU/ui.ui.bas"
UB="$QU/ui.ui.bas"
if [[ -s "$UB" ]]; then
    R=$(python3 - "$UB" <<'PY'
import sys
b = open(sys.argv[1], "rb").read(); L = b.split(b"\r\n")
bad = []
if b.count(b"\n") != b.count(b"\r\n"): bad.append("not CR LF")
if max(len(l) for l in L) > 255: bad.append("a line of %d" % max(len(l) for l in L))
if not any(l.startswith(b"CONST COLS = 80, ROWS = 25, NWIN = 2,") for l in L): bad.append("CONST: %r" % [l for l in L if l.startswith(b"CONST COLS")])
print("ok" if not bad else "; ".join(bad))
PY
)
    [[ "$R" == ok ]] && pass "the program: 80 x 25, 2 windows, CR LF lines under 255" || fail "ui.ui.bas: $R"
else
    fail "ui.ui.bas not written"
fi

# --- 4 (first: DRAW's frames). TRANSITION TO FRAMES on window 2 -------------------------
pal_cmd "transition to frames"
d_click "$TR_D" TRFDC W:OPEN; d_click "$TR_D" TRFDC S:8; d_click "$TR_D" TRFDC X:EXPLODE
grep -q "^TRFD 1 0 EXPLODE [A-Z]* OPEN 8 .* 9$" "$TR_D" && pass "TRANSITION TO FRAMES: EXPLODE, OPENING, 8 steps = 9 frames" || fail "dialog: $(grep -m1 '^TRFD ' "$TR_D")"
d_click "$TR_D" TRFDC MAKE; wait_for 1.0 "asked"; key Return; wait_for 1.0 "made"; dk_settle
grep '^TMHG \|^TMCR ' "$DK_DUMP" > "$QU/frames.txt"
assert_no_crash
draw_quit; draw_settle

# --- 3. compiled and run ------------------------------------------------------------------
if [[ -x "$QU_QB" && -s "$UB" ]]; then
    python3 - "$UB" "$QU/t.bas" <<'PY'
import sys, re
s = open(sys.argv[1], encoding="latin-1").read().replace("\r\n", "\n")
a, b = s.index("' --- main"), s.index("' --- end of main ---")
main = '''OPEN COMMAND$ FOR OUTPUT AS #9
Dump "SCREEN"
WinOpen 1: Dump "W1"
WinSave 2: WinStep 2, 3, NSTEPS: Dump "S3": WinStep 2, 5, NSTEPS: Dump "S5"
WinStep 2, NSTEPS, NSTEPS: Dump "W2"
WinClose 2: WinClose 1: Dump "CLOSED"
CLOSE #9: SYSTEM
'''
s = s[:a] + main + s[b:]
s = re.sub(r"CONST FXDELAY = [^\n]*", "CONST FXDELAY = 0", s)
s = s.replace("DECLARE SUB Pause ()", "DECLARE SUB Pause ()\nDECLARE SUB Dump (t AS STRING)", 1)
s += '''
SUB Dump (t AS STRING)
    DIM r AS INTEGER, c AS INTEGER, o$
    PRINT #9, "@" + t
    FOR r = 1 TO ROWS
        o$ = ""
        FOR c = 1 TO COLS: o$ = o$ + RIGHT$("0" + HEX$(SCREEN(r, c)), 2) + RIGHT$("0" + HEX$(SCREEN(r, c, 1)), 2): NEXT c
        PRINT #9, o$
    NEXT r
END SUB
'''
open(sys.argv[2], "w", encoding="latin-1").write(s)
PY
    ( cd "$QU" && "$QU_QB" -x -w ui.ui.bas -o ui.run > qb0.log 2>&1 ) && [[ -x "$QU/ui.run" ]] && pass "the program compiles as written" || fail "ui.ui.bas does not compile: $(grep -m3 -i 'error\|line' "$QU/qb0.log" | tr '\n' ' ')"
    # [macOS] its make 3.81 compares whole seconds: a second compile within the same second gives the first program again
    [[ "$(uname)" == Darwin ]] && sleep 1.2
    ( cd "$QU" && "$QU_QB" -x -w t.bas -o t.run > qb.log 2>&1 && timeout --foreground -k 5 30 ./t.run "$QU/screens.txt" </dev/null > t.txt 2>&1 ); RC=$?
    R=$(python3 - "$QU/screens.txt" "$QU/frames.txt" 2>&1 <<'PY'
import sys
S, cur = {}, None
for l in open(sys.argv[1]).read().split("\n"):
    if l.startswith("@"): cur = l[1:]; S[cur] = []
    elif cur and l: S[cur].append(l)
if len(S) != 6: sys.exit(print("dumps:", sorted(S)))
def cell(k, c, r): h = S[k][r][c * 4:c * 4 + 4]; return int(h[:2], 16), int(h[2:], 16)
page = lambda c, r: (65 + (c + r) % 26, 0x17)
bad = []
for k in ("SCREEN", "CLOSED"):
    n = sum(cell(k, c, r) != page(c, r) for r in range(25) for c in range(80))
    if n: bad.append("%s: %d cells not the page" % (k, n))
want = {("W1", 14, 3): (0xC9, None), ("W1", 23, 6): (0xBC, None), ("W1", 24, 4): (65 + 28 % 26, 0x08), ("W1", 16, 7): (65 + 23 % 26, 0x08),
        ("W1", 26, 4): page(26, 4), ("W2", 30, 10): (0xDA, None), ("W2", 45, 13): (0xD9, None), ("W2", 31, 11): page(31, 11), ("W2", 14, 3): (0xC9, None)}
for (k, c, r), (ch, at) in want.items():
    g = cell(k, c, r)
    if g[0] != ch or (at is not None and g[1] != at) or (at is None and g[1] >> 4 != 1): bad.append("%s %d,%d = %02X %02X" % (k, c, r, g[0], g[1]))
# DRAW's frames: the sheet's frames 4 and 6 (steps 3 and 5) = the program's S3 / S5
F, sc = {}, 0
for l in open(sys.argv[2]).read().split("\n"):
    if l.startswith("TMHG "): sc = int(l.split()[2]) // 80
    elif l.startswith("TMCR "): F[int(l.split()[1])] = l.split("|", 1)[1]
for fr, k in ((4, "S3"), (6, "S5")):
    i = fr - 1; r0, c0 = (i // sc) * 25, (i % sc) * 80; diff = []
    for r in range(25):
        row = F.get(r0 + r, "")
        for c in range(80):
            h = row[(c0 + c) * 4:(c0 + c) * 4 + 4]
            if len(h) < 4 or h == "....": diff.append((c, r)); continue
            if (int(h[:2], 16), int(h[3], 16) * 16 + int(h[2], 16)) != cell(k, c, r): diff.append((c, r))
    if diff: bad.append("%s differs from DRAW's frame %d at %d cells, first %s" % (k, fr, len(diff), diff[:3]))
print("ok" if not bad else "; ".join(bad))
PY
)
    [[ "$R" == ok ]] && pass "it runs: the page, window 1 with its shadow, window 2 over both, both closed = the page; EXPLODE steps 3 and 5 = DRAW's frames" || fail "the program's screens: $(tail -1 <<< "$R") [exit $RC, $(tail -1 "$QU/qb.log") $(ls -l "$QU"/{screens,frames}.txt 2>&1 | tr "\n" " ")] $(tail -2 "$QU/t.txt" 2>/dev/null | tr '\n' ' ') $(grep -m2 -i 'error' "$QU/qb.log" | tr '\n' ' ')"
else
    info "qb64pe not found at $QU_QB (or no program): not compiled"
fi

# --- 5. the command line ----------------------------------------------------------------------
( cd "$DRAW_ROOT" && HOME="$QU/home" XDG_CONFIG_HOME="$QU/home/.config" APPDATA="$QU/home/.config" XDG_DATA_HOME="$QU/home/.local/share" DRAW_DATA_DIR="$QU/home/.local/share/DRAW" XDG_CACHE_HOME="$QU/home/.cache" LOCALAPPDATA="$QU/home/.cache" \
  timeout --foreground -k 5 60 "$DRAW_BIN" "$QU/page.bin" --export "$QU/cli.ui.bas" --export-set FX=WIPE </dev/null > "$QU/cli.txt" 2>&1 ); QU_RC=$?
[[ $QU_RC == 0 ]] && grep -aq "NWIN = 0," "$QU/cli.ui.bas" 2>/dev/null && pass "--export NAME.ui.bas: the page alone, no windows (exit 0)" || fail "CLI exit $QU_RC: $(tr '\n' ' ' < "$QU/cli.txt" | tail -c 300)"
[[ -n "${QA_KEEP:-}" ]] || rm -rf -- "${QU:?}"

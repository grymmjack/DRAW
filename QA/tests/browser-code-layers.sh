#!/bin/bash
# =============================================================================
# browser-code-layers.sh — QA test: the Browser lists .draw.bas code layers and
# opens one as File > Open does (Rick 2026-12-15: "we need to modify the internal
# browser to show code-layers .draw.bas files").
#
#  1. a folder with a picture, a .draw.bas and an .html: the Browser lists the
#     picture and the .draw.bas (ALL SUPPORTED), not the .html
#  2. a double-click on the .draw.bas: a new document holding it as a code layer
#     (CLAY_open_document%, not DRW_load - which read it as a picture)
#
# Dump: BROWSERS / BROWSERPV (the selected name) / CLAY (the code layer's file).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_POS_X=40 BROWSER_POS_Y=40 BROWSER_WIDTH=520 BROWSER_HEIGHT=360 BROWSER_DEFAULT_VIEW_MODE=0 BROWSER_DEFAULT_PREVIEW_OPEN=1 BROWSER_VISIBLE=1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Browser: .draw.bas code layers ==="

BC_DIR="$(mktemp -d /tmp/draw-qa-brcode-XXXXXX)"
magick -size 32x20 xc:'#3060a0' "PNG32:$BC_DIR/a-pic.png"
cat > "$BC_DIR/b-green.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 40 30
'$DRAW:REFRESH MANUAL
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 40
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 30
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGB32(0, 160, 60), BF
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
EOF
echo "<form id='X'></form>" > "$BC_DIR/c-form.html"

draw_quit
draw_settle
DRAW_TEST_OPTIONS+=" --option BROWSER_DEFAULT_FOLDER=$(native_path "$BC_DIR")"
draw_launch 15
wait_for 1.5 "launched, the Browser at $BC_DIR"
dk_begin

pv() { read -r _ _ _ _ _ _ _ _ _ _ _ _ PV_NAME <<< "$(grep -m1 '^BROWSERPV ' "$DK_DUMP")"; }
bs() { read -r _ BS_VIS BS_SEL _ BS_ROWH BS_TOP BS_SCROLL BS_N _ _ BS_OPENS _ <<< "$(grep -m1 '^BROWSERS ' "$DK_DUMP")"; }
bwin() { read -r _ _ WX WY WW WH _ <<< "$(grep -m1 '^WIN browser ' "$DK_DUMP")"; read -r _ _ LX _ _ _ _ DW _ <<< "$(grep -m1 '^BROWSERL' "$DK_DUMP")"; }
vx() { echo $(( WX + $1 * WW / DW )); }
vy() { echo $(( WY + $1 * WW / DW )); }
rowy() { echo $(( BS_TOP + $1 * BS_ROWH - BS_SCROLL + BS_ROWH / 2 )); }

# --- 1. the list: every row's name ---------------------------------------------------
bs; bwin
NAMES=""; CODE_ROW=-1
for (( i = 0; i < BS_N; i++ )); do
    click "$(vx $(( LX + 30 )))" "$(vy "$(rowy $i)")"; wait_for 0.5 "row $i"; dk_settle; pv
    NAMES+=" $PV_NAME"
    [[ "$PV_NAME" == "b-green.draw.bas" ]] && CODE_ROW=$i
done
info "listed:$NAMES"
(( BS_VIS == -1 )) && [[ " $NAMES " == *" a-pic.png "* ]] && pass "the Browser lists the picture" || fail "Browser: visible $BS_VIS, listed [$NAMES ]"
(( CODE_ROW >= 0 )) && pass "it lists the .draw.bas (row $CODE_ROW)" || fail "no b-green.draw.bas in [$NAMES ]"
[[ " $NAMES " != *" c-form.html "* ]] && pass "not the .html beside it" || fail "the .html is listed: [$NAMES ]"

# --- 2. double-click: a new document with it as a code layer ----------------------------
if (( CODE_ROW >= 0 )); then
    bs; O0=$BS_OPENS
    double_click "$(vx $(( LX + 30 )))" "$(vy "$(rowy $CODE_ROW)")"; wait_for 2.0 "open the code layer"; dk_park; dk_settle; bs
    K_FILE=$(grep -m1 '^CLAY ' "$DK_DUMP" | cut -d' ' -f8- | cut -d'|' -f1)
    [[ "$K_FILE" == "b-green.draw.bas" ]] && pass "double-click: a code layer of b-green.draw.bas (opens $O0 -> $BS_OPENS)" \
        || fail "double-click: CLAY [$(grep -m1 '^CLAY ' "$DK_DUMP")] opens $O0 -> $BS_OPENS"
fi
assert_no_crash
screenshot "browser-code-layers"
rm -rf "$BC_DIR"
info "=== Browser: .draw.bas done ==="

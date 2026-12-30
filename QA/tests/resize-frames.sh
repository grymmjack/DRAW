#!/bin/bash
# =============================================================================
# resize-frames.sh - QA test: Image > Resize Canvas / Resize Image with Content on a picture
#   with frames (Rick, 2026-12-29: resized "to make the frames larger ... the code layer
#   remained at 320x200 and just stretched it's output across all the frames").
#   It asks FRAMES | SHEET ONLY | CANCEL. FRAMES: every frame gets the size, the sheet is laid
#   out again, a code layer with keys runs once per frame at the new size (behind a bar) and
#   its pictures are in the new cells; one undo step. A size no sheet can hold: the largest
#   that fits is offered. Esc on the bar: the rest is drawn in the background.
#   (ANIM_OPS_ask_frames%, ANIM_OPS_resize_sheet%, CLAY_render_wait)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE
# QA-LAUNCH: self
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== Resize the frames ==="
RF_DIR="$(mktemp -d /tmp/draw-qa-frames-XXXXXX)"; mkdir -p "$RF_DIR/data/DRAW" "$RF_DIR/doc"
QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$RF_DIR"; return 0 2>/dev/null || exit 0
fi
cat > "$RF_DIR/doc/keys.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 160 30
'$DRAW:REFRESH MANUAL
'$UX:INPUT HUE SELECT GREEN|BLUE GREEN "HUE"
'$UX:INPUT LEVEL RANGE 0 255 60 "LEVEL"
'$UX:INPUT RED CHECK FALSE "RED"
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&, LV&, RD&, FF&, HU$
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 160
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
LV& = 60: IF LEN(ENVIRON$("DRAW_LEVEL")) THEN LV& = VAL(ENVIRON$("DRAW_LEVEL"))
RD& = VAL(ENVIRON$("DRAW_RED"))
HU$ = ENVIRON$("DRAW_HUE"): IF HU$ = "" THEN HU$ = "GREEN"
IF _FILEEXISTS(_STARTDIR$ + "/slow") THEN _DELAY 1.5
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
IF RD& THEN
    LINE (0, 0)-(W& - 1, H& - 1), _RGB32(LV&, 0, 0), BF
ELSEIF HU$ = "BLUE" THEN
    LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, 0, LV&), BF
ELSE
    LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, LV&, 0), BF
END IF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
FF& = FREEFILE
OPEN _STARTDIR$ + "/seen.txt" FOR APPEND AS #FF&
PRINT #FF&, "F="; _TRIM$(ENVIRON$("DRAW_FRAME")); " N="; _TRIM$(ENVIRON$("DRAW_FRAMES")); " LEVEL="; _TRIM$(STR$(LV&)); " RED="; _TRIM$(STR$(RD&)); " W="; _TRIM$(STR$(W&)); " H="; _TRIM$(STR$(H&)); " HUE="; HU$
CLOSE #FF&
SYSTEM 0
EOF
SEEN="$RF_DIR/doc/seen.txt"
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: $1, expected $2"; }
rf_line() { grep -m1 "^$1 " "$DK_DUMP" 2>/dev/null; }
rf_size() { dk_settle; echo "$(rf_line CANVAS | cut -d' ' -f2,3)"; }
rf_idle() { local i r b; for i in $(seq 1 120); do sleep 0.25; dk_settle; r=$(rf_line CLAYJ | cut -d' ' -f2); b=$(rf_line CLAY | cut -d' ' -f4); [[ "$r" == 0 && "$b" == 0 ]] && return 0; done; return 1; }
rf_ran() { # W H: the last run of each frame 1-8 was W x H, LEVEL 60 -> 1; else what they were
    local f o="" l
    for f in 1 2 3 4 5 6 7 8; do l=$(grep "^F=$f " "$SEEN" 2>/dev/null | tail -1 | tr -d '\r'); [[ "$l" == *" LEVEL=60 "*" W=$1 H=$2 "* ]] || o+="[$f: $l]"; done
    [[ -z "$o" ]] && echo 1 || echo "$o"
}
rf_ask() { # COMMAND SIZE: FRAMES, then the size
    vx_cmd "$1"; bx_wait "*[Rr][Ee][Ss][Ii][Zz][Ee]*"; bx_click B0; bx_wait "*[Ff][Rr][Aa][Mm][Ee][Ss]*"
    [[ -n "$(bx_v BOXV)" ]] || fail "the size now is not in the box"
    key ctrl+a; type_text "$2"; key Return
}

RF_OLD="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$RF_DIR/data" DRAW_DATA_DIR="$RF_DIR/data/DRAW"
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$RF_DIR/doc/keys.draw.bas" --export "$RF_DIR/doc/flat.draw" </dev/null >"$RF_DIR/cli.txt" 2>&1 )
BLOB=$(python3 -c "import struct;print(struct.pack('<10h',1,20,30,0,0,8,1,12,0,0).hex())")
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$RF_DIR/doc/flat.draw" "$RF_DIR/doc/pic.draw" drAn "$BLOB" || fail "no pic.draw: $(tail -3 "$RF_DIR/cli.txt" | tr '\n' ' ')"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $RF_DIR/doc/pic.draw"
draw_launch 15; wait_for 1.0 "launched"; assert_no_crash; dk_begin; rf_idle
read -r _ _ _ KX KY <<< "$(rf_line 'LPPK LEVEL')"
click "$KX" "$KY"; wait_for 0.6 "a key: it draws frame by frame"; rf_idle
is "$(rf_ran 20 30)" 1 "a run a frame, 20x30"

info "--- CANCEL and SHEET ONLY ---"
vx_cmd "Resize Canvas"; bx_wait "*[Rr][Ee][Ss][Ii][Zz][Ee]*"; screenshot resize-frames-ask; key Escape; bx_gone; is "$(rf_size)" "160 30" "CANCEL: nothing"
vx_cmd "Resize Canvas"; bx_wait "*[Rr][Ee][Ss][Ii][Zz][Ee]*"; bx_click B1; key ctrl+a; type_text "160x60"; key Return; bx_gone; wait_for 0.6 "the sheet"
is "$(rf_size)" "160 60" "SHEET ONLY: the canvas"; key ctrl+z; wait_for 0.6 "undo"; rf_idle; is "$(rf_size)" "160 30" "undone"

info "--- every frame, with its content ---"
H0=$(rf_line HIST | cut -d' ' -f2); rm -f "$SEEN"
rf_ask "Resize Image with" "60x90"; wait_for 1 "the frames"; rf_idle
is "$(rf_size)" "480 90" "the sheet: 8 frames of 60x90"
is "$(rf_ran 60 90)" 1 "the program ran once a frame at 60x90"
is "$(grep -c " W=60 H=90 " "$SEEN")" 8 "... and only once" # (a late run of the undo before is 20x30: not counted)
is "$(rf_line HIST | cut -d' ' -f2)" $(( H0 + 1 )) "one undo step"
key ctrl+s; wait_for 1.5 "saved"
P=""; for x in 5,85 55,85 65,85 475,85; do P+="$(vx_px "$RF_DIR/doc/pic.draw" $x) "; done
is "$P" "003C00FF 003C00FF 003C00FF 003C00FF " "its pictures fill the new cells"
rm -f "$SEEN"; key ctrl+z; wait_for 0.8 "undo"; rf_idle; is "$(rf_size)" "160 30" "Ctrl+Z: the sheet as it was"
for i in $(seq 1 40); do [[ "$(rf_ran 20 30)" == 1 ]] && break; sleep 0.25; done # (its run in the background starts a moment after the undo)
is "$(rf_ran 20 30)" 1 "... and the layer at 20x30 again"
key ctrl+y; wait_for 0.8 "redo"; rf_idle; is "$(rf_size)" "480 90" "Ctrl+Y: 60x90 again"

info "--- too wide for one row, too big for a sheet ---"
rf_ask "Resize Canvas" "4096x64"; wait_for 1 "the frames"; rf_idle
is "$(rf_size)" "16384 128" "8 frames of 4096x64: laid out 4 x 2"
is "$(rf_ran 4096 64)" 1 "the program at 4096x64"
key ctrl+z; wait_for 1 "undo"; rf_idle; is "$(rf_size)" "480 90" "undone"
rf_ask "Resize Canvas" "4096x4096"; wait_for 0.6 "too big"; bx_read
[[ "$(bx_v BOXT)" == *"2896x2896"* ]] && pass "8 x 4096x4096: the largest that fits is named" || fail "too big: $(head -4 <<< "$BXT" | tr '\n' '|')"
screenshot resize-frames-too-big; bx_click B0; for i in $(seq 1 30); do [[ -n "$(bx_v BOXV)" ]] && break; sleep 0.1; done; is "$(bx_v BOXV)" "2896x2896" "... and offered"
key Escape; bx_gone; is "$(rf_size)" "480 90" "cancelled: nothing"

info "--- Esc on the bar ---"
touch "$RF_DIR/doc/slow"; rm -f "$SEEN"
rf_ask "Resize Canvas" "40x60"; wait_real 1.0 "the bar"; screenshot resize-frames-bar; key Escape; wait_for 0.5 "Esc"
is "$(rf_size)" "320 60" "Esc: the frames have their size"
rm -f "$RF_DIR/doc/slow"; rf_idle; is "$(rf_ran 40 60)" 1 "... and the rest came in the background"
assert_no_crash
draw_quit; draw_settle
if [[ "$RF_OLD" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$RF_OLD"; fi
unset DRAW_DATA_DIR; DRAW_EXTRA_ARGS=""
rm -rf "$RF_DIR"

#!/bin/bash
# =============================================================================
# vector-text-object.sh - QA test: text objects on a vector layer (TOOLS/VECTOR-WORDS)
#   1. the Text tool's click opens NEW TEXT; the canvas shows it as it is typed; OK: one object, one undo step
#   2. a double-click (Move) opens it with its words; two lines, size, bold, another font; one step; CANCEL
#      leaves it alone; the same words: no step
#   3. FILL AND STROKE has SIZE and EDIT TEXT; it is moved and filled like any object
#   4. saved and opened again it can still be retyped; its .svg has its outlines and its words
#   5. where its font is missing it looks as before
# Dump: <dump>.artw TEXT_OBJECT; VSM id text faces SIZE=n
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
vn_helpers
info "=== vector layers: text objects ==="
is() { [[ "$1" == $2 ]] && pass "$3: $1" || { fail "$3: '$1', wanted '$2'"; screenshot "vector-text-object-fail"; }; }
sm() { grep '^VSM ' "$VX_DUMP" | tail -1 | cut -d' ' -f3-; }
n_obj() { grep -c '^VSM .* text ' "$VX_DUMP"; }
pic() { local a b c d; vn_at 0 0; a=$AX; b=$AY; vn_at 320 200; snap_region $a $b $(( AX - a )) $(( AY - b )) "$1"; R="$SNAP_RESULT"; }
gone() { local i; for i in $(seq 1 30); do aw_read; [[ "$AW_ON" == 0 ]] && return 0; sleep 0.1; done; fail "the window is still open"; }
first() { aw_read; aw_box LIST; click $(( BX + 20 )) $(( BY + 6 )); wait_for 0.3 "the first font of the list"; }
dbl() { vn_at $1 $2; double_click $AX $AY; aw_wait TEXT_OBJECT; }
draw_quit; draw_settle; rm -f "$VX_DUMP" "$VX_DUMP.artw"
F="$VX/a.draw"; vx_run make --new vga --export "$F"; [[ -f "$F" ]] || fail "no $F: $(vx_said make)"
DRAW_EXTRA_ARGS="$F"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
vx_cmd "New Vector Layer"; vx_settle; pic empty; empty="$R"

info "--- 1. new"
k t; c 40 60; aw_wait TEXT_OBJECT; is "$(aw_err)" "TYPE SOMETHING" "nothing typed"
aw_type FIND "quicksand"; first; aw_read; [[ "$(sed -n 's/^ARTWX //p' <<< "$AW")" == *"|0 "* ]] && { info "no Quicksand here: any font"; aw_type FIND ""; }
aw_type N_SIZE 40; aw_box WORDS; click $(( BX + 20 )) $(( BY + 10 )); wait_for 0.3 "in the words"; type_text "Mill"; wait_for 0.8 "typed"
screenshot "vector-text-new"; aw_read; is "$(aw_v WORDS)" Mill "its words"
key ctrl+Return; gone; vx_settle; is "$(n_obj)" 1 "one text object"; is "$(sm)" "text 0 SIZE=40" "its numbers"
pic mill; mill="$R"; assert_regions_differ "$empty" "$mill" "it is on the canvas"
undo; is "$(n_obj)" 0 "one Ctrl+Z takes it away"; pic back; assert_regions_same "$empty" "$R" "the canvas as before"
k ctrl+y; is "$(n_obj)" 1 "Ctrl+Y"

info "--- 2. retyped"
k v; read -r X1 Y1 X2 Y2 <<< "$(grep -m1 '^VECO ' "$VX_DUMP" | cut -d' ' -f7-10)"; info "its box: $X1 $Y1 $X2 $Y2"
MX=$(awk -v a="$X1" 'BEGIN{print a + 2.5}'); MY=$(awk -v a="$Y1" -v b="$Y2" 'BEGIN{print (a + b) / 2}')   # in the M's first stem
dbl $MX $MY; is "$(aw_v WORDS)" Mill "the double-click brings its words"
key End; type_text "s"; key Return; type_text "two"; wait_for 0.6 "typed"; aw_click B; aw_click ALIGN_1; aw_click OK; gone; vx_settle
is "$(n_obj)" 1 "still one object"; pic two; two="$R"; assert_regions_differ "$mill" "$two" "two lines, bold, centered"; screenshot "vector-text-two"
dbl $MX $MY; aw_click CANCEL; gone; vx_settle; pic same; assert_regions_same "$two" "$R" "CANCEL leaves it alone"
undo; pic one; assert_regions_same "$mill" "$R" "one step back: Mill"
dbl $MX $MY; aw_click OK; gone; undo; is "$(n_obj)" 0 "OK with nothing changed was no step"; k ctrl+y

info "--- 3. like any object"
c $MX $MY; grep -q '^LPPB N_SIZE ' "$VX_DUMP" && pass "SIZE is in the panel" || fail "no SIZE in the panel"
b="$(vx_obj 1)"; k shift+Right; [[ "$(vx_obj 1)" != "$b" ]] && pass "the arrow keys move it" || fail "it did not move: $b"
undo; vx_cmd "Vector: Text Object"; aw_wait TEXT_OBJECT; is "$(aw_v WORDS)" Mill "TEXT OBJECT... with it selected"; aw_click CANCEL; gone

info "--- 4. saved"
key ctrl+s; wait_real 1.0 "saved"; vx_run svg "$F" --export "$VX/a.svg"
grep -q 'Mill' "$VX/a.svg" && grep -q '<path' "$VX/a.svg" && pass "the .svg has its outlines and its name" || fail "the .svg: $(head -c 400 "$VX/a.svg")"
vx_relaunch "$F"; is "$(n_obj)" 1 "opened again: a text object"; pic again; assert_regions_same "$mill" "$R" "it looks the same"
k v; dbl $MX $MY; is "$(aw_v WORDS)" Mill "and can be retyped"; aw_click CANCEL; gone

info "--- 5. its font is gone"
draw_quit; draw_settle; XDG0="$XDG_DATA_HOME"; export XDG_DATA_HOME="$VX/data"; mkdir -p "$VX/data/DRAW/FONTS"; cp "$DRAW_ROOT/ASSETS/FONTS/COMPUTERS/Teletext.ttf" "$VX/data/DRAW/FONTS/QALETTERS.ttf"
F="$VX/c.draw"; vx_run make2 --new vga --export "$F"; vx_relaunch "$F"; vx_cmd "New Vector Layer"; vx_settle
k t; c 40 60; aw_wait TEXT_OBJECT; aw_type FIND "qaletters"; first; aw_type N_SIZE 40; aw_box WORDS; click $(( BX + 20 )) $(( BY + 10 )); wait_for 0.3 "in the words"; type_text "Hey"; wait_for 0.8 "typed"
aw_read; [[ "$(sed -n 's/^ARTWX //p' <<< "$AW")" == *QALETTERS* ]] && pass "a font of the user's own" || fail "not QALETTERS: $(sed -n 's/^ARTWX //p' <<< "$AW")"
aw_click OK; gone; k v; c 300 180; pic hey; hey="$R"; read -r X1 Y1 X2 Y2 <<< "$(grep -m1 '^VECO ' "$VX_DUMP" | cut -d' ' -f7-10)"
key ctrl+s; wait_real 1.0 "saved"; draw_quit; draw_settle; mv "$VX/data/DRAW/FONTS/QALETTERS.ttf" "$VX/gone.ttf"
vx_relaunch "$F"; is "$(n_obj)" 1 "opened without the font"; pic nofont; assert_regions_same "$hey" "$R" "it looks as before"
k v; dbl $(awk -v a="$X1" -v b="$Y1" -v d="$Y2" 'BEGIN{print a + 2, (b + d) / 2}'); is "$(aw_err)" *FONT* "the window says its font is missing"; aw_click CANCEL; gone
c 300 180; pic nofont2; assert_regions_same "$hey" "$R" "CANCEL leaves it"
draw_quit; draw_settle; [[ -n "$XDG0" ]] && export XDG_DATA_HOME="$XDG0" || unset XDG_DATA_HOME
draw_launch 15; assert_no_crash
vx_done

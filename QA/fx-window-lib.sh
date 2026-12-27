#!/bin/bash
# fx-window-lib.sh — helpers for tests of the effect window (GUI/FX-WINDOW). The test needs
#   # QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
#   fx_open WORDS [ID]     the effect from the command palette; waits for its window
#   fx_read                the dump -> FX (text), FX_ON (1 = open)
#   fx_v NAME              a value            fx_f LINE N   field N of line FXWR / FXWX ...
#   fx_box ID              -> BX BY BW BH (its corner and size; fails when it is not there)
#   fx_click ID            a click in its middle; fx_dbl ID a double-click
#   fx_slide NAME PCT      a click on the slider at PCT % of its length
#   fx_type NAME TEXT      a number typed into its box
#   fx_idle                until the preview is made
#   fx_reset               RESET pressed (the window opens with the values used last)
#   fx_own_data / fx_own_data_end   DRAW started again with a data folder of the test's own
#                          (FX_DATA): no last values, no presets. Needs # QA-LAUNCH: self
#   fx_again               DRAW ended and started again, that folder kept
#   fx_shot ID LABEL       a picture of that control -> SNAP_RESULT
# IDs: a value's NAME (slider, checkbox, color, dropdown; a radio's NAME + number), N_NAME
# its number box, L_NAME its name, D_NAME its dial, USE_NAME; PREVIEW ZIN ZOUT BEFORE MIXFOLD
# PRESET SAVE DEL OK RESET CANCEL
FX_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.fxw"
fx_read() {
    local i t2
    for i in 1 2 3 4 5 6 7 8; do # (until two reads agree: DRAW may be writing it)
        FX="$(tr -d '\r' < "$FX_DUMPF" 2>/dev/null)"; sleep 0.04; t2="$(tr -d '\r' < "$FX_DUMPF" 2>/dev/null)"
        [[ "$FX" == "$t2" && -n "$FX" ]] && break
    done
    FX_ON=0; [[ "$FX" == "FXW 1 "* ]] && FX_ON=1
}
fx_v() { sed -n "s/^FXWV $1=//p" <<< "$FX"; }
fx_f() { awk -v l="$1" -v n="$2" '$1 == l { print $(n + 1); exit }' <<< "$FX"; }
fx_box() { BX=""; read -r _ _ BX BY BW BH <<< "$(grep -m1 "^FXWB $1 " <<< "$FX")"; [[ -n "$BX" ]]; }
# the control must be there: a slow machine has the window up before its list is written
fx_need() { local i; for i in $(seq 1 40); do fx_box "$1" && return 0; sleep 0.1; fx_read; done; return 1; }
fx_idle() { local i; for i in $(seq 1 30); do fx_read; [[ "$FX_ON" == 0 || "$(fx_f FXWR 2)" == 0 ]] && return 0; sleep 0.1; done; return 1; }
# After OK: the window is gone and the canvas drawn again (a slow machine is still at it when
# the clock says so: effect-colorize on the Mac compared the picture from before)
fx_closed() { local i; for i in $(seq 1 80); do fx_read; [[ "$FX_ON" == 0 ]] && { qa_frames 2 0.2; return 0; }; sleep 0.1; done; fail "the effect window is still open"; return 1; }
fx_open() {
    local i
    rm -f "$FX_DUMPF"
    park_mouse; key question; wait_for 0.6 "Command palette"
    type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 0.8 "$1"
    for i in $(seq 1 80); do fx_read; [[ "$FX_ON" == 1 ]] && break; sleep 0.15; done # (a heavy preview on a slow machine: over 3 s)
    [[ "$FX_ON" == 1 && ( -z "${2:-}" || "$FX" == "FXW 1 $2"* ) ]] || { fail "$1: the window did not open"; return 1; }
    fx_idle
}
fx_click() { fx_need "$1" || { fail "no $1 in the window"; return 1; }; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "$1"; fx_idle; [[ "$1" == OK ]] && { local i; for i in $(seq 1 80); do [[ "$FX_ON" == 0 ]] && break; sleep 0.1; fx_read; done; }; return 0; } # (OK: until it is applied)
fx_dbl() { fx_need "$1" || { fail "no $1 in the window"; return 1; }; double_click $(( BX + ${2:-8} )) $(( BY + BH / 2 )); wait_for 0.3 "$1 twice"; fx_idle; }
fx_slide() { fx_need "$1" || { fail "no $1 in the window"; return 1; }; click $(( BX + BW * $2 / 100 )) $(( BY + BH / 2 )); wait_for 0.3 "$1"; fx_idle; }
fx_type() {
    fx_need "N_$1" || { fail "no number box for $1"; return 1; }
    click $(( BX + 8 )) $(( BY + BH / 2 )); wait_for 0.2 "in the box"
    key ctrl+a; type_text "$2"; key Tab; wait_for 0.3 "$1 = $2"; fx_idle
}
fx_shot() { fx_need "$1" || { fail "no $1 in the window"; return 1; }; snap_region "$BX" "$BY" "$BW" "$BH" "$2"; }
fx_reset() { fx_click RESET; }
fx_again() { draw_quit; draw_settle; rm -f "$FX_DUMPF"; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; }
fx_own_data() {
    FX_DATA="$(mktemp -d /tmp/draw-qa-fxw-XXXXXX)"; mkdir -p "$FX_DATA/DRAW"
    FX_OLD_XDG="${XDG_DATA_HOME-__unset__}"
    export XDG_DATA_HOME="$FX_DATA" DRAW_DATA_DIR="$FX_DATA/DRAW"
    fx_again
}
fx_own_data_end() {
    draw_quit; draw_settle
    if [[ "$FX_OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$FX_OLD_XDG"; fi
    unset DRAW_DATA_DIR
    [[ "$FX_DATA" == /tmp/draw-qa-fxw-* ]] && rm -rf "$FX_DATA"
}
fx_is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: $1, not $2"; }
fx_doc() { # the document as the dock dump has it: H_CUR H_CNT, L1 (layer 1's top-left pixel)
    local f="$DRAW_ROOT/QA/.dock-dump.txt"
    { hover 300 250; wait_for 0.2 "render"; hover 303 251; wait_for 0.3 "render"; } >&2
    read -r _ L1 _ <<< "$(grep -m1 '^L1PX ' "$f" | tr -d '\r')"
    read -r _ H_CUR H_CNT _ <<< "$(grep -m1 '^HIST ' "$f" | tr -d '\r')"
}
#   fx_sweep "WORDS|FILE" ...   each effect's window (ASSETS/UI/effects/FILE.html): it opens, has
#                          every control of the file at its default, its preview shows the effect
#                          ("WORDS|FILE|same" = its defaults change nothing). Needs fx_sweep_start.
fx_sweep_start() {
    FX_PIC="$(mktemp -d /tmp/draw-qa-fxs-XXXXXX)/pic.png"
    magick -size 320x200 xc:none \( -size 150x120 gradient:'#f0c060'-'#702020' \) -geometry +30+40 -composite -fill '#3080e0' -draw 'circle 230,100 230,40' \
        -fill '#101820' -draw 'rectangle 60,70 100,90' -fill '#f0f0f0' -draw 'rectangle 215,80 245,95' PNG32:"$FX_PIC"
    DRAW_EXTRA_ARGS="$FX_PIC"
    fx_own_data
    fx_open "levels..." LEVELS; fx_after "fxs-plain"; FX_PLAIN="$SNAP_RESULT"; key Escape; wait_for 0.3 "closed"
}
fx_sweep_end() { fx_own_data_end; DRAW_EXTRA_ARGS=""; rm -f "$FX_PIC"; rmdir "$(dirname "$FX_PIC")"; }
fx_after() { fx_box PREVIEW; snap_region $(( BX + BW / 2 + 8 )) $(( BY + 18 )) $(( BW / 2 - 12 )) $(( BH - 24 )) "$1"; }
fx_sweep() {
    local e w f same l n v sh bad plain
    for e in "$@"; do
        IFS='|' read -r w f same <<< "$e"
        fx_open "$w" "$(tr a-z A-Z <<< "$f")" || continue
        bad=""
        while IFS= read -r l; do
            n="$(sed -n 's/.* name="\([^"]*\)".*/\1/p' <<< "$l")"; v="$(sed -n 's/.* value="\([^"]*\)".*/\1/p' <<< "$l")"
            [[ "$l" == *'type="gradient"'* ]] && continue # (its default is the drawer's gradient)
            [[ "$(fx_v "$n")" == "$v" ]] || bad="$bad $n=$(fx_v "$n") (not $v)"
            [[ "$l" == *show-if* ]] || fx_box "$n" || fx_box "${n}0" || fx_box "USE_$n" || bad="$bad $n (no control)"
        done < <(grep '<label>' "$DRAW_ROOT/ASSETS/UI/effects/$f.html")
        [[ -z "$bad" ]] && pass "$f: every control, at its default" || fail "$f:$bad"
        fx_after "fxs-$f"; v="$SNAP_RESULT"
        plain="$FX_PLAIN"
        if [[ "$(magick identify -format '%wx%h' "$plain")" != "$(magick identify -format '%wx%h' "$v")" ]]; then # (a window with a preview of another size: its own picture without the effect)
            fx_box BEFORE; mouse_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "BEFORE held"; fx_idle; fx_after "fxs-before-$f"; plain="$SNAP_RESULT"; mouse_up; wait_for 0.3 "let go"; fx_idle
        fi
        screenshot "fxs-win-$f"
        if [[ -n "$same" ]]; then assert_regions_same "$plain" "$v" "$f: its defaults change nothing"; else assert_regions_differ "$plain" "$v" "$f: the preview shows it"; fi
        key Escape; wait_for 0.3 "closed"; fx_read; fx_is "$FX_ON" 0 "$f: Esc closes it"
    done
}
#   fx_place "WORDS|ID" ...     what the effect's preview shows = what the layer becomes. Needs
#                          fx_place_start (800 x 600, the layer moved); fx_sweep_end ends it.
fx_place_start() {
    FX_PIC="$(mktemp -d /tmp/draw-qa-fxs-XXXXXX)/pic.png"
    magick -size 800x600 xc:none \( -size 300x260 gradient:'#f0c060'-'#702020' \) -geometry +240+180 -composite -fill '#3080e0' -draw 'circle 470,300 470,220' \
        -fill '#101820' -draw 'rectangle 400,250 430,280' -fill '#f0f0f0' -draw 'rectangle 440,290 490,310' PNG32:"$FX_PIC"
    DRAW_EXTRA_ARGS="$FX_PIC"
    fx_own_data
    canvas_focus v; drag "$CANVAS_CX" "$CANVAS_CY" $(( CANVAS_CX + 14 )) $(( CANVAS_CY - 9 )); wait_for 0.4 "the layer moved"
}
fx_place() {
    local e w f a
    for e in "$@"; do
        IFS='|' read -r w f <<< "$e"
        fx_open "$w" "$f" || continue
        fx_after "fxp-shown-$f"; a="$SNAP_RESULT"
        fx_click OK; fx_read; [[ "$FX_ON" == 0 ]] || { fail "$f: OK did not close it"; key Escape; continue; }
        fx_open "levels..." LEVELS; fx_after "fxp-layer-$f"
        assert_regions_same "$a" "$SNAP_RESULT" "$f: the layer is what the preview showed"
        key Escape; wait_for 0.3 "closed"; key ctrl+z; wait_for 0.4 "undo"
    done
}

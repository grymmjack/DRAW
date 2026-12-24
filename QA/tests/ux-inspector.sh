#!/bin/bash
# =============================================================================
# ux-inspector.sh — QA test: the UX INSPECTOR (GUI SDK M6: GUI/UX-INSPECTOR + the
# library's QB64_GJ_LIB/UX/UX-INSPECT): devtools for a UX form in DRAW.
#
#   - Inspect Form with no code layer: nothing to inspect, no dialog
#   - in EFFECTS > CODE EFFECT..., F12 over the effect's form opens the inspector on it:
#     its elements listed (the BLUR form: RADIUS / SMOOTH / EDGES / ALPHA)
#   - the pointer over an element outlines it; a click picks it: its label, box, styles
#   - NAME + VALUE + Enter sets a style live: the element's box changes (height 30px)
#   - CLEAR takes it away: the box as it was
#   - DEFAULTS TOO lists more styles
#   - Esc in a field lets go of it; Esc again shuts the inspector, the effect dialog stays
#
# While it is up the dialog writes <DOCK_DUMP>.uxi: UXI 1 elements picked hovered, UXIS
# label, UXIA / UXIB / UXIF NAME / UXIE n x y w h label (viewport px), UXIP name=value,
# UXIX status; "UXI 0" when shut. The effect dialog's own: <DOCK_DUMP>.codefx.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== UX INSPECTOR: devtools for a form ==="
UI_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
UI_F="$UI_DUMPF.uxi"
UI_CF="$UI_DUMPF.codefx"
UI_DIR="$(mktemp -d /tmp/draw-qa-uxi-XXXXXX)"
mkdir -p "$UI_DIR/data/DRAW/EFFECTS"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$UI_DIR"; return 0 2>/dev/null || exit 0
fi

ui_read() { read -r _ UI_OPEN UI_N UI_SEL UI_HOV <<< "$(grep -m1 '^UXI ' "$UI_F" 2>/dev/null)"; UI_S=$(sed -n 's/^UXIS //p' "$UI_F" 2>/dev/null | head -1); UI_X=$(sed -n 's/^UXIX //p' "$UI_F" 2>/dev/null | head -1); }
ui_s() { echo "open $UI_OPEN n $UI_N sel $UI_SEL hover $UI_HOV [$UI_S] status [$UI_X]"; }
ui_el() { # LABEL-PART -> CX CY the centre of the first element whose label has it
    local l; l=$(grep -m1 "^UXIE .*$1" "$UI_F" 2>/dev/null)
    read -r _ _ bx by bw bh _ <<< "$l"
    CX=$(( ${bx:-0} + ${bw:-0} / 2 )); CY=$(( ${by:-0} + ${bh:-0} / 2 ))
    [[ -n "$l" ]]
}
ui_ctl() { # NAME -> CX CY the centre of an inspector control
    local l; l=$(grep -m1 "^UXIF $1 " "$UI_F" 2>/dev/null)
    read -r _ _ bx by bw bh <<< "$l"
    CX=$(( ${bx:-0} + ${bw:-0} / 2 )); CY=$(( ${by:-0} + ${bh:-0} / 2 ))
    [[ -n "$l" ]]
}
ui_box_h() { awk '/^UXIB /{print $5; exit}' "$UI_F" 2>/dev/null; }
ui_props() { grep -c '^UXIP ' "$UI_F" 2>/dev/null; }
ui_wait() { # until CONDITION (a bash expression over ui_read's values) or about SECS
    local t=0
    while (( t < $2 * 4 )); do ui_read; eval "$1" && return 0; sleep 0.25; t=$(( t + 1 )); done
    return 1
}

UI_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$UI_DIR/data"
export DRAW_DATA_DIR="$UI_DIR/data/DRAW"
draw_quit; draw_settle; rm -f "$UI_DUMPF" "$UI_F" "$UI_CF"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB"
draw_launch 15; wait_for 1.0 "DRAW up"
assert_no_crash

# -- no code layer: Inspect Form has nothing to inspect --
key question; wait_for 0.4 "palette"; type_text "inspect form"; wait_for 0.3 "filter"; key Return; wait_for 1.0 "nothing"
[[ ! -f "$UI_F" ]] && pass "Inspect Form with no code layer: no dialog" || fail "a dialog opened: $(head -1 "$UI_F")"

# -- the effect dialog, then F12 over its form --
key question; wait_for 0.4 "palette"; type_text "code effect"; wait_for 0.3 "filter"; key Return
for t in $(seq 1 20); do wait_for 0.4 "dialog"; grep -q '^CFX 1 ' "$UI_CF" 2>/dev/null && break; done
FX_L=$(grep -m1 '^CFXB RADIUS ' "$UI_CF" 2>/dev/null)
if [[ -z "$FX_L" ]]; then
    fail "no CODE EFFECT dialog with BLUR's form: $(head -1 "$UI_CF" 2>/dev/null)"
else
    read -r _ _ bx by bw bh <<< "$FX_L"
    hover $(( bx + bw / 2 )) $(( by + bh / 2 )); wait_for 0.3 "over the form"
    key F12
    if ui_wait '[[ "$UI_OPEN" == 1 ]]' 8; then
        pass "F12 over the effect's form: the inspector ($UI_N elements)"
    else
        fail "F12: no inspector"
    fi
    screenshot "ux-inspector-open"
    grep -q '^UXIE .*\[name=RADIUS\]' "$UI_F" && grep -q '^UXIE .*\[name=ALPHA\]' "$UI_F" && pass "it lists BLUR's elements (RADIUS ... ALPHA)" || fail "elements: $(grep -c '^UXIE' "$UI_F")"

    # -- hover outlines, a click picks --
    if ui_el '\[name=SMOOTH\]'; then
        hover "$CX" "$CY"; wait_for 0.3 "hover"
        ui_wait '[[ "$UI_HOV" -gt 0 ]]' 3 && pass "the pointer over SMOOTH: hovered ($UI_HOV)" || fail "hover: $(ui_s)"
        click "$CX" "$CY"; wait_for 0.5 "pick"
        ui_wait '[[ "$UI_S" == *"[name=SMOOTH]"* ]]' 3 && pass "a click picks it: $UI_S" || fail "pick: $(ui_s)"
        H0=$(ui_box_h)
        (( $(ui_props) > 3 )) && pass "its styles listed ($(ui_props), box height $H0)" || fail "styles: $(ui_props)"
    else fail "no SMOOTH element"; fi

    # -- a style set live --
    if ui_ctl PNAME; then
        click "$CX" "$CY"; wait_for 0.3 "NAME"; type_text "height"
        ui_ctl PVAL; click "$CX" "$CY"; wait_for 0.3 "VALUE"; type_text "30px"; key Return; wait_for 0.6 "set"
        ui_read
        [[ "$(ui_box_h)" == 30 && "$UI_X" == "height: 30px" ]] && pass "NAME height, VALUE 30px, Enter: the element is 30 high" || fail "set: box h $(ui_box_h) $(ui_s)"
        grep -q '^UXIP height=30px' "$UI_F" && pass "  its styles say height=30px" || fail "  styles: $(grep '^UXIP height' "$UI_F")"
        screenshot "ux-inspector-set"
        ui_ctl CLEAR; click "$CX" "$CY"; wait_for 0.6 "clear"
        [[ "$(ui_box_h)" == "$H0" ]] && pass "CLEAR: the box as it was ($H0)" || fail "clear: box h $(ui_box_h), was $H0"
    else fail "no NAME field"; fi

    # -- DEFAULTS TOO --
    if ui_ctl ALL; then
        P0=$(ui_props); click "$CX" "$CY"; wait_for 0.6 "defaults"
        (( $(ui_props) > P0 )) && pass "DEFAULTS TOO: $P0 -> $(ui_props) styles" || fail "defaults: $P0 -> $(ui_props)"
    else fail "no DEFAULTS TOO box"; fi

    # -- Esc: a field lets go first, then the inspector shuts; the effect dialog stays --
    ui_ctl PVAL; click "$CX" "$CY"; wait_for 0.3 "a field"
    key Escape; wait_for 0.5 "Esc 1"; ui_read
    [[ "$UI_OPEN" == 1 ]] && pass "Esc in a field: the inspector stays" || fail "Esc 1: $(ui_s)"
    key Escape; wait_for 0.5 "Esc 2"
    ui_wait '[[ "$UI_OPEN" == 0 ]]' 4 && pass "Esc again: the inspector shuts" || fail "Esc 2: $(ui_s)"
    hover 320 300; wait_for 0.4 "the effect dialog"
    grep -q '^CFX 1 ' "$UI_CF" && pass "the effect dialog is still up" || fail "effect dialog: $(head -1 "$UI_CF")"
    key Escape; wait_for 0.6 "effect dialog shut"
fi
assert_no_crash

draw_quit; draw_settle
if [[ "$UI_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$UI_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$UI_DIR"
DRAW_EXTRA_ARGS=""

#!/bin/bash
# =============================================================================
# drawer-filter.sh — QA test: the Drawer's SHOW filter and SETS column (Rick
# 2026-12-13). Right-click a bin: SHOW ANY COLORS / FG + TRANSPARENT / BG +
# TRANSPARENT / FG + BG (patterns, gradients) or STATIC / ANIM BRUSHES pick the
# kinds of bin the drawer shows; the menu stays open between clicks. Its second
# column lists the mode's sets: a click loads one.
# default-pattern-set: 16 bins - 5 of colours of their own, 5 FG + BG, 6 FG +
# transparent. DazzleDraw-black+white patterns 1 (set 2): 13 without ANY.
# State: DRAWERF mask shownN menuOpen setsRows curSet setCount |first shown slots
#        DRAWERFM menuX menuW yAny yFgBg setsX setsW ySet2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt DRAWER_MINI_PALETTE=0 DEFAULT_DSET_PATTERNS_FILE=ASSETS/DSETS/PATTERNS/default-pattern-set.dset
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

df_read() {
    read -r _ DF_MASK DF_N DF_OPEN DF_SETS DF_CUR DF_COUNT _ <<< "$(grep '^DRAWERF ' "$DK_DUMP")"
    DF_FIRST="$(grep '^DRAWERF ' "$DK_DUMP" | sed 's/.*|//' | xargs)"
    read -r _ FM_X FM_W FM_YANY FM_YFGBG FM_SX FM_SW FM_YSET2 FM_Y FM_SY FM_TOP FM_ROWS FM_YUP FM_YDN _ <<< "$(grep '^DRAWERFM ' "$DK_DUMP")"
}
dl_read() { read -r _ DL_COLS _ _ _ _ _ DL_CX DL_CY DL_BW DL_BH _ <<< "$(grep '^DRAWERL ' "$DK_DUMP")"; }
expect() { if [[ "$2" == "$3" ]]; then pass "$1 = $3"; else fail "$1 = '$2', want '$3'"; fi; }

info "=== Drawer: SHOW filter + SETS column ==="
dk_begin
wake_draw; key F3; dk_settle; df_read
expect "pattern mode: filter (all four kinds)" "$DF_MASK" 15
expect "every bin shows" "$DF_N" 96

# the menu: right-click the first bin
dl_read
right_click $(( DL_CX + DL_BW / 2 )) $(( DL_CY + DL_BH / 2 )); dk_settle; df_read
expect "context menu open" "$DF_OPEN" 1
expect "a line for each row (DRAWERMI): EDIT PATTERN..., its y" "$(awk '$1 == "DRAWERMI" && /EDIT PATTERN/ { print $3 }' "$DK_DUMP")" "$(awk '$1 == "DRAWERFM" { print $15 }' "$DK_DUMP")"
if [[ -n "$DF_SETS" ]] && (( DF_SETS > 3 )); then pass "SETS column: $DF_SETS rows ($DF_COUNT sets)"; else fail "SETS column rows '$DF_SETS'"; fi
if [[ -n "$FM_SX" ]] && (( FM_SX >= FM_X + FM_W - 2 || FM_SX + FM_SW <= FM_X + 2 )); then pass "SETS column beside the menu"; else fail "SETS column at x '$FM_SX' (menu $FM_X + $FM_W)"; fi
expect "SETS column top = the menu's top" "$FM_SY" "$FM_Y"
if (( DF_SETS <= FM_ROWS + 2 )); then pass "SETS column no taller than the menu ($DF_SETS rows, $FM_ROWS fit)"; else fail "SETS column $DF_SETS rows, only $FM_ROWS fit"; fi

# SHOW ANY COLORS off: the 11 FG / BG patterns
click $(( FM_X + 20 )) "$FM_YANY"; dk_settle; df_read
expect "ANY off: filter" "$DF_MASK" 14
expect "ANY off: bins shown" "$DF_N" 11
expect "ANY off: first bins" "$DF_FIRST" "2 3 5 7 10 15 18 21 24 27 30"
expect "the menu stays open" "$DF_OPEN" 1

# SHOW FG + BG off too: the 6 FG + transparent ones
click $(( FM_X + 20 )) "$FM_YFGBG"; dk_settle; df_read
expect "FG + BG off: bins shown" "$DF_N" 6
expect "FG + BG off: bins" "$DF_FIRST" "15 18 21 24 27 30"
click $(( FM_X + 20 )) "$FM_YFGBG"; dk_settle; df_read
expect "FG + BG back on: bins shown" "$DF_N" 11

# the SETS column scrolls when the sets do not fit: MORE BELOW pages down, the
# wheel over the column goes back up to the top (set 2 shows again)
if (( DF_COUNT > FM_ROWS )); then
    if (( FM_YDN > 0 )); then
        top0=$FM_TOP
        click $(( FM_SX + 20 )) "$FM_YDN"; dk_settle; df_read
        if (( FM_TOP > top0 )); then pass "MORE BELOW scrolls ($top0 -> $FM_TOP)"; else fail "MORE BELOW: top $top0 -> $FM_TOP"; fi
        expect "the menu stays open after MORE BELOW" "$DF_OPEN" 1
    else
        pass "(the loaded set is at the end: no MORE BELOW)"
    fi
    for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do
        (( FM_TOP <= 1 )) && break
        scroll_up $(( FM_SX + 20 )) $(( FM_SY + 40 )); sleep 0.2; dk_settle; df_read
    done
    expect "the wheel scrolls the column to the top" "$FM_TOP" 1
    expect "at the top: no MORE ABOVE" "$FM_YUP" -1
    if (( FM_YDN > 0 )); then pass "at the top: MORE BELOW shows"; else fail "at the top: no MORE BELOW"; fi
    screenshot "drawer-filter-sets-top"
fi

# the SETS column: set 2 loads, the filter applies to it
click $(( FM_SX + 20 )) "$FM_YSET2"; dk_settle; df_read
expect "set 2 loaded" "$DF_CUR" 2
expect "set 2 under the filter: bins shown" "$DF_N" 13
screenshot "drawer-filter-menu"
expect "the menu stays open after a set" "$DF_OPEN" 1

# a click on a bin closes it (and selects that bin - the first one shown)
key Escape; dk_settle; df_read
if [[ "$DF_OPEN" == 1 ]]; then dl_read; click $(( DL_CX + DL_BW / 2 )) $(( DL_CY + DL_BH / 2 )); dk_settle; df_read; fi
expect "menu closed" "$DF_OPEN" 0

# the filter is kept in the config: a relaunch still shows 13 of set 2... or the
# default set's 11 (the drawer restores its set) - either way not all 96
draw_quit
draw_launch 15
dk_begin
wake_draw; key F3; dk_settle; df_read
expect "after a relaunch: filter kept" "$DF_MASK" 14
assert_window_exists
info "=== Drawer filter PASSED ==="

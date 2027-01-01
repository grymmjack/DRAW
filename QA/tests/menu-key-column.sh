#!/bin/bash
# =============================================================================
# menu-key-column.sh - QA test: in the menu bar's menus and in a right-click menu
# the keys stand in one straight column, in the quiet color, and a gray row can
# be read (Rick signed the mockup off 2026-12-31).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE THEME=DEFAULT
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Menus: the keys in one column ==="
dk_begin
# the left ends of the runs of key-colored pixels, one per row of text: "rows ends"
column() { # x y w h
    snap_region "$1" "$2" "$3" "$4" keycol >/dev/null
    magick "$SNAP_RESULT" -depth 8 txt:- | awk -F'[,: ]' '/#A0A0A0/ { if (!($2 in m) || $1 < m[$2]) m[$2] = $1 }
        END { for (y in m) { n++; if (!(k = m[y]) ) k = 0; c[k]++ } best = 0; for (k in c) if (c[k] > best) { best = c[k]; at = k } print n + 0, best, at }'
}
has() { magick "$SNAP_RESULT" -depth 8 txt:- | grep -c "$1"; }

park_mouse; click $(( WORK_LEFT + 40 )) 6; wait_for 0.5 "EDIT is open"; screenshot menu-keys
read -r n best at < <(column "$WORK_LEFT" 12 330 300)
info "rows of pixels with key color: $n, the same left end: $best (x $at)"
[[ $n -gt 20 && $(( best * 3 )) -ge $n ]] && pass "the keys start at one x" || fail "the keys start at one x ($n rows, $best at $at)"
[[ $(has '#808080') -gt 10 ]] && pass "gray rows are drawn in the lighter gray" || fail "gray rows are drawn in the lighter gray"
[[ $(has '#6C6C6C') -eq 0 ]] && pass "the old dark gray is gone" || fail "the old dark gray is gone"
snap_region "$WORK_LEFT" 0 330 12 bar; [[ $(has '#46648C') -gt 100 ]] && pass "the open menu's name is lit in the accent" || fail "the open menu's name is lit in the accent"
key Escape; wait_for 0.3 "closed"
assert_no_crash

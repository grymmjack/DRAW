#!/bin/bash
# =============================================================================
# toolbar-shipped-lists.sh - QA test: the toolbars DRAW comes with are Rick's own setup
#   (2026-12-30: "take the current state of my toolbars configurations and use them
#   throughout the defaults and workspaces")
#   1. DEFAULT: the I/O bar and the PANELS bar share one row on top; dividers of 8 with a line
#   2. all four bars hold the same buttons in the plain Default (the built-in lists)
#   3. every shipped workspace with a drawing toolbox has the retouch row (ANNOTATE keeps its own)
# Dump: BTN <bar> <place> <kind> <action> ...; TBSTYLE <bar> size px lines gaps; P <panel> ...
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default-2 WORKSPACE_HOME=default-2 STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== The toolbars DRAW comes with ==="
W="$DRAW_ROOT/QA/.ws-shipped-$$"; mkdir -p "$W"; WP="$W"; [[ "${QA_OS:-}" == Windows ]] && WP="$(cygpath -m "$W")"
OPTS="$DRAW_TEST_OPTIONS"
go() { draw_quit; draw_settle; DRAW_TEST_OPTIONS="$OPTS --option WORKSPACES_DIR=$WP $*"; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; dk_begin; dk_park; dk_settle; }
ids() { awk -v p="$1" '$1 == "BTN" && $2 == p { printf "%s ", ($4 == 3 ? "|" : $5) }' "$DK_DUMP"; }
EDIT="301 302 | 304 303 322 305 312 | 323 321 | 308 | 313 314 324 | 315 316 317 318 319 320 | 910 | 959 | 1803 1804 | 4000 | 903 3749 911 3750 2054 4001 4002 3514 "
ADV="434 435 | 2050 2053 2054 | 440 908 907 909 | 607 414 2020 332 | 1501 1502 1503 1504 | 1901 1902 1903 1904 1905 1906 | 1907 1908 | 950 2060 | 453 "
PAN="4045 404 2472 2473 | 434 435 449 2771 2024 2028 2600 2505 | 2681 2689 2700 2702 2977 2824 2946 2970 2971 2972 2973 2974 2976 2952 | 438 401 1420 439 2660 | 403 | 2975 "
IO="209 2562 210 2058 | 206 208 2301 | 202 204 | 3980 2204 2217 211 205 2300 220 | 2710 "
lists() { # WHERE
    local b want
    for b in editbar advbar panelsbar iobar; do
        case $b in editbar) want=$EDIT ;; advbar) want=$ADV ;; panelsbar) want=$PAN ;; iobar) want=$IO ;; esac
        [[ "$(ids $b)" == "$want" ]] && pass "$1: $b has the shipped buttons" || fail "$1: $b is [$(ids $b)]"
        [[ "$(grep -m1 "^TBSTYLE $b " "$DK_DUMP")" == "TBSTYLE $b "*" 8 -1 0" ]] && pass "$1: $b: dividers of 8 with a line" || fail "$1: $(grep -m1 "^TBSTYLE $b " "$DK_DUMP")"
    done
}

go
lists DEFAULT
IV="$(awk '$1 == "CBAR" && $2 == "io_bar" {print $4}' "$DK_DUMP")"; PV="$(awk '$1 == "CBAR" && $2 == "panels_bar" {print $4}' "$DK_DUMP")"
dk_p iobar; IX1=$P_X; IY1=$P_Y; IX2=$(( P_X + P_W - 1 )); dk_p panelsbar; PX1=$P_X; PY1=$P_Y; PX2=$(( P_X + P_W - 1 ))
[[ "$IV" == -1 && "$PV" == -1 ]] && pass "DEFAULT shows both bars" || fail "visible: I/O '$IV', PANELS '$PV'"
(( IY1 == PY1 && IX2 <= PX1 && IY1 < VIEWPORT_H / 4 )) && pass "one row on top, I/O first ($IX1-$IX2, $PX1-$PX2 at y $IY1)" || fail "I/O $IX1-$IX2 at $IY1, PANELS $PX1-$PX2 at $PY1"
screenshot "toolbar-shipped-default"

go --option WORKSPACE=default --option WORKSPACE_HOME=default --option PANELS_BAR=TRUE --option IO_BAR=TRUE
lists "plain Default"
screenshot "toolbar-shipped-plain"

RT="cmd:4020,cmd:4021,cmd:4022,cmd:4023,cmd:4024,cmd:4025,cmd:4026,cmd:4027"; MISS=""; N=0
for f in "$DRAW_ROOT"/ASSETS/WORKSPACES/*.workspace; do
    grep -q '^BUTTONS=move,hand,' "$f" || continue
    N=$(( N + 1 )); grep -q "^BUTTONS=move,hand,.*,|,$RT" "$f" || MISS="$MISS $(basename "$f")"
done
[[ -z "$MISS" && $N -gt 15 ]] && pass "the retouch row is in all $N drawing toolboxes" || fail "$N files, without it:$MISS"
assert_no_crash
draw_quit; draw_settle; DRAW_TEST_OPTIONS="$OPTS"
case "$W" in "$DRAW_ROOT"/QA/.ws-shipped-*) rm -rf "$W" ;; esac

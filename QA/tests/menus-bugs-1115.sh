#!/bin/bash
# =============================================================================
# menus-bugs-1115.sh — QA test: the menu items from PLANS/BUGS.md (2026-11-15)
#
#  - Help ends on a real item: the menu table no longer overflows its old
#    600-item cap (SHOW TOOLTIPS 1608 and the crash-log items 1610 / 1611 were
#    dropped, leaving a divider under EXAMPLES, and AUDIO lost every item)
#  - no menu ends on a divider
#  - Tools has no Code... (1704); View has no Layout (442)
#  - the color strip's size menu carries the color cycling actions, flattened:
#    17 root rows; hovering a cycling row opens no submenu; clicking one runs it
#    (the menu closes)
#
# Dump: MROOT <label> <x> <w> | MENUI <action ids, 0 = divider> | PSM ... | PSMR row value y h checked x w lit level
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Menus: BUGS.md 2026-11-15 ==="
dk_begin

menu_items() { # ROOT_LABEL -> the open menu's MENUI ids
    local ax aw
    read -r _ _ ax aw <<< "$(grep -m1 "^MROOT $1 " "$DK_DUMP")"
    [[ -z "$ax" ]] && { echo "NOROOT"; return; }
    click $(( ax + aw / 2 )) 6 >&2; wait_for 0.6 "$1 menu open" >&2; dk_settle >&2
    grep -m1 '^MENUI' "$DK_DUMP" | cut -d' ' -f2-
    key Escape >&2; wait_for 0.4 "closed" >&2
}
has() { [[ " $1 " == *" $2 "* ]]; }

for root in file edit view select tools brush layer palette image effects anim help audio; do
    ids=$(menu_items "$root")
    [[ "$ids" == "NOROOT" ]] && { fail "$root: no such root menu"; continue; }
    [[ -n "$ids" ]] || { fail "$root: the menu has no rows"; continue; }
    last=${ids##* }
    [[ "$last" != 0 ]] && pass "$root: ends on an item ($last)" || fail "$root: ends on a divider: $ids"
    [[ "${ids%% *}" != 0 ]] || fail "$root: starts with a divider"
    case $root in
        help)
            has "$ids" 1607 && has "$ids" 1608 && has "$ids" 1610 && has "$ids" 1611 \
                && pass "help: EXAMPLES, SHOW TOOLTIPS and both crash-log items are there" \
                || fail "help: items missing: $ids" ;;
        tools) has "$ids" 1704 && fail "tools: Code... (1704) is still there" || pass "tools: no Code..." ;;
        view)  has "$ids" 442 && fail "view: Layout (442) is still there" || pass "view: no Layout flyout" ;;
        audio) has "$ids" 417 && pass "audio: its items registered (SOUND FX 417)" || fail "audio: $ids" ;;
    esac
done

# -- the color strip's size menu: + the color cycling actions --
psm() { PM_RX=""; read -r _ PM_RX PM_RY PM_RW PM_SUB _ <<< "$(grep -m1 '^PSM ' "$DK_DUMP")"; }
pact() { awk -v v="$1" '$1=="PSMR" && $3==10000 + v {print $4 + int($5 / 2)}' "$DK_DUMP"; }         # the row of action v: its middle
plit() { awk '$1=="PSMR" && $9==-1 && $10==0 {print $3 - 10000}' "$DK_DUMP"; }                         # the lit row's action
read -r _ ST_Y _ <<< "$(grep -m1 '^PSTRIP ' "$DK_DUMP")"
right_click 1 $(( ST_Y + 2 )); wait_for 0.6 "the size menu"; dk_settle; psm
[[ -n "$PM_RX" ]] || fail "no size menu after a right-click left of the chips"
N=0; for a in 2061 2062 2063 2064 2065 2066 2067 2068 2069; do [[ -n "$(pact $a)" ]] && N=$(( N + 1 )); done
(( N == 9 )) && pass "size menu: the nine color cycling actions are rows of it" || fail "size menu: $N of the 9 cycling actions"
[[ "$(awk '$1=="PSMR" && $10==0' "$DK_DUMP" | wc -l)" == 17 ]] && pass "... 17 rows in all (4 sizes + EDGE, a line, COLOR CYCLING, 7 actions, a line, 2 that delete)" || fail "size menu rows: $(awk '$1=="PSMR" && $10==0' "$DK_DUMP" | wc -l)"
screenshot "palette-strip-menu-cycling"
hover $(( PM_RX + PM_RW / 2 )) $(( PM_RY + 2 + 6 )); wait_for 0.4 "row 0"; dk_settle; psm
(( PM_SUB == 0 )) && pass "hovering MAX ROWS opens its submenu" || fail "row 0 submenu '$PM_SUB'"
hover $(( PM_RX + 20 )) "$(pact 2064)"; wait_for 0.6 "a cycling row"; dk_settle; psm
[[ "$PM_SUB" == -1 && "$(plit)" == 2064 ]] && pass "hovering CHANGE DIRECTION: highlighted, no submenu" || fail "cycling row: sub '$PM_SUB' lit '$(plit)'"
hover $(( PM_RX + 20 )) $(( $(pact 2061) - 12 )); wait_for 0.3 "the heading"; dk_settle
[[ -z "$(plit)" ]] && pass "the COLOR CYCLING heading is not a hover row" || fail "heading lit '$(plit)'"
click $(( PM_RX + 20 )) "$(pact 2069)"; wait_for 0.6 "CHECK DUPLICATE COLORS"; dk_settle; psm
[[ -z "$PM_RX" ]] && pass "clicking a cycling row runs it and closes the menu" || fail "the menu stayed open"
assert_no_crash

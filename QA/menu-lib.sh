# =============================================================================
# menu-lib.sh - the menu bar's menus and the right-click menus, read from the
# dump (source it after dock-lib.sh).
#
# MROW <level> <row> <act> <x> <y> <w> <kind> <usable> <mark> <on> <lit> <fly> <label>
#   level 0 = the menu under the bar, 1 = its second menu, 2 = the one beside that,
#   3 = the >> list; kind 0 = a row, 1 = a line, 2 = a caption; mark 1 = a box, 2 = round
# =============================================================================

# mn_open ROOT - open a menu of the bar (its name in the dump's MROOT, lower case)
mn_open() {
    local ax aw
    read -r _ _ ax aw <<< "$(grep -m1 "^MROOT $1 " "$DK_DUMP")"
    [[ -n "$ax" ]] || { fail "mn_open: no menu '$1'"; return 1; }
    click $(( ax + aw / 2 )) 6; wait_for 0.5 "the $1 menu"; dk_settle
    mn_isopen || { fail "mn_open: $1 did not open"; return 1; }
}
mn_isopen() { grep -q '^MROW ' "$DK_DUMP"; }
# mn_row LEVEL WHAT - R_ACT R_X R_Y R_W R_KIND R_USE R_MARK R_ON R_LIT R_FLY R_LABEL of a row;
# WHAT = its action id, or the start of its name (a row that opens a second menu has no id)
mn_row() {
    R_X=""; read -r R_ACT R_X R_Y R_W R_KIND R_USE R_MARK R_ON R_LIT R_FLY R_LABEL <<< \
        "$(awk -v l="$1" -v a="$2" '$1=="MROW" && $2==l { s=$0; for (i=0;i<13;i++) sub(/^[^ ]+ /,"",s)
            if (a ~ /^[0-9]+$/ ? $4==a : toupper(substr(s,1,length(a)))==toupper(a)) {print $4,$5,$6,$7,$8,$9,$10,$11,$12,$13,s; exit} }' "$DK_DUMP")"
    [[ -n "$R_X" ]]
}
# mn_lit - "LEVEL NAME" of the lit row of the last open level
mn_lit() { awk '$1=="MROW" && $12==-1 {s=$0; for (i=0;i<13;i++) sub(/^[^ ]+ /,"",s); t=$2" "s} END {print t}' "$DK_DUMP"; }
mn_level() { awk '$1=="MROW" && $2>m {m=$2} END {print m+0}' "$DK_DUMP"; }
mn_hover() { mn_row "$1" "$2" || { fail "no row $2 at level $1"; return 1; }; hover $(( R_X + R_W / 2 )) $(( R_Y + 5 )); wait_for 0.4 "over row $2"; dk_settle; }
mn_click() { mn_row "$1" "$2" || { fail "no row $2 at level $1"; return 1; }; click $(( R_X + R_W / 2 )) $(( R_Y + 5 )); wait_for 0.5 "row $2"; dk_settle; }

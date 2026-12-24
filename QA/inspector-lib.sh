#!/bin/bash
# =============================================================================
# inspector-lib.sh - helpers for the INSPECTOR panel (GUI/INSPECTOR; source after dock-lib.sh)
#   insp_kind / insp_tabs / insp_on   the layer's kind, its tabs "A|B|HISTORY", the tab that shows
#   insp_tab NAME                     click a tab
#   insp_fact NAME                    a fact's value
#   insp_btns                         the buttons "COPY|EDIT|..."; insp_btn LABEL clicks one
#   insp_rows / insp_lit              the listed rows in view, the lit ones (text only)
#   insp_row ERE                      click the first row in view whose text matches
# Dump: INSP x y w h kind tab tabs fw fh |KIND| lang; INSPT n x y w h |NAME|; INSPF |NAME|value;
#   INSPB b |LABEL|; CODEV / CODEVB / CODEVR (see code-view.sh)
# =============================================================================
INSP_DP=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
insp_px() { # panel px -> viewport px (the panel can be a scaled surface)
    local on x y w h uw uh
    read -r _ _ on _ x y w h uw uh _ <<< "$(grep "^PSURF $INSP_DP " "$DK_DUMP")"
    if [[ "$on" == -1 && "${uw:-0}" -gt 0 ]]; then echo "$(( x + ($1 - x) * w / uw )) $(( y + ($2 - y) * h / uh ))"; else echo "$1 $2"; fi; }
insp_kind() { sed -n 's/^INSP .*|\([^|]*\)|.*/\1/p' "$DK_DUMP" | head -1; }
insp_tabs() { sed -n 's/^INSPT .*|\([^|]*\)|$/\1/p' "$DK_DUMP" | paste -sd'|'; }
insp_on() { local n; n=$(grep -m1 '^INSP ' "$DK_DUMP" | cut -d' ' -f7); sed -n "s/^INSPT $n .*|\([^|]*\)|\$/\1/p" "$DK_DUMP" | head -1; }
insp_fact() { sed -n "s/^INSPF |$1|//p" "$DK_DUMP" | head -1; }
insp_btns() { sed -n 's/^INSPB [0-9]* |\([^|]*\)|$/\1/p' "$DK_DUMP" | paste -sd'|'; }
insp_rows() { sed -n 's/^CODEVR [0-9]* [-0-9]* [0-9]* //p' "$DK_DUMP"; }
insp_lit() { awk '$1 == "CODEVR" && $4 % 4 >= 2 { t = $0; sub(/^CODEVR [0-9]+ [-0-9]+ [0-9]+ /, "", t); print t }' "$DK_DUMP"; }
insp_tab() {
    local x y w h; read -r _ _ x y w h _ <<< "$(grep '^INSPT ' "$DK_DUMP" | grep -F -m1 "|$1|")"
    [[ -n "$h" ]] || { fail "no tab $1: $(insp_tabs)"; return 1; }
    click $(insp_px $(( x + w / 2 )) $(( y + h / 2 ))); wait_for 0.6 "tab $1"; dk_park; dk_settle; }
insp_btn() {
    local b x y w; b=$(grep '^INSPB ' "$DK_DUMP" | grep -F -m1 "|$1|" | cut -d' ' -f2)
    read -r _ _ x y w <<< "$(grep -m1 "^CODEVB ${b:-x} " "$DK_DUMP")"
    [[ -n "$w" ]] || { fail "no button $1: $(insp_btns)"; return 1; }
    click $(insp_px $(( x + w / 2 )) $(( y + 6 ))); wait_for 0.6 "button $1"; dk_park; dk_settle; }
insp_row() {
    local n x rh sc ly
    n=$(RE="$1" awk '$1 == "CODEVR" { t = $0; sub(/^CODEVR [0-9]+ [-0-9]+ [0-9]+ /, "", t); if (t ~ ENVIRON["RE"]) { print $2; exit } }' "$DK_DUMP")
    [[ -n "$n" ]] || { fail "no row '$1'"; return 1; }
    read -r _ _ x _ _ _ rh _ _ sc _ _ ly _ <<< "$(grep -m1 '^CODEV ' "$DK_DUMP")"
    click $(insp_px $(( x + 80 )) $(( ly + 1 + (n - 1 - sc) * rh + rh / 2 ))); wait_for 0.6 "row"; dk_park; dk_settle; }

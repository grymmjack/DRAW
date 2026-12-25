#!/bin/bash
# =============================================================================
# lospec-window.sh - QA test: Palette > Load from Lospec (action 1514), the window in
# INPUT/API-LOSPEC. Offline: DRAW_LOSPEC_DIR holds the answers lospec.com would give.
#   1 a search lists what was found, the first one picked, its colors and maker at the right
#   2 a row clicked: that one's colors
#   3 DOWNLOAD with nothing ticked takes the clicked one; USE IT RIGHT AWAY: it is the palette
#   4 two ticked: DOWNLOAD 2 takes both; USE IT off: the palette stays
#   5 a search that finds nothing says so; CLOSE
# Dump <dock dump>.artw: ARTWX = found picked ticked name|maker|colors.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"

LD="$DRAW_ROOT/QA/.lospec"; rm -rf "$LD"; mkdir -p "$LD/web" "$LD/data"
pal() { # SLUG NAME MAKER COLORS...
    local s=$1 n=$2 m=$3 c; shift 3
    { printf '{"name":"%s","author":"%s","colors":[' "$n" "$m"; printf '"%s",' "$@" | sed 's/,$//'; printf ']}'; } > "$LD/web/$s.json"
    { printf 'GIMP Palette\n#Palette Name: %s\n#Colors: %s\n' "$n" "$#"; for c in "$@"; do printf '%d\t%d\t%d\t%s\n' "0x${c:0:2}" "0x${c:2:2}" "0x${c:4:2}" "$c"; done; } > "$LD/web/$s.gpl"
}
pal qa-lantern "Qa Lantern" "M. Example" 201010 805040 e0d0a0 60a060
pal qa-moss "Qa Moss" "A. Sample" 102010 30c050 a0f0c0
pal qa-dusk "Qa Dusk" "T. Tester" 101030 6040c0 f0a0d0 ffffff 000000
echo '[{"title":"Qa Lantern","slug":"qa-lantern"},{"title":"Qa Moss","slug":"qa-moss"},{"title":"Qa Dusk","slug":"qa-dusk"}]' > "$LD/web/qa"
echo '[]' > "$LD/web/nothing"
export DRAW_LOSPEC_DIR="$LD/web" DRAW_DATA_DIR="$LD/data"
command -v cygpath >/dev/null 2>&1 && export DRAW_LOSPEC_DIR="$(cygpath -m "$LD/web")" DRAW_DATA_DIR="$(cygpath -m "$LD/data")"

draw_launch 15
unset DRAW_LOSPEC_DIR DRAW_DATA_DIR
wait_for 1.0 "settle"; key Escape; dk_park; dk_settle

lx() { aw_read; sed -n 's/^ARTWX //p' <<< "$AW" | cut -d'|' -f1; }
lc() { sed -n 's/^ARTWX //p' <<< "$AW" | cut -d'|' -f"$1"; }
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: '$1', wanted '$2'"; }
gpl() { find "$LD/data" -name '*.gpl' -printf '%f\n' | sort | tr '\n' ','; }
strip() { snap_region 20 $(( VIEWPORT_H - 32 )) 300 20 "$1"; } # the palette strip

info "=== LOAD FROM LOSPEC ==="
# --- 1 -----------------------------------------------------------------------------------
strip "strip0"; P0="$SNAP_RESULT"
aw_cmd "palette from lospec"; aw_wait LOAD_FROM_LOSPEC
is "$(lx)" "0 -1 0" "it opens empty"
type_text "qa"; key Return; wait_for 1.0 "the search"; for i in $(seq 1 30); do aw_read; [[ -n "$(lc 3)" ]] && break; sleep 0.1; done # (the colors come a frame later)
is "$(lx)" "3 0 0 Qa Lantern" "3 found, the first picked"
is "$(lc 2) $(lc 3)" "M. Example 201010,805040,e0d0a0,60a060" "its maker and colors"
screenshot "lospec-window"

# --- 2 -----------------------------------------------------------------------------------
aw_click R_1; wait_for 0.3 "its colors"; is "$(lx) $(lc 3)" "3 1 0 Qa Moss 102010,30c050,a0f0c0" "a row clicked"
is "$(aw_v N) $(aw_v USEIT)" "1 -1" "DOWNLOAD 1, USE IT RIGHT AWAY ticked"

# --- 3 -----------------------------------------------------------------------------------
aw_click OK "DOWNLOAD"; wait_for 0.6 "downloaded"; aw_read
is "$(gpl)" "Qa Moss (3).gpl," "the clicked one is in the palettes folder"
[[ "$(aw_v REST)" == *"IS THE PALETTE NOW"* ]] && pass "$(aw_v REST)" || fail "after DOWNLOAD: $(aw_v REST)"
screenshot "lospec-window-downloaded"

# --- 4 -----------------------------------------------------------------------------------
aw_click USEIT; aw_click TK0; aw_click TK2
is "$(lx | cut -d' ' -f3) $(aw_v N)" "2 2" "two ticked: DOWNLOAD 2"
aw_click OK "DOWNLOAD"; wait_for 0.6 "downloaded"; aw_read
is "$(gpl)" "Qa Dusk (5).gpl,Qa Lantern (4).gpl,Qa Moss (3).gpl," "both came"
[[ "$(aw_v REST)" == "2 DOWNLOADED" ]] && pass "USE IT off: the palette stays" || fail "after 2: $(aw_v REST)"
is "$(lx | cut -d' ' -f3)" 0 "the ticks are gone"

# --- 5 -----------------------------------------------------------------------------------
aw_type Q "nothing"; aw_click FIND; wait_for 0.6 "the search"; is "$(lx)" "0 -1 0" "nothing found"
screenshot "lospec-window-nothing"
is "$(aw_v N)" 0 "no DOWNLOAD"
aw_click CANCEL "CLOSE"; wait_for 0.5 "closed"; aw_read; is "$AW_ON" 0 "CLOSE"
dk_park; dk_settle; strip "strip1"; assert_regions_differ "$P0" "$SNAP_RESULT" "the palette strip shows QA MOSS"
assert_no_crash
draw_quit
rm -rf "$LD"

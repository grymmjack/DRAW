#!/bin/bash
# =============================================================================
# export-dialog.sh - QA test: File > EXPORT... (GUI/EXPORT-DIALOG): opens on the document's machine, tabs, tiles,
#   formats, the conversion and its count, the clash layer, presets, writing with VERIFY, EXPORT AGAIN
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== EXPORT ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "export-fail"; }; }
XD="$VX_DUMP.export"; rm -f "$XD"
convert -size 320x200 gradient:navy-orange +antialias -fill '#EDF171' -draw 'rectangle 40,40 120,120' "$VX/in.png"
vx_run a --export-set DITHER=FS "$VX/in.png" --export "$VX/a.koa"; vx_run b "$VX/a.koa" --export "$VX/pic.draw"
fld() { grep -m1 "^EXPD 1 " "$XD" | cut -d'|' -f$1; }
v() { grep -m1 "^EXPDV $1=" "$XD" | cut -d= -f2-; }
num() { grep -m1 '^EXPDC ' "$XD" | cut -d' ' -f$1; }
bx() { local l; l="$(grep -m1 -E "^EXPD[BT] $1 " "$XD")"; read -r _ _ x y w h _ <<< "$l"; [[ -n "$w" && "$w" != 0 ]] || { fail "no $1 on the dialog"; return 1; }; click $((x + w / 2)) $((y + h / 2)); wait_real 0.5 "$1"; }
# a tile by its machine's name; the tiles scroll, so the wheel first brings it between the tabs and the format list
sys() { local id y h tx tw t th f i
    id="$(awk -F'|' -v n="$1" '/^EXPDT/ && $2 == n { split($1, a, " "); print a[2] }' "$XD")"; [[ -n "$id" ]] || { fail "no tile $1"; return; }
    for i in {1..20}; do
        read -r _ _ _ y _ h _ <<< "$(grep -m1 "^EXPDT $id " "$XD")"; read -r _ _ tx t tw th <<< "$(grep -m1 '^EXPDB TAB_COMMON ' "$XD")"; read -r _ _ _ f _ <<< "$(grep -m1 '^EXPDB FMT ' "$XD")"
        (( y + h / 2 > t + th + 8 && y + h / 2 < f - 8 )) && break
        if (( y > t + th )); then scroll_down $((tx + 20)) $((t + th + 40)); else scroll_up $((tx + 20)) $((t + th + 40)); fi; wait_real 0.2 "wheel"
    done; bx "$id"; }
xopen() { park_mouse; key alt+shift+e; wait_real 1.2 "EXPORT"; }

vx_relaunch "$VX/pic.draw"
# the two right columns of the toolbox: the window covers the others
park_mouse; key b; vx_settle; snap_region 912 4 44 225 "toolbox" >/dev/null; TB="$SNAP_RESULT"
xopen; is "$(fld 2) $(fld 3)" "C=64 MULTICOLOR C64-KOALA" "opens on the picture's machine"
snap_region 912 4 44 225 "toolbox-open" >/dev/null; assert_regions_same "$TB" "$SNAP_RESULT" "Alt of Alt+Shift+E does not leave the Picker behind the window"
is "$(num 2) $(num 3)" "1 0" "what was a Koala picture still is one"
is "$(grep -m1 '^EXPDS ' "$XD")" "EXPDS 10,003 BYTES*" "it says its size"
screenshot "export-koala"
bx UX_GW; bx UX_GB; grep -q "^EXPDB UX_GM " "$XD" && fail "M under a picture that is everything" || pass "B W T, no M"; bx UX_GT
sys "C=64 HIRES"; is "$(fld 3)" "C64-ART" "another machine's tile: its first format"
n=$(num 3); (( n > 0 )) && pass "$n cells lose colors" || fail "no clash in hires"
is "$(grep -m1 '|C=64 HIRES$' "$XD" | awk '{ print ($4 > 0) }')" 1 "its tile"; screenshot "export-hires"
is "$(grep "^EXPDG" "$XD" | tr "\n" " ")" "" "no machine is gray"
sys "ATARI ST LOW"; is "$(num 2) $(fld 3)" "1 ST-PI1" "Atari ST"
sys "NES"; is "$(num 2) $(fld 3)" "1 NES-ROM" "a console"; screenshot "export-nes"
sys "LUCASARTS SCUMM"; is "$(num 2) $(fld 3)" "1 PC-LBM" "the last tile that was gray"
sys "APPLE ][ HIRES"; is "$(fld 3)" "A2-HGR" "Apple"
screenshot "export-apple"
sys "C=64 HIRES"; bx CLASHES; vx_settle; is "$(cat "$XD")" "EXPD 0" "CLASH LAYER: back in the picture"
is "$(grep -c '^LAYERN .*CLASHES' "$VX_DUMP")" 1 "a layer with the marks"
xopen; is "$(fld 3) $(num 3)" "C64-ART $n" "the marks are not exported"
key Escape; wait_for 0.6 "cancel"; key ctrl+z; wait_for 0.5 "undo"
xopen; sys "C=64 MULTICOLOR"; is "$(v FORMAT)" C64-KOALA "back to Koala"
bx OK; wait_real 1.0 "save dialog"; key ctrl+a; type_text "$VX/out.koa"; key Return Return; wait_real 1.5 "written"
cmp -s "$VX/out.koa" "$VX/a.koa" && pass "the file it came from, byte for byte" || is "$(qa_fsize "$VX/out.koa")" 10003 "written"
is "$(cat "$XD")" "EXPD 0" "the dialog is gone"
rm -f "$VX/out.koa"; park_mouse; key ctrl+shift+e; wait_real 1.0 "again"; is "$(qa_fsize "$VX/out.koa")" 10003 "EXPORT AGAIN"
xopen; bx TAB_COMMON; is "$(fld 3)" PNG "COMMON"
# JPEG and GIF lose colors: the preview is the file read back, not the picture that goes in
row() { local x y w h; read -r _ _ x y w h _ <<< "$(grep -m1 '^EXPDB FMT ' "$XD")"; click $((x + w / 6)) $((y + h * $1 / 1000)); wait_real 0.8 "format"; }
read -r _ _ px py pw ph _ <<< "$(grep -m1 '^EXPDB PREVIEW ' "$XD")"; [[ -n "$pw" ]] || fail "no PREVIEW in the dump"
park_mouse; snap_region $px $py $pw $ph export-look-png >/dev/null; A="$SNAP_RESULT"
row 216; is "$(fld 3) $(grep -m1 '^EXPDS ' "$XD")" "JPG EXPDS 320 X 200, *BYTES. NO TRANSPARENCY, NOT EXACT" "JPEG: its size"
park_mouse; snap_region $px $py $pw $ph export-look-jpg >/dev/null; B="$SNAP_RESULT"; assert_regions_differ "$A" "$B" "JPEG: the preview shows what it loses"
row 101; is "$(fld 3) $(grep -m1 '^EXPDS ' "$XD")" "GIF EXPDS 320 X 200, *BYTES" "GIF: its size"
 bx TAB_TEXT; is "$(fld 3)" ANS "TEXT"
bx TAB_QB; is "$(fld 3) $(v SCREEN)" "QB-BSAVE 13" "QB"; screenshot "export-qb"
bx SAVE; wait_real 0.8 "name"; key ctrl+a; type_text "QA ONE"; key Return Return; wait_real 0.8 "saved"; is "$(grep -m1 '^EXPDP ' "$XD")" "EXPDP QA ONE" "a preset"
bx TAB_USER; is "$(grep -m1 '^EXPD 1 ' "$XD")" "EXPD 1 USER *" "USER"; screenshot "export-user"
bx DEL; wait_real 0.6 "sure?"; key Return; wait_real 0.6 "deleted"; is "$(grep -m1 '^EXPDP ' "$XD")" "EXPDP " "deleted"
key Escape; wait_for 0.6 "closed"; assert_no_crash
vx_done

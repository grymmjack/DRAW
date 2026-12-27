#!/bin/bash
# =============================================================================
# textmode-convert-blur.sh - QA test: CONVERT TO's BLUR, BOX and GAUSSIAN (Rick 2026-12-27: "there is
#   sharpen, but no blur. i'd like a blur adjustment too, with options for box and gausian")
#   every kind has the slider; BOX | GAUSSIAN waits until BLUR is over 0; the picture changes with the
#   blur and with its kind; noise blurred away = fewer different cells; RESET; a preset keeps both
# Dumps: TCK BLUR value x 100, TCC name x y w h dis
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== CONVERT TO: BLUR ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "blur-fail"; }; }
TC_DIR="/tmp/draw-qa-tcb-$$"; mkdir -p "$TC_DIR/data"
OLD_XDG="${XDG_DATA_HOME-__unset__}"; export XDG_DATA_HOME="$TC_DIR/data" DRAW_DATA_DIR="$(native_path "$TC_DIR/data/DRAW")"
magick -size 640x400 -seed 3 xc:'#808080' +noise Random -colorspace Gray "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }
key_v() { awk -v k="$1" '$1=="TCK" && $2==k {print $3; exit}' "$TC_F" 2>/dev/null; }
dis() { tc_show "$1" >&2; awk -v k="$1" '$1=="TCC" && $2==k {print $7; exit}' "$TC_F" 2>/dev/null; }
shot() { local x y w h; dk_park >&2; wait_for 1.0 "matched" >&2; read -r x y w h <<< "$(awk '$1=="TCV"{print $6, $7; exit}' "$TC_F")"; snap_region 344 60 280 200 "blur-$1" >&2; echo "$SNAP_RESULT"; }
sd() { magick "$1" -colorspace Gray -format '%[fx:int(standard_deviation*1000)]' info:; } # how busy the preview is
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="$TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"; dk_begin
vx_cmd "Convert to ANSI"; for i in $(seq 1 30); do [[ "$(tcd)" == 1* ]] && break; sleep 0.1; done
is "$(key_v BLUR) $(key_v BLURKIND)" "0 100" "no blur, GAUSSIAN picked"; is "$(dis BM:0)" 1 "BOX | GAUSSIAN wait for a blur"
A=$(shot none); SA=$(sd "$A")
tc_type V:BLUR 6; is "$(key_v BLUR)" 600 "BLUR 6"; is "$(dis BM:0)" 0 "BOX | GAUSSIAN can be picked"
B=$(shot gauss); SB=$(sd "$B"); (( SB * 2 < SA )) && pass "the noise is gone (spread $SA -> $SB)" || fail "still noisy: $SA -> $SB"; screenshot "blur-gauss"
tc_click BM:0; is "$(key_v BLURKIND)" 0 "BOX"; C=$(shot box); assert_regions_differ "$B" "$C" "BOX is not GAUSSIAN"
read -r mx my <<< "$(tc_mid S:BLUR)"; scroll_up "$mx" "$my"; wait_for 0.6 "the wheel"; is "$(key_v BLUR)" 625 "the wheel: a quarter more"
info "--- a preset ---"
tc_click P:SAVEAS; bx_wait "SAVE ANSI PRESET"; key ctrl+a; type_text "Soft"; key Return Return; bx_gone; wait_for 0.8 "saved"
P="$TC_DIR/data/DRAW/CONVERT-PRESETS/ANSI/Soft.tcp"; is "$(command grep -c '^BLUR=6.25\|^BLURKIND=0' "$P" 2>/dev/null)" 2 "the preset has both"
tc_click ARESET; is "$(key_v BLUR) $(key_v BLURKIND)" "0 100" "RESET"; D=$(shot reset); assert_regions_same "$A" "$D" "as it was"
for k in ASCII PETSCII UNICODE; do
    tc_click K:$k; wait_for 1.0 "$k"; A=$(shot "$k"); tc_type V:BLUR 8; B=$(shot "$k-soft"); assert_regions_differ "$A" "$B" "$k blurs too"; tc_click ARESET
done
screenshot "blur-end"; key Escape; wait_for 0.6 "closed"; assert_no_crash
draw_quit; draw_settle
if [[ "$OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$OLD_XDG"; fi
unset DRAW_DATA_DIR; rm -rf "${TC_DIR:?}"; vx_done

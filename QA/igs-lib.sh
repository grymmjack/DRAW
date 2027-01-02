#!/bin/bash
# igs-lib.sh - helpers of the IGS drawing tests (TOOLS/IGS-DRAW). After dock-lib.sh and vector-lib.sh.
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "$T-fail"; }; }
ig_open() { # CONTENT (printf's): DRAW with it as an .ig, the picture fit
    [[ -n "${DRAW_PID:-}" ]] && kill -0 "$DRAW_PID" 2>/dev/null && draw_quit # (a second one empties the first one's cache folder under it)
    printf "$1" > "$VX/in.ig"; DRAW_EXTRA_ARGS="$VX/in.ig"; draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; }
g() { grep -m1 '^IGSL ' "$VX_DUMP" | cut -d' ' -f"$1"; }   # 4 bytes, 5 commands, 6 the one shown
e() { grep -m1 '^IGSD ' "$VX_DUMP" | cut -d' ' -f"$1"; }   # 6 picked item, 7 after it, 8 - 11 its box, 12 stamp
src() { grep -m1 '^IGST ' "$VX_DUMP" | tr -d '\r' | cut -c6- | sed 's#//$##; s#//G\##|#g'; } # the file's end; a line's end + G# is |
last() { src | sed 's/.*|//'; }                            # its last line
d() { local a b; read -r a b <<< "$(vx_xy $1 $2)"; drag $a $b $(vx_xy $3 $4); wait_for 0.6 "dragged"; vx_settle; }
cl() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; vx_settle; }
t() { park_mouse; key "$1"; wait_for 0.5 "$1"; vx_settle; }
lp_see() { # a control of the panel into view: X Y W H are its box then
    local i PX PY PW PH; for (( i = 0; i < 30; i++ )); do
        read -r _ _ X Y W H <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; read -r _ _ PX PY PW PH _ <<< "$(grep -m1 "^LPP " "$VX_DUMP")"; [[ -n "$H" ]] || return 1
        if (( Y + H > PY + PH - 4 )); then scroll_down $((PX + 12)) $((PY + PH / 2)); elif (( Y < PY + 24 )); then scroll_up $((PX + 12)) $((PY + PH / 2)); else return 0; fi
        wait_for 0.3 "scrolled"; vx_settle; done; }
b() { local X Y W H; lp_see $1 || { fail "no $1 button"; return; }; click $((X + W / 2)) $((Y + H / 2)); wait_for 0.6 "$1"; vx_settle; }
bn() { local X Y W H; lp_see $1 || { fail "no $1"; return; }; local c=$3 r=1 i=$(($2 - 1)); (( $3 == 6 )) && { c=3; r=2; }; (( $3 == 4 )) && { c=2; r=2; }; click $((X + W * (2 * (i % c) + 1) / (c * 2))) $((Y + H * (2 * (i / c) + 1) / (r * 2))); wait_for 0.6 "$1 $2"; vx_settle; } # pill N of M (4: two a row, 6: three)
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "$1"; }
# the IGS X-SHEET (GUI/IGS-SHEET)
xs() { grep -m1 '^IGSX ' "$VX_DUMP" | cut -d' ' -f"$1"; }   # 7 clips, 8 kind picked, 9 its item, 10 notes, 11 BPM
xb() { local X Y W H; read -r _ _ X Y W H <<< "$(grep -m1 "^IGSXB $1 " "$VX_DUMP")"; [[ -n "$H" ]] || { fail "no $1 button"; return; }; click $((X + W / 2)) $((Y + H / 2)); wait_for 0.6 "$1"; vx_settle; }
xclips() { grep '^IGSXC ' "$VX_DUMP" | awk '{printf "%s%s@%.1f ", ($2==1?"S":$2==2?"T":"O"), ($2==1?$7:""), $5/100}'; } # S3@1.0 T@2.0
xnotes() { grep '^IGSXN ' "$VX_DUMP" | cut -d' ' -f2- | sort -n -k1,1 -k3,3 | paste -sd'|'; } # when len voice note instrument volume
xat() { awk -v s="$1" -v r="$2" 'FNR==NR && /^IGSX /{gx=$12;ry=$13;rh=$14;f=$18/$19} /^IGSXS /{printf "%d %d\n", gx+(s-$3/100)*$2/100*f, ry+(r+.5)*rh; exit}' "$VX_DUMP" "$VX_DUMP"; } # a second, a row: 0 the seconds, 1 PICTURE, 2 MUSIC, 3 SOUND
xroll() { awk -v t="$1" -v n="$2" '/^IGSX /{gx=$12;ro=$15;top=$17;f=$18/$19} /^IGSXS /{printf "%d %d\n", gx+(t-$5)*$4/1000*f, ro+((top-n)*6+2.5)*f; exit}' "$VX_DUMP"; } # a time (1/200 s), a note
xc() { click $1 $2; wait_for 0.6 "clicked"; vx_settle; }
xd() { drag $1 $2 $3 $4; wait_for 0.6 "dragged"; vx_settle; }

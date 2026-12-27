#!/bin/bash
# file-window-lib.sh - helpers for OPEN / SAVE / CHOOSE A FOLDER (GUI/FILE-WINDOW).
# Needs DOCK_DUMP=QA/.dock-dump.txt; the lines are written above FLW_dump.
#   fw_read           the dump -> FWT; FW_ON (1 = open), FW_MODE (0 open, 1 save, 2 folder)
#   fw_open / fw_gone wait until it is open / closed
#   fw_v FLWP|FLWN|FLWG|FLWK|FLWH|FLWS|FLWV|FLWD   what a line says
#   fw_is LINE TEXT WHAT      the check of it (waits up to ~2 s)
#   fw_click ID       a control (BACK FWD UP MK FIND VIEW_n S_n HID PVB NAME OK CANCEL REPLACE KEEP C_n CTYPE)
#   fw_file NAME [click|double_click|right_click|ctrl|shift]   a file or folder in the list
#   fw_place LABEL    a place at the left
#   fw_type ".PNG"    a SAVE AS / SHOW button
#   fw_go DIR         Ctrl+L, the path, Enter
FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.flw"
fw_read() {
    local i t2
    for i in 1 2 3 4 5 6 7 8; do # (until two reads agree: DRAW may be writing it)
        FWT="$(tr -d '\r' < "$FW_DUMPF" 2>/dev/null)"; sleep 0.04; t2="$(tr -d '\r' < "$FW_DUMPF" 2>/dev/null)"
        [[ "$FWT" == "$t2" && -n "$FWT" ]] && break
    done
    FW_ON=0; [[ "$FWT" == "FLW 1 "* ]] && FW_ON=1
    FW_MODE="$(head -1 <<< "$FWT" | cut -d' ' -f3)"
}
fw_open() { local i; for i in $(seq 1 40); do fw_read; [[ "$FW_ON" == 1 ]] && { pass "the window is open${1:+: $1}"; return 0; }; sleep 0.1; done; fail "the file window did not open${1:+: $1}"; screenshot "fw-missing"; return 1; }
fw_gone() { local i; for i in $(seq 1 40); do fw_read; [[ "$FW_ON" == 0 ]] && return 0; sleep 0.1; done; fail "the file window is still open"; screenshot "fw-still"; return 1; }
# a path DRAW said, as the test knows it: [Windows] C:\Users\... -> /tmp/...
fw_unix() { if [[ "$1" == [A-Za-z]:[/\\]* ]] && command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"; else printf '%s' "$1"; fi; }
# fw_home DIR: DRAW started from here on has DIR as its home folder ([Windows]: USERPROFILE - with HOME
# alone the tests read and wrote the user's own .file-dialog.cfg, 2026-12-26); fw_home_end: as it was
fw_home() { FW_OLD_HOME="$HOME"; FW_OLD_UP="${USERPROFILE-__unset__}"; export HOME="$1"; if command -v cygpath >/dev/null 2>&1; then export USERPROFILE="$(cygpath -w "$1")"; fi; }
fw_home_end() { export HOME="$FW_OLD_HOME"; [[ "$FW_OLD_UP" == __unset__ ]] || export USERPROFILE="$FW_OLD_UP"; }
# is folder PATH one of the places at the left
fw_has_place() { local l; while IFS= read -r l; do [[ "$(fw_unix "${l##*|}")" == "$1" ]] && return 0; done < <(grep '^FLWL ' <<< "$FWT"); return 1; }
# a file the test wants hidden (a name with a dot is; [Windows] the attribute is what counts there)
fw_hide() { if command -v cygpath >/dev/null 2>&1; then MSYS2_ARG_CONV_EXCL='*' attrib +h "$(cygpath -w "$1")"; fi; }
# is NAME (deleted in a DRAW whose HOME / data folder are DIR/home, DIR/data) in the trash ([Windows]: the Recycle Bin, [macOS]: the user's own Trash whatever HOME says - neither is looked into)
fw_trashed() { [[ -f "$1/data/Trash/files/$2" || -f "$1/home/.Trash/$2" ]] || command -v cygpath >/dev/null 2>&1 || [[ "$(uname -s)" == Darwin ]]; }
fw_v() { fw_read; sed -n "s/^$1 \{0,1\}//p" <<< "$FWT" | head -1; }
fw_is() {
    local i v
    for i in $(seq 1 14); do v="$(fw_unix "$(fw_v "$1")")"; [[ "$v" == $2 ]] && { pass "$3"; return 0; }; sleep 0.1; done
    fail "$3 ($1 is '$v', not '$2')"; screenshot "fw-$1"; return 1
}
fw_at() { FX=$(( $1 + $3 / 2 )); FY=$(( $2 + $4 / 2 )); } # x y w h -> its middle
fw_click() {
    local x y w h; fw_read; read -r _ _ x y w h <<< "$(grep -m1 "^FLWC $1 " <<< "$FWT")"
    [[ -n "$h" ]] || { fail "no $1 in the file window"; return 1; }
    fw_at "$x" "$y" "$w" "$h"; click "$FX" "$FY"; wait_for 0.4 "$1"
}
fw_file() {
    local x y w h; fw_read; read -r x y w h <<< "$(awk -v n="$1" '/^FLWI /{s=$0; sub(/^FLWI [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ /,"",s); if (s==n) {print $3,$4,$5,$6; exit}}' <<< "$FWT")"
    [[ -n "$h" ]] || { fail "no '$1' in the list"; screenshot "fw-no-file"; return 1; }
    fw_at "$x" "$y" "$(( w > 80 ? 80 : w ))" "$h"
    case "${2:-click}" in
        ctrl) ctrl_click "$FX" "$FY" ;;
        shift) shift_click "$FX" "$FY" ;;
        *) "${2:-click}" "$FX" "$FY" ;;
    esac
    wait_for 0.4 "$1"
}
fw_has() { fw_read; awk -v n="$1" '/^FLWI /{s=$0; sub(/^FLWI [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ /,"",s); if (s==n) f=1} END{exit !f}' <<< "$FWT"; }
fw_first() { fw_read; awk '/^FLWI /{s=$0; sub(/^FLWI [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ /,"",s); print s}' <<< "$FWT" | sed -n "${1:-1}p"; }
fw_place() {
    local x y w h; fw_read; read -r _ x y w h _ <<< "$(grep -m1 "^FLWL .* $1|" <<< "$FWT")"
    [[ -n "$h" ]] || { fail "no place $1"; return 1; }
    fw_at "$x" "$y" "$w" "$h"; click "$FX" "$FY"; wait_for 0.4 "$1"
}
fw_type() {
    local x y w h; fw_read; read -r _ _ x y w h _ <<< "$(grep -m1 -F -- "FLWY " <<< "$(grep -E "^FLWY .* ${1//./\\.}\$" <<< "$FWT")")"
    [[ -n "$h" ]] || { fail "no type $1"; return 1; }
    fw_at "$x" "$y" "$w" "$h"; click "$FX" "$FY"; wait_for 0.4 "$1"
}
fw_go() { key ctrl+l; wait_for 0.4 "the path field"; type_text "$1"; key Return; wait_for 0.5 "in $1"; }

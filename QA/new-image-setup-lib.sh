#!/bin/bash
# =============================================================================
# new-image-setup-lib.sh — helpers for the NEW IMAGE setup tests (sourced):
#   new-image-setup.sh        FG / BG, PALETTE RANDOM, GRID + OVERLAYS, SNAPPING, CHARACTERS
#   new-image-setup-tools.sh  TOOLS, PAINT, FILL, TEXT (+ the rest of the Text tool from a preset)
#   new-image-setup-view.sh   WORKSPACE, REFERENCE, CRT, shipped presets, a USER preset
# Each part starts DRAW itself with a scratch data folder (ns_begin) and puts every
# option it sets back before the next section ("and back" checks).
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

ns_begin() {
    NS_DIR="/tmp/draw-qa-newset-$$"
    mkdir -p "$NS_DIR/data/DRAW/NEW-IMAGE-PRESETS"
    NS_PRESETS="$NS_DIR/data/DRAW/NEW-IMAGE-PRESETS"
    NS_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
    export XDG_DATA_HOME="$NS_DIR/data"
    # DRAW_DATA_DIR moves the data folder on every OS (CORE/PATHS) - XDG_DATA_HOME alone is
    # Linux-only: Windows wrote the presets to %APPDATA% and never read the test's (2026-12-09)
    export DRAW_DATA_DIR="$NS_DIR/data/DRAW"
    command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
    draw_quit; draw_settle
    draw_launch 15
    wait_for 1.2 "DRAW up with a scratch data folder"
    NI_F="$DK_DUMP.newimg"
}

ns_end() {
    draw_quit; draw_settle
    if [[ "$NS_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NS_OLD_XDG_DATA"; fi
    unset DRAW_DATA_DIR
    rm -rf "$NS_DIR" "$NI_F"
}

ni_read() { read -r _ NI_OPEN NI_RES NI_W NI_H _ _ _ _ _ _ _ _ _ _ _ NI_FOC NI_LIST _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() { # CONTROL -> NX NY, its centre (viewport px)
    ni_reveal "$1"
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_rclick() { ni_xy "$1"; right_click "$NX" "$NY"; wait_for 0.35 "right-click $1"; ni_read; }
ni_mclick() { ni_xy "$1"; middle_click "$NX" "$NY"; wait_for 0.35 "middle-click $1"; ni_read; }
ni_open() { # Ctrl+N, then wait for the dialog's first dump (a heavy font can make it slow to open)
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
ni_type() { # FIELD TEXT
    ni_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key End; key BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace
    type_text "$2"; wait_for 0.3 "typed $2"; ni_read
}
# the dialog's value of option KEY ("" = not set: it keeps the live value)
no_get() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=.*\*\$" | sed "s/^$1=//; s/\*\$//"; }
# the dialog's value of KEY as shown, set or live
no_val() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//; s/\*\$//"; }
# DRAW's live value of option KEY (the dock dump's NEWSET line). The dump is current
# only after a render, so a read hovers to make one - once: the line is kept (with
# DRAW's input-frame count, QA_SYNC) and the next reads use it until DRAW has had
# input again. "OK: ... 6 values" was 6 hovers + 12 renders; now 1. Without frame
# sync every read hovers, as before.
ns_get() {
    local f i c=""
    if [[ "${QA_SYNC:-1}" != 0 && -n "${QA_SYNC_FILE:-}" && -s "$QA_SYNC_FILE" ]]; then
        read -r f i _ <<< "$(_qa_sync_read)"; c="$i"
    fi
    if [[ -z "$c" || ! -s "$NS_DIR/newset" || "$(head -1 "$NS_DIR/newset")" != "$c" ]]; then
        { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
        i=""; [[ -n "$c" ]] && read -r f i _ <<< "$(_qa_sync_read)"
        { echo "${i:-none}"; grep -m1 '^NEWSET ' "$DK_DUMP" 2>/dev/null; } > "$NS_DIR/newset"
    fi
    sed -n 2p "$NS_DIR/newset" | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//"
}
ni_ctl() { grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null; }
ni_slide() { # SLIDER FRACTION(0..100): click that far along it
    ni_reveal "$1"; local l; l=$(ni_ctl "$1"); read -r _ _ cx cy cw ch <<< "$l"
    click $(( cx + 1 + (cw - 3) * $2 / 100 )) $(( cy + ch / 2 )); wait_for 0.35 "slide $1"; ni_read
}
nx_show() { read -r _ NX_SHOW _ <<< "$(grep -m1 '^NEWIMGX ' "$NI_F" 2>/dev/null)"; echo "$NX_SHOW"; }
ni_pick() { # NAME - click the open list's row of that name (wheeling the list until it shows)
    local names i n
    for n in 1 2 3 4 5 6 7 8 9 10; do
        names=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//')
        i=$(echo "$names" | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | head -1 | cut -d: -f1)
        [[ -n "$i" ]] && break
        ni_xy ROW1
        if (( n <= 3 )); then scroll_up "$NX" "$NY"; scroll_up "$NX" "$NY"; scroll_up "$NX" "$NY"; else scroll_down "$NX" "$NY"; scroll_down "$NX" "$NY"; fi
        wait_for 0.3 "wheel the list"
    done
    ni_click "ROW${i:-0}"
}

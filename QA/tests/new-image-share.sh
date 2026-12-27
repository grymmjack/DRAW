#!/usr/bin/env bash
# =============================================================================
# new-image-share.sh - NEW IMAGE presets shared between machines:
#   - EXPORT...: a .nip (the whole setup) + copies of the files it uses that
#     DRAW doesn't ship (a reference image, a user palette), named in it
#     without a folder
#   - IMPORT...: that .nip into the USER presets - the reference image kept
#     beside it (its path made whole), a palette this DRAW lacks installed into
#     the user palettes - and loaded; a name already used asks first
#
# The dialog writes <DOCK_DUMP>.newimg while it is up; after OK the dock dump's
# NEWSET line. Presets / palettes go to a scratch XDG_DATA_HOME.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: share presets ==="

NS_DIR="/tmp/draw-qa-newshare-$$"
mkdir -p "$NS_DIR/data/DRAW/NEW-IMAGE-PRESETS" "$NS_DIR/data/DRAW/PALETTES"
NS_PRESETS="$NS_DIR/data/DRAW/NEW-IMAGE-PRESETS"
printf "GIMP Palette\nName: QA Share\nColumns: 4\n#\n255   0   0 Red\n  0 255   0 Green\n  0   0 255 Blue\n255 255 255 White\n" > "$NS_DIR/data/DRAW/PALETTES/QA Share (4).GPL"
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
no_get() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=.*\*\$" | sed "s/^$1=//; s/\*\$//"; }
# DRAW's live value of option KEY (the dock dump's NEWSET line)
ns_get() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    grep -m1 '^NEWSET ' "$DK_DUMP" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//"
}
ni_ctl() { grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null; }
ni_slide() { # SLIDER FRACTION(0..100): click that far along it
    ni_reveal "$1"; local l; l=$(ni_ctl "$1"); read -r _ _ cx cy cw ch <<< "$l"
    click $(( cx + 1 + (cw - 3) * $2 / 100 )) $(( cy + ch / 2 )); wait_for 0.35 "slide $1"; ni_read
}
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

# --- Share: EXPORT... a .nip + the files it uses DRAW doesn't ship; IMPORT... it back as a USER preset ---
NS_SH="$NS_DIR/share"; mkdir -p "$NS_SH"
cp "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/Amiga.png" "$NS_DIR/qa-ref.png"
# paths as DRAW reads them: an msys /tmp/... path means \tmp on the current drive to a
# Windows DRAW, so the reference was never found or copied (2026-12-09)
ns_nat() { if command -v cygpath >/dev/null; then cygpath -m "$1"; else printf '%s\n' "$1"; fi; }
ns_same() { [[ "$(printf '%s' "$1" | tr -d '\r' | tr '\\' '/' | tr 'A-Z' 'a-z')" == "$(ns_nat "$2" | tr 'A-Z' 'a-z')" ]]; } # DRAW's PATH, bash PATH
printf "WIDTH=40\nHEIGHT=30\nPALETTE=QA Share (4)\nREF_IMAGE=%s\nREF_OPACITY=45\nTOOL=LINE\nFONT=QB64 8x8\n" "$(ns_nat "$NS_DIR/qa-ref.png")" > "$NS_PRESETS/QA Share.nip"
ni_name() { grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null | sed 's/.*|//'; }
fd_type() { # PATH - the save dialog: replace its file name with PATH, Enter
    key End; for _ in $(seq 1 40); do key BackSpace; done
    type_text "$1"; wait_for 0.4 "typed"; key Return Return; wait_for 1.4 "the file dialog closes"; ni_read
}
fd_pick() { # NAME - the open dialog (in the folder used last): type the name to find it, Enter
    type_text "$1"; wait_for 0.5 "typed"; key Return Return; wait_for 1.4 "the file dialog closes"; ni_read
}
ni_open
[[ -n "$(ni_ctl EXPORT)" && -n "$(ni_ctl IMPORT)" ]] && pass "PRESET row: EXPORT... and IMPORT..." || fail "share buttons: $(grep '^NEWIMGC [EI][XM]PORT' "$NI_F")"
ni_click LIST
ROWN=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n '^QA Share$' | cut -d: -f1)
ni_click "ROW${ROWN:-0}"
ni_click EXPORT; wait_for 1.0 "the save dialog"
screenshot "new-image-setup-export-dialog"
fd_type "$NS_SH/QA Share.nip"
NS_X="$NS_SH/QA Share.nip"
wait_for 1.0 "the export written"
NS_BAD=""
for f in "QA Share.nip" qa-ref.png "QA Share (4).GPL"; do [[ -f "$NS_SH/$f" ]] || NS_BAD="$NS_BAD [no $f]"; done
for l in 'REF_IMAGE=qa-ref.png' 'PALETTE=QA Share (4)' 'TOOL=LINE' 'FONT=QB64 8x8' 'WORKSPACE=default'; do tr -d '\r' < "$NS_X" 2>/dev/null | grep -qxF "$l" || NS_BAD="$NS_BAD [no $l]"; done
grep -q '^FONT_FILE=' "$NS_X" 2>/dev/null && NS_BAD="$NS_BAD [a FONT_FILE for a built-in font]"
[[ -z "$NS_BAD" ]] && pass "EXPORT: QA Share.nip (the whole setup), the reference image and the user palette beside it, named without a folder; a font DRAW ships is not copied" \
    || fail "export:$NS_BAD [$(/bin/ls "$NS_SH" | tr '\n' ',')] $(tr '\n' ' ' < "$NS_X" 2>/dev/null)"
[[ "$NI_OPEN" == 1 ]] && pass "... and the dialog is still up" || fail "export closed the dialog"
# (.nip lines may end CRLF - QB64's PRINT #; the reader takes either)
# (another machine: the palette is one this DRAW doesn't have, the preset another name)
mv "$NS_SH/QA Share (4).GPL" "$NS_SH/QA Moved (4).GPL"; sed -i 's/^PALETTE=.*/PALETTE=QA Moved (4)/' "$NS_X"; mv "$NS_X" "$NS_SH/QA Shared.nip"
ni_click IMPORT; wait_for 1.0 "the open dialog"
fd_pick "QA Shared.nip"
NS_I="$NS_PRESETS/QA Shared.nip"
if [[ -f "$NS_I" && -f "$NS_PRESETS/qa-ref.png" && -f "$NS_DIR/data/DRAW/PALETTES/QA Moved (4).GPL" ]] && ns_same "$(grep -m1 '^REF_IMAGE=' "$NS_I" | sed 's/^REF_IMAGE=//')" "$NS_PRESETS/qa-ref.png"; then
    pass "IMPORT: QA Shared in the USER presets, the reference image beside it (path made whole), the palette installed"
else
    fail "import: [$(/bin/ls "$NS_PRESETS" | tr '\n' ',')] [$(/bin/ls "$NS_DIR/data/DRAW/PALETTES" | tr '\n' ',')] $(grep '^REF_IMAGE' "$NS_I" 2>/dev/null)"
fi
[[ "$(ni_name)" == "QA Shared" && "$(no_get TOOL)" == LINE && "$(no_get REF_OPACITY)" == 45 ]] && pass "... and loaded: QA Shared, LINE, the reference at 45 %" || fail "import load: [$(ni_name)] $(grep '^NEWIMGO' "$NI_F")"
screenshot "new-image-setup-imported"
NS_M0=$(qa_mtime "$NS_I"); sleep 1
ni_click IMPORT; wait_for 1.0 "the open dialog"
fd_pick "QA Shared.nip"
screenshot "new-image-setup-import-clash"
key Escape; wait_for 0.6 "No"; ni_read
[[ "$NI_OPEN" == 1 && -f "$NS_I" && "$(qa_mtime "$NS_I")" == "$NS_M0" ]] && pass "IMPORT again: the name is taken - it asks; No leaves the preset as it was" || fail "clash: open $NI_OPEN mtime $(qa_mtime "$NS_I") / $NS_M0"
ni_click OK
ns_same "$(ns_get REF_IMAGE)" "$NS_PRESETS/qa-ref.png" && [[ "$(ns_get TOOL)" == LINE ]] && pass "OK: the imported setup applied" || fail "import applied: $(ns_get REF_IMAGE) $(ns_get TOOL)"
ni_open; ni_rclick OPT:REF_IMAGE; ni_click OPT:TOOL; ni_pick BRUSH; ni_click OK
rm -f "$NS_PRESETS/QA Share.nip" "$NS_PRESETS/QA Shared.nip"

assert_no_crash

draw_quit; draw_settle
if [[ "$NS_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$NS_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$NS_DIR" "$NI_F"
info "=== NEW IMAGE: share presets: done ==="

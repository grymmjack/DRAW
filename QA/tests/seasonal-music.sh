#!/bin/bash
# =============================================================================
# seasonal-music.sh — QA test: seasonal music packs + the menu bar's holiday emoji
# (Rick 2026-12-13). Music in <SEASONAL_MUSIC_DIR>/<HOLIDAY>/<YEAR>/; DRAW_TODAY in the
# environment stands in for the date. The files are silent WAVs and music is muted, so
# nothing is heard even when the theme's music plays.
#   1. Dec 13, music off: the chip shows CHRISTMAS (its short name - no emoji drawn);
#      a click turns seasonal music on (music on with it) - a Christmas track plays;
#      a click again turns it off, and music back off
#   2. Dec 13, music on: Christmas plays by itself (auto); a click turns it off for the
#      season (SKIP CHRISTMAS 2026), a click again brings it back
#   3. AUDIO > SEASONS: the flyout's first row (CHRISTMAS 2026) ticks into the playlist
#   4. Aug 1: no chip; with SEASONAL_EMOJI=ALWAYS the chip shows HALLOWEEN, a click
#      plays a Halloween track (out of season, none ticked: the next holiday)
#   5. AUDIO > LOOP TRACK: the playing track again at its end, not the other one
# Dumps: SEAS active on auto skip emojiMode holiday emoji chipX chipW rows playlist now
#        (CORE/SEASONS-MUSIC); MROOT / MENU / MENUI / MENUG (GUI/DOCK).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE MUSIC_MUTED=TRUE SEASONAL_MUSIC_DIR=/tmp/draw-qa-seasons
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Seasonal music ==="

SM_DIR=/tmp/draw-qa-seasons
rm -rf "$SM_DIR"
mkdir -p "$SM_DIR/CHRISTMAS/2026" "$SM_DIR/HALLOWEEN/2025"
# 2 s of silence each - python's wave (no ffmpeg on the Windows farm host)
SM_N=$(native_path "$SM_DIR")   # the form DRAW reports its tracks in (C:/... on Windows)
python3 - "$SM_N" <<'PY'
import sys, wave
for f in ("CHRISTMAS/2026/a.wav", "CHRISTMAS/2026/b.wav", "HALLOWEEN/2025/boo.wav"):
    w = wave.open(sys.argv[1] + "/" + f, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(22050)
    w.writeframes(b"\0\0" * 44100); w.close()
PY

sm_read() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle
    read -r _ S_ACT S_ON S_AUTO S_SKIP S_EM S_HOL S_EMO S_CX S_CW S_ROWS S_PL S_NOW <<< "$(grep -m1 '^SEAS ' "$DK_DUMP")"; }
sm_chip() { click $(( S_CX + S_CW / 2 )) 6; wait_for 1.0 "${1:-the chip}"; dk_park; sm_read; }
sm_launch() { draw_quit; draw_settle; DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "up"; assert_no_crash; sm_read; }

# -- 1. in season, music off: the click turns it on ---------------------------
export DRAW_TODAY=2026-12-13
sm_launch
if [[ -z "$S_ACT" ]]; then
    fail "no SEAS line in the dump"
else
    [[ "$S_HOL" == CHRISTMAS && "$S_CW" -gt 0 ]] && pass "Dec 13: the chip shows CHRISTMAS (x $S_CX w $S_CW)" || fail "Dec 13: chip '$S_HOL' w '$S_CW'"
    [[ "$S_ROWS" == 2 ]] && pass "two holiday years read" || fail "rows: '$S_ROWS'"
    [[ "$S_ACT" == 0 ]] && pass "music off: no seasonal music by itself" || fail "music off but seasonal active '$S_ACT'"
    screenshot "seasonal-chip-christmas"
    sm_chip "seasonal on"
    [[ "$S_ACT" == 1 && "$S_ON" == 1 && "$S_NOW" == "$SM_N/CHRISTMAS/2026/"* ]] && pass "a click: seasonal music on, a Christmas track ($S_NOW)" || fail "after the click: active '$S_ACT' on '$S_ON' now '$S_NOW'"
    screenshot "seasonal-chip-on"
    sm_chip "seasonal off"
    [[ "$S_ACT" == 0 && "$S_ON" == 0 ]] && pass "a click again: off" || fail "after the second click: active '$S_ACT' on '$S_ON'"

    # -- 2. in season, music on: it plays by itself ------------------------------
    sm_launch --option MUSIC_ENABLED=TRUE
    [[ "$S_ACT" == 1 && "$S_ON" == 0 && "$S_AUTO" == 1 && "$S_NOW" == "$SM_N/CHRISTMAS/2026/"* ]] && pass "music on in season: Christmas plays by itself ($S_NOW)" || fail "auto: active '$S_ACT' on '$S_ON' auto '$S_AUTO' now '$S_NOW'"
    sm_chip "off for the season"
    [[ "$S_ACT" == 0 && "$S_SKIP" == CHRISTMAS_2026 ]] && pass "a click: off for this season (skip $S_SKIP)" || fail "after the click: active '$S_ACT' skip '$S_SKIP'"
    sm_chip "back on"
    [[ "$S_ACT" == 1 && "$S_ON" == 0 && "$S_SKIP" == - && "$S_NOW" == "$SM_N/CHRISTMAS/2026/"* ]] && pass "a click again: back by itself, the skip cleared" || fail "after the second click: active '$S_ACT' on '$S_ON' skip '$S_SKIP' now '$S_NOW'"

    # -- 3. AUDIO > SEASONS: tick CHRISTMAS 2026 ---------------------------------
    read -r _ _ ax aw <<< "$(grep -m1 '^MROOT audio ' "$DK_DUMP")"
    if [[ -z "$ax" ]]; then
        fail "no AUDIO root in the dump"
    else
        click $(( ax + aw / 2 )) 6; wait_for 0.6 "AUDIO menu"; hover $(( ax + aw / 2 )) 8; wait_for 0.3 "render"; dk_settle
        read -r _ mx my _ _ <<< "$(grep -m1 '^MENU ' "$DK_DUMP")"
        read -r -a ids <<< "$(grep -m1 '^MENUI' "$DK_DUMP" | cut -d' ' -f2-)"
        off=9; row=-1
        for id in "${ids[@]}"; do
            if [[ "$id" == 2920 ]]; then row=$off; break; fi
            (( id == 0 )) && off=$(( off + 5 )) || off=$(( off + 12 ))
        done
        if (( row < 0 )); then
            fail "no SEASONAL MUSIC row in the AUDIO menu (${ids[*]})"
        else
            pass "AUDIO has SEASONAL MUSIC"
            hover $(( mx + 30 )) $(( my + row + 12 )); wait_for 0.5 "SEASONS flyout"
            hover $(( mx + 34 )) $(( my + row + 12 )); wait_for 0.5 "SEASONS flyout"; dk_settle # (no sm_read: its hover closes the flyout)
            read -r _ gx gy _ _ g1 _ <<< "$(grep -m1 '^MENUG' "$DK_DUMP")"
            screenshot "seasonal-seasons-flyout"
            if [[ -z "$gx" ]]; then
                fail "the SEASONS flyout did not open"; key Escape
            else
                [[ "$g1" == 3100:0 ]] && pass "the flyout's first row: CHRISTMAS 2026, not ticked" || fail "the flyout's first row: '$g1'"
                hover $(( gx + 30 )) $(( gy + 8 )); wait_for 0.3 "row"
                click $(( gx + 30 )) $(( gy + 8 )); wait_for 0.8 "ticked"; dk_park; sm_read
                [[ "$S_PL" == CHRISTMAS/2026 ]] && pass "ticked: the playlist is CHRISTMAS/2026" || fail "playlist: '$S_PL'"
            fi
        fi
    fi
    key Escape; wait_for 0.3 "menu closed"

    # -- 4. out of season --------------------------------------------------------
    export DRAW_TODAY=2026-08-01
    sm_launch --option MUSIC_ENABLED=TRUE --option SEASONAL_MUSIC_PLAYLIST=
    [[ "$S_CW" == 0 && "$S_HOL" == - ]] && pass "Aug 1: no chip" || fail "Aug 1: chip '$S_HOL' w '$S_CW'"
    [[ "$S_ACT" == 0 ]] && pass "Aug 1, music on: no seasonal music by itself" || fail "Aug 1: active '$S_ACT'"
    sm_launch --option SEASONAL_EMOJI=ALWAYS --option SEASONAL_MUSIC_PLAYLIST=
    [[ "$S_HOL" == HALLOWEEN && "$S_CW" -gt 0 ]] && pass "EMOJI ALWAYS: the chip shows the next holiday, HALLOWEEN" || fail "ALWAYS: chip '$S_HOL' w '$S_CW'"
    sm_chip "seasonal on"
    [[ "$S_ACT" == 1 && "$S_NOW" == "$SM_N/HALLOWEEN/2025/"* ]] && pass "a click: the next holiday's music ($S_NOW)" || fail "out of season on: active '$S_ACT' now '$S_NOW'"
    sm_chip "seasonal off"

    # -- 5. LOOP TRACK: two 2 s tracks - without it the other one follows, with it the same one goes on
    export DRAW_TODAY=2026-12-13
    changes() { local n=0 l="$S_NOW" i; for i in 1 2 3 4 5 6 7; do wait_real 1.0 "the tracks play"; sm_read; [[ "$S_NOW" != "$l" ]] && n=$((n + 1)); l="$S_NOW"; done; echo $n; }
    sm_launch --option MUSIC_ENABLED=TRUE --option SEASONAL_MUSIC_PLAYLIST=
    n=$(changes | tail -1); (( n >= 2 )) && pass "LOOP TRACK off: the other track follows ($n changes in 7 s)" || fail "loop off: $n changes"
    key question; wait_for 0.5 "Command palette"; type_text "Loop Track"; wait_for 0.3 "Filter"; key Return; wait_for 0.6 "LOOP TRACK on"; dk_park; sm_read
    [[ "$(_cfg MUSIC_LOOP)" == TRUE ]] && pass "LOOP TRACK is saved" || fail "MUSIC_LOOP in the config: '$(_cfg MUSIC_LOOP)'"
    n=$(changes | tail -1); (( n == 0 )) && [[ "$S_NOW" == *.wav ]] && pass "LOOP TRACK on: the same track ($S_NOW)" || fail "loop on: $n changes, now '$S_NOW'"
fi

unset DRAW_TODAY
draw_quit; draw_settle
rm -rf "$SM_DIR"
# (no relaunch: the runner starts every test on a fresh DRAW)

#!/bin/bash
# =============================================================================
# audio-settings-markup.sh — QA test: Settings > AUDIO drawn from markup
# (ASSETS/UI/settings-audio.html + GUI/SETTINGS-UX), opened by AUDIO > AUDIO
# SETTINGS... (action 2949):
#   - the page shows the cfg's values (SETUXV AUDIO KEY=value) and its controls
#     are in the dump (SETTMB, one box per bound input + CLEAR)
#   - SOUNDS ENABLED checkbox, the effects VOLUME slider's left end, HOLIDAY
#     EMOJI from its list, CLEAR (the soundfont): each changes the Settings copy
#   - the value keys (Rick 2026-12-20: "the mousewheel isn't changing the value,
#     and middle click isn't working"): the wheel over the slider +1 / -1, Shift x10,
#     a middle-click its factory default; the slider keeps its width as the number
#     beside it goes from 1 to 3 digits ("the numbers are shifting when digits change")
#   - every slider / number box's value= in the page is DRAW.cfg.default's (a
#     middle-click puts that back)
#   - Esc = CANCEL: every change dropped; a change, then Enter = OK: saved
#
# Dump: <dump>.settings (SETTINGS tab ..., SETUXV AUDIO KEY=value, SETTMB key x y w h),
# <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SOUNDS_ENABLED=FALSE SOUNDS_VOLUME=35 SOUNDS_MUTED=FALSE MUSIC_ENABLED=FALSE MUSIC_MUTED=TRUE SEASONAL_EMOJI=NEVER MIDI_SF2_FILE=/tmp/draw-qa-none.sf2
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > AUDIO from markup (ASSETS/UI) ==="

AU_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"

au_cmd() {
    park_mouse; key question; wait_for 1.0 "Command palette"
    type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 1.5 "$1"
}
au_read() { # the .settings dump -> S, AU_TAB
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$AU_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$AU_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q '^SETUXV AUDIO ' <<< "$S" && break; sleep 0.15
    done
    read -r _ AU_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
au_v() { grep -m1 "^SETUXV AUDIO $1=" <<< "$S" | sed 's/^[^=]*=//'; } # KEY -> its value
au_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
au_click() { # X Y: a click, then the dump again
    rm -f "$AU_DUMPF.settings"
    click "$1" "$2"; wait_for 0.5 "click"
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    au_read
}
au_dlg() { tr -d '\r' < "$AU_DUMPF.dialog" 2>/dev/null; }
au_after() { # a gesture done: the dump again
    hover $(( BX + BW / 2 + 1 )) $(( BY + BH / 2 )); wait_for 0.4 "redraw"
    au_read; au_box SOUNDS_VOLUME
}

# -- the page's defaults = the factory's (a middle-click resets to value=) --
DEF_BAD=""
while read -r k v; do
    d=$(tr -d '\r' < "$DRAW_ROOT/DRAW.cfg.default" | grep -m1 "^$k=" | cut -d= -f2-)
    [[ "$d" == "$v" ]] || DEF_BAD+=" $k=$v(factory $d)"
done < <(grep -oE '<input type="(range|number)"[^>]*>' "$DRAW_ROOT/ASSETS/UI/settings-audio.html" | sed -E 's/.*name="([A-Z0-9_]+)".*value="([^"]*)".*/\1 \2/')
[[ -z "$DEF_BAD" ]] && pass "the page's slider defaults are DRAW.cfg.default's" || fail "page defaults differ:$DEF_BAD"

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash

# -- the page --
rm -f "$AU_DUMPF.settings"
au_cmd "audio settings"
au_read
screenshot "audio-settings-markup"
[[ "$AU_TAB" == 4 ]] && pass "Audio Settings...: Settings on its AUDIO tab" || fail "settings tab: [$(head -2 <<< "$S")]"
# [Windows] the harness passes DRAW the path in its own form
SF2=/tmp/draw-qa-none.sf2; command -v cygpath >/dev/null 2>&1 && SF2=$(cygpath -m "$SF2")
V="$(au_v SOUNDS_ENABLED) $(au_v SOUNDS_VOLUME) $(au_v MUSIC_MUTED) $(au_v SEASONAL_EMOJI) $(au_v MIDI_SF2_FILE)"
[[ "$V" == "0 35 -1 2 $SF2" ]] && pass "the page shows the cfg's values (sounds off, volume 35, music muted, emoji NEVER, the soundfont)" || fail "values: [$V] $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
N=$(grep -c '^SETTMB ' <<< "$S")
(( N >= 11 )) && pass "the form's controls in the dump ($N boxes: 10 values + CLEAR)" || fail "boxes: $N [$(grep '^SETTMB ' <<< "$S" | head -3)]"

# -- the checkbox --
if au_box SOUNDS_ENABLED; then
    au_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(au_v SOUNDS_ENABLED)" == -1 ]] && pass "SOUNDS ENABLED ticked (-1)" || fail "sounds enabled '$(au_v SOUNDS_ENABLED)' after the click"
else fail "no SOUNDS_ENABLED box"; fi

# -- the slider's left end = 0 --
if au_box SOUNDS_VOLUME; then
    au_click $(( BX + 1 )) $(( BY + BH / 2 ))
    [[ "$(au_v SOUNDS_VOLUME)" == 0 ]] && pass "effects VOLUME: its left end = 0" || fail "volume '$(au_v SOUNDS_VOLUME)' (want 0)"
    au_box SOUNDS_VOLUME; W0=$BW
    # -- the value keys: wheel up twice, Shift+wheel up, wheel down, middle-click --
    rm -f "$AU_DUMPF.settings"; scroll_up $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"
    scroll_up $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"; au_after
    [[ "$(au_v SOUNDS_VOLUME)" == 2 ]] && pass "the wheel over the slider: up twice = 2" || fail "volume '$(au_v SOUNDS_VOLUME)' after 2 wheel ups (want 2)"
    rm -f "$AU_DUMPF.settings"; shift_scroll_up $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"
    scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"; au_after
    [[ "$(au_v SOUNDS_VOLUME)" == 11 ]] && pass "Shift+wheel up = +10, wheel down = -1: 11" || fail "volume '$(au_v SOUNDS_VOLUME)' (want 11)"
    rm -f "$AU_DUMPF.settings"; middle_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "middle"; au_after
    [[ "$(au_v SOUNDS_VOLUME)" == 10 ]] && pass "a middle-click: its factory default (10)" || fail "volume '$(au_v SOUNDS_VOLUME)' after a middle-click (want 10)"
    # -- the right end = 100: the slider as wide as at 0 --
    au_click $(( BX + BW - 1 )) $(( BY + BH / 2 )); au_box SOUNDS_VOLUME
    screenshot "audio-settings-volume-100"
    [[ "$(au_v SOUNDS_VOLUME)" == 100 && "$BW" == "$W0" ]] && pass "at 100 the slider is as wide as at 0 ($BW px): the number beside it has a fixed width" || fail "volume '$(au_v SOUNDS_VOLUME)', slider width $BW at it vs $W0 at 0"
else fail "no SOUNDS_VOLUME box"; fi

# -- the dropdown: open it, the first row (IN SEASON) --
if au_box SEASONAL_EMOJI; then
    au_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    screenshot "audio-settings-emoji-list"
    au_click $(( BX + BW / 2 )) $(( BY + BH + BH / 2 + 1 ))
    [[ "$(au_v SEASONAL_EMOJI)" == 0 ]] && pass "HOLIDAY EMOJI: IN SEASON from the list (0)" || fail "emoji '$(au_v SEASONAL_EMOJI)' (want 0)"
else fail "no SEASONAL_EMOJI box"; fi

# -- "..." (right of the path field) opens DRAW's file dialog over Settings; Esc there
#    cancels it: Settings stays, the path as it was --
if au_box MIDI_SF2_FILE; then
    click $(( BX + BW + 12 )) $(( BY + BH / 2 )); wait_for 1.5 "the file dialog"
    screenshot "audio-settings-sf2-browse"
    key Escape; wait_for 1.0 "the file dialog cancelled"
    rm -f "$AU_DUMPF.settings"; hover $(( BX + 3 )) $(( BY + 3 )); wait_for 0.5 "redraw"; au_read
    [[ "$(au_dlg)" == "DLG 1"* && "$AU_TAB" == 4 ]] && pass "... then Esc in the file dialog: back on the AUDIO tab" || fail "after the file dialog: [$(au_dlg)] tab '$AU_TAB'"
    [[ "$(au_v MIDI_SF2_FILE)" == $SF2 ]] && pass "... the soundfont path as it was" || fail "soundfont '$(au_v MIDI_SF2_FILE)' after a cancelled browse"
    assert_no_crash
else fail "no MIDI_SF2_FILE box"; fi

# -- CLEAR: no soundfont, and the button goes --
if au_box SF2_CLEAR; then
    au_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ -z "$(au_v MIDI_SF2_FILE)" ]] && pass "CLEAR: no soundfont" || fail "soundfont '$(au_v MIDI_SF2_FILE)' after CLEAR"
    au_box SF2_CLEAR && fail "CLEAR still shows with no soundfont" || pass "CLEAR shows only while there is a soundfont"
else fail "no SF2_CLEAR box"; fi

# -- Esc = CANCEL: every change above dropped --
key Escape; wait_for 1.0 "cancel"
[[ "$(au_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(au_dlg)]" || pass "Esc: Settings closed (CANCEL)"
rm -f "$AU_DUMPF.settings"
au_cmd "audio settings"
au_read
V="$(au_v SOUNDS_ENABLED) $(au_v SOUNDS_VOLUME) $(au_v SEASONAL_EMOJI) $(au_v MIDI_SF2_FILE)"
[[ "$V" == "0 35 2 $SF2" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: [$V]"

# -- a change, then Enter = OK: saved --
if au_box SOUNDS_ENABLED; then
    au_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(au_v SOUNDS_ENABLED)" == -1 ]] && pass "ticked again in the copy" || fail "sounds enabled '$(au_v SOUNDS_ENABLED)' (want -1)"
else fail "no SOUNDS_ENABLED box (2nd time)"; fi
key Return; wait_for 1.5 "OK"
[[ "$(au_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(au_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
rm -f "$AU_DUMPF.settings"
au_cmd "audio settings"
au_read
V="$(au_v SOUNDS_ENABLED) $(au_v SOUNDS_VOLUME) $(au_v MIDI_SF2_FILE)"
[[ "$V" == "-1 35 $SF2" ]] && pass "opened again: SOUNDS_ENABLED saved (-1), the rest as it was" || fail "after OK: [$V]"
key Escape; wait_for 0.8 "closed"
assert_no_crash

#!/bin/bash
# =============================================================================
# system-rules.sh — QA test: a document's SYSTEM (CORE/SYSRULES-DOC, PLANS/SYSTEM-RULES.md
# step 2, Rick 2026-12-13): a SYSTEMS preset with rule keys (SYSTEM= / RULES= / CELL= ...)
# gives the document its system - the [SYSTEM] chip beside the menu bar's last root (click:
# rules on / off), the title's [ZX SPECTRUM] / [ZX SPECTRUM - RULES OFF], the apron in the
# system's border colour - kept in the .draw ("drSy"); NEW IMAGE shows the rules in words
# and FOLLOW THE RULES.
#   1. --new zx: ZX SPECTRUM, rules on, the chip shown, the apron = border pen 7 (white),
#      the title says [ZX SPECTRUM]
#   2. a click on the chip: rules off (the title says RULES OFF), a click again: on
#   3. --new zx --new-set RULES=0: the rules start off
#   4. --export a .draw, open it: the system and its rules (off) come back
#   5. --new vga: a system with no color rules - its name in the title, the cfg's apron
#   6. NEW IMAGE, SYSTEMS, ZX SPECTRUM: FOLLOW THE RULES (ticked) and the rules in words
#      under CANVAS; untick it, OK: the document's rules start off
# Dumps: SYSD active on chipX chipW short borderPen apronRGB name (CORE/SYSRULES-DOC);
#        <dump>.newimg NEWIMGS rulesOn |name|keys; NEWIMGC (GUI/NEW-IMAGE).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== System rules: the document's system ==="

SR_DIR="/tmp/draw-qa-sysrules-$$"
mkdir -p "$SR_DIR"

sr_read() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle
    read -r _ Y_ACT Y_ON Y_CX Y_CW Y_SHORT Y_BORDER Y_APRON Y_NAME <<< "$(grep -m1 '^SYSD ' "$DK_DUMP")"
    Y_TITLE=$(driver_window_title "$DRAW_WID" 2>/dev/null); }
sr_s() { echo "active $Y_ACT on $Y_ON chip $Y_CX+$Y_CW short $Y_SHORT border $Y_BORDER apron $Y_APRON name $Y_NAME title [$Y_TITLE]"; }
sr_chip() { click $(( Y_CX + Y_CW / 2 )) 6; wait_for 0.8 "${1:-the chip}"; dk_park; sr_read; }
sr_launch() { draw_quit; draw_settle; rm -f "$DK_DUMP"; DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""
    local n=0; while [[ ! -f "$DK_DUMP" && $n -lt 25 ]]; do sleep 0.2; n=$((n + 1)); done
    wait_for 1.0 "up"; assert_no_crash; sr_read; }

# -- 1. --new zx -----------------------------------------------------------------
sr_launch --new zx
if [[ -z "$Y_ACT" ]]; then
    fail "no SYSD line in the dump"
else
    [[ "$Y_ACT $Y_ON $Y_NAME" == "1 1 ZX_SPECTRUM" && "${Y_CW:-0}" -gt 0 ]] && pass "--new zx: ZX SPECTRUM, rules on, the chip at $Y_CX (w $Y_CW)" || fail "--new zx: $(sr_s)"
    [[ "$Y_BORDER" == 7 && "$Y_APRON" == CFCFCF ]] && pass "the apron is the border colour (pen 7, #$Y_APRON)" || fail "apron: $(sr_s)"
    [[ "$Y_TITLE" == *"[ZX SPECTRUM]"* ]] && pass "the title: [ZX SPECTRUM]" || fail "title: [$Y_TITLE]"
    screenshot "system-rules-zx-on"

    # -- 2. the chip ----------------------------------------------------------------
    sr_chip "rules off"
    [[ "$Y_ACT $Y_ON" == "1 0" && "$Y_TITLE" == *"[ZX SPECTRUM - RULES OFF]"* ]] && pass "a click: rules off, the title says so" || fail "after the click: $(sr_s)"
    screenshot "system-rules-zx-off"
    sr_chip "rules on"
    [[ "$Y_ON" == 1 && "$Y_TITLE" == *"[ZX SPECTRUM]"* ]] && pass "a click again: rules on" || fail "after the second click: $(sr_s)"
fi

# -- 3. RULES=0 on the command line ----------------------------------------------------
sr_launch --new zx --new-set RULES=0
[[ "$Y_ACT $Y_ON $Y_NAME" == "1 0 ZX_SPECTRUM" ]] && pass "--new-set RULES=0: the rules start off" || fail "RULES=0: $(sr_s)"

# -- 4. kept in the .draw --------------------------------------------------------------
draw_quit; draw_settle
# a batch run (DRAW exports and quits): run it, not draw_launch - that waited for a GUI
# window, caught the batch run's brief one at 0,0 on Windows / the Mac and the geometry
# check ended the test (2026-12-16)
mkdir -p "$SR_DIR/home"
( cd "$DRAW_ROOT" && HOME="$SR_DIR/home" XDG_CONFIG_HOME="$SR_DIR/home/.config" APPDATA="$SR_DIR/home/.config" XDG_DATA_HOME="$SR_DIR/home/.local/share" DRAW_DATA_DIR="$SR_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$SR_DIR/home/.cache" LOCALAPPDATA="$SR_DIR/home/.cache" timeout --foreground -k 5 90 "$DRAW_BIN" --new zx --new-set RULES=0 --export "$SR_DIR/zx.draw" \
    </dev/null >"$SR_DIR/cli.txt" 2>&1 )
n=0; while [[ ! -s "$SR_DIR/zx.draw" && $n -lt 40 ]]; do sleep 0.25; n=$((n + 1)); done
if [[ ! -s "$SR_DIR/zx.draw" ]]; then
    fail "--export wrote no .draw"
else
    grep -qa drSy "$SR_DIR/zx.draw" && pass "the .draw has a drSy chunk" || fail "no drSy chunk in the .draw"
    sr_launch "$SR_DIR/zx.draw"
    [[ "$Y_ACT $Y_ON $Y_NAME $Y_BORDER" == "1 0 ZX_SPECTRUM 7" ]] && pass "opened: ZX SPECTRUM, rules off, border pen 7" || fail "opened: $(sr_s)"
fi

# -- 5. no system ------------------------------------------------------------------------
sr_launch --new vga
[[ "$Y_ACT $Y_APRON" == "1 111111" && "$Y_TITLE" == *"[VGA]"* && "$Y_TITLE" != *"RULES OFF"* ]] && pass "--new vga: the VGA by name, no rules, the cfg's apron" || fail "vga: $(sr_s)"

# -- 6. NEW IMAGE: FOLLOW THE RULES ------------------------------------------------------
NI_F="$DK_DUMP.newimg"
ni_xy() { ni_reveal "$1"; local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null); read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 )); }
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.4 "click $1"; }
ni_sys() { read -r _ NS_ON _ <<< "$(grep -m1 '^NEWIMGS ' "$NI_F" 2>/dev/null)"; NS_NAME=$(grep -m1 '^NEWIMGS ' "$NI_F" 2>/dev/null | cut -d'|' -f2); }
rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
for t in 1 2 3 4 5 6 7 8 9 10; do grep -q '^NEWIMG 1 ' "$NI_F" 2>/dev/null && break; wait_for 0.5 "dialog dump"; done
ni_click TAB1
I=$(grep -m1 '^NEWIMGT ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n -x -F "ZX SPECTRUM" | head -1 | cut -d: -f1)
for k in 1 2 3 4 5 6 7 8 9 10 11 12; do grep -q "^NEWIMGC LT${I:-0} " "$NI_F" && break
    a=$(grep -m1 '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $2}'); ni_xy "$a"; scroll_down "$NX" "$NY"; wait_for 0.3 "wheel"; done
ni_click "LT${I:-0}"; ni_sys
[[ "$NS_ON $NS_NAME" == "1 ZX SPECTRUM" ]] && pass "NEW IMAGE: ZX SPECTRUM, FOLLOW THE RULES ticked" || fail "newimg: on '$NS_ON' name '$NS_NAME'"
grep -q '^NEWIMGC RULES ' "$NI_F" && grep -q '^NEWIMGC SYSTXT1 ' "$NI_F" && pass "the checkbox and the rules in words show" || fail "no RULES / SYSTXT1 control in the dialog"
screenshot "system-rules-new-image"
ni_click RULES; ni_sys
[[ "$NS_ON" == 0 ]] && pass "unticked: FOLLOW THE RULES off" || fail "untick: on '$NS_ON'"
ni_click OK; wait_for 1.0 "made"; dk_park; sr_read
[[ "$Y_ACT $Y_ON $Y_NAME" == "1 0 ZX_SPECTRUM" ]] && pass "OK: the ZX SPECTRUM document, rules off" || fail "after OK: $(sr_s)"
assert_no_crash

draw_quit; draw_settle
rm -rf "$SR_DIR"
# (no relaunch: the runner starts every test on a fresh DRAW)

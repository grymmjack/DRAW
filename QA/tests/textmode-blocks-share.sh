#!/bin/bash
# =============================================================================
# textmode-blocks-share.sh — QA test: IMPORT SET... / EXPORT SET... in the
# TEXTMODE panel's BLOCKS section (BLK-4, Rick 2026-12-12: "i would also love a
# way to import and export block set!"). TOOLS/TEXTMODE-BLOCKS TMBK_export_set /
# TMBK_import_set / TMBK_import_file$.
#   1. EXPORT SET... writes the set shown to a .tmbk where the dialog says (the
#      same bytes as the set's own file)
#   2. IMPORT SET... of that file: a name clash becomes "STARTER 2", shown
#   3. a PETSCII set imported on an ANSI layer joins the PETSCII sets, the ANSI
#      set stays shown; a PETSCII layer then shows it
#   4. a file that is not a block set: refused (an alert), nothing written
# The dialogs open in LAST_DIR_KIT (--option); sets go to a scratch data folder.
# Dump: TMBK kind n binW binH |set; TXPC ... code.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_TAB=BLOCK ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== TEXTMODE block sets: import / export ==="

BK_DIR="/tmp/draw-qa-tmbks-$$"
SH="$BK_DIR/share"
DD="$BK_DIR/data/DRAW/TEXTMODE-BLOCKS"
mkdir -p "$BK_DIR/data/DRAW" "$SH"
BK_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$BK_DIR/data"
export DRAW_DATA_DIR="$BK_DIR/data/DRAW"
SH_NATIVE="$SH"
command -v cygpath >/dev/null && { DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR"); SH_NATIVE=$(cygpath -w "$SH"); }
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--option LAST_DIR_KIT=$SH_NATIVE"
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"

source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
bk() { dk_settle; read -r _ BK_KIND BK_N _ _ BK_SET <<< "$(grep -m1 '^TMBK ' "$DK_DUMP")"; BK_SET=${BK_SET#|}; }
import_file() { # NAME (in the share folder)
    txp_click BSETIMP || return 1
    wait_for 1.2 "the IMPORT SET dialog"
    type_text "$1"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "imported $1"
    dk_park; bk
}

dk_begin
# --- an ANSI layer -------------------------------------------------------------------------
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
[[ -n "$l" ]] && { click $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; } || fail "no TEXTMODE toggle on the Text bar"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park; dk_settle
read -r _ _ _ _ _ _ TG_KIND _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
[[ "$TG_KIND" == 1 ]] && pass "an ANSI layer is being edited" || { fail "no ANSI layer (TMG kind '$TG_KIND')"; exit 0; }
bk; N0=$BK_N
[[ "$BK_KIND" == 1 && "$BK_SET" == STARTER ]] && pass "BLOCKS: the ANSI starter set ($N0 blocks)" || fail "TMBK kind '$BK_KIND' set '$BK_SET'"
txc BSETIMP && txc BSETEXP && pass "IMPORT SET... and EXPORT SET... are in the BLOCKS section" || fail "no BSETIMP / BSETEXP chip"

# --- 1. EXPORT SET... -----------------------------------------------------------------------
txp_click BSETEXP
wait_for 1.2 "the EXPORT SET dialog (named after the set)"
key Return Return; wait_for 1.5 "exported"; dk_park
if [[ -f "$SH/STARTER.tmbk" ]]; then
    cmp -s "$SH/STARTER.tmbk" "$DD/ANSI/STARTER.tmbk" && pass "EXPORT SET... wrote STARTER.tmbk, the set's own bytes" || fail "STARTER.tmbk differs from the set's file"
else
    fail "EXPORT SET... wrote nothing in $SH ($(ls "$SH" | tr '\n' ' '))"
fi

# --- 2. IMPORT SET... (a name clash) ----------------------------------------------------------
import_file STARTER.tmbk
[[ "$BK_KIND" == 1 && "$BK_SET" == "STARTER 2" && "$BK_N" == "$N0" ]] && pass "IMPORT SET...: shown as 'STARTER 2' ($BK_N blocks)" || fail "after import: kind '$BK_KIND' set '$BK_SET' n '$BK_N' (want 1 'STARTER 2' $N0)"
[[ -f "$DD/ANSI/STARTER 2.tmbk" ]] && pass "written among the ANSI sets" || fail "no 'ANSI/STARTER 2.tmbk' ($(ls "$DD/ANSI" | tr '\n' ' '))"
screenshot "textmode-blocks-share-imported"

# --- 3. another kind's set ------------------------------------------------------------------
cp "$DRAW_ROOT/ASSETS/PRESETS/TEXTMODE-BLOCKS/PETSCII/STARTER.tmbk" "$SH/PETBITS.tmbk"
import_file PETBITS.tmbk
[[ "$BK_KIND" == 1 && "$BK_SET" == "STARTER 2" ]] && pass "a PETSCII set on an ANSI layer: the ANSI set stays shown" || fail "after the PETSCII import: kind '$BK_KIND' set '$BK_SET'"
[[ -f "$DD/PETSCII/PETBITS.tmbk" ]] && pass "it joined the PETSCII sets" || fail "no PETSCII/PETBITS.tmbk ($(ls "$DD/PETSCII" 2>/dev/null | tr '\n' ' '))"
[[ ! -f "$DD/ANSI/PETBITS.tmbk" ]] && pass "not among the ANSI sets" || fail "PETBITS landed in ANSI"

# --- 4. not a block set ---------------------------------------------------------------------
printf 'hello, not a block set' > "$SH/JUNK.tmbk"
import_file JUNK.tmbk
key Return; wait_for 0.8 "the alert closed"; dk_park; bk
ls "$DD"/*/JUNK* >/dev/null 2>&1 && fail "a junk file was imported" || pass "a file that is not a block set is refused"
[[ "$BK_SET" == "STARTER 2" ]] && pass "the set shown is unchanged" || fail "set shown '$BK_SET' after the junk import"

# --- the PETSCII layer shows the imported set -------------------------------------------------
txp_pick KIND 2
wait_for 0.8 "PETSCII"; bk
[[ "$BK_KIND" == 2 && "$BK_SET" == PETBITS ]] && pass "a PETSCII layer shows PETBITS (imported last for that kind)" || fail "PETSCII layer: kind '$BK_KIND' set '$BK_SET'"
screenshot "textmode-blocks-share-petscii"

assert_no_crash
draw_quit
unset DRAW_EXTRA_ARGS
if [[ "$BK_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$BK_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$BK_DIR"

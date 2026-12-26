#!/bin/bash
# =============================================================================
# effect-edit-copy.sh - QA test: EDIT never opens a file of DRAW's own (GUI/CODE-EFFECT CFX_own_file$,
#   TOOLS/LAYER-FX LFX_edit_file): the INSPECTOR's EDIT on a live effect that came with DRAW writes a copy
#   to the user's folder, the layer uses the copy (one undo step), a second EDIT takes the same copy; a
#   program effect's copy finds the effects kit beside it
# QA-OS: !windows   # the stub editor is a shell script
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== EDIT: a copy of your own ==="
GOT="$VX/edited.txt"
printf '#!/bin/sh\nprintf "%%s\\n" "$1" >> "%s"\n' "$GOT" > "$VX/editor.sh"; chmod +x "$VX/editor.sh"
magick -size 64x48 xc:none -fill '#C86432' -draw 'rectangle 20,10 39,29' "$VX/in.png"
SHIPPED="$(cd "$DRAW_ROOT" && find ASSETS/SHADERS ASSETS/EFFECTS -type f -exec cksum {} + | sort)"
edit() { rm -f "$GOT"; insp_btn EDIT >&2; for t in $(seq 1 20); do [[ -s "$GOT" ]] && break; sleep 0.3; done; head -1 "$GOT" 2>/dev/null; } # -> the file the editor was given
export XDG_DATA_HOME="$VX/data" DRAW_DATA_DIR="$VX/data/DRAW"; mkdir -p "$DRAW_DATA_DIR"
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="$VX/in.png --effect CORONA --effect INVERT --option CODE_EDITOR=$VX/editor.sh"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin; dk_park; dk_settle
[[ "$(insp_fact EFFECT)" == INVERT ]] && pass "a shader is the picked effect" || fail "picked: $(insp_fact EFFECT)"
F="$(edit)"; info "the editor was given: $F"
[[ -f "$F" && "$F" == "$DRAW_DATA_DIR/"* && "$F" == *.frag ]] && pass "EDIT: a copy in the user's folder" || fail "EDIT opened '$F'"
G="$(edit)"; [[ -n "$G" && "$G" == "$F" ]] && pass "EDIT again: the same copy" || fail "EDIT again: '$G'"
printf 'uniform sampler2D uInput;\nvoid main() { gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0); }\n' > "$F"
wait_real 2.5 "saved, read again"; dk_settle; insp_btn COPY; [[ "$(dk_clip_get)" == *"vec4(0.0, 1.0, 0.0, 1.0)"* ]] && pass "the layer runs the copy: saved, it is read again" || fail "the copy's new text is not used"
insp_row '^// 1 CORONA'; F="$(edit)"; info "the editor was given: $F"
[[ -f "$F" && "$F" == "$DRAW_DATA_DIR/"*/CORONA.draw.bas ]] && pass "a program effect: a copy too" || fail "EDIT opened '$F'"
grep -q "INCLUDE:'FX-KIT.BI'" "$F" && ! grep -q "'\.\./FX-KIT" "$F" && [[ -f "$(dirname "$F")/FX-KIT.BI" ]] && pass "with the effects kit beside it" || fail "its kit: $(grep INCLUDE "$F")"
[[ "$(cd "$DRAW_ROOT" && find ASSETS/SHADERS ASSETS/EFFECTS -type f -exec cksum {} + | sort)" == "$SHIPPED" ]] && pass "DRAW's own files are untouched" || fail "a file in ASSETS changed"
screenshot "effect-edit-copy"
assert_no_crash

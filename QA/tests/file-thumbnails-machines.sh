#!/bin/bash
# =============================================================================
# file-thumbnails-machines.sh - QA test: an old machine's files have a small picture too
# (OUTPUT/THUMBS over TOOLS/RETRO-FMT). SAMPLES/SYSTEMS is the same waterfall on every machine.
#   1. DRAW --thumbnail of a screen, a program, a tape, a cartridge, each with colors in it; a file
#      with such a name that is none of theirs has none, and says so
#   2. the BROWSER on the Amstrad CPC folder: the three .scr show, their .pal and .dsk do not;
#      a .rom of something else keeps its icon and does no harm
# Dump: BROWSERS ... count | BROWSERSC ... <thumbnails loaded>
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=1 DOCK_CUSTOM=1 DOCK_LEFT_1=WIDTH:312;browser DOCK_RIGHT_1=AUTO;toolbox|layers BROWSER_DEFAULT_VIEW_MODE=2 BROWSER_DEFAULT_ZOOM_LEVEL=1 BROWSER_DEFAULT_PREVIEW_OPEN=0
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== thumbnails of old machines' files ==="
SY="$DRAW_ROOT/SAMPLES/SYSTEMS"; F="$VX/files"; mkdir -p "$F"
w1() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
cp "$SY/AMSTRAD-CPC/"* "$F/"
head -c 5000 /dev/urandom > "$F/zz-other.rom"
cat > "$VX/doc.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48"><rect x="4" y="4" width="20" height="16" fill="#00ff00"/></svg>
S

# --- 1. the command line -------------------------------------------------------------------
th() { ( cd "$DRAW_ROOT"; mkdir -p "$VX/home/$1"; env -u DISPLAY -u WAYLAND_DISPLAY -u DRAW_HEADLESS HOME="$VX/home/$1" XDG_CONFIG_HOME="$VX/home/$1/.config" APPDATA="$VX/home/$1/.config" XDG_DATA_HOME="$VX/home/$1/.local/share" DRAW_DATA_DIR="$VX/home/$1/.local/share/DRAW" \
    XDG_CACHE_HOME="$VX/home/$1/.cache" LOCALAPPDATA="$VX/home/$1/.cache" timeout --foreground -k 5 40 "$DRAW_BIN" --thumbnail "$2" "$VX/$1.png" --size 128 </dev/null >"$VX/$1.out" 2>&1; echo $? > "$VX/$1.rc" ); }
pids=(); names=()
for d in AMSTRAD-CPC/*MODE0.scr C64/*.koa C64/*.prg ZX-SPECTRUM/*.tap NES/*.nes GAME-BOY/*.gb ATARI-ST/*.pi1 APPLE-IIGS/*.shr; do
    f=$(compgen -G "$SY/$d" | head -1); [[ -n "$f" ]] || { fail "no sample $d"; continue; }
    n="${d%%/*}-${f##*.}"; names+=("$n"); th "$n" "$f" & pids+=($!)
done
th other "$F/zz-other.rom" & pids+=($!)
wait "${pids[@]}"
for n in "${names[@]}"; do
    s=$(identify -format '%w %h' "$VX/$n.png" 2>/dev/null); c=$(vx_colors "$VX/$n.png")
    [[ "$(vx_rc "$n")" == 0 && " $s " == *" 128 "* ]] && (( c >= 4 )) && pass "$n: ${s/ /x}, $c colors" || fail "$n: exit $(vx_rc "$n"), '$s', $c colors: $(vx_said "$n")"
done
w1 "$(vx_rc other)" "1" "a .rom of something else: no picture"

# --- 2. the BROWSER ------------------------------------------------------------------------
DRAW_TEST_OPTIONS+=" --option BROWSER_DEFAULT_FOLDER=$F"
vx_relaunch "$VX/doc.svg"
loaded() { grep -m1 '^BROWSERSC ' "$VX_DUMP" | awk '{print $7}'; }
for t in 1 2 3 4 5 6 7 8; do [[ "$(loaded)" == 3 ]] && break; wait_real 0.5 "thumbnails"; vx_settle; done
wait_real 0.5 "no more of them"; vx_settle
w1 "$(loaded)" "3" "the three screens have a picture, the rest their icon"
screenshot "file-thumbnails-machines"
assert_no_crash
vx_done

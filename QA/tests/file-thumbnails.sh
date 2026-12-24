#!/bin/bash
# =============================================================================
# file-thumbnails.sh - QA test: small pictures of files (OUTPUT/THUMBS, PLANS/VECTOR-LAYERS.md)
#   1. DRAW --thumbnail IN OUT.png --size N, with no display: .svg (a small one drawn bigger),
#      .rip, .pdf / .eps saved by DRAW (their own small picture - no other program found), an .eps
#      from elsewhere (Ghostscript, when there is one), text art (its first screen), .lbm, .png;
#      a file that is written again gets a new one; errors have an exit code and a line; the
#      user's config is not written
#   2. the Image Browser: every one of them has its thumbnail, slow ones are kept on disk, and the
#      vector layer that is open keeps its objects and selection
# Dump: BROWSERS ... count | BROWSERSC ... <thumbnails loaded> | VEC / VECO
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=1 DOCK_CUSTOM=1 DOCK_LEFT_1=WIDTH:312;browser DOCK_RIGHT_1=AUTO;toolbox|layers BROWSER_DEFAULT_VIEW_MODE=2 BROWSER_DEFAULT_ZOOM_LEVEL=1 BROWSER_DEFAULT_PREVIEW_OPEN=0
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== file thumbnails ==="
F="$VX/files"; mkdir -p "$F" "$VX/bin"
cat > "$F/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="24" height="12" fill="#ff0000"/><rect y="12" width="24" height="12" fill="#0000ff"/></svg>
S
cat > "$VX/doc.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48"><rect x="4" y="4" width="20" height="16" fill="#00ff00"/><circle cx="44" cy="30" r="9" fill="#ff8800"/></svg>
S
printf '%%!PS-Adobe-3.0 EPSF-3.0\n%%%%BoundingBox: 0 0 100 50\n1 0 0 setrgbcolor 0 0 50 50 rectfill 0 0 1 setrgbcolor 50 0 50 50 rectfill showpage\n' > "$VX/x.eps"
{ printf '\033[44m%80s\033[0m\r\n' ' '; for i in $(seq 60); do printf 'line %s\r\n' "$i"; done; } > "$F/t.ans"
cp "$DRAW_ROOT/SAMPLES/COLOR CYCLING/snake.lbm" "$F/"
# DRAW's own .pdf .eps .rip .png of the document
vx_run make "$VX/doc.svg" --export "$F/d.pdf" --export "$F/d.eps" --export "$F/d.rip" --export "$F/d.png"
[[ -s "$F/d.pdf" && -s "$F/d.eps" && -s "$F/d.rip" && -s "$F/d.png" ]] && pass "the files to show are there" || fail "export: $(vx_said make)"

# --- 1. the command line: no display, and a PATH with no program that draws PDF -----------
th() { local t=$1 h=$2; shift 2; ( cd "$DRAW_ROOT"; mkdir -p "$VX/home/$h"; env -u DISPLAY -u WAYLAND_DISPLAY -u DRAW_HEADLESS HOME="$VX/home/$h" XDG_CONFIG_HOME="$VX/home/$h/.config" APPDATA="$VX/home/$h/.config" XDG_DATA_HOME="$VX/home/$h/.local/share" DRAW_DATA_DIR="$VX/home/$h/.local/share/DRAW" \
    XDG_CACHE_HOME="$VX/home/$h/.cache" LOCALAPPDATA="$VX/home/$h/.cache" PATH="${TH_PATH:-$PATH}" timeout --foreground -k 5 40 "$DRAW_BIN" --thumbnail "$@" </dev/null >"$VX/$t.out" 2>&1; echo $? > "$VX/$t.rc" ); }
for n in sh env cat mkdir uname mv timeout; do ln -sf "$(command -v $n)" "$VX/bin/$n"; done
NOTOOLS="$VX/bin"; command -v cygpath >/dev/null 2>&1 && NOTOOLS=/usr/bin # [Windows] Git Bash's programs need their own folder's DLLs; nothing in it draws PDF
pids=()
for f in a.svg d.pdf d.eps d.rip t.ans snake.lbm d.png; do TH_PATH="$NOTOOLS" th "${f/./_}" cli "$F/$f" "$VX/$f.png" --size 96 & pids+=($!); done
wait "${pids[@]}"
sz() { identify -format '%wx%h' "$1" 2>/dev/null; }
w1() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
w1 "$(vx_rc a_svg) $(sz "$VX/a.svg.png")" "0 96x96" "a 24 x 24 .svg, 96 big"
w1 "$(vx_px "$VX/a.svg.png" 40,20 40,70)" "FF0000FF 0000FFFF" "its colours"
w1 "$(vx_rc d_pdf) $(sz "$VX/d.pdf.png")" "0 96x72" "DRAW's .pdf"
w1 "$(vx_px "$VX/d.pdf.png" 15,15 66,45)" "00FF00FF FF8800FF" "the small picture in it"
w1 "$(vx_px "$VX/d.eps.png" 15,15 66,45)" "00FF00FF FF8800FF" "DRAW's .eps has one too"
w1 "$(vx_rc d_rip) $(sz "$VX/d.rip.png")" "0 96x52" "a .rip: the terminal's 640 x 350"
(( $(vx_colors "$VX/d.rip.png") > 2 )) && pass "with something on it" || fail "the .rip's thumbnail is empty"
h=$(sz "$VX/t.ans.png"); h=${h#*x}; [[ "$h" =~ ^[0-9]+$ ]] && (( h > 20 && h < 70 )) && pass "text art: its first screen (96 x $h), not all 61 lines" || fail "t.ans: '$(sz "$VX/t.ans.png")' $(vx_said t_ans)"
w1 "$(vx_rc snake_lbm) $(( $(vx_colors "$VX/snake.lbm.png") > 5 ))" "0 1" "a DeluxePaint .lbm"
w1 "$(vx_px "$VX/d.png.png" 15,15 66,45)" "00FF00FF FF8800FF" "a small .png, sharp"
[[ -e "$VX/home/cli/.config/DRAW/DRAW.cfg" ]] && fail "--thumbnail wrote a config" || pass "no config written"
# written again: a new one; the mistakes; an .eps from elsewhere
sed -i 's/ff0000/ffff00/' "$F/a.svg"
pids=()
th again cli "$F/a.svg" "$VX/a2.png" --size 96 & pids+=($!)
th none cli "$F/nope.svg" "$VX/n.png" & pids+=($!)
th notpng cli "$F/a.svg" "$VX/n.gif" & pids+=($!)
TH_PATH="$NOTOOLS" th notool cli "$VX/x.eps" "$VX/n2.png" & pids+=($!)
( cd "$F" && th rel cli a.svg "$VX/rel.png" ) & pids+=($!)
wait "${pids[@]}"
w1 "$(vx_px "$VX/a2.png" 40,20)" "FFFF00FF" "the file written again: a new thumbnail"
w1 "$(vx_rc none) $(vx_rc notpng) $(vx_rc notool)" "1 2 1" "exit codes: no such file, not a .png, nothing here draws it"
[[ "$(vx_said none)" == *"no such file"* ]] && pass "and it says so" || fail "none: '$(vx_said none)'"
if command -v gs >/dev/null; then
    th gs cli "$VX/x.eps" "$VX/x.png" --size 96
    w1 "$(sz "$VX/x.png") $(vx_px "$VX/x.png" 20,20 70,20)" "96x48 FF0000FF 0000FFFF" "an .eps from elsewhere, by Ghostscript"
    cp "$VX/x.eps" "$F/"
fi

# --- 2. the Image Browser over an open vector layer ----------------------------------------
mkdir "$F/0more"; cp "$F/a.svg" "$F/d.rip" "$F/snake.lbm" "$F/0more/"
{ echo '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400">'; for i in $(seq 0 399); do echo "<circle cx=\"$(( i % 20 * 20 + 10 ))\" cy=\"$(( i / 20 * 20 + 10 ))\" r=\"9\" fill=\"#0000ff\" stroke=\"#ff0000\"/>"; done; echo '</svg>'; } > "$F/big.svg"
touch "$VX/start"
DRAW_TEST_OPTIONS+=" --option BROWSER_DEFAULT_FOLDER=$F"
vx_relaunch "$VX/doc.svg"
vn_helpers
N=6 # (all but the .pdf and .eps: DRAW does not open those, ALL FILES shows them)
loaded() { grep -m1 '^BROWSERSC ' "$VX_DUMP" | awk '{print $7}'; }
for t in 1 2 3 4 5 6 7 8; do [[ "$(loaded)" == "$N" ]] && break; wait_real 0.7 "thumbnails"; vx_settle; done
w1 "$(loaded)" "$N" "every file has its thumbnail"
screenshot "file-thumbnails"
C="$(cd "$DRAW_ROOT"; "$DRAW_BIN" --dir-cache 2>/dev/null | tail -1)"
(( $(find "$C/thumbs" -name '*.png' -newer "$VX/start" | wc -l) >= 1 )) && pass "a slow one is kept in $C/thumbs" || fail "nothing new in $C/thumbs"
k v; c 10 10
B="$(vx_vec) | $(vx_obj 1) | $(vx_obj 2)"
w1 "$(vx_objs)" "2" "the vector layer's objects"
# into a folder of more of them while an object is selected
bs()  { read -r _ BS_VIS BS_SEL BS_LAST BS_ROWH BS_TOP BS_SCROLL BS_N BS_VIEW _ <<< "$(grep -m1 '^BROWSERS ' "$VX_DUMP")"; }
read -r _ _ WX WY WW WH _ <<< "$(grep -m1 '^WIN browser ' "$VX_DUMP")"; read -r _ _ LX _ _ _ _ DW _ <<< "$(grep -m1 '^BROWSERL' "$VX_DUMP")"
read -r _ _ _ _ CELLW CELLH _ <<< "$(grep -m1 '^BROWSERSC ' "$VX_DUMP")"; bs
double_click $(( WX + (LX + CELLW / 2) * WW / DW )) $(( WY + (BS_TOP + CELLH / 2 - BS_SCROLL) * WW / DW )); wait_for 1.0 "into the folder"
for t in 1 2 3 4 5 6 7 8; do [[ "$(loaded)" == 3 ]] && break; wait_real 0.5 "thumbnails"; vx_settle; done
w1 "$(loaded)" "3" "the folder in it: a .svg, a .rip, a .lbm"
A="$(vx_vec) | $(vx_obj 1) | $(vx_obj 2)"
w1 "$A" "$B" "reading files leaves the open vector layer as it was"
m 10 10 20 14
[[ "$(vx_obj 1)" != "$(cut -d'|' -f2 <<< "$B" | xargs)" && "$(vx_objs)" == 2 ]] && pass "and its object still moves" || fail "after the thumbnails: $(vx_obj 1)"
assert_no_crash
vx_done

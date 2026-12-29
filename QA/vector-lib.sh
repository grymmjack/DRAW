#!/bin/bash
# =============================================================================
# vector-lib.sh - helpers for the vector-layer QA tests (source after dock-lib.sh)
#   vx_run NAME args...  one DRAW run of its own (its own HOME); vx_rc / vx_said NAME
#   vx_px PNG x,y ...    the pixels as RRGGBBAA, one line
#   vx_count PNG RRGGBBAA  how many pixels have exactly that colour
#   vx_cmd "words"       run a command from the command palette
#   vx_settle            two hovers, so the dump is of now
#   vx_vec / vx_obj N    the VEC line / the Nth VECO line of the dump (fields after the word)
#   vx_xy X Y            canvas pixel -> viewport point (its centre)
# =============================================================================
VX_DUMP="$DRAW_ROOT/QA/.dock-dump.txt"
VX="$(mktemp -d /tmp/draw-qa-vec-XXXXXX)"
VX_NEW=(--new vga --new-set WIDTH=64 --new-set HEIGHT=48)
cat > "$VX/px.py" <<'PY'
import sys, zlib, struct
def png(p):  # RGBA rows of an 8-bit RGB / RGBA PNG (what DRAW writes)
    b = open(p, "rb").read(); i = 8; w = h = ct = 0; dat = b""
    while i < len(b):
        n, t = struct.unpack(">I4s", b[i:i + 8]); c = b[i + 8:i + 8 + n]; i += 12 + n
        if t == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", c[:10])
        elif t == b"IDAT": dat += c
    bpp = 4 if ct == 6 else 3; raw = zlib.decompress(dat); s = w * bpp; out = []; prev = bytearray(s); o = 0
    for y in range(h):
        f = raw[o]; cur = bytearray(raw[o + 1:o + 1 + s]); o += 1 + s
        for x in range(s):
            a = cur[x - bpp] if x >= bpp else 0; up = prev[x]; ul = prev[x - bpp] if x >= bpp else 0
            if f == 1: cur[x] = (cur[x] + a) & 255
            elif f == 2: cur[x] = (cur[x] + up) & 255
            elif f == 3: cur[x] = (cur[x] + (a + up) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(up - ul), abs(a - ul), abs(a + up - 2 * ul)
                cur[x] = (cur[x] + (a if pa <= pb and pa <= pc else up if pb <= pc else ul)) & 255
        out.append([tuple(cur[x * bpp:x * bpp + bpp]) + (() if bpp == 4 else (255,)) for x in range(w)]); prev = cur
    return out
h8 = lambda v: "%02X%02X%02X%02X" % v
img = png(sys.argv[2])
if sys.argv[1] == "px": print(*[h8(img[int(a.split(",")[1])][int(a.split(",")[0])]) for a in sys.argv[3:]])
elif sys.argv[1] == "count": print(sum(1 for r in img for v in r if h8(v) == sys.argv[3]))
elif sys.argv[1] == "box":   # the box of the pixels with that colour
    q = [(x, y) for y, r in enumerate(img) for x, v in enumerate(r) if h8(v) == sys.argv[3]]
    print(*( (min(a[0] for a in q), min(a[1] for a in q), max(a[0] for a in q), max(a[1] for a in q)) if q else ("none",) ))
elif sys.argv[1] == "colors": print(len({v for r in img for v in r}))
PY
vx_px() { python3 "$VX/px.py" px "$@" 2>&1 | tail -1; }
vx_count() { python3 "$VX/px.py" count "$@" 2>&1 | tail -1; }
vx_box() { python3 "$VX/px.py" box "$@" 2>&1 | tail -1; }
vx_colors() { python3 "$VX/px.py" colors "$@" 2>&1 | tail -1; }
vx_run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$VX/home/$t"; HOME="$VX/home/$t" XDG_CONFIG_HOME="$VX/home/$t/.config" APPDATA="$VX/home/$t/.config" XDG_DATA_HOME="$VX/home/$t/.local/share" DRAW_DATA_DIR="$VX/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$VX/home/$t/.cache" LOCALAPPDATA="$VX/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$VX/$t.out" 2>&1; echo $? > "$VX/$t.rc" )
    # [macOS] that DRAW took the front: the open one gets it back now, or the next key is lost (marquee-keeps-paint-in)
    if [[ "$(uname)" == Darwin && -n "$DRAW_WID" ]]; then driver_window_activate "$DRAW_WID"; sleep 0.4; fi; }
vx_rc() { cat "$VX/$1.rc" 2>/dev/null; }
vx_said() { grep -v '^$' "$VX/$1.out" | tail -1 | sed 's/\x1b\[[0-9;]*m//g'; }
vx_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
vx_ask_open() { # until a small box (GUI/BOX-WINDOW) is open, 6 s at most: a key sent before it
    # goes to the picture - Ctrl+A chose every point there (vector-corners, 5 of 17 runs)
    local i; for i in $(seq 1 60); do [[ "$(head -1 "$VX_DUMP.box" 2>/dev/null)" == "BOX 1 "* ]] && { wait_real 0.15 "its box"; return 0; }; sleep 0.1; done
    info "no box opened"
}
vx_cmd() { # never type unless the palette is open: the query would go in as hotkeys
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$VX_DUMP" 2>/dev/null && { ok=1; break; }
        vx_settle; grep -q '^POPUP cmdpalette' "$VX_DUMP" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
vx_vec() { grep -m1 '^VEC ' "$VX_DUMP" 2>/dev/null | cut -d' ' -f2-; }
vx_obj() { grep -m1 "^VECO $1 " "$VX_DUMP" 2>/dev/null | cut -d' ' -f3-; }
vx_objs() { grep -c '^VECO ' "$VX_DUMP" 2>/dev/null; }
vx_xy() { local cw ch cx cy w h; read -r _ cw ch _ <<< "$(grep -m1 '^CANVAS ' "$VX_DUMP")"; read -r _ cx cy w h _ <<< "$(grep -m1 '^CANVR ' "$VX_DUMP")"
    awk -v x="$1" -v y="$2" -v cw="$cw" -v cx="$cx" -v cy="$cy" -v w="$w" -v ch="$ch" -v h="$h" 'BEGIN{z = w / cw; v = h / ch; printf "%d %d\n", cx + (x + .5) * z, cy + (y + .5) * v}'; }
vx_relaunch() { # FILE [ARGS]: DRAW again with FILE open
    draw_quit; draw_settle; rm -f "$VX_DUMP"
    DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; }
vn_helpers() {
# --- Direct Select (vector-direct.sh, vector-nodes.sh) ---
# vn_at X Y: canvas place (0 = a pixel's edge) -> AX AY; c / sc / m / k click, shift+click, drag, key
vn_at() { local cw ch cx cy w h; read -r _ cw ch _ <<< "$(grep -m1 '^CANVAS ' "$VX_DUMP")"; read -r _ cx cy w h _ <<< "$(grep -m1 '^CANVR ' "$VX_DUMP")"
    read -r AX AY <<< "$(awk -v x="$1" -v y="$2" -v cw="$cw" -v cx="$cx" -v cy="$cy" -v w="$w" -v ch="$ch" -v h="$h" 'BEGIN{z = w / cw; v = h / ch; printf "%d %d\n", cx + x * z, cy + y * v}')"; }
c() { vn_at $1 $2; click $AX $AY; wait_for 0.6 "clicked"; vx_settle; }
sc() { vn_at $1 $2; shift_click $AX $AY; wait_for 0.6 "shift+clicked"; vx_settle; }
m() { local a b; vn_at $1 $2; a=$AX; b=$AY; vn_at $3 $4; drag $a $b $AX $AY; wait_for 0.6 "dragged"; vx_settle; }
nodes() { grep "^VECN $1 " "$VX_DUMP" | awk '{printf "%s%s,%s", (n++ ? " " : ""), $8, $9}'; }   # the nodes' places
nsel() { grep "^VECN " "$VX_DUMP" | awk '$7 == 1 {printf "%s%s.%s", (n++ ? " " : ""), $2, $3}'; } # object.node of the selected
types() { grep "^VECN $1 " "$VX_DUMP" | awk '{printf "%s", $6}'; }
hs() { grep -c "^VECNH " "$VX_DUMP"; }
w() { [[ "$1" == "$2" ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2' ($(grep -m1 '^VECD ' "$VX_DUMP"))"; screenshot "vector-node-fail"; }; }
k() { park_mouse; key "$1"; wait_for 0.6 "$1"; vx_settle; }
undo() { k ctrl+z; }
altdrag() { # Alt goes down in the drag: under Xvfb a press with it held never arrives
    mouse_down $1 $2; sleep 0.1; hover $(( ($1 + $3) / 2 )) $(( ($2 + $4) / 2 )); raw_key down alt; sleep 0.2; hover $3 $4; sleep 0.1; mouse_up; sleep 0.1; raw_key up alt; wait_for 0.6 "alt drag"; vx_settle; }
at() { vn_at "$@"; }
}
vt_helpers() {
# --- Edit > Transform (transform-angle-snap.sh, transform-no-undo.sh) ---
q() { grep -m1 '^XFQ ' "$VX_DUMP" | cut -d' ' -f4-; }     # TL TR BR BL
on() { grep -m1 '^XFQ ' "$VX_DUMP" | cut -d' ' -f2; }
qw() { local a b i ok=1; read -ra a <<< "$(q)"; read -ra b <<< "$1"  # within a pixel: a screen pixel is less than one of the canvas
    for i in 0 1 2 3 4 5 6 7; do (( ${a[i]:-9999} - b[i] > 1 || b[i] - ${a[i]:-9999} > 1 )) && ok=0; done
    (( ok )) && pass "$2: ${a[*]}" || { fail "$2: '${a[*]}', wanted '$1'"; screenshot "transform-angle-fail"; }; }
kdrag() { # X1 Y1 X2 Y2 KEYS...: the keys go down in the drag
    local a b x; vn_at $1 $2; a=$AX; b=$AY; vn_at $3 $4; mouse_down $a $b; sleep 0.1; hover $(( (a + AX) / 2 )) $(( (b + AY) / 2 ))
    for x in "${@:5}"; do raw_key down $x; done; sleep 0.2; hover $AX $AY; sleep 0.2; [[ -n "${SHOT:-}" ]] && screenshot "$SHOT"; mouse_up; sleep 0.1
    for x in "${@:5}"; do raw_key up $x; done; wait_for 0.5 "dragged"; vx_settle; }
start() { vx_cmd "transform $1"; vx_settle; [[ "$(on)" == -1 ]] || fail "transform $1 is not up"; }
esc() { park_mouse; key Escape; wait_for 0.5 "cancelled"; vx_settle; w "$(on)" 0 "Esc: it is gone"; }
}
vx_done() { rm -rf "$VX"; }

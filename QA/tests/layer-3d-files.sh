#!/bin/bash
# =============================================================================
# layer-3d-files.sh - QA test: models in and pictures out of a 3D layer (TOOLS/LAYER-3D, native/r3d.h):
#   .obj with its .mtl and picture, .glb, a .draw that has them, a layer as a board, the pixel settings,
#   frames with keys, a sheet of its sides; files that are no model
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== 3D files ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
same() { [[ "$(compare -metric AE "$1" "$2" null: 2>&1 | cut -d' ' -f1)" == 0 ]]; }
python3 - "$VX" <<'PY'
import sys, struct, json, zlib
d = sys.argv[1]
def png(w, h, f):
    raw = b''.join(b'\0' + b''.join(bytes(f(x, y)) for x in range(w)) for y in range(h))
    c = lambda t, b: struct.pack('>I', len(b)) + t + b + struct.pack('>I', zlib.crc32(t + b))
    return b'\x89PNG\r\n\x1a\n' + c(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + c(b'IDAT', zlib.compress(raw)) + c(b'IEND', b'')
open(d + '/t.png', 'wb').write(png(2, 2, lambda x, y: [(255, 0, 0), (0, 255, 0), (0, 0, 255), (255, 255, 0)][y * 2 + x]))
open(d + '/q.mtl', 'w').write('newmtl m\nKd 1 1 1\nmap_Kd t.png\n')
open(d + '/q.obj', 'w').write('mtllib q.mtl\nv -1 0 0\nv 1 0 0\nv 1 2 0\nv -1 2 0\nvt 0 0\nvt 1 0\nvt 1 1\nvt 0 1\nusemtl m\nf 1/1 2/2 3/3 4/4\n')
b = struct.pack('<9f', -1, 0, 0, 1, 0, 0, 0, 2, 0) + struct.pack('<3H', 0, 1, 2) + b'\0\0'
j = json.dumps({"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0}], "materials": [{"pbrMetallicRoughness": {"baseColorFactor": [0, 1, 0, 1]}}],
    "meshes": [{"primitives": [{"attributes": {"POSITION": 0}, "indices": 1, "material": 0}]}], "buffers": [{"byteLength": len(b)}],
    "bufferViews": [{"buffer": 0, "byteOffset": 0, "byteLength": 36}, {"buffer": 0, "byteOffset": 36, "byteLength": 6}],
    "accessors": [{"bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3", "min": [-1, 0, 0], "max": [1, 2, 0]}, {"bufferView": 1, "componentType": 5123, "count": 3, "type": "SCALAR"}]}).encode()
j += b' ' * (-len(j) % 4)
open(d + '/tri.glb', 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(b)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(b), 0x004E4942) + b)
open(d + '/no.obj', 'w').write('nothing here\n')
PY
DOC=(--new vga --new-set WIDTH=64 --new-set HEIGHT=64); F=(--3d-set VIEW=front --3d-set VIEW=fit)
vx_run q "${DOC[@]}" --model "$VX/q.obj" --3d-set SHADE=0 "${F[@]}" --export "$VX/q.png" --export "$VX/q.draw" & 
vx_run g "${DOC[@]}" --model "$VX/tri.glb" --3d-set SHADE=0 "${F[@]}" --export "$VX/g.png" & wait
is "$(vx_rc q) $(vx_rc g)" "0 0" "an .obj, a .glb"
is "$(vx_px "$VX/q.png" 26,26 38,26 26,38 38,38)" "FF0000FF 00FF00FF 0000FFFF FFFF00FF" "the .obj with its picture, the right way up"
is "$(vx_px "$VX/g.png" 32,36)" 00FF00FF "the .glb in its color"
mv "$VX/q.obj" "$VX/gone.obj"; mv "$VX/t.png" "$VX/gone.png"
vx_run r "$VX/q.draw" --3d-set BANDS=0 --export "$VX/r.png" & vx_run r0 "$VX/q.draw" --export "$VX/r0.png" & wait
same "$VX/q.png" "$VX/r0.png" && pass "the .draw shows it" || fail "the .draw looks different"
same "$VX/q.png" "$VX/r.png" && pass "and has the model: drawn again without its files" || fail "drawn again it looks different"
mv "$VX/gone.obj" "$VX/q.obj"; mv "$VX/gone.png" "$VX/t.png"
vx_run o "$VX/q.obj" --export "$VX/o.png" & vx_run n "${DOC[@]}" --model "$VX/no.obj" --export "$VX/n.png" & wait
is "$(vx_rc o) $(identify -format '%wx%h' "$VX/o.png")" "0 320x200" "opened by itself: a document"; [[ "$(vx_rc n)" != 0 ]] && pass "no model in it: $(grep -m1 -o 'there is no model.*' "$VX/n.out")" || fail "a file with no model went in"
info "--- pixels ---"
C=(--model new --3d-set ADD=cube --3d-set "COLOR=#FF8040" --3d-set VIEW=fit)
vx_run p1 "${DOC[@]}" "${C[@]}" --export "$VX/p1.png" & vx_run p2 "${DOC[@]}" "${C[@]}" --3d-set PALETTE=1 --3d-set DITHER=50 --3d-set RES=2 --export "$VX/p2.png" & wait
vx_run p3 "${DOC[@]}" "${C[@]}" --3d-set OUTLINE=1 --3d-set "OUTCOLOR=#00FF00" --export "$VX/p3.png" & vx_run bd "${DOC[@]}" --model new --3d-set ADD=plane --3d-set BOARD=1 --3d-set KEYX=1 --export "$VX/bd.png" & wait
(( $(vx_count "$VX/p3.png" 00FF00FF) > 40 )) && pass "an outline" || fail "no outline"
python3 - "$VX" > "$VX/chk" <<'PY'
import sys; sys.argv = [sys.argv[0], "x", sys.argv[1] + "/p2.png"] + [sys.argv[1]]
src = open(sys.argv[3] + "/px.py").read().split('if sys.argv[1] == "px"')[0]; exec(src)
print("blocks" if all(img[y][x] == img[y & ~1][x & ~1] for y in range(64) for x in range(64)) else "not blocks")
PY
is "$(cat "$VX/chk")" blocks "pixels 2 x 2"
[[ "$(vx_rc bd)" != 0 ]] && pass "an unknown setting is said: $(grep -m1 -o 'KEYX.*' "$VX/bd.out" | sed 's/\x1b\[[0-9;]*m//g')" || fail "KEYX=1 went by"
info "--- sides ---"
vx_run s "${DOC[@]}" "${C[@]}" --3d-set SIDES=4 --3d-set "SHEET=$VX/s.png" --3d-set SIDES=8 --3d-set "SHEET=$VX/s8.png" --export "$VX/s0.png"
is "$(identify -format '%wx%h ' "$VX/s.png" "$VX/s8.png")" "256x64 256x128 " "4 sides, 8 sides"
convert "$VX/s8.png" -crop 64x64+0+0 +repage "$VX/c0.png"; same "$VX/c0.png" "$VX/s0.png" && pass "the first is the view" || fail "the first side is not the view"
vx_done

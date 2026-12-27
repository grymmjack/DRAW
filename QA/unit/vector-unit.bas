' =============================================================================
' QA/unit/vector-unit.bas - headless unit test for TOOLS/VECTOR.BM, the pure core of
' vector layers (PLANS/VECTOR-LAYERS.md): the object list, matrices, nodes, corners,
' path text, boxes, hits, gradients, styles, SVG out and in.
' Build + run:
'   ~/git/qb64pe/qb64pe -w -x -o vector-unit.run vector-unit.bas && env -u DISPLAY -u WAYLAND_DISPLAY ./vector-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
'$DYNAMIC
CONST TRUE = -1, FALSE = 0
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../TOOLS/STR-LANG.BI'
'$INCLUDE:'../../TOOLS/DRAW-STR.BI'
'$INCLUDE:'../../TOOLS/VECTOR.BI'
'$INCLUDE:'../../TOOLS/VECTOR-PAT.BI'
'$INCLUDE:'../../TOOLS/VECTOR-NODES.BI'
'$INCLUDE:'../../TOOLS/VECTOR-SHAPES.BI'
'$INCLUDE:'../../TOOLS/VECTOR-PDF.BI'
DIM img AS LONG, img2 AS LONG, i AS LONG, j AS LONG, m AS VEC_MATRIX, s AS STRING, t AS STRING, w AS INTEGER, x1 AS DOUBLE, y1 AS DOUBLE, x2 AS DOUBLE, y2 AS DOUBLE, ok AS INTEGER

' --- numbers, colours ---
check "n", VEC_f$(1.5) + " " + VEC_f$(-0.25) + " " + VEC_f$(3) + " " + VEC_f$(0.00001) + " " + VEC_f$(2.99999) + " " + VEC_f$(-7), "1.5 -.25 3 0 3 -7"
check "colours", HEX$(VEC_col~&("#f80", 0, ok)) + " " + HEX$(VEC_col~&("rgb(1, 2,3)", 0, ok)) + " " + HEX$(VEC_col~&("rgba(255,0,0,0.5)", 0, ok)) + " " + HEX$(VEC_col~&("Tomato", 0, ok)) + " " + HEX$(VEC_col~&("#11223344", 0, ok)) + " " + HEX$(VEC_col~&("rgb(100%, 0%, 50%)", 0, ok)), "FFFF8800 FF010203 80FF0000 FFFF6347 44112233 FFFF0080"
s = HEX$(VEC_col~&("none", 0, ok)): check "none", STR$(ok), " 0"

' --- path text ---
check "lines", dround$("M1 2L3,4 5 6z"), "M1 2L3 4L5 6Z"
check "relative, H V", dround$("m10 10h5v5h-5z"), "M10 10L15 10L15 15L10 15Z"
check "closing point merged", dround$("M0 0L4 0L4 4L0 0Z"), "M0 0L4 0L4 4Z"
check "curve closed on its start", dround$("M0 0C1 0 2 1 2 2C2 3 1 4 0 0Z"), "M0 0C1 0 2 1 2 2C2 3 1 4 0 0Z"
check "S mirrors", dround$("M0 0C1 1 2 1 3 0S5-1 6 0"), "M0 0C1 1 2 1 3 0C4 -1 5 -1 6 0"
check "Q as a cubic", dround$("M0 0Q3 3 6 0"), "M0 0C2 2 4 2 6 0"
check "two subpaths", dround$("M0 0L1 0M5 5L6 5Z"), "M0 0L1 0M5 5L6 5Z"
check "on after Z", dround$("M1 1L2 1L2 2ZL5 5"), "M1 1L2 1L2 2ZM1 1L5 5"
check "a half circle", dround$("M0 5A5 5 0 0 1 10 5"), "M0 5C0 2.2386 2.2386 0 5 0C7.7614 0 10 2.2386 10 5"
check "stops at rubbish", dround$("M0 0L5 5xyz"), "M0 0L5 5"

' --- the list ---
VEC_clear 100, 80
i = VEC_new&(VEC_RECT, 0): setp i, 10, 10, 20, 10
i = VEC_new&(VEC_GROUP, 0): j = VEC_O(i).id
i = VEC_new&(VEC_RECT, j): setp i, 40, 10, 20, 10
i = VEC_new&(VEC_ELLIPSE, 0): setp i, 80, 20, 10, 5
i = VEC_new&(VEC_ELLIPSE, j): setp i, 50, 40, 10, 10
check "a group's new member stays in its run", idlist$, "1:R 2:G 3:R/2 5:E/2 4:E"
check "end of the group", STR$(VEC_end&(2)), " 4"
check "top of a member", STR$(VEC_top&(4, 0)) + STR$(VEC_top&(4, j)), " 2 4"
i = VEC_move_to&(2, VEC_N + 1, 0): check "group to the top", STR$(i) + "|" + idlist$, " 3|1:R 4:E 2:G 3:R/2 5:E/2"
i = VEC_move_to&(3, 1, 0): check "group to the bottom", STR$(i) + "|" + idlist$, " 1|2:G 3:R/2 5:E/2 1:R 4:E"
i = VEC_dup&(1): check "copy of a group", idlist$, "2:G 3:R/2 5:E/2 6:G 7:R/6 8:E/6 1:R 4:E"
VEC_delete 5: VEC_delete 5: check "a group left empty goes", idlist$, "2:G 3:R/2 5:E/2 1:R 4:E"

' --- boxes and transforms ---
ok = VEC_box%(1, 0, x1, y1, x2, y2): check "group box", box4$(x1, y1, x2, y2), "40 10 60 50"
VEC_mat_scale m, 2, 3, 40, 10: VEC_apply 1, m
check "scaled into the numbers", VEC_f$(VEC_O(2).p1) + " " + VEC_f$(VEC_O(2).p2) + " " + VEC_f$(VEC_O(2).p3) + " " + VEC_f$(VEC_O(2).p4), "40 10 40 30"
VEC_mat_rot m, _PI / 2, 60, 25: VEC_apply 2, m
check "a quarter turn swaps the sides", VEC_f$(VEC_O(2).p1) + " " + VEC_f$(VEC_O(2).p2) + " " + VEC_f$(VEC_O(2).p3) + " " + VEC_f$(VEC_O(2).p4) + STR$(VEC_mat_is_id%(2)), "45 5 30 40-1"
VEC_mat_scale m, -1, 1, 0, 0: VEC_apply 2, m
check "mirrored", VEC_f$(VEC_O(2).p1) + " " + VEC_f$(VEC_O(2).p3), "-75 30"
VEC_mat_rot m, _PI / 4, 0, 0: VEC_apply 4, m
ok = VEC_box%(4, 0, x1, y1, x2, y2): check "turned rect's box", box4$(x1, y1, x2, y2), "-7.0711 14.1421 14.1421 35.3553"
VEC_mat_rot m, -_PI / 4, 0, 0: VEC_apply 4, m
check "and back", VEC_f$(VEC_O(4).p1) + " " + VEC_f$(VEC_O(4).p2) + STR$(VEC_mat_is_id%(4)), "10 10-1"
VEC_clear 50, 50: i = VEC_new&(VEC_PATH, 0): VEC_d_read "M0 0C0 10 10 10 10 0": VEC_O(i).d = VEC_nodes$
ok = VEC_box%(i, 0, x1, y1, x2, y2): check "a curve's box is the curve's", box4$(x1, y1, x2, y2), "0 0 10 7.5"
VEC_O(i).sk = 1: VEC_O(i).sw = 4: ok = VEC_box%(i, -1, x1, y1, x2, y2): check "with its stroke", box4$(x1, y1, x2, y2), "-2 -2 12 9.5"

' --- hits ---
VEC_clear 100, 100
i = VEC_new&(VEC_RECT, 0): setp i, 10, 10, 40, 40
i = VEC_new&(VEC_ELLIPSE, 0): setp i, 50, 50, 20, 20: VEC_O(i).fk = 0: VEC_O(i).sk = 1: VEC_O(i).sw = 2
check "fill", hit1$(20, 20, 1, 1), " 1 1"
check "through an unfilled ellipse", hit1$(45, 45, 1, 1), " 1 1"
check "its stroke", hit1$(70, 50, 1, 1), " 2 2"
check "nothing", STR$(VEC_pick&(90, 90, 1, 1, w)), " 0"
VEC_O(1).lck = -1: check "locked", STR$(VEC_pick&(20, 20, 1, 1, w)), " 0": VEC_O(1).lck = 0
i = VEC_new&(VEC_RECT, 0): setp i, 15, 15, 10, 10
check "second under the first", STR$(VEC_pick&(20, 20, 1, 1, w)) + STR$(VEC_pick&(20, 20, 1, 2, w)), " 3 1"
i = VEC_new&(VEC_PATH, 0): VEC_d_read "M70 70L90 70L90 90L70 90ZM75 75L85 75L85 85L75 85Z": VEC_O(i).d = VEC_nodes$: VEC_O(i).rule = VEC_EVENODD
check "even-odd hole", STR$(VEC_hit%(i, 80, 80, 1, 0)) + STR$(VEC_hit%(i, 72, 80, .5, 0)), " 0 1"
VEC_O(i).rule = VEC_NONZERO: check "nonzero: no hole", STR$(VEC_hit%(i, 80, 80, 1, 0)), " 1"

' --- corners ---
VEC_NC = 0: VEC_node_add 0, 0, -1: VEC_node_add 10, 0, 0: VEC_node_add 10, 10, 0: VEC_node_add 0, 10, 0: VEC_ND(1).cl = -1
VEC_ND(2).ct = VEC_CR_FILLET: VEC_ND(2).cr = 2: VEC_ND(3).ct = VEC_CR_CHAMFER: VEC_ND(3).cr = 3: VEC_ND(4).ct = VEC_CR_INVERT: VEC_ND(4).cr = 2
VEC_bake
check "fillet, chamfer, inverted", VEC_d$, "M0 0L8 0C9.1046 0 10 .8954 10 2L10 7L7 10L2 10C2 8.8954 1.1046 8 0 8Z"
VEC_NC = 0: VEC_node_add 0, 0, -1: VEC_node_add 10, 0, 0: VEC_node_add 10, 10, 0: VEC_ND(2).ct = 1: VEC_ND(2).cr = 50: VEC_bake
check "a corner never eats more than half a side", VEC_d$, "M0 0L5 0C7.7614 0 10 2.2386 10 5L10 10"

' --- auto nodes ---
VEC_NC = 0: VEC_node_add 0, 0, -1: VEC_node_add 10, 0, 0: VEC_node_add 20, 0, 0: VEC_ND(2).tp = VEC_AUTO: VEC_auto_all
check "auto in line", VEC_d$, "M0 0C0 0 6.6667 0 10 0C13.3333 0 20 0 20 0"

' --- gradients ---
VEC_grad_get "L0 0 10 0 0 0 0 1 0 0 1 0 0|0 #FF000000 .5|1 #FFFFFFFF .5"
check "middle", HEX$(VEC_grad_at~&(.5)), "FF808080"
VEC_GS(0).md = .25: check "midpoint at a quarter", HEX$(VEC_grad_at~&(.25)), "FF808080"
s = VEC_grad$: VEC_grad_get s: check "text round trip", VEC_grad$, s
VEC_G.dm = 2: VEC_G.ds = .5: t = VEC_grad$: VEC_G.dm = 0: VEC_grad_get t: check "a dither's round trip", STR$(VEC_G.dm) + STR$(VEC_G.ds) + STR$(VEC_G.n) + VEC_grad$, " 2 .5 2" + t: VEC_grad_get s: check "and none", STR$(VEC_G.dm), " 0"
check "short text", VEC_stops$, "0:000000:250;1000:FFFFFF"
VEC_stops_get "1000:80FF0000;0:00FF00:300;500:0000FF;x;700:12": check "short text read", VEC_stops$, "0:00FF00:300;500:0000FF;1000:80FF0000"
VEC_grad_flip: check "flipped", VEC_stops$, "0:80FF0000;500:0000FF:700;1000:00FF00"
VEC_stops_get "0:000000;1000:FFFFFF": i = VEC_stop_add%(.25): check "stop added", STR$(i) + " " + VEC_stops$, " 1 0:000000;250:404040;1000:FFFFFF"
i = VEC_stop_move%(0, .6): check "stop moved past", STR$(i) + " " + VEC_stops$, " 1 250:404040;600:000000;1000:FFFFFF"
i = VEC_stop_del%(1): check "stop deleted", STR$(i) + " " + VEC_stops$, "-1 250:404040;1000:FFFFFF"
check "two stops stay", STR$(VEC_stop_del%(0)), " 0"
check "spread", VEC_f$(VEC_spread#(1.25, 0)) + " " + VEC_f$(VEC_spread#(1.25, 1)) + " " + VEC_f$(VEC_spread#(1.25, 2)) + " " + VEC_f$(VEC_spread#(-.25, 1)), "1 .75 .25 .25"
VEC_mat_set m, 1, 0, 0, 1, 0, 0
VEC_G.kind = 1: VEC_G.x1 = 10: VEC_G.y1 = 0: VEC_G.x2 = 30: VEC_G.y2 = 0: check "linear t", VEC_f$(VEC_grad_t#(15, 9, m)), ".25"
VEC_G.kind = 2: VEC_G.x2 = 20: VEC_G.fx = 10: VEC_G.fy = 0: check "radial t", VEC_f$(VEC_grad_t#(10, 5, m)), ".25"
VEC_G.fx = 20: check "focus t", VEC_f$(VEC_grad_t#(20, 0, m)) + " " + VEC_f$(VEC_grad_t#(25, 0, m)) + " " + VEC_f$(VEC_grad_t#(-10, 0, m)), "0 .5 1"
VEC_G.kind = 3: VEC_G.x2 = 20: VEC_G.y2 = 0: check "conical t", VEC_f$(VEC_grad_t#(10, 5, m)) + " " + VEC_f$(VEC_grad_t#(10, -5, m)), ".25 .75"
' a radial that is turned keeps its turn (its handle is where its first radius points); a circle that is not is folded
VEC_grad_get "R10 10 5 0 10 10 0 1 0 0 1 3 4|0 #FF000000 .5|1 #FFFFFFFF .5": VEC_grad_fold: check "radial moved, folded", VEC_f$(VEC_G.x1) + " " + VEC_f$(VEC_G.m.e), "13 0"
VEC_grad_get "R10 10 5 0 10 10 0 0 1 -1 0 20 0|0 #FF000000 .5|1 #FFFFFFFF .5": VEC_grad_fold: check "radial turned, kept", VEC_f$(VEC_G.x1) + " " + VEC_f$(VEC_G.m.b), "10 1"
VEC_grad_get s: VEC_GS(0).md = .5: VEC_G.kind = 1: s = VEC_grad$
VEC_mat_rot m, _PI / 2, 0, 0: check "turned", LEFT$(VEC_grad_move$(s, m), 19), "L0 0 0 10 0 0 0 1 0"

' --- styles ---
VEC_clear 10, 10: i = VEC_new&(VEC_RECT, 0): setp i, 1, 1, 5, 5
VEC_style_put i, VEC_css_tidy$("FILL : none ; stroke:#ff0000;stroke-width: 3px; stroke-linecap:round;stroke-linejoin:bevel;stroke-dasharray:4,2;opacity:.5;fill-rule:evenodd;stroke-opacity:.5"), ""
s = VEC_style$(i)
check "style text", s, "fill:none;fill-rule:evenodd;stroke:#ff0000;stroke-opacity:.502;stroke-width:3;stroke-linecap:round;stroke-linejoin:bevel;stroke-miterlimit:4;stroke-dasharray:4 2;stroke-dashoffset:0;opacity:.5;-draw-align:on"
j = VEC_new&(VEC_RECT, 0): VEC_style_put j, VEC_css_tidy$(s), "": check "put on another", VEC_style$(j), s

' --- SVG out and in ---
VEC_clear 64, 48
i = VEC_new&(VEC_RECT, 0): setp i, 2.5, 3.5, 10, 8: VEC_O(i).p5 = 2: VEC_O(i).p6 = 2: VEC_O(i).fc = &HFFFF0000~&: VEC_O(i).nm = "a <b> \x"
i = VEC_new&(VEC_GROUP, 0): VEC_O(i).op = .5: j = VEC_O(i).id
i = VEC_new&(VEC_ELLIPSE, j): setp i, 30, 20, 6, 4: VEC_mat_rot m, .5, 30, 20: VEC_apply i, m: VEC_O(i).fk = VEC_P_GRAD: VEC_O(i).fg = "L24 20 36 20 0 0 0 1 0 0 1 0 0|0 #FF000000 .3|1 #80FFFFFF .5"
i = VEC_new&(VEC_STAR, j): setp i, 50, 20, 8, 4: VEC_O(i).p5 = 5: VEC_O(i).sk = 1: VEC_O(i).sw = 2: VEC_O(i).dash = "3 1": VEC_O(i).hid = -1
i = VEC_new&(VEC_PATH, 0): VEC_d_read "M5 40C5 30 20 30 20 40L30 45Z": VEC_ND(1).tp = VEC_SMOOTH: VEC_ND(2).ct = 2: VEC_ND(2).cr = 1.5: VEC_O(i).d = VEC_nodes$: VEC_O(i).rule = VEC_EVENODD: VEC_O(i).fk = 0: VEC_O(i).fc = &HFF112233~&
s = VEC_svg$(VEC_SVG_DRAW)
check "no line breaks, no backslash", STR$(INSTR(s, CHR$(10)) + INSTR(s, "\")), " 0"
check "reads its own", STR$(VEC_read%(s, 0, 0)), "-1"
t = VEC_svg$(VEC_SVG_DRAW)
check "SVG round trip", t, s
check "name", VEC_O(1).nm, "a <b> \x"
check "kinds", idlist$, "1:R 2:G 3:E/2 4:S/2 5:P"
check "corner kept as one node", STR$(LEN(VEC_O(5).d) \ VEC_NODE_SZ), " 3"
t = VEC_svg$(0): check "plain SVG has no draw:", STR$(INSTR(t, "draw:")), " 0"
w = VEC_read%(t, 0, 0): check "plain SVG reads", STR$(w) + STR$(VEC_N), "-1 5"
' foreign files
t = "<?xml version='1.0'?><!-- c --><svg viewBox='0 0 20 10' width='40' height='20'><style>.a{fill:#0f0;stroke:blue} #z{stroke-width:3}</style><defs><linearGradient id='q'><stop offset='0%' stop-color='red'/><stop offset='1' style='stop-color:blue;stop-opacity:.5'/></linearGradient><linearGradient id='p' xlink:href='#q' x1='0' x2='0' y2='1'/><g id='sy'><circle r='1'/></g></defs>"
t = t + "<g transform='translate(1,2)' fill='yellow'><rect class='a' id='z' width='4' height='2'/><polygon points='0,0 1,0 1,1'/><g transform='scale(2)'><circle cx='1' cy='1' r='1' fill='url(#p)'/></g></g><text>hi</text><use href='#sy' x='5' y='5' fill='red'/></svg>"
w = VEC_read%(t, 0, 0): check "foreign reads", STR$(w) + " " + VEC_SKIP + STR$(VEC_W) + STR$(VEC_H), "-1 <text> 40 20"
check "its objects", idlist$, "1:G 2:R/1 3:P/1 4:G/1 5:E/4 6:G 7:E/6"
i = 2: check "class + id + place", VEC_f$(VEC_O(i).p1) + " " + VEC_f$(VEC_O(i).p2) + " " + VEC_f$(VEC_O(i).p3) + " " + VEC_f$(VEC_O(i).sw) + " " + HEX$(VEC_O(i).fc) + " " + HEX$(VEC_O(i).sc), "2 4 8 6 FF00FF00 FF0000FF"
check "inherited fill", HEX$(VEC_O(3).fc), "FFFFFF00"
VEC_grad_get VEC_O(5).fg: check "gradient by href on the box", VEC_f$(VEC_G.x1) + " " + VEC_f$(VEC_G.y1) + " " + VEC_f$(VEC_G.y2) + STR$(VEC_G.n) + " " + HEX$(VEC_GS(1).col), "2 4 12 2 800000FF"
check "use", VEC_f$(VEC_O(7).p1) + " " + VEC_f$(VEC_O(7).p3) + " " + HEX$(VEC_O(7).fc), "10 2 FFFF0000"
' each layer's own soft / hard edges: draw:aa on its <svg>
VEC_clear 20, 20: check "edges: not said", STR$(VEC_AA) + STR$(INSTR(VEC_svg$(VEC_SVG_DRAW), "draw:aa")), "-1 0"
VEC_AA = 0: s = VEC_svg$(VEC_SVG_DRAW): VEC_AA = 1: w = VEC_read%(s, 0, 0): check "edges: hard, written and read", STR$(VEC_aa_of%(s)) + STR$(VEC_AA) + STR$(INSTR(VEC_svg$(0), "draw:aa")), " 0 0 0"
t = VEC_aa_in$(s, 1): w = VEC_read%(t, 0, 0): check "edges: soft put in", STR$(VEC_aa_of%(t)) + STR$(VEC_AA) + STR$(LEN(t) - LEN(s)), " 1 1 0"
t = VEC_aa_in$("<?xml version='1.0'?><svg width='9' height='9'><g/></svg>", 0): check "edges: into a foreign file, once", STR$(VEC_aa_of%(t)) + STR$(VEC_aa_in$(t, 0) = t), " 0-1"
check "edges: only the <svg> tag counts", STR$(VEC_aa_of%("<svg width='1'><g draw:aa='1'/></svg>")), "-1"
w = VEC_read%("<html>", 0, 0): check "nothing to read", STR$(w) + VEC_ERR, " 0no <svg> in it"
VEC_clear 20, 20: w = VEC_read_piece%("<path d='M0 0L5 5'/><rect width='2' height='2'/>"): check "a piece", STR$(w) + STR$(VEC_O(2).sel), " 2-1"

' mapping
DIM h(0 TO 7) AS DOUBLE, qx(0 TO 3) AS DOUBLE, qy(0 TO 3) AS DOUBLE, u AS DOUBLE, v AS DOUBLE
VEC_d_read "M0 0C0 4 4 8 8 8L0 8Z": VEC_subdivide 2, 0
check "subdivide: the curve only", VEC_d$, "M0 0C0 2 1 4 2.5 5.5C4 7 6 8 8 8L0 8Z"
VEC_d_read "M0 0L8 0L8 8Z": VEC_subdivide 2, -1: check "subdivide: lines too", VEC_d$, "M0 0L4 0L8 0L8 4L8 8L4 4Z"
qx(0) = 10: qy(0) = 20: qx(1) = 30: qy(1) = 20: qx(2) = 30: qy(2) = 24: qx(3) = 10: qy(3) = 24
w = VEC_quad%(0, 0, 10, 4, qx(), qy(), h()): u = 5: v = 2: VEC_quad_pt h(), u, v: check "quad: scaled", STR$(w) + " " + VEC_f$(u) + " " + VEC_f$(v), " 1 20 22"
qx(0) = 2: qx(1) = 8: qy(0) = 0: qy(1) = 0: qx(2) = 10: qx(3) = 0: qy(2) = 10: qy(3) = 10
w = VEC_quad%(5, 5, 15, 15, qx(), qy(), h()): s = STR$(w)
u = 5: v = 5: VEC_quad_pt h(), u, v: s = s + " " + VEC_f$(u) + "," + VEC_f$(v)
u = 15: v = 15: VEC_quad_pt h(), u, v: s = s + " " + VEC_f$(u) + "," + VEC_f$(v)
u = 5: v = 15: VEC_quad_pt h(), u, v: s = s + " " + VEC_f$(u) + "," + VEC_f$(v)
u = 10: v = 5: VEC_quad_pt h(), u, v: s = s + " " + VEC_f$(u) + "," + VEC_f$(v)
check "quad: perspective", s, " 2 2,0 10,10 0,10 5,0"
VEC_clear 40, 40: i = VEC_new&(VEC_RECT, 0): setp i, 10, 10, 20, 10: VEC_O(i).fk = 0: VEC_O(i).sk = VEC_P_FLAT
check "touches: across, inside without a fill, off", STR$(VEC_touches%(i, 5, 12, 35, 14)) + STR$(VEC_touches%(i, 15, 12, 16, 13)) + STR$(VEC_touches%(i, 0, 0, 5, 5)), "-1 0 0"
VEC_O(i).fk = VEC_P_FLAT: check "touches: inside the fill", STR$(VEC_touches%(i, 15, 12, 16, 13)), "-1"

' --- nodes (TOOLS/VECTOR-NODES) ---
VEC_d_read "M0 0L10 0L10 10L0 10Z": VEC_ND(2).sel = -1: VEC_sel_move 3, -2: check "a node moved", VEC_d$, "M0 0L13 -2L10 10L0 10Z"
VEC_d_read "M0 0C0 4 4 8 8 8C12 8 16 4 16 0": VEC_ND(2).tp = VEC_SMOOTH: VEC_handle_put 2, VEC_H_OUT, 8, 14, 0
check "a smooth node's other handle turns", VEC_d$, "M0 0C0 4 8 4 8 8C8 14 16 4 16 0"
VEC_ND(2).tp = VEC_SYMM: VEC_handle_put 2, VEC_H_IN, 2, 8, 0: check "a symmetric one's is the mirror", VEC_d$, "M0 0C0 4 2 8 8 8C14 8 16 4 16 0"
VEC_handle_put 2, VEC_H_IN, 8, 2, -1: check "one alone: a cusp", VEC_d$ + STR$(VEC_ND(2).tp), "M0 0C0 4 8 2 8 8C14 8 16 4 16 0 0"
VEC_d_read "M0 0L10 0C10 5 15 10 20 10": VEC_ND(2).tp = VEC_CUSP: VEC_node_type 2, VEC_SMOOTH: check "smooth beside a line", VEC_d$, "M0 0L10 0C15 0 15 10 20 10"
VEC_ND(1).sel = -1: VEC_sel_move 10, -10: check "... stays in line with it", VEC_d$, "M10 -10L10 0C10 5 15 10 20 10"
VEC_handle_put 2, VEC_H_OUT, 14, 8, 0: check "... also when it is dragged", VEC_d$, "M10 -10L10 0C10 8 15 10 20 10"
VEC_d_read "M0 0L10 10L20 0": VEC_node_type 2, VEC_SMOOTH: check "smooth from a corner", dq$, "M0 0C0 0 5.286 10 10 10C14.714 10 20 0 20 0"
VEC_d_read "M0 0C1 1 7 10 10 10C10 14 15 20 20 20": VEC_node_type 2, VEC_SYMM: check "symmetric: one length", VEC_f$(VEC_h_len#(2, 1)) + " " + VEC_f$(VEC_h_len#(2, 2)), "3.5 3.5"
VEC_d_read "M0 0L10 0L10 10L0 10Z": VEC_ND(4).sel = -1: VEC_ND(1).sel = -1: i = VEC_insert&: check "a node in the closing line", STR$(i) + " " + VEC_d$, " 1 M0 0L10 0L10 10L0 10L0 5Z"
VEC_d_read "M0 0C0 10 20 10 20 0": VEC_ND(1).sel = -1: i = VEC_insert&: check "a node in a curve", STR$(i) + STR$(VEC_ND(2).tp) + " " + VEC_d$, " 1 1 M0 0C0 5 5 7.5 10 7.5C15 7.5 20 5 20 0"
VEC_ND(1).sel = 0: VEC_ND(2).sel = -1: VEC_delete_nodes: check "deleted again: the curve it was", dq$, "M0 0C0 10 20 10 20 0"
VEC_clear 100, 80: i = VEC_new&(VEC_ELLIPSE, 0): setp i, 50, 40, 20, 20: VEC_nodes_of i: VEC_ND(1).sel = -1: VEC_delete_nodes: VEC_nodes_box x1, y1, x2, y2
check "a circle without its right node", STR$(VEC_NC) + STR$(VEC_ND(1).cl) + STR$(x2 > 65 _ANDALSO x2 < 75) + STR$(ABS(y1 - 20) < 3), " 3-1-1-1"
VEC_d_read "M0 0L10 0L10 10L0 10Z": VEC_ND(1).sel = -1: VEC_delete_nodes: check "a square without its first corner", VEC_d$, "M10 0L10 10L0 10Z"
VEC_ND(1).sel = -1: VEC_ND(2).sel = -1: VEC_delete_nodes: check "one node is no path", STR$(VEC_NC), " 0"
VEC_d_read "M0 0L10 0L20 0L30 5M50 50L60 60": VEC_ND(1).sel = -1: VEC_ND(4).sel = -1: VEC_delete_nodes: check "an open one loses its ends", VEC_d$, "M10 0L20 0M50 50L60 60"
VEC_d_read "M0 0L10 0L10 10L0 10Z": VEC_ND(3).sel = -1: i = VEC_break&: check "a closed one opens", STR$(i) + STR$(VEC_nsel&) + " " + VEC_d$, " 1 1 M10 10L0 10L0 0L10 0L10 10"
VEC_ND(1).sel = -1: VEC_ND(5).sel = -1: ok = VEC_join%(.75): check "its ends joined: closed", STR$(ok) + " " + VEC_d$, "-1 M10 10L0 10L0 0L10 0Z"
VEC_d_read "M0 0L10 0L20 0": VEC_ND(2).sel = -1: i = VEC_break&: check "an open one in two", STR$(i) + " " + VEC_d$, " 1 M0 0L10 0M10 0L20 0"
VEC_d_read "M0 0L10 0M50 50L60 60M30 0L20 5": VEC_ND(1).sel = -1: VEC_ND(6).sel = -1: ok = VEC_join%(.75): check "two paths by a line", STR$(ok) + " " + VEC_d$, "-1 M10 0L0 0L20 5L30 0M50 50L60 60"
VEC_ND(2).sel = -1: check "not two ends", STR$(VEC_join%(.75)), " 0"
VEC_d_read "M0 0C0 10 20 10 20 0L30 0": VEC_ND(1).sel = -1: VEC_ND(2).sel = -1: i = VEC_segs_to&(0): check "to a line", STR$(i) + " " + VEC_d$, " 1 M0 0L20 0L30 0"
VEC_ND(1).sel = 0: VEC_ND(3).sel = -1: i = VEC_segs_to&(-1): check "to a curve", STR$(i) + " " + dq$, " 1 M0 0L20 0C23.333 0 26.667 0 30 0"
VEC_d_read "M0 0C0 10 20 10 20 0": VEC_bend 1, .5, 0, 3: DIM cubPt(0 TO 7) AS DOUBLE: VEC_seg 1, 2, cubPt(): VEC_cub_at cubPt(), .5, x1, y1: check "bent: the point goes along", VEC_f$(x1) + " " + VEC_f$(y1), "10 10.5"
VEC_d_read "M0 0C0 10 20 10 20 0L30 0": i = VEC_near_seg&(10, 8, 2, x1): check "the nearest segment", STR$(i) + " " + VEC_f$(INT(x1 * 1000 + .5) / 1000), " 1 .5"
i = VEC_near_seg&(26, 1, 2, x1): check "... a line", STR$(i) + " " + VEC_f$(x1), " 2 .6"
check "... none", STR$(VEC_near_seg&(26, 9, 2, x1)), " 0"

VEC_d_read "M0 0L20 0L20 10L0 10ZM50 0L60 0L70 0": VEC_ND(2).sel = -1: i = VEC_corners&(VEC_CR_CHAMFER, 4, 0, 0): check "a corner cut", STR$(i) + STR$(VEC_ND(2).ct) + " " + VEC_f$(VEC_ND(2).cr) + STR$(VEC_ND(1).ct), " 1 2 4 0"
i = VEC_corners&(-1, 3, 0, -1): check "all corners: the kind stays", STR$(i) + STR$(VEC_ND(2).ct) + STR$(VEC_ND(1).ct) + STR$(VEC_ND(6).ct), " 4 2 1 0"
i = VEC_corners&(VEC_CR_FILLET, 0, 0, -1): check "radius 0: sharp", STR$(i) + STR$(VEC_ND(2).ct), " 4 0"
i = VEC_corners&(VEC_CR_FILLET, -1, 9, -1): check "the usual radius, no more than fits", VEC_f$(VEC_ND(1).cr) + " " + VEC_f$(VEC_corner_max#(2, 1)), "5 5"

VEC_clear 40, 40: i = VEC_new&(VEC_RECT, 0): setp i, 0, 0, 20, 10: VEC_O(i).p5 = 4: VEC_O(i).p6 = 4: VEC_nodes_of i: check "a round rect: four round corners", STR$(VEC_NC) + STR$(VEC_ND(3).ct) + " " + VEC_f$(VEC_ND(3).cr), " 4 1 4"
VEC_O(i).fc = &HFF102030~&: VEC_O(i).fk = VEC_P_FLAT: VEC_O(i).sk = 0: j = VEC_new&(VEC_RECT, 0): VEC_O(j) = VEC_O(i): VEC_O(j).fc = &HFF102230~&: VEC_O(j).sw = 9
check "same fill, stroke, width", STR$(VEC_same%(VEC_O(i), VEC_O(j), 1, 0)) + STR$(VEC_same%(VEC_O(i), VEC_O(j), 1, 2)) + STR$(VEC_same%(VEC_O(i), VEC_O(j), 6, 0)), " 0-1-1"
VEC_O(i).sk = VEC_P_FLAT: VEC_O(j).sk = VEC_P_FLAT: check "another width", STR$(VEC_same%(VEC_O(i), VEC_O(j), 4, 255)), " 0"

VEC_clear 40, 40: FOR i = 1 TO 5: j = VEC_new&(VEC_RECT, 0): setp j, i, i, 5, 5: NEXT i
VEC_O(2).sel = -1: VEC_O(4).sel = -1: j = VEC_group_sel&: check "grouped where the top one was", STR$(j) + " " + idlist$, " 2 1:R 3:R 6:G 2:R/6 4:R/6 5:R"
ok = VEC_order_sel%(-1): check "one down", idlist$, "1:R 6:G 2:R/6 4:R/6 3:R 5:R"
ok = VEC_order_sel%(2): check "to the front", idlist$, "1:R 3:R 5:R 6:G 2:R/6 4:R/6"
ok = VEC_order_sel%(1): check "already there", STR$(ok), " 0"
VEC_O(4).op = .5: j = VEC_ungroup_sel&: check "taken apart", STR$(j) + " " + idlist$ + " " + VEC_f$(VEC_O(4).op) + STR$(VEC_O(5).sel), " 1 1:R 3:R 5:R 2:R 4:R .5-1"
VEC_O(1).sel = -1: VEC_O(4).sel = 0: ok = VEC_order_sel%(2): check "two to the front keep their order", idlist$, "3:R 5:R 2:R 1:R 4:R"
ok = VEC_order_sel%(-2): check "and to the back", idlist$, "1:R 4:R 3:R 5:R 2:R"

' --- Copy / Paste Style ---
VEC_clear 100, 100: i = VEC_new&(VEC_RECT, 0): setp i, 10, 10, 20, 20: j = VEC_new&(VEC_RECT, 0): setp j, 50, 0, 40, 10
VEC_O(1).fk = VEC_P_GRAD: VEC_O(1).fg = "L10 20 30 20 0 0 0 1 0 0 1 0 0|0 #FFFF0000 .5|1 #FF0000FF .5": VEC_O(1).sw = 3: VEC_O(1).op = .5
VEC_style_put 2, VEC_style_text$(VEC_style_copy$(1)), "": VEC_style_fit 2, VEC_style_text$(VEC_style_copy$(1)): VEC_grad_get VEC_O(2).fg
check "a gradient fits the other box", box4$(VEC_G.x1 * VEC_G.m.a + VEC_G.m.e, VEC_G.y1 * VEC_G.m.d + VEC_G.m.f, VEC_G.x2 * VEC_G.m.a + VEC_G.m.e, VEC_G.y2 * VEC_G.m.d + VEC_G.m.f) + STR$(VEC_G.n) + " " + VEC_f$(VEC_O(2).sw) + " " + VEC_f$(VEC_O(2).op), "50 5 90 5 2 3 .5"
check "style from CSS", VEC_style_text$("Fill : red; stroke-width: 2px"), "fill:red;stroke-width:2px;"
check "style from a rule", VEC_style_text$(".a { opacity:.5 }"), "opacity:.5;"
check "style from an SVG", VEC_style_text$("<svg><path d='M0 0' fill='url(#g)' stroke='#0f0' style='opacity:.3'/></svg>"), "stroke:#0f0;opacity:.3;"
check "no style in it", VEC_style_text$("Hello: a letter; bye") + VEC_style_text$("x = 1") + VEC_style_text$("<b>fill</b>"), ""

' --- a freehand path ---
VEC_FN = 0: FOR i = 0 TO 40: VEC_fit_pt 10 + i, 20 + .3 * (i MOD 2): NEXT i: VEC_fit_path 1, 0
check "a straight stroke", STR$(VEC_NC) + " " + dq$, " 2 M10 20L50 20"
VEC_FN = 0: FOR i = 0 TO 30: VEC_fit_pt 10 + i, 10: NEXT i: FOR i = 1 TO 30: VEC_fit_pt 40, 10 + i: NEXT i: VEC_fit_path 1, 0
check "a corner", STR$(VEC_NC) + " " + dq$, " 3 M10 10L40 10L40 40"
VEC_FN = 0: FOR i = 0 TO 199: VEC_fit_pt INT((50 + 30 * COS(i * _PI / 100)) * 2 + .5) / 2, INT((50 + 30 * SIN(i * _PI / 100)) * 2 + .5) / 2: NEXT i: VEC_fit_path 1, -1
check "a circle: few smooth nodes, closed", STR$(VEC_NC <= 6) + STR$(VEC_ND(1).cl) + STR$(VEC_ND(1).tp) + STR$(VEC_ND(2).tp) + STR$(freeoff# < 1.6), "-1-1 1 1-1"
VEC_FN = 0: FOR i = 0 TO 120: VEC_fit_pt i, 50 + 20 * SIN(i / 12): NEXT i
VEC_fit_path .5, 0: j = VEC_NC: VEC_fit_path 12, 0
check "more smoothing, fewer nodes", STR$(j > VEC_NC) + STR$(j < 14), "-1-1"
VEC_FN = 0: VEC_fit_pt 160, 170: VEC_fit_pt 180, 175: VEC_fit_pt 180.5, 175: VEC_fit_pt 180, 175: VEC_fit_pt 200, 170: VEC_fit_pt 200.5, 170: VEC_fit_pt 200, 170: VEC_fit_pt 220, 175: VEC_fit_path 1, 0: i = 0: FOR j = 2 TO VEC_NC: IF VEC_ND(j - 1).ox < VEC_ND(j - 1).x _ORELSE VEC_ND(j - 1).ox > VEC_ND(j).ix THEN i = i + 1
NEXT j
check "a few points far apart: no hooks", STR$(i) + STR$(VEC_NC <= 4), " 0-1"
VEC_FN = 0: VEC_fit_pt 5, 5: VEC_fit_path 1, 0: check "one point", STR$(VEC_NC), " 1"
VEC_FN = 0: VEC_fit_pt 5, 5: VEC_fit_pt 5.5, 5: VEC_fit_pt 5, 5: VEC_fit_path 1, 0: check "a shaken click: one point", STR$(VEC_NC), " 1"
' --- a TEXTMODE cell from how much of its quarters is covered ---
DIM fitQ(0 TO 3) AS SINGLE, fitCov(0 TO 4) AS SINGLE
fitCov(1) = .25: fitCov(2) = .5: fitCov(3) = .75: fitCov(4) = 1
check "cell: empty", STR$(VEC_cell_fit%(fitQ(), fitCov(), 5, 4)), " 0"
fitQ(2) = 1: fitQ(3) = 1: check "cell: the lower half", STR$(VEC_cell_fit%(fitQ(), fitCov(), 5, 4)), " 101"
check "cell: no half blocks = a shade", STR$(VEC_cell_fit%(fitQ(), fitCov(), 5, 0)), " 2"
fitQ(0) = .9: fitQ(1) = 1: check "cell: nearly full", STR$(VEC_cell_fit%(fitQ(), fitCov(), 5, 4)), " 4"
fitQ(0) = .1: fitQ(1) = .9: fitQ(2) = 0: check "cell: the right half", STR$(VEC_cell_fit%(fitQ(), fitCov(), 5, 4)), " 103"
' --- SVG text: what it is, what is wrong with it, an <svg>'s frame ---
DIM lf AS STRING: lf = CHR$(10)
check "SVG or not", STR$(VEC_text_kind%("<?xml version='1.0'?>" + lf + "<!-- a > b --><!DOCTYPE svg [ <!ENTITY x 'y'> ]>" + lf + "<svg/>")) + STR$(VEC_text_kind%("  <path d=''/>")) + STR$(VEC_text_kind%("<svg:rect/>")) + STR$(VEC_text_kind%("<html>")) + STR$(VEC_text_kind%("a <svg>")) + STR$(VEC_text_kind%("")), " 1 2 2 0 0 0"

' --- PDF / EPS ---
VPD_PLAIN = -1
ok = VEC_read%("<svg width='20' height='10'><rect x='1' y='2' width='3' height='4' fill='#ff0000'/><path d='M0 0C1 0 2 1 2 2L5 5Z' stroke='#0000ff' fill='none'/><g opacity='.5'><path d='M0 0h9v9z' fill='#00ff00' fill-rule='evenodd'/></g></svg>", 0, 0): check "PDF's model", STR$(ok) + STR$(VEC_N) + VEC_ERR, "-1 4"
VPD_begin 20, 10, 0: VPD_layer_begin 1: VPD_model: VPD_layer_end 1, "": s = VPD_end$("a (b)", 0)
check "PDF a box", STR$(INSTR(s, "1 0 0 rg" + lf + "1 2 3 4 re" + lf + "f Q") > 0), "-1"
check "PDF a path", STR$(INSTR(s, "0 0 m" + lf + "1 0 2 1 2 2 c" + lf + "5 5 l" + lf + "h" + lf + "S Q") > 0), "-1"
check "PDF a group's opacity", STR$(INSTR(s, "/ca .5 /CA .5") > 0) + STR$(INSTR(s, "/G1 gs /X1 Do Q") > 0) + STR$(INSTR(s, "f* Q") > 0), "-1-1-1"
check "PDF title", STR$(INSTR(s, "/Title (a _b_)") > 0), "-1"
i = VAL(MID$(s, INSTR(s, "startxref") + 10)): check "PDF startxref", MID$(s, i + 1, 5), "xref" + lf
VPD_begin 20, 10, -1: VPD_layer_begin 1: VPD_model: VPD_layer_end 1, "Multiply": s = VPD_end$("t", 0)
check "EPS", STR$(INSTR(s, "%%BoundingBox: 0 0 20 10") > 0) + STR$(INSTR(s, "gsave .5 1 .5 rg" + lf) > 0) + " " + VPD_NOTE, "-1-1 transparency mixed with white (EPS has none), blend modes left out"
check "ASCII85", VPD_a85$("Man is d") + VPD_a85$(STRING$(4, 0)) + VPD_a85$("ab"), "9jqo^BlbD-z@:B"
check "XML that is right", VEC_xml_err$("<?xml?><svg a='>'>" + lf + "<g><path d='<!--'/></g><!-- <g> --></svg>"), "LINE 2: <path HAS NO END (A QUOTE OR > MISSING)"
check "XML that is right 2", VEC_xml_err$("<?xml?><svg a='>'>" + lf + "<g><path/></g><!-- <g> --></svg>"), ""
check "XML: a tag not ended", VEC_xml_err$("<svg>" + lf + "<g>" + lf + "<rect x='1'/>" + lf + "</svg>"), "LINE 4: </svg> WHERE </g> SHOULD BE"
check "XML: cut short", VEC_xml_err$("<svg>" + lf + "<g/>" + lf + "<rect x='1"), "LINE 3: <rect HAS NO END (A QUOTE OR > MISSING)"
check "XML: none", VEC_xml_err$("hello"), "THERE IS NO SVG IN IT"
VEC_clear 100, 100: i = VEC_read_piece%("<svg viewBox='10 10 20 20' width='40' height='40'><rect x='15' y='15' width='5' height='5'/></svg>"): i = VEC_box%(1, 0, x1, y1, x2, y2): check "pasted: its viewBox", box4$(x1, y1, x2, y2) + STR$(VEC_W), box4$(10, 10, 20, 20) + " 100"
VEC_clear 100, 100: i = VEC_read_piece%("<svg width='400' height='400'><rect x='40' y='0' width='40' height='400'/></svg>"): i = VEC_box%(1, 0, x1, y1, x2, y2): check "pasted: bigger than the picture", box4$(x1, y1, x2, y2), box4$(10, 0, 20, 100)
' --- smart shapes ---
VEC_clear 100, 100
smart "polygon", 50, 50, 20, 20, 4, 100, 0, 0: check "a 4-sided polygon", dq$, "M50 30L70 50L50 70L30 50Z"
t = VSH_tweak$(1, 0, 1, 1): i = VSH_bake%(1): VEC_nodes_of 1: check "a side more", t + STR$(VEC_NC), "SIDES 5 5"
t = VSH_tweak$(1, -1, 0, 10): i = VSH_bake%(1): VEC_nodes_of 1: check "a star", t + STR$(VEC_NC), "POINTS 50 10"
i = VSH_nums_put%(1, "sides=6, points 100 turn=30"): check "its numbers", STR$(i) + " " + VSH_nums$(1), " 3 SIDES=6 POINTS=100 TURN=30"
i = VSH_nums_put%(1, "sides=99"): check "limits", VSH_nums$(1), "SIDES=30 POINTS=100 TURN=30"
smart "pie", 50, 50, 20, 10, 4, 50, 0, 0: check "a pie with a hole", STR$(VEC_NC) + STR$(VEC_ND(1).cl) + STR$(VEC_ND(5).cl), " 16-1-1"
smart "pacman", 50, 50, 20, 20, 60, 0, 0, 0: i = VEC_box%(1, 0, x1, y1, x2, y2): check "pac-man", box4$(x1, y1, x2, y2) + STR$(VEC_ND(VEC_NC).x), box4$(30, 29.9982, 50 + 20 * COS(_PI / 6), 70.0018) + " 50"
smart "tab", 10, 10, 50, 30, 5, 2, 0, 0: check "a tab, flat below", dq$, "M10 15C10 12.239 12.239 10 15 10L45 10C47.761 10 50 12.239 50 15L50 30L10 30Z"
t = VSH_tweak$(1, 1, 0, 1): t = t + VSH_tweak$(1, 1, 0, 1): check "its flat side goes round", t, "SIDE 3SIDE 0"
smart "pill", 10, 10, 50, 30, 100, 2, 0, 0: i = VEC_box%(1, 0, x1, y1, x2, y2): check "a pill in two parts", box4$(x1, y1, x2, y2) + STR$(VEC_NC), box4$(10, 10, 50, 30) + " 8"
smart "bevel", 10, 10, 50, 30, 4, 3, 0, 0: check "a bevel with a border", STR$(VEC_NC) + STR$(VEC_ND(9).x) + STR$(VEC_ND(9).y), " 16 17 13"
smart "arrow", 10, 20, 50, 20, 50, 25, 100, 20: check "an arrow", dq$, "M10 25L10 15L40 15L40 10L50 20L40 30L40 25Z"
smart "pie", 50, 50, 20, 20, 4, 0, 0, 0: check "a pie taken apart", vshBoxes$, " 4: 50,30 70,50 | 50,50 70,70 | 30,50 50,70 | 30,30 50,50"
smart "pie", 50, 50, 20, 20, 2, 50, 0, 0: s = vshBoxes$: check "with a hole", s + STR$(VEC_hit%(2, 55, 50, 0, -1)) + STR$(VEC_hit%(2, 65, 50, 0, -1)), " 2: 50,30 70,70 | 30,30 50,70 0 1"
smart "pill", 10, 10, 50, 30, 100, 4, 0, 0: s = vshBoxes$: check "a pill taken apart", s + STR$(VEC_hit%(2, 11, 11, 0, -1)) + STR$(VEC_hit%(2, 15, 20, 0, -1)), " 4: 10,10 20,30 | 20,10 30,30 | 30,10 40,30 | 40,10 50,30 0 1"
smart "pill", 10, 10, 50, 30, 100, 8, 0, 0: check "its ends in two", vshBoxes$, " 8: 10,11.34 15,28.66 | 15,10 20,30 | 20,10 25,30 | 25,10 30,30 | 30,10 35,30 | 35,10 40,30 | 40,10 45,30 | 45,11.34 50,28.66"
smart "pill", 10, 10, 50, 30, 50, 2, 0, 0: s = vshBoxes$: check "in the middle", s + STR$(VEC_hit%(3, 49, 11, 0, -1)), " 2: 10,10 30,30 | 30,10 50,30 0"
smart "pill", 10, 10, 50, 30, 0, 2, 0, 0: check "square ends", vshBoxes$, " 2: 10,10 30,30 | 30,10 50,30"
smart "bevel", 10, 10, 50, 30, 4, 3, 0, 0: s = vshBoxes$: check "a bevel taken apart", s + STR$(VEC_hit%(2, 30, 20, 0, -1)) + STR$(VEC_hit%(2, 30, 11, 0, -1)), " 2: 10,10 50,30 | 13,13 47,27 0 1"
smart "arrow", 10, 20, 50, 20, 50, 25, 100, 20: check "an arrow is one piece", vshBoxes$, " 0"
smart "arrow", 10, 20, 50, 20, 50, 25, 100, 20
VEC_mat_set m, 2, 0, 0, 1, 5, 0: VEC_apply 1, m: s = VEC_O(1).d: i = VSH_bake%(1): check "moved and scaled, made again: the same", STR$(s = VEC_O(1).d), "-1"
i = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0): check "kept in the SVG", VSH_kind$(1) + " " + VSH_nums$(1) + STR$(VEC_O(1).ma), "arrow STEM=50 HEAD=25 FLARE=100 THICK=20 2"
VEC_clear 100, 100: i = VEC_new&(VEC_GROUP, 0): VEC_O(1).nm2 = "solid": VEC_O(1).p5 = 6: VEC_O(1).p8 = 25: VEC_O(1).fc = &HFF102030~&: i = VEC_new&(VEC_RECT, VEC_O(1).id): VEC_O(2).p3 = 9: VEC_O(2).p4 = 9
VEC_mat_set m, 1, 0, 0, 1, 7, 8: VEC_apply 1, m: i = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0)
check "a solid's group keeps its numbers", VSH_kind$(1) + " " + VSH_nums$(1) + STR$(VEC_O(1).me) + " " + HEX$(VEC_O(1).fc) + STR$(VEC_O(2).p1), "solid DEPTH=0 TURN=25 TILT=0 DICE=6 7 FF102030 7"
i = VEC_read%("<svg xmlns='http://www.w3.org/2000/svg' width='320' height='200'><path d='M40.5 170.5L40.51 170.5' fill='none' stroke='#fff'/></svg>", 0, 0): VEC_nodes_of 1: check "a dot is read back", STR$(VEC_N) + STR$(VEC_NC), " 1 2"
i = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0): VEC_nodes_of 1: check "and again", STR$(VEC_N) + STR$(VEC_NC), " 1 2"


' --- where the stroke lies ---
VEC_clear 100, 100: i = VEC_new&(VEC_RECT, 0): setp 1, 20, 20, 40, 30: VEC_O(1).sk = VEC_P_FLAT: VEC_O(1).sw = 6
i = VEC_box%(1, -1, x1, y1, x2, y2): check "a stroke on the outline: its box", box4$(x1, y1, x2, y2), "17 17 63 53"
VEC_O(1).al = VEC_AL_OUT: i = VEC_box%(1, -1, x1, y1, x2, y2): check "outside", box4$(x1, y1, x2, y2), "14 14 66 56"
VEC_O(1).fk = VEC_P_NONE: check "outside: hit there only", STR$(VEC_hit%(1, 15, 30, .5, 0)) + STR$(VEC_hit%(1, 24, 30, .5, 0)), " 2 0"
VEC_O(1).al = VEC_AL_IN: i = VEC_box%(1, -1, x1, y1, x2, y2): check "inside", box4$(x1, y1, x2, y2), "20 20 60 50"
check "inside: hit there only", STR$(VEC_hit%(1, 15, 30, .5, 0)) + STR$(VEC_hit%(1, 24, 30, .5, 0)), " 0 2"
i = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0): check "kept in the SVG", STR$(VEC_O(1).al) + STR$(VEC_align%(1)), " 2 2"
check "not in a plain one", STR$(INSTR(VEC_svg$(0), "align")), " 0"
s = VEC_style$(1): VEC_O(1).al = 0: VEC_style_put 1, s, "": check "in the style", STR$(VEC_O(1).al), " 2"
VEC_to_path 1: VEC_nodes_of 1: VEC_ND(1).cl = 0: VEC_O(1).d = VEC_nodes$: check "an open line: on it", STR$(VEC_align%(1)) + STR$(VEC_O(1).al), " 0 2"
' --- patterns ---
img = _NEWIMAGE(3, 2, 32): _DEST img: PSET (0, 0), _RGB32(255, 0, 0): PSET (1, 0), _RGB32(0, 255, 0): PSET (2, 1), _RGBA32(0, 0, 255, 128): _DEST _CONSOLE
s = VPT_of$(img): i = VPT_get%(s): check "a picture as a pattern", STR$(i) + STR$(VPT_W) + STR$(VPT_H) + STR$(VPT_PX = VPT_pixels$(img)), "-1 3 2-1"
VEC_clear 100, 100: i = VEC_new&(VEC_RECT, 0): setp 1, 0, 0, 10, 10: VEC_O(1).fk = VEC_P_PAT: VEC_O(1).fg = s: VEC_O(1).fc = _RGBA32(255, 0, 0, 128)
VEC_mat_set m, 2, 0, 0, 2, 5, 6: VEC_apply 1, m: VPT_place VEC_O(1).fg: check "it moves with the object", VEC_mat_n$(VPT_M), "2 0 0 2 5 6"
s = VEC_svg$(0): check "in SVG: a <pattern>", STR$(INSTR(s, "<pattern id=" + CHR$(34) + "t1") > 0) + STR$(INSTR(s, "patternTransform=" + CHR$(34) + "matrix(2 0 0 2 5 6)") > 0) + STR$(INSTR(s, "fill=" + CHR$(34) + "url(#t1)") > 0), "-1-1-1"
i = VEC_read%(s, 0, 0): i = VPT_get%(VEC_O(1).fg): check "and back", STR$(VEC_O(1).fk) + STR$(_ALPHA32(VEC_O(1).fc)) + " " + VEC_mat_n$(VPT_M) + STR$(VPT_PX = VPT_pixels$(img)), " 3 128 2 0 0 2 5 6-1"
i = VEC_new&(VEC_RECT, 0): setp 2, 30, 30, 10, 10: VEC_style_put 2, VEC_style$(1), "": check "with the style", STR$(VEC_O(2).fk) + STR$(VEC_O(2).fg = VEC_O(1).fg), " 3-1"
s = VEC_svg$(0): check "one tile, one <pattern>", STR$(INSTR(INSTR(s, "<pattern ") + 9, s, "<pattern ")), " 0"
check "the same paint wherever it lies", STR$(VEC_same_paint%(VEC_P_PAT, 0, VEC_O(1).fg, VEC_P_PAT, 0, VPT_put$(VEC_O(1).fg), 0)), "-1"
s = "<svg xmlns='http://www.w3.org/2000/svg' width='100' height='100'><defs><pattern id='p' width='.5' height='.25'><image width='6' height='2' href='data:image/png;base64," + MID$(VEC_O(1).fg, INSTR(VEC_O(1).fg, "|") + 1) + "'/></pattern></defs><rect x='10' y='20' width='12' height='8' fill='url(#p)'/></svg>"
i = VEC_read%(s, 0, 0): i = VPT_get%(VEC_O(1).fg): check "a pattern in parts of the box", STR$(VEC_O(1).fk) + STR$(VPT_W) + STR$(VPT_H) + " " + VEC_mat_n$(VPT_M), " 3 3 2 2 0 0 1 10 20"
img2 = VPT_picture&(VEC_O(1).fg, 100, 100, 10, 20, 21, 27): _SOURCE img2: check "its tiles", HEX$(POINT(10, 20)) + " " + HEX$(POINT(17, 22)) + " " + HEX$(POINT(9, 20)) + " " + HEX$(POINT(13, 24)), "FFFF0000 FFFF0000 0 FF00FF00": _SOURCE 0
VPD_PLAIN = -1: VPD_begin 100, 100, 0: VPD_layer_begin 1: VPD_model: VPD_layer_end 1, "": s = VPD_end$("t", 0): check "PDF: a picture in the outline", STR$(INSTR(s, "re" + CHR$(10) + "W n") > 0) + STR$(INSTR(s, "/Subtype /Image /Width 14 /Height 10") > 0), "-1-1"
VPD_begin 100, 100, -1: VPD_layer_begin 1: VPD_model: VPD_layer_end 1, "": s = VPD_end$("t", 0): check "EPS too", STR$(INSTR(s, "clip newpath") > 0) + STR$(INSTR(s, "/ImageType 3") > 0), "-1-1"
' --- a brush as paint ---
s = VPT_marked$(VPT_of$(img), " B0"): check "a pattern marked as a brush", VPT_mark$(s) + STR$(VPT_along%(s)) + STR$(LEN(VPT_mark$(VPT_of$(img)))), " B0 0 0"
s = VPT_marked$(s, VPT_along_mark$(-2.5, 1)): i = VPT_along%(s): check "along the line", VPT_mark$(s) + STR$(VPT_along%(s)) + STR$(VPT_GAP) + STR$(VPT_FACE), " B1 -2.5 1-1-2.5 1"
check "its picture is whole", STR$(VPT_get%(s)) + STR$(VPT_PX = VPT_pixels$(img)), "-1-1"
VEC_mat_set VPT_M, 2, 0, 0, 2, 5, 6: s = VPT_put$(s): check "it stays marked when it is laid elsewhere", LEFT$(s, INSTR(s, "|")), "P2 0 0 2 5 6 B1 -2.5 1|"
VEC_clear 100, 100: i = VEC_new&(VEC_RECT, 0): setp 1, 10, 10, 40, 20: VEC_O(1).sk = VEC_P_PAT: VEC_O(1).sg = VPT_marked$(s, VPT_along_mark$(4, 0)): VEC_O(1).sw = 1
check "as wide as its brush", STR$(VPT_width#(1)), " 4"
VEC_mat_set m, 0, 3, -3, 0, 60, 0: VEC_apply 1, m: VPT_place VEC_O(1).sg: check "an object turned and scaled: the brush as it is", VEC_mat_n$(VPT_M), "2 0 0 2 5 6"
VEC_mat_set m, -1, 0, 0, 1, 60, 0: VEC_apply 1, m: VPT_place VEC_O(1).sg: check "mirrored: turned over", VEC_mat_n$(VPT_M), "2 0 0 -2 5 6"
s = VEC_O(1).sg: i = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0): check "kept in the SVG", STR$(VEC_O(1).sg = s) + " " + LEFT$(VEC_O(1).sg, INSTR(VEC_O(1).sg, "|")), "-1 P2 0 0 -2 5 6 B1 4 0|"
VEC_mat_set m, .8, .6, .6, -.8, 0, 0: VEC_apply 1, m: s = VEC_O(1).sg: i = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0): check "on a turned, mirrored rectangle too", STR$(VEC_O(1).sg = s), "-1"
check "not in a plain one", STR$(INSTR(VEC_svg$(0), "draw:")), " 0"
i = VEC_new&(VEC_RECT, 0): VEC_style_put 2, VEC_style$(1), "": check "with the style", STR$(VEC_O(2).sg = VEC_O(1).sg), "-1"
s = VPT_marked$(VPT_of$(img2), " B0"): check "another brush in its place", VPT_mark$(VPT_swap$(VEC_O(1).sg, s)) + STR$(LEN(VPT_mark$(VPT_swap$(VEC_O(1).sg, VPT_of$(img2))))), " B1 4 0 0"

' an origin of its own (TOOLS/ORIGIN): it goes along, in a group too, and is in the text
VEC_clear 100, 100: i = VEC_new&(VEC_RECT, 0): setp i, 10, 10, 20, 10: VEC_O(i).og = -1: VEC_O(i).gx = 10: VEC_O(i).gy = 20
VEC_mat_set m, 0, 1, -1, 0, 30, 0: VEC_apply 1, m: check "an object's origin turns with it", VEC_f$(VEC_O(1).gx) + " " + VEC_f$(VEC_O(1).gy), "10 10"
s = VEC_svg$(VEC_SVG_DRAW): VEC_O(1).og = 0: i = VEC_read%(s, 0, 0): check "it is in the text", STR$(VEC_O(1).og) + " " + VEC_f$(VEC_O(1).gx) + " " + VEC_f$(VEC_O(1).gy), "-1 10 10"
check "a plain SVG has none", STR$(INSTR(VEC_svg$(0), "origin")), " 0"
VEC_clear 100, 100: j = VEC_new&(VEC_GROUP, 0): VEC_O(j).og = -1: VEC_O(j).gx = 1: VEC_O(j).gy = 2: i = VEC_new&(VEC_RECT, VEC_O(j).id): setp i, 10, 10, 20, 10: VEC_O(i).og = -1: VEC_O(i).gx = 30: VEC_O(i).gy = 5
VEC_mat_set m, 1, 0, 0, 1, 3, 4: VEC_apply 1, m: check "a group's and the ones in it, once each", VEC_f$(VEC_O(1).gx) + " " + VEC_f$(VEC_O(1).gy) + " / " + VEC_f$(VEC_O(2).gx) + " " + VEC_f$(VEC_O(2).gy), "4 6 / 33 9"

' --- a fade of the fill's and the stroke's own ---
VEC_clear 100, 80
i = VEC_new&(VEC_RECT, 0): setp i, 10, 10, 20, 10
VEC_O(1).fk = VEC_P_FLAT: VEC_O(1).fc = _RGB32(255, 0, 0): VEC_O(1).sk = VEC_P_FLAT: VEC_O(1).sc = _RGB32(0, 0, 255): VEC_O(1).sw = 4
VEC_grad_get "L 10 10 30 10 0 0 0 1 0 0 1 0 0|0 #FFFFFFFF .5|1 #00FFFFFF .5": VEC_O(1).tf = VEC_grad$
VEC_G.y2 = 20: VEC_O(1).ts = VEC_grad$
s = VEC_O(1).tf: t = VEC_O(1).ts: ok = VEC_read%(VEC_svg$(VEC_SVG_DRAW), 0, 0)
check "fades of the sides: written and read", STR$(VEC_O(1).tf = s) + STR$(VEC_O(1).ts = t) + STR$(LEN(VEC_O(1).tg)) + STR$(s <> t), "-1-1 0-1"
VEC_mat_set m, 1, 0, 0, 1, 5, 7: VEC_apply 1, m: VEC_grad_get VEC_O(1).ts: x1 = VEC_G.x1: y1 = VEC_G.y2: VEC_mat_pt VEC_G.m, x1, y1
check "they move along", VEC_f$(x1) + " " + VEC_f$(y1), "15 27"
s = VEC_style_copy$(1): i = VEC_new&(VEC_RECT, 0): setp i, 50, 10, 40, 10: VEC_style_put 2, s, "": VEC_style_fit 2, s
VEC_grad_get VEC_O(2).tf: x1 = VEC_G.x1: y1 = VEC_G.y1: VEC_mat_pt VEC_G.m, x1, y1: x2 = VEC_G.x2: y2 = VEC_G.y2: VEC_mat_pt VEC_G.m, x2, y2
check "and with a copied style onto the other's box", box4$(x1, y1, x2, y2), "50 10 90 10"

PRINT _TRIM$(STR$(PASSES)); "/"; _TRIM$(STR$(PASSES + FAILS)); " pass"
SYSTEM -(FAILS > 0)

SUB smart (kind AS STRING, a AS DOUBLE, b AS DOUBLE, c AS DOUBLE, d AS DOUBLE, e AS DOUBLE, f AS DOUBLE, g AS DOUBLE, h AS DOUBLE)
    DIM i AS LONG
    VEC_clear 100, 100: i = VEC_new&(VEC_SMART, 0): VEC_O(i).nm2 = kind
    VEC_O(i).p1 = a: VEC_O(i).p2 = b: VEC_O(i).p3 = c: VEC_O(i).p4 = d: VEC_O(i).p5 = e: VEC_O(i).p6 = f: VEC_O(i).p7 = g: VEC_O(i).p8 = h
    IF VSH_bake%(i) THEN VEC_nodes_of i ELSE VEC_NC = 0
END SUB

FUNCTION vshBoxes$ ' the shape split: how many, each one's box (hundredths)
    DIM n AS INTEGER, k AS LONG, s AS STRING, x1 AS DOUBLE, y1 AS DOUBLE, x2 AS DOUBLE, y2 AS DOUBLE, r AS INTEGER
    n = VSH_split%(1): s = STR$(n)
    FOR k = 2 TO VEC_N
        r = VEC_box%(k, 0, x1, y1, x2, y2)
        s = s + _IIF(k = 2, ": ", " | ") + _TRIM$(STR$(_ROUND(x1 * 100) / 100)) + "," + _TRIM$(STR$(_ROUND(y1 * 100) / 100)) + " " + _TRIM$(STR$(_ROUND(x2 * 100) / 100)) + "," + _TRIM$(STR$(_ROUND(y2 * 100) / 100))
    NEXT k
    vshBoxes$ = s
END FUNCTION

SUB check (nm AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN
        PASSES = PASSES + 1
    ELSE
        FAILS = FAILS + 1: PRINT "FAIL "; nm: PRINT "   got  "; got: PRINT "   want "; want
    END IF
END SUB

FUNCTION hit1$ (x AS DOUBLE, y AS DOUBLE, tol AS DOUBLE, nth AS INTEGER)
    DIM w AS INTEGER, i AS LONG
    i = VEC_pick&(x, y, tol, nth, w): hit1$ = STR$(i) + STR$(w)
END FUNCTION

FUNCTION dq$ ' the path, numbers to three places
    DIM k AS LONG
    FOR k = 1 TO VEC_NC
        VEC_ND(k).x = q3#(VEC_ND(k).x): VEC_ND(k).y = q3#(VEC_ND(k).y): VEC_ND(k).ix = q3#(VEC_ND(k).ix): VEC_ND(k).iy = q3#(VEC_ND(k).iy): VEC_ND(k).ox = q3#(VEC_ND(k).ox): VEC_ND(k).oy = q3#(VEC_ND(k).oy)
    NEXT k
    dq$ = VEC_d$
END FUNCTION

FUNCTION freeoff# ' how far the path is from the circle 50, 50, 30 at most
    DIM k AS LONG, j AS LONG, q AS INTEGER, c(0 TO 7) AS DOUBLE, x AS DOUBLE, y AS DOUBLE, m AS DOUBLE
    FOR k = 1 TO VEC_NC
        j = k + 1: IF j > VEC_NC THEN j = 1
        c(0) = VEC_ND(k).x: c(1) = VEC_ND(k).y: c(2) = VEC_ND(k).ox: c(3) = VEC_ND(k).oy: c(4) = VEC_ND(j).ix: c(5) = VEC_ND(j).iy: c(6) = VEC_ND(j).x: c(7) = VEC_ND(j).y
        FOR q = 0 TO 20: VEC_cub_at c(), q / 20, x, y: m = _MAX(m, ABS(_HYPOT(x - 50, y - 50) - 30)): NEXT q
    NEXT k
    freeoff# = m
END FUNCTION

FUNCTION q3# (v AS DOUBLE)
    q3# = INT(v * 1000 + .5) / 1000
END FUNCTION

FUNCTION dround$ (d AS STRING)
    VEC_d_read d: dround$ = VEC_d$
END FUNCTION

SUB setp (i AS LONG, a AS DOUBLE, b AS DOUBLE, c AS DOUBLE, d AS DOUBLE)
    VEC_O(i).p1 = a: VEC_O(i).p2 = b: VEC_O(i).p3 = c: VEC_O(i).p4 = d
END SUB

FUNCTION idlist$
    DIM i AS LONG, s AS STRING
    FOR i = 1 TO VEC_N
        s = s + _IIF(i > 1, " ", "") + _TRIM$(STR$(VEC_O(i).id)) + ":" + MID$("PRESM   G", VEC_O(i).kind, 1) + _IIF(VEC_O(i).par, "/" + _TRIM$(STR$(VEC_O(i).par)), "")
    NEXT i
    idlist$ = s
END FUNCTION

FUNCTION box4$ (a AS DOUBLE, b AS DOUBLE, c AS DOUBLE, d AS DOUBLE)
    box4$ = VEC_f$(a) + " " + VEC_f$(b) + " " + VEC_f$(c) + " " + VEC_f$(d)
END FUNCTION
'$INCLUDE:'../../TOOLS/STR-LANG.BM'
'$INCLUDE:'../../TOOLS/DRAW-STR.BM'
'$INCLUDE:'../../TOOLS/VECTOR.BM'
'$INCLUDE:'../../TOOLS/VECTOR-PAT.BM'
'$INCLUDE:'../../TOOLS/VECTOR-NODES.BM'
'$INCLUDE:'../../TOOLS/VECTOR-SHAPES.BM'
'$INCLUDE:'../../TOOLS/VECTOR-PDF.BM'

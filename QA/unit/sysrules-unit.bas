' =============================================================================
' QA/unit/sysrules-unit.bas - headless unit test for CORE/SYSRULES.BM (SYSTEM
' RULES, PLANS/SYSTEM-RULES.md): rule keys, masks, the rules in words, the cell
' check (ZX Spectrum, C=64 hires / multicolour, MSX, VIC-20), the stroke fix-up
' and making a cell legal by least colour error.
' Build + run (no display):
'   ~/git/qb64pe/qb64pe -w -x -o sysrules-unit.run sysrules-unit.bas && env -u DISPLAY ./sysrules-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../CORE/SYSRULES.BI'
ON ERROR GOTO onErr

DIM SHARED ZXP(15) AS _UNSIGNED LONG, C64P(15) AS _UNSIGNED LONG
DIM SHARED CUR(255) AS INTEGER, BEF(255) AS INTEGER, CHG(255) AS INTEGER, FX(255) AS INTEGER
DIM zx AS SYSR_RULES, c64 AS SYSR_RULES, c64m AS SYSR_RULES, msx AS SYSR_RULES, vic AS SYSR_RULES
DIM fm AS STRING, i AS INTEGER, r AS INTEGER

' the ZX palette: 0-7 normal, 8-15 bright (BLACK BLUE RED MAGENTA GREEN CYAN YELLOW WHITE)
DATA 0,0,0, 1,0,206, 207,1,0, 207,1,206, 0,207,21, 1,207,207, 207,207,21, 207,207,207
DATA 0,0,0, 2,0,253, 255,2,1, 255,2,253, 0,255,28, 2,255,255, 255,255,29, 255,255,255
DIM rr AS INTEGER, gg AS INTEGER, bb AS INTEGER
FOR i = 0 TO 15: READ rr, gg, bb: ZXP(i) = _RGB32(rr, gg, bb): NEXT i
' C=64 (BLACK WHITE RED CYAN PURPLE GREEN BLUE YELLOW ORANGE BROWN LTRED DKGREY GREY LTGREEN LTBLUE LTGREY)
DATA 0,0,0, 255,255,255, 129,51,56, 117,206,200, 142,60,151, 86,172,77, 46,44,155, 237,241,113
DATA 142,80,41, 85,56,0, 196,108,113, 74,74,74, 123,123,123, 169,255,159, 112,109,235, 178,178,178
FOR i = 0 TO 15: READ rr, gg, bb: C64P(i) = _RGB32(rr, gg, bb): NEXT i

' -- masks --
ok SYSR_mask_text$(SYSR_mask_list$("0-7")) = "0-7", "mask: 0-7"
ok SYSR_mask_text$(SYSR_mask_list$("1-15")) = "1-15", "mask: 1-15"
ok SYSR_mask_text$(SYSR_mask_list$("6,0,2, 4-5")) = "0, 2, 4-6", "mask: a list, sorted and merged"
ok SYSR_mask_list$("") = SYSR_mask_all$, "mask: blank = all"
ok SYSR_in_mask%(SYSR_mask_list$("0-7"), 8) = 0 _ANDALSO SYSR_in_mask%(SYSR_mask_list$("0-7"), 7), "mask: 7 in, 8 out"
ok SYSR_in_mask%(SYSR_mask_all$, -1) = 0, "mask: -1 (transparent) is never in a mask"

' -- rule keys --
SYSR_rules_clear zx
ok SYSR_rules_key%(zx, "CELL", "8X8") _ANDALSO zx.kind = SYSR_KIND_CELL _ANDALSO zx.cellW = 8 _ANDALSO zx.cellH = 8, "keys: CELL=8X8"
ok SYSR_rules_key%(zx, "CELL_COLORS", "2") _ANDALSO zx.own = 2, "keys: CELL_COLORS=2"
ok SYSR_rules_key%(zx, "bright", "8") _ANDALSO zx.bright = 8, "keys: BRIGHT=8 (case ignored)"
ok SYSR_rules_key%(zx, "SHARED", "border") _ANDALSO SYSR_has_shared%(zx, "BORDER") _ANDALSO SYSR_has_shared%(zx, "BG") = 0, "keys: SHARED=BORDER"
ok SYSR_rules_key%(zx, "WIDTH", "256") = 0, "keys: WIDTH is not a rule key"
SYSR_rules_clear msx: r = SYSR_rules_key%(msx, "CELL", "8x1"): r = SYSR_rules_key%(msx, "CELL_PENS", "1-15")
ok msx.cellW = 8 _ANDALSO msx.cellH = 1, "keys: MSX CELL=8X1"
SYSR_rules_clear c64: r = SYSR_rules_key%(c64, "CELL", "8X8")
SYSR_rules_clear c64m: r = SYSR_rules_key%(c64m, "CELL", "8X8"): r = SYSR_rules_key%(c64m, "CELL_COLORS", "3"): r = SYSR_rules_key%(c64m, "SHARED", "BG,BORDER")
SYSR_rules_clear vic: r = SYSR_rules_key%(vic, "CELL", "8X8"): r = SYSR_rules_key%(vic, "CELL_COLORS", "1"): r = SYSR_rules_key%(vic, "CELL_PENS", "0-7"): r = SYSR_rules_key%(vic, "SHARED", "BG,BORDER,AUX")

' -- the rules in words --
ok SYSR_rules_text$(zx) = "8 x 8 cells, 2 colors each. A cell's colors are all bright or all not (black is either). Every cell may also use the screen's border color.", "text: ZX = " + SYSR_rules_text$(zx)
ok SYSR_rules_text$(vic) = "8 x 8 cells, 1 color each (colors 0-7). Every cell may also use the screen's background, border color and auxiliary color.", "text: VIC-20 = " + SYSR_rules_text$(vic)
DIM nr AS SYSR_RULES: SYSR_rules_clear nr
ok SYSR_rules_text$(nr) = "No colour rules.", "text: no rules"

' -- ZX cell check (8 px row cells for brevity: n = 8) --
fm = SYSR_mask_none$
cellset "0 0 2 2 0 0 2 2": ok SYSR_cell_ok%(zx, CUR(), 8, fm), "ZX: black + red is fine"
cellset "0 0 2 2 4 0 2 2": ok SYSR_cell_ok%(zx, CUR(), 8, fm) = 0, "ZX: a third colour breaks it"
cellset "8 8 2 2 0 0 2 2": ok SYSR_cell_ok%(zx, CUR(), 8, fm), "ZX: bright black is black"
cellset "10 10 4 4 10 4 4 4": ok SYSR_cell_ok%(zx, CUR(), 8, fm) = 0, "ZX: bright red + green breaks BRIGHT"
cellset "10 10 12 12 0 0 0 0": ok SYSR_cell_ok%(zx, CUR(), 8, fm) = 0, "ZX: 3 colours (black counts)"
cellset "10 10 12 12 12 12 12 12": ok SYSR_cell_ok%(zx, CUR(), 8, fm), "ZX: bright red + bright green"
cellset "10 10 -1 -1 8 8 -1 -1": ok SYSR_cell_ok%(zx, CUR(), 8, fm), "ZX: transparent counts for nothing"

' -- the stroke fix-up --
' red on black; the stroke paints green over two red pixels: every red becomes green
cellset "0 0 2 2 0 0 2 2": befset: cellset "0 0 4 4 0 0 2 2": chgset "0 0 1 1 0 0 0 0"
r = SYSR_cell_fix%(zx, CUR(), BEF(), CHG(), 8, fm, ZXP(), 16)
ok cellget$(8) = "0 0 4 4 0 0 4 4" _ANDALSO r, "fix: the colour painted over is replaced across the cell (" + cellget$(8) + ")"
' the stroke paints green over black: black is the colour covered, so black goes
cellset "0 0 2 2 0 0 2 2": befset: cellset "4 0 2 2 0 0 2 2": chgset "1 0 0 0 0 0 0 0"
r = SYSR_cell_fix%(zx, CUR(), BEF(), CHG(), 8, fm, ZXP(), 16)
ok cellget$(8) = "4 4 2 2 4 4 2 2", "fix: painting over the paper recolours the paper (" + cellget$(8) + ")"
' a legal stroke changes nothing else
cellset "0 0 2 2 0 0 2 2": befset: cellset "2 0 2 2 0 0 2 2": chgset "1 0 0 0 0 0 0 0"
r = SYSR_cell_fix%(zx, CUR(), BEF(), CHG(), 8, fm, ZXP(), 16)
ok cellget$(8) = "2 0 2 2 0 0 2 2" _ANDALSO r = 0, "fix: a legal stroke is left alone"
' BRIGHT: painting bright green into red / black turns the red bright
cellset "0 0 2 2 0 0 2 2": befset: cellset "12 0 2 2 0 0 2 2": chgset "1 0 0 0 0 0 0 0"
r = SYSR_cell_fix%(zx, CUR(), BEF(), CHG(), 8, fm, ZXP(), 16)
ok cellget$(8) = "12 12 10 10 12 12 10 10" _ANDALSO SYSR_cell_ok%(zx, CUR(), 8, fm), "fix: BRIGHT follows the stroke, then the paper goes (" + cellget$(8) + ")"
cellset "0 0 2 2 0 0 2 2": befset: cellset "0 0 10 2 0 0 2 2": chgset "0 0 1 0 0 0 0 0"
r = SYSR_cell_fix%(zx, CUR(), BEF(), CHG(), 8, fm, ZXP(), 16)
ok cellget$(8) = "0 0 10 10 0 0 10 10", "fix: bright red over red brightens the cell's red (" + cellget$(8) + ")"

' -- C=64 multicolour: the background is free --
fm = SYSR_mask_none$: SYSR_mask_set fm, 6, -1 ' background = blue
cellset "6 6 1 1 2 2 5 5": ok SYSR_cell_ok%(c64m, CUR(), 8, fm), "C64M: 3 colours + background"
cellset "6 6 1 1 2 2 5 7": ok SYSR_cell_ok%(c64m, CUR(), 8, fm) = 0, "C64M: a 4th colour breaks it"
cellset "6 6 1 1 2 2 5 5": befset: cellset "6 6 1 1 2 2 5 7": chgset "0 0 0 0 0 0 0 1"
r = SYSR_cell_fix%(c64m, CUR(), BEF(), CHG(), 8, fm, C64P(), 16)
ok cellget$(8) = "6 6 1 1 2 2 7 7", "C64M: yellow over green replaces the green (" + cellget$(8) + ")"
cellset "6 6 1 1 2 2 5 5": befset: cellset "7 6 1 1 2 2 5 5": chgset "1 0 0 0 0 0 0 0"
r = SYSR_cell_fix%(c64m, CUR(), BEF(), CHG(), 8, fm, C64P(), 16)
ok SYSR_cell_ok%(c64m, CUR(), 8, fm) _ANDALSO LEFT$(cellget$(8), 4) = "7 6 ", "C64M: over the background, the least used colour goes (" + cellget$(8) + ")"
fm = SYSR_mask_none$
cellset "0 0 1 1 0 0 1 1": befset: cellset "0 0 1 1 0 0 2 1": chgset "0 0 0 0 0 0 1 0"
r = SYSR_cell_fix%(c64, CUR(), BEF(), CHG(), 8, fm, C64P(), 16)
ok cellget$(8) = "0 0 2 2 0 0 2 2", "C64 hires: red over white turns the white red (" + cellget$(8) + ")"

' -- MSX: 8x1, entry 0 is transparent (not a pen) --
cellset "1 1 15 15 1 1 15 15": ok SYSR_cell_ok%(msx, CUR(), 8, fm), "MSX: black + white"
cellset "0 0 15 15 0 0 15 15": ok SYSR_cell_ok%(msx, CUR(), 8, fm) = 0, "MSX: entry 0 is not a colour of its own"

' -- VIC-20: one pen 0-7, plus the screen's colours --
fm = SYSR_mask_none$: SYSR_mask_set fm, 1, -1 ' background = white
cellset "1 1 5 5 1 1 5 5": ok SYSR_cell_ok%(vic, CUR(), 8, fm), "VIC: green on the white background"
cellset "1 1 5 5 1 1 2 5": ok SYSR_cell_ok%(vic, CUR(), 8, fm) = 0, "VIC: a second pen breaks it"
cellset "1 1 9 9 1 1 9 9": ok SYSR_cell_ok%(vic, CUR(), 8, fm) = 0, "VIC: 8-15 cannot be a pen"
cellset "1 1 5 5 1 1 5 5": befset: cellset "2 1 5 5 1 1 5 5": chgset "1 0 0 0 0 0 0 0"
r = SYSR_cell_fix%(vic, CUR(), BEF(), CHG(), 8, fm, C64P(), 16)
ok cellget$(8) = "2 1 2 2 1 1 2 2", "VIC: red over the background makes the cell's pen red (" + cellget$(8) + ")"
cellset "1 1 5 5 1 1 5 5": befset: cellset "1 1 9 5 1 1 5 5": chgset "0 0 1 0 0 0 0 0"
r = SYSR_cell_fix%(vic, CUR(), BEF(), CHG(), 8, fm, C64P(), 16)
ok SYSR_cell_ok%(vic, CUR(), 8, fm), "VIC: a pen 8-15 becomes its nearest 0-7 (" + cellget$(8) + ")"

' -- making a cell legal: least colour error --
fm = SYSR_mask_none$
' mostly black, some white, one blue pixel: keeps black + white, blue -> black (nearest)
cellset "0 0 0 0 7 7 7 1": SYSR_cell_legal zx, CUR(), 8, fm, ZXP(), 16
ok cellget$(8) = "0 0 0 0 7 7 7 0", "legal: least error keeps black + white (" + cellget$(8) + ")"
' bright red + green + black: one brightness, 2 colours
cellset "10 10 10 4 4 4 0 0": SYSR_cell_legal zx, CUR(), 8, fm, ZXP(), 16
ok SYSR_cell_ok%(zx, CUR(), 8, fm), "legal: a ZX cell keeps the rules (" + cellget$(8) + ")"
' the stroke alone brings 3 colours: fix falls back to legal
cellset "0 0 0 0 0 0 0 0": befset: cellset "2 4 6 0 0 0 0 0": chgset "1 1 1 0 0 0 0 0"
r = SYSR_cell_fix%(zx, CUR(), BEF(), CHG(), 8, fm, ZXP(), 16)
ok SYSR_cell_ok%(zx, CUR(), 8, fm), "fix: a 3-colour stroke ends legal (" + cellget$(8) + ")"
' a full 8x8 ZX cell: 64 pixels
FOR i = 0 TO 63: CUR(i) = _IIF(i MOD 3 = 0, 2, _IIF(i MOD 3 = 1, 4, 7)): NEXT i
SYSR_cell_legal zx, CUR(), 64, fm, ZXP(), 16
ok SYSR_cell_ok%(zx, CUR(), 64, fm), "legal: a 64-pixel cell of 3 colours ends legal"

' -- MAKE LEGAL: fixed pixels (what shows from behind) count and stay --
' blue behind half the cell; red, green, white on top: blue is kept, one more
cellset "1 1 1 1 2 2 4 7": FOR i = 0 TO 7: FX(i) = (i < 4): NEXT i
SYSR_cell_legal_fx zx, CUR(), FX(), 8, fm, ZXP(), 16
ok LEFT$(cellget$(8), 7) = "1 1 1 1" _ANDALSO SYSR_cell_ok%(zx, CUR(), 8, fm), "legal fx: the blue behind stays, the cell keeps the rules (" + cellget$(8) + ")"
' three colours behind already break it: they stay as they are, the rest goes least error
cellset "1 2 4 0 7 7 7 7": FOR i = 0 TO 7: FX(i) = (i < 3): NEXT i
SYSR_cell_legal_fx zx, CUR(), FX(), 8, fm, ZXP(), 16
ok LEFT$(cellget$(8), 5) = "1 2 4", "legal fx: fixed pixels never change (" + cellget$(8) + ")"
' a photo's cell: 64 pixels of 16 colours ends legal, fast
FOR i = 0 TO 63: CUR(i) = i MOD 16: FX(i) = 0: NEXT i
SYSR_cell_legal_fx zx, CUR(), FX(), 64, fm, ZXP(), 16
ok SYSR_cell_ok%(zx, CUR(), 64, fm), "legal fx: a 16-colour cell ends legal (" + LEFT$(cellget$(16), 40) + ")"
FOR i = 0 TO 255: FX(i) = 0: NEXT i

' -- key blobs (a .nip preset's / a .draw's system keys) --
DIM kb AS STRING, kr AS SYSR_RULES
kb = SYSR_kv_put$("", "system", "ZX SPECTRUM")
kb = SYSR_kv_put$(kb, "CELL", "8X8")
kb = SYSR_kv_put$(kb, "RULES", "1")
kb = SYSR_kv_put$(kb, "BRIGHT", "8")
ok kb = "SYSTEM=ZX SPECTRUM" + CHR$(10) + "CELL=8X8" + CHR$(10) + "RULES=1" + CHR$(10) + "BRIGHT=8" + CHR$(10), "kv: keys added in order, names uppercased"
kb = SYSR_kv_put$(kb, "rules", "0")
ok SYSR_kv_get$(kb, "RULES") = "0" _ANDALSO INSTR(kb, "RULES=0" + CHR$(10) + "BRIGHT") > 0, "kv: a key set again keeps its place"
kb = SYSR_kv_put$(kb, "CELL", "")
ok SYSR_kv_get$(kb, "CELL") = "" _ANDALSO INSTR(kb, "CELL") = 0, "kv: an empty value takes the key out"
ok SYSR_kv_pen%(kb, "BORDER_PEN") = -1, "kv: an unset pen is -1"
kb = SYSR_kv_put$(kb, "BORDER_PEN", "7")
ok SYSR_kv_pen%(kb, "border_pen") = 7, "kv: a pen reads back"
kb = SYSR_kv_put$(kb, "CELL", "8X8") + "CELL_COLORS=2" + CHR$(10) + "SHARED=BG" + CHR$(10)
SYSR_rules_load kr, kb
ok kr.kind = SYSR_KIND_CELL _ANDALSO kr.cellW = 8 _ANDALSO kr.bright = 8 _ANDALSO SYSR_has_shared%(kr, "BG"), "kv: rules load from a blob"
ok SYSR_is_key%("cell_pens") _ANDALSO SYSR_is_key%("SYSTEM") _ANDALSO SYSR_is_key%("WIDTH") = 0, "kv: which keys are system keys"
SYSR_rules_load kr, ""
ok kr.kind = SYSR_KIND_NONE, "kv: an empty blob is no rules"

' -- PALETTE systems (COLORS / LEVELS) --
DIM st AS SYSR_RULES, gb AS SYSR_RULES
SYSR_rules_load st, "SYSTEM=ATARI ST LOW" + CHR$(10) + "COLORS=16" + CHR$(10) + "LEVELS=8" + CHR$(10)
ok st.kind = SYSR_KIND_PALETTE _ANDALSO st.colors = 16 _ANDALSO st.levels = 8, "palette: COLORS + LEVELS make a PALETTE system"
ok SYSR_rules_text$(st) = "Up to 16 colors on screen at once, out of 512 (8 levels each of red, green and blue).", "palette: ST in words [" + SYSR_rules_text$(st) + "]"
SYSR_rules_load gb, "COLORS=4" + CHR$(10)
ok gb.kind = SYSR_KIND_PALETTE _ANDALSO gb.levels = 0 _ANDALSO SYSR_rules_text$(gb) = "Up to 4 colors on screen at once, from the palette.", "palette: COLORS alone, a fixed palette [" + SYSR_rules_text$(gb) + "]"
SYSR_rules_load kr, "COLORS=16" + CHR$(10) + "CELL=8X8" + CHR$(10)
ok kr.kind = SYSR_KIND_CELL, "palette: CELL wins over COLORS"
ok SYSR_is_key%("colors") _ANDALSO SYSR_is_key%("LEVELS"), "palette: COLORS / LEVELS are system keys"
ok SYSR_level%(100, 8) = 109 _ANDALSO SYSR_level%(0, 8) = 0 _ANDALSO SYSR_level%(255, 8) = 255 _ANDALSO SYSR_level%(20, 8) = 36, "levels: 8 a gun (0 36 73 109 ... 255)"
ok SYSR_level%(100, 16) = 102 _ANDALSO SYSR_level%(100, 3) = 128 _ANDALSO SYSR_level%(100, 0) = 100, "levels: 16 (steps of 17), 3 (0 128 255), none"
ok SYSR_on_levels%(_RGB32(36, 255, 0), 8) _ANDALSO SYSR_on_levels%(_RGB32(37, 255, 0), 8) = 0, "levels: on / off the ST's"
' keep 2 of 4 used entries: black 100, white 90, near-white 80, red 5 -> black + one of the whites
DIM kp(3) AS _UNSIGNED LONG, kc(3) AS LONG, km AS STRING, nk AS INTEGER
kp(0) = _RGB32(0, 0, 0): kp(1) = _RGB32(255, 255, 255): kp(2) = _RGB32(240, 240, 240): kp(3) = _RGB32(255, 0, 0)
kc(0) = 100: kc(1) = 90: kc(2) = 80: kc(3) = 5
km = SYSR_keep_colors$(kp(), 4, kc(), 2, SYSR_mask_all$, nk)
ok nk = 2 _ANDALSO SYSR_in_mask%(km, 0) _ANDALSO (SYSR_in_mask%(km, 1) _ORELSE SYSR_in_mask%(km, 2)) _ANDALSO SYSR_in_mask%(km, 3) = 0, "keep: 2 of 4 by least error (black + a white) [" + LEFT$(km, 4) + "]"
km = SYSR_keep_colors$(kp(), 4, kc(), 3, SYSR_mask_all$, nk)
ok nk = 3 _ANDALSO SYSR_in_mask%(km, 3), "keep: 3 of 4 - red, far from the rest, beats the second white [" + LEFT$(km, 4) + "]"
km = SYSR_keep_colors$(kp(), 4, kc(), 8, SYSR_mask_all$, nk)
ok nk = 4, "keep: no more used than allowed - all kept"
kc(3) = 0: km = SYSR_keep_colors$(kp(), 4, kc(), 8, SYSR_mask_list$("0-1"), nk)
ok nk = 2 _ANDALSO SYSR_in_mask%(km, 2) = 0, "keep: only entries in the mask"
' median cut: two clusters (reds, blues) into 2 colours at 8 levels
DIM mc(5) AS _UNSIGNED LONG, mcn(5) AS LONG, mo(255) AS _UNSIGNED LONG, nmo AS INTEGER
mc(0) = _RGB32(250, 10, 10): mc(1) = _RGB32(230, 20, 0): mc(2) = _RGB32(240, 0, 20)
mc(3) = _RGB32(10, 10, 250): mc(4) = _RGB32(0, 20, 230): mc(5) = _RGB32(20, 0, 240)
FOR i = 0 TO 5: mcn(i) = 10: NEXT i
nmo = SYSR_median_cut%(mc(), mcn(), 6, 2, 8, mo())
ok nmo = 2 _ANDALSO SYSR_on_levels%(mo(0), 8) _ANDALSO SYSR_on_levels%(mo(1), 8) _ANDALSO ((_RED32(mo(0)) > 200 _ANDALSO _BLUE32(mo(1)) > 200) _ORELSE (_BLUE32(mo(0)) > 200 _ANDALSO _RED32(mo(1)) > 200)), "median cut: a red and a blue, at the ST's levels [" + HEX$(mo(0)) + " " + HEX$(mo(1)) + "]"
nmo = SYSR_median_cut%(mc(), mcn(), 6, 16, 8, mo())
ok nmo >= 2 _ANDALSO nmo <= 6, "median cut: no more colours than the picture has, once each [" + STR$(nmo) + "]"
nmo = SYSR_median_cut%(mc(), mcn(), 6, 1, 0, mo())
ok nmo = 1 _ANDALSO _RED32(mo(0)) > 100 _ANDALSO _BLUE32(mo(0)) > 100, "median cut: one colour = the middle of them all [" + HEX$(mo(0)) + "]"

PRINT: PRINT PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1 ELSE SYSTEM 0

onErr:
PRINT "ERROR"; ERR; "at line"; _ERRORLINE; ": "; _ERRORMESSAGE$; " ("; _INCLERRORFILE$; _INCLERRORLINE; ")"
SYSTEM 1

SUB ok (cond AS INTEGER, what AS STRING)
    IF cond THEN
        PASSES = PASSES + 1: PRINT "PASS "; what
    ELSE
        FAILS = FAILS + 1: PRINT "FAIL "; what
    END IF
END SUB

' "0 0 2 2 ..." -> CUR()
SUB cellset (s AS STRING)
    DIM p AS LONG, q AS LONG, n AS INTEGER, t AS STRING
    t = _TRIM$(s) + " "
    p = 1
    DO WHILE p <= LEN(t)
        q = INSTR(p, t, " ")
        IF q > p THEN CUR(n) = VAL(MID$(t, p, q - p)): n = n + 1
        p = q + 1
    LOOP
END SUB

SUB befset ()
    DIM i AS INTEGER
    FOR i = 0 TO 255: BEF(i) = CUR(i): NEXT i
END SUB

SUB chgset (s AS STRING)
    DIM p AS LONG, q AS LONG, n AS INTEGER, t AS STRING
    t = _TRIM$(s) + " "
    p = 1
    DO WHILE p <= LEN(t)
        q = INSTR(p, t, " ")
        IF q > p THEN CHG(n) = (VAL(MID$(t, p, q - p)) <> 0): n = n + 1
        p = q + 1
    LOOP
END SUB

FUNCTION cellget$ (n AS INTEGER)
    DIM i AS INTEGER, s AS STRING
    FOR i = 0 TO n - 1
        s = s + _IIF(i, " ", "") + _TRIM$(STR$(CUR(i)))
    NEXT i
    cellget$ = s
END FUNCTION

'$INCLUDE:'../../CORE/SYSRULES.BM'

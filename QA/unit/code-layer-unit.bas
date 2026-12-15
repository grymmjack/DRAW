' =============================================================================
' QA/unit/code-layer-unit.bas - headless unit test for TOOLS/CODE-LAYER.BM, the
' pure part of code layers (PLANS/CODE-LAYER.md): the .draw.bas name rule, the
' magic comment directives, validation, ADD TO SOURCE, the compiler log's first
' error and the embed rules. Build + run:
'   ~/git/qb64pe/qb64pe -w -x -o code-layer-unit.run code-layer-unit.bas && ./code-layer-unit.run
' With an argument, also writes the ADD TO SOURCE result of a sample program to
' that path (compile it to check the patch builds). Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../TOOLS/CODE-LAYER.BI'

DIM d AS CODEL_DIRECTIVES, s AS STRING, p AS STRING, nl AS STRING, q AS STRING
nl = CHR$(10): q = CHR$(34)

' --- names ---
check "name lower", STR$(CODEL_is_code_name%("plasma.draw.bas")), STR$(-1)
check "name upper", STR$(CODEL_is_code_name%("/a/b/PLASMA.DRAW.BAS")), STR$(-1)
check "name mixed", STR$(CODEL_is_code_name%("x.Draw.Bas")), STR$(-1)
check "plain .bas", STR$(CODEL_is_code_name%("plasma.bas")), STR$(0)
check "drawbas no dot", STR$(CODEL_is_code_name%("plasmadraw.bas")), STR$(0)

' --- directives ---
s = "' hello" + nl + "'$DRAW:LAYER" + nl + "OUTPUT$ = COMMAND$(1)" + nl
CODEL_parse s, d
check "layer seen", STR$(d.isLayer), STR$(-1)
check "output seen", STR$(d.hasOutput), STR$(-1)
check "no refresh = inherit", STR$(d.refreshSet), STR$(0)
check "no embed = inherit", STR$(d.embedSet), STR$(0)
check "overrides default allow", STR$(d.overrides), STR$(CODEL_OVR_ALLOW)

s = " '$DRAW:LAYER" + nl + "PRINT 1" + nl
CODEL_parse s, d
check "indented directive ignored (column 1 only)", STR$(d.isLayer), STR$(0)
check "no OUTPUT$", STR$(d.hasOutput), STR$(0)
s = "'$draw:layer" + nl
CODEL_parse s, d
check "directive any case", STR$(d.isLayer), STR$(-1)

s = "'$DRAW:REFRESH AUTO, EVERY 5" + nl + "'$DRAW:EMBED 'AUTO, SIZE < 1024KB, NETWORK'" + nl + "'$DRAW:OVERRIDES DENY" + nl + "'$DRAW:SIZE 320x200" + nl
CODEL_parse s, d
check "refresh set", STR$(d.refreshSet), STR$(-1)
check "refresh AUTO+EVERY", STR$(d.refresh), STR$(CODEL_RF_AUTO OR CODEL_RF_EVERY)
check "refresh every 5", STR$(d.refreshSecs), STR$(5)
check "embed mask", STR$(d.embed), STR$(CODEL_EM_AUTO OR CODEL_EM_SIZE OR CODEL_EM_NETWORK)
check "embed kb", STR$(d.embedKB), STR$(1024)
check "overrides deny", STR$(d.overrides), STR$(CODEL_OVR_DENY)
check "size w (WxH)", STR$(d.sizeW), STR$(320)
check "size h (WxH)", STR$(d.sizeH), STR$(200)

s = "'$DRAW:REFRESH MANUAL" + nl + "'$DRAW:EMBED SIZE<64 KB" + nl + "'$DRAW:SIZE 64 48 ' small" + nl
CODEL_parse s, d
check "refresh manual = set, 0", STR$(d.refreshSet) + STR$(d.refresh), STR$(-1) + STR$(0)
check "embed SIZE<64 KB", STR$(d.embed) + STR$(d.embedKB), STR$(CODEL_EM_SIZE) + STR$(64)
check "size w h + comment", STR$(d.sizeW) + STR$(d.sizeH), STR$(64) + STR$(48)
s = "'$DRAW:REFRESH EVERY" + nl
CODEL_parse s, d
check "EVERY without n is not EVERY", STR$(d.refresh), STR$(0)

' --- the OUTPUT$ check ---
CODEL_parse "PRINT " + q + "OUTPUT$ = x" + q + nl, d
check "OUTPUT$ in a string is not code", STR$(d.hasOutput), STR$(0)
CODEL_parse "' OUTPUT$ = 1" + nl, d
check "OUTPUT$ in a comment is not code", STR$(d.hasOutput), STR$(0)
CODEL_parse "PRINT 1 ' OUTPUT$ = 1" + nl, d
check "OUTPUT$ in a trailing comment", STR$(d.hasOutput), STR$(0)
CODEL_parse "MY_OUTPUT$ = " + q + "a" + q + nl, d
check "MY_OUTPUT$ is another name", STR$(d.hasOutput), STR$(0)
CODEL_parse "x = 1: output$=command$(1)" + nl, d
check "lower case, after a colon", STR$(d.hasOutput), STR$(-1)
CODEL_parse "_SAVEIMAGE DRAW_OUTPUT, i&, " + q + "PNG" + q + nl, d
check "DRAW_OUTPUT (the include) counts", STR$(d.hasOutput), STR$(-1)

' --- validation ---
CODEL_parse "PRINT 1" + nl, d
check "problems: all", STR$(CODEL_problems%("a.bas", d)), STR$(CODEL_BAD_NAME OR CODEL_BAD_LAYER OR CODEL_BAD_OUTPUT)
check "problem text", CODEL_problem_text$(CODEL_BAD_LAYER OR CODEL_BAD_OUTPUT), "- is not a valid code layer" + nl + "  (missing '$DRAW:LAYER magic comment directive)" + nl + "- is missing OUTPUT$ RGBA 32bit image render file"
CODEL_parse "'$DRAW:LAYER" + nl + "OUTPUT$ = COMMAND$(1)" + nl, d
check "valid", STR$(CODEL_problems%("a.draw.bas", d)), STR$(0)

' --- effects ('$DRAW:EFFECT) ---
CODEL_parse "'$DRAW:EFFECT" + nl + "OUTPUT$ = COMMAND$(1)" + nl, d
check "effect seen", STR$(d.isEffect), STR$(-1)
check "an effect is no layer", STR$(d.isLayer), STR$(0)
check "valid effect", STR$(CODEL_fx_problems%("blur.draw.bas", d)), STR$(0)
check "an effect: not a layer", STR$(CODEL_problems%("blur.draw.bas", d)), STR$(CODEL_BAD_LAYER)
CODEL_parse "'$DRAW:LAYER" + nl + "OUTPUT$ = COMMAND$(1)" + nl, d
check "a layer: not an effect", STR$(CODEL_fx_problems%("a.bas", d)), STR$(CODEL_BAD_NAME OR CODEL_BAD_EFFECT)
check "effect problem text", CODEL_problem_text$(CODEL_BAD_EFFECT), "- is not an effect" + nl + "  (missing '$DRAW:EFFECT magic comment directive)"

' --- ADD TO SOURCE ---
s = "OUTPUT$ = COMMAND$(1)" + nl + "PRINT 1" + nl
p = CODEL_add_to_source$(s)
check "only the LAYER line added", p, "'$DRAW:LAYER" + nl + s
CODEL_parse p, d
check "patched: valid", STR$(CODEL_problems%("x.draw.bas", d)), STR$(0)
check "valid source unchanged", CODEL_add_to_source$(p), p

s = "' my plasma" + nl + "OPTION _EXPLICIT" + nl + "DIM i AS LONG" + nl + "FOR i = 1 TO 3: dot i: NEXT" + nl + "END" + nl + nl + "' a dot" + nl + "SUB dot (n AS LONG)" + nl + "    PSET (n, n), _RGB32(255, 0, 0)" + nl + "END SUB" + nl
p = CODEL_add_to_source$(s)
CODEL_parse p, d
check "full patch: valid", STR$(CODEL_problems%("x.draw.bas", d)), STR$(0)
check "header after OPTION", STR$(INSTR(p, "OPTION _EXPLICIT" + nl + "''''") > 0), STR$(-1)
check "footer before END", STR$(INSTR(p, "SYSTEM 0" + nl + STRING$(79, "'") + nl + "END" + nl) > 0), STR$(-1)
check "SUB after the footer", STR$(INSTR(p, "SYSTEM 0") < INSTR(p, "' a dot")), STR$(-1)
check "no line lost", STR$(INSTR(p, "    PSET (n, n), _RGB32(255, 0, 0)" + nl + "END SUB" + nl) > 0), STR$(-1)
check "one $CONSOLE:ONLY", STR$(INSTR(p, "$CONSOLE:ONLY") > 0 _ANDALSO INSTR(INSTR(p, "$CONSOLE:ONLY") + 1, p, "$CONSOLE:ONLY") = 0), STR$(-1)
IF LEN(COMMAND$(1)) THEN
    OPEN COMMAND$(1) FOR OUTPUT AS #1: PRINT #1, p;: CLOSE #1
END IF

s = "$CONSOLE:ONLY" + CHR$(13) + nl + "PRINT 1" + CHR$(13) + nl
p = CODEL_add_to_source$(s)
check "CRLF kept", STR$(INSTR(p, "_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, " + q + "PNG" + q + CHR$(13) + nl) > 0), STR$(-1)
check "$CONSOLE:ONLY not doubled", STR$(INSTR(INSTR(p, "$CONSOLE:ONLY") + 1, p, "$CONSOLE:ONLY")), STR$(0)
check "footer at the end", RIGHT$(p, 20), RIGHT$(CODEL_footer$(CHR$(13) + nl), 20)

' --- hash ---
check "hash", CODEL_hash$("abc"), "900150983cd24fb0d6963f7d28e17f72"
s = "'$INCLUDE:'A.BM'" + nl + "  REM $INCLUDE: 'sub/B.BI'  " + CHR$(13) + nl + "PRINT 1 ' $INCLUDE:'NO.BM'" + nl + "'$include:'c.bm'"
check "includes", CODEL_includes$(s), "A.BM" + nl + "sub/B.BI" + nl + "c.bm" + nl
check "no includes", CODEL_includes$("PRINT 1" + nl + "' a comment"), ""

' --- compiler log ---
s = "QB64-PE Compiler V4.8.0" + nl + nl + "Beginning C++ output from QB64 code... " + nl + "[....    ] 8%" + CHR$(27) + "[A" + nl + CHR$(27) + "[38;5;9mExpected variable/value after '+'" + nl + "Caused by (or after):PRINT A +" + nl + "LINE 4:PRINT a +" + nl
check "first error (QB64)", CODEL_first_error$(s), "LINE 4: Expected variable/value after '+'"
s = "Beginning C++ output from QB64 code... " + nl + "Compiling C++ code into executable..." + nl + "main.cpp:12: error: boom" + nl + "ERROR: C++ compilation failed." + nl
check "first error (C++)", CODEL_first_error$(s), "main.cpp:12: error: boom"
check "first error (empty)", CODEL_first_error$(""), ""

' --- embed rules ---
check "auto embeds", STR$(CODEL_should_embed%(CODEL_EM_AUTO, 0, 5000, 0, 0)), STR$(-1)
check "auto, under size", STR$(CODEL_should_embed%(CODEL_EM_AUTO OR CODEL_EM_SIZE, 10, 5000, 0, 0)), STR$(-1)
check "auto, over size", STR$(CODEL_should_embed%(CODEL_EM_AUTO OR CODEL_EM_SIZE, 4, 5000, 0, 0)), STR$(0)
check "over size but network", STR$(CODEL_should_embed%(CODEL_EM_AUTO OR CODEL_EM_SIZE OR CODEL_EM_NETWORK, 4, 5000, -1, 0)), STR$(-1)
check "manual, not ticked", STR$(CODEL_should_embed%(CODEL_EM_MANUAL, 0, 10, 0, 0)), STR$(0)
check "manual, ticked", STR$(CODEL_should_embed%(CODEL_EM_MANUAL, 0, 10, 0, 1)), STR$(-1)
check "auto, unticked", STR$(CODEL_should_embed%(CODEL_EM_AUTO OR CODEL_EM_NETWORK, 0, 10, -1, 2)), STR$(0)
check "network alone, local", STR$(CODEL_should_embed%(CODEL_EM_NETWORK, 0, 10, 0, 0)), STR$(0)

PRINT
PRINT PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1 ELSE SYSTEM 0

SUB check (what AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN
        PASSES = PASSES + 1
    ELSE
        FAILS = FAILS + 1
        PRINT "FAIL: "; what
        PRINT "   got:  ["; got; "]"
        PRINT "   want: ["; want; "]"
    END IF
END SUB

'$INCLUDE:'../../TOOLS/CODE-LAYER.BM'

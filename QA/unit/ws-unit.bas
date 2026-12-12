' =============================================================================
' QA/unit/ws-unit.bas - headless unit test for CFG/WORKSPACE.BM (scan, user
' override, BASED_ON inheritance + cycles, key normalization, lists). Run from
' the repo root so ASSETS/WORKSPACES resolves:
'   ~/git/qb64pe/qb64pe -w -x -o QA/unit/ws-unit.run QA/unit/ws-unit.bas && QA/unit/ws-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
CONST TRUE = -1, FALSE = 0
DIM SHARED PATHS_DATA_DIR AS STRING
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
' what CFG/WORKSPACE.BM reads from the rest of DRAW (CORE/HELPERS.BI, CFG/CONFIG.BI)
CONST MOD_CTRL = 1, MOD_SHIFT = 2, MOD_ALT = 4
TYPE WSU_CFG
    WORKSPACE_HOME AS STRING
END TYPE
DIM SHARED CFG AS WSU_CFG
CFG.WORKSPACE_HOME = "default" ' (the plain Default is home: listed, as the checks below expect)
'$INCLUDE:'../../CFG/WORKSPACE.BI'

DIM tmpRoot AS STRING, ud AS STRING, fh AS INTEGER, i AS INTEGER
CHDIR _STARTDIR$ ' QB64 starts in the exe's folder; ASSETS/ is relative to the repo root
tmpRoot = _CWD$ + "/QA/unit/ws-unit-tmp"
IF _DIREXISTS(tmpRoot) = 0 THEN MKDIR tmpRoot
ud = tmpRoot + "/WORKSPACES"
IF _DIREXISTS(ud) = 0 THEN MKDIR ud
PATHS_DATA_DIR = tmpRoot + "/"

' user override of a built-in + a child + a cycle pair
fh = FREEFILE: OPEN ud + "/simple.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "NAME=My Simple": PRINT #fh, "[CHROME]": PRINT #fh, "MENUBAR=HIDE   ; inline note"
CLOSE #fh
fh = FREEFILE: OPEN ud + "/child.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "NAME=Child": PRINT #fh, "BASED_ON=Annotate"
PRINT #fh, "[CHROME]": PRINT #fh, "LAYER_PANEL=SHOW"
PRINT #fh, "[KEYS]": PRINT #fh, "q=rect"
PRINT #fh, "[START]": PRINT #fh, "FG=#00FF00"
CLOSE #fh
fh = FREEFILE: OPEN ud + "/loopa.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "BASED_ON=loopb": PRINT #fh, "[CHROME]": PRINT #fh, "PREVIEW=SHOW"
CLOSE #fh
fh = FREEFILE: OPEN ud + "/loopb.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "BASED_ON=loopa": PRINT #fh, "[CHROME]": PRINT #fh, "DRAWER=SHOW"
CLOSE #fh

WS_scan
DIM nBuiltin AS INTEGER, bf AS STRING
bf = _FILES$("ASSETS/WORKSPACES/*.workspace")
DO WHILE LEN(bf): nBuiltin = nBuiltin + 1: bf = _FILES$: LOOP
' Default (its file fills slot 1) + Current + the other built-ins (simple among them) + child loopa loopb
CHECK WS_COUNT = nBuiltin + 4, "built-ins + current + child loopa loopb:" + STR$(nBuiltin + 4) + ", got" + STR$(WS_COUNT)
CHECK WS_LIST(1).id = "default", "default listed first"
CHECK WS_LIST(2).id = WS_CURRENT_ID$, "current listed second"
CHECK WS_LIST(2).fpath = "" AND WS_LIST(2).title = "Current", "current is virtual (no file) until something is kept there"
CHECK WS_resolve%("current"), "a virtual current resolves (empty overlay)"
FOR i = 4 TO WS_COUNT
    CHECK UCASE$(WS_LIST(i - 1).title) <= UCASE$(WS_LIST(i).title), "sorted by title at" + STR$(i)
NEXT i
CHECK WS_find%("ANNOTATE") > 0, "find by id, any case"
CHECK WS_find%("annotate.workspace") = WS_find%("annotate"), "find tolerates the extension"
CHECK WS_find%("My Simple") = WS_find%("simple"), "find by title"
CHECK WS_find%("nope") = 0, "missing -> 0"
CHECK WS_LIST(WS_find%("simple")).userFile AND WS_LIST(WS_find%("simple")).builtin, "simple: user overrides built-in"
CHECK WS_LIST(WS_find%("simple")).title = "My Simple", "user header wins"
CHECK WS_is_default%("Default"), "is_default"

' a real current.workspace (named anything) stays second, titled Current
fh = FREEFILE: OPEN ud + "/current.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "NAME=Aardvark": PRINT #fh, "[CHROME]": PRINT #fh, "PREVIEW=SHOW"
CLOSE #fh
WS_scan
CHECK WS_COUNT = nBuiltin + 4, "a current file is not listed twice, got" + STR$(WS_COUNT)
CHECK WS_LIST(2).id = WS_CURRENT_ID$ AND WS_LIST(2).userFile, "current file listed second"
CHECK WS_LIST(2).title = "Current", "current keeps its title"
KILL ud + "/current.workspace"
WS_scan

' default resolves to an empty overlay
CHECK WS_resolve%("default"), "resolve default"
CHECK WS_next_in_section%("CHROME", 0) = 0, "default has no CHROME keys"

' user simple: only its own file (the built-in is replaced, not merged)
CHECK WS_resolve%("simple"), "resolve simple"
CHECK WS_get$("chrome.menubar", "?") = "HIDE", "inline comment stripped"
CHECK WS_has%("TOOLBOX.BUTTONS") = FALSE, "user file replaces built-in wholesale"

' child of annotate inherits and overrides
CHECK WS_resolve%("child"), "resolve child"
CHECK WS_RES_ID = "child", "res id"
CHECK WS_get$("CHROME.LAYER_PANEL", "?") = "SHOW", "child overrides parent"
CHECK WS_get$("CHROME.ORGANIZER", "?") = "HIDE", "child inherits parent"
CHECK WS_get$("START.FG", "?") = "#00FF00", "# value not treated as comment"
CHECK WS_get$("KEYS.q", "?") = "rect", "child key"
CHECK WS_get$("KEYS.r", "?") = "rect", "inherited key r"
CHECK WS_get$("KEYS.R", "?") = "rect-filled", "KEYS keep case: R"
CHECK WS_get$("WORKSPACE.NAME", "?") = "Child", "name from child"
CHECK WS_list_count%(WS_get$("TOOLBOX.BUTTONS", "")) >= 8, "annotate's buttons inherited"
CHECK WS_list_item$(WS_get$("TOOLBOX.BUTTONS", ""), 6) = "text", "6th button text"
CHECK WS_list_item$("a, b ,c", 2) = "b", "list item trimmed"
CHECK WS_list_item$("a,b", 3) = "", "past end"
CHECK WS_list_count%("") = 0, "empty list"
DIM n AS INTEGER: n = 0: i = 0
DO
    i = WS_next_in_section%("KEYS", i)
    IF i = 0 THEN EXIT DO
    n = n + 1
LOOP
CHECK n = 16, "16 keys (15 annotate + q), got" + STR$(n)

' HOTKEY= (Rick 2026-12-12): parse, label, a shared key, never inherited
DIM hkc AS LONG, hkm AS INTEGER, hkWhy AS STRING
hkWhy = WS_hotkey_parse$("ctrl+shift+f12", hkc, hkm)
CHECK hkWhy = "" AND hkc = 34304 AND hkm = (MOD_CTRL OR MOD_SHIFT), "ctrl+shift+f12"
hkWhy = WS_hotkey_parse$(" Alt + T ", hkc, hkm)
CHECK hkWhy = "" AND hkc = 116 AND hkm = MOD_ALT, "Alt + T (spaces, case)"
hkWhy = WS_hotkey_parse$("F9", hkc, hkm)
CHECK hkWhy = "" AND hkc = 17152 AND hkm = 0, "a bare F-key"
hkWhy = WS_hotkey_parse$("ctrl++", hkc, hkm)
CHECK hkWhy = "" AND hkc = 43 AND hkm = MOD_CTRL, "ctrl++ = Ctrl and +"
hkWhy = WS_hotkey_parse$("ctrl+pagedown", hkc, hkm)
CHECK hkWhy = "" AND hkc = 20736, "ctrl+pagedown"
hkWhy = WS_hotkey_parse$("shift+x", hkc, hkm)
CHECK LEN(hkWhy) > 0 AND hkc = 0, "shift+x refused (typing)"
hkWhy = WS_hotkey_parse$("ctrl+nope", hkc, hkm)
CHECK LEN(hkWhy) > 0, "an unknown key name refused"
hkWhy = WS_hotkey_parse$("", hkc, hkm)
CHECK LEN(hkWhy) > 0, "empty refused"
CHECK WS_hotkey_text$(34304, MOD_CTRL OR MOD_SHIFT) = "Ctrl+Shift+F12", "label Ctrl+Shift+F12"
CHECK WS_hotkey_text$(116, MOD_ALT) = "Alt+T", "label Alt+T"
fh = FREEFILE: OPEN ud + "/hka.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "NAME=HK A": PRINT #fh, "HOTKEY=Ctrl+Shift+F12"
CLOSE #fh
fh = FREEFILE: OPEN ud + "/hkb.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "NAME=HK B": PRINT #fh, "HOTKEY=ctrl+shift+f12   ; the same key"
CLOSE #fh
fh = FREEFILE: OPEN ud + "/hkc.workspace" FOR OUTPUT AS #fh
PRINT #fh, "[WORKSPACE]": PRINT #fh, "NAME=HK C": PRINT #fh, "BASED_ON=hka"
CLOSE #fh
WS_scan
CHECK WS_LIST(WS_find%("hka")).hkCode = 34304, "HK A has its hotkey"
CHECK WS_hotkey_label$(WS_find%("hka")) = "Ctrl+Shift+F12", "HK A label"
CHECK WS_LIST(WS_find%("hkb")).hkCode = 0, "HK B: the same key is refused (HK A sorts first)"
CHECK WS_LIST(WS_find%("hkc")).hkCode = 0, "HK C (BASED_ON hka) does not inherit the hotkey"
CHECK WS_HK_N = 1, "one working hotkey, got" + STR$(WS_HK_N)
CHECK WS_resolve%("hkc") AND WS_get$("WORKSPACE.HOTKEY", "?") = "", "resolved HK C: no HOTKEY"
CHECK WS_resolve%("hka") AND WS_get$("WORKSPACE.HOTKEY", "?") = "Ctrl+Shift+F12", "resolved HK A: its HOTKEY"

' cycle terminates and still resolves both files
CHECK WS_resolve%("loopa"), "cycle resolves"
CHECK WS_get$("CHROME.PREVIEW", "?") = "SHOW" AND WS_get$("CHROME.DRAWER", "?") = "SHOW", "cycle merged both"
CHECK WS_resolve%("ghost") = FALSE, "missing fails"
CHECK LEN(WS_LAST_ERROR) > 0, "error set"

KILL ud + "/*.workspace": RMDIR ud: RMDIR tmpRoot
PRINT "ws-unit:"; PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1
SYSTEM 0

SUB CHECK (ok AS INTEGER, msg AS STRING)
    IF ok THEN PASSES = PASSES + 1 ELSE FAILS = FAILS + 1: PRINT "FAIL: "; msg
END SUB

FUNCTION PATHS_sep$ ()
    PATHS_sep$ = "/"
END FUNCTION

'$INCLUDE:'../../CFG/WORKSPACE.BM'

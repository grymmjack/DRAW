$CONSOLE:ONLY
' Build: qbc a4_common_as_main.bas a4_common_as_mod.bas
DECLARE SUB Helper ()
COMMON SHARED G AS LONG
G = 5
Helper
SYSTEM

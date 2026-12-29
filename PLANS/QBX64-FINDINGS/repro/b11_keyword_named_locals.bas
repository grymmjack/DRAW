$CONSOLE:ONLY
OPTION _EXPLICIT
DIM fn AS STRING, oct AS INTEGER, free AS INTEGER, mid AS SINGLE
DIM val$, key$
fn = "a": oct = 1: free = 2: mid = 3: val$ = "4": key$ = "5"
_ECHO fn + STR$(oct + free + mid) + val$ + key$
SYSTEM

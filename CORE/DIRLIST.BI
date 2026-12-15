$INCLUDEONCE
' =============================================================================
' CORE/DIRLIST - list a folder with QB64-PE's own _FILES$, no shell.
'
' DRAW used to list folders by SHELLing out (dir /b, find, ls) into a temp file.
' On Windows each of those starts a cmd.exe (most without _HIDE: a console
' flashes), and a QA farm run of hundreds of launches ran Windows out of room to
' start one - cmd.exe failed with 0xc0000142 and its error box sat over DRAW for
' hours (thinkpad 2026-12-15). DIRLIST_write keeps the temp-file hand-off the
' callers read, so each site only swaps its SHELL pair for one call.
' =============================================================================

CONST DIRLIST_NAMES = 0      ' the files' names (like dir /b, ls -1)
CONST DIRLIST_DEEP = 1       ' the files' full paths, the folder and every folder below (dir /b /s, find)
CONST DIRLIST_DIRS = 2       ' the subfolders' names (dir /b /ad, find -type d)
CONST DIRLIST_MAX_DEPTH = 16 ' DEEP goes no further down (a symlink back up loops forever otherwise)

REDIM SHARED DIRLIST_BUF(0) AS STRING ' one listing's entries, sorted before written
DIM SHARED DIRLIST_N AS LONG

''
' DRAW - CORE/SEASONS-MUSIC.BI
' =============================================================================
' Seasonal music (Rick 2026-12-13): music packs in
'   ASSETS/MUSIC/SEASONS/<HOLIDAY>/<YEAR>/   (CFG.SEASONAL_MUSIC_DIR moves it)
' e.g. SEASONS/CHRISTMAS/2026/, any format DRAW plays (wav ogg mp3 flac qoa, the
' trackers, MIDI). AUDIO > SEASONS lists each holiday's years ("CHRISTMAS 2026");
' the ticked ones are the playlist (CFG.SEASONAL_MUSIC_PLAYLIST, "CHRISTMAS/2026,...").
' With none ticked, the holiday in season plays (all its years).
' AUDIO > SEASONAL MUSIC (CFG.SEASONAL_MUSIC) puts the playlist in place of the
' theme's music. CFG.SEASONAL_MUSIC_AUTO (on by default, Rick 2026-12-13): while a
' holiday is in season and music is on, its music plays by itself (its ticked
' years, or all of them) - a click on the emoji then turns it off for that
' season (CFG.SEASONAL_MUSIC_SKIP = "CHRISTMAS 2026"), the next season it is back. The menu bar shows the holiday's emoji left of AUDIO - one of
' its emoji at random, from ASSETS/EMOJI (QB64_GJ_LIB/EMOJI), its short name if
' none is drawn yet - and a click on it turns SEASONAL MUSIC on / off.
' CFG.SEASONAL_EMOJI: in season (default), always (the next holiday), never.
' Folders are read when the menu is built (start-up, a workspace change); the
' files in them each time a track is picked. The dates: CORE/SEASONS.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SEAS_ACT_TOGGLE = 2920       ' AUDIO > SEASONAL MUSIC, and a click on the menu bar's emoji
CONST SEAS_ACT_EMOJI_SEASON = 2921 ' AUDIO > SEASONS > EMOJI IN SEASON
CONST SEAS_ACT_EMOJI_ALWAYS = 2922 ' ... EMOJI ALWAYS
CONST SEAS_ACT_EMOJI_NEVER = 2923  ' ... NO EMOJI
CONST SEAS_ACT_FOLDER = 2924       ' ... OPEN SEASONS FOLDER
CONST SEAS_ACT_AUTO = 2925         ' ... PLAY IN SEASON (CFG.SEASONAL_MUSIC_AUTO)
CONST SEAS_ACT_ITEM0 = 3100        ' + row - 1: a row (a holiday's year) in / out of the playlist (was 2930: its 70 rows
'                                     took the code layers' 2940-2947 - moved 2026-12-15)
CONST SEAS_MAX = 70                ' rows (3100 - 3169)
CONST SEAS_EMOJI_SEASON = 0, SEAS_EMOJI_ALWAYS = 1, SEAS_EMOJI_NEVER = 2 ' CFG.SEASONAL_EMOJI
CONST SEAS_EMOJI_H = 10            ' the menu bar emoji's height (the bar is 12): draw them 10 x 10
CONST SEAS_EMOJI_DIR = "./ASSETS/EMOJI"

TYPE SEAS_ROW
    hol   AS STRING ' the holiday's folder name ("CHRISTMAS")
    yr    AS STRING ' the year's folder name ("2026")
    path  AS STRING ' the year's folder, ending in "/"
    files AS LONG   ' music files in it when read
END TYPE
DIM SHARED SEAS(1 TO SEAS_MAX) AS SEAS_ROW
DIM SHARED SEAS_N AS INTEGER
DIM SHARED SEAS_CHIP_HOL AS STRING    ' the holiday the menu bar shows ("" = none)
DIM SHARED SEAS_CHIP_EMOJI AS STRING  ' its emoji's key for this run ("" = its short name)
DIM SHARED SEAS_CHIP_PICKED AS STRING ' the holiday that emoji was picked for
DIM SHARED SEAS_CHIP_X AS INTEGER, SEAS_CHIP_W AS INTEGER ' the menu bar chip (W 0 = none)
DIM SHARED SEAS_MUSIC_WAS AS INTEGER  ' CFG.MUSIC_ENABLED before the emoji turned seasonal music on (-2 = not)
DIM SHARED SEAS_CUR_PATH AS STRING, SEAS_PREV_PATH AS STRING ' the seasonal track playing / before it
DIM SHARED SEAS_EMOJI_READ AS INTEGER ' ASSETS/EMOJI has been read
SEAS_MUSIC_WAS = -2

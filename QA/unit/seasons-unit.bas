' =============================================================================
' QA/unit/seasons-unit.bas - headless unit test for CORE/SEASONS.BM: Easter,
' each holiday's season (its first and last days and the days either side),
' the holiday in season / the next one, labels, emoji lists, date parsing.
' Build + run (no display):
'   ~/git/qb64pe/qb64pe -w -x -o seasons-unit.run seasons-unit.bas && env -u DISPLAY ./seasons-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../CORE/SEASONS.BI'
ON ERROR GOTO onErr

DIM y AS LONG, m AS LONG, d AS LONG

' -- Easter (known dates) --
ok SEAS_easter&(2019) = 421, "Easter 2019 is 21 April"
ok SEAS_easter&(2024) = 331, "Easter 2024 is 31 March"
ok SEAS_easter&(2025) = 420, "Easter 2025 is 20 April"
ok SEAS_easter&(2026) = 405, "Easter 2026 is 5 April"
ok SEAS_easter&(2027) = 328, "Easter 2027 is 28 March"
ok SEAS_easter&(2038) = 425, "Easter 2038 is 25 April (the latest)"

' -- day numbers --
ok SEAS_day&(2026, 3, 1) - SEAS_day&(2026, 2, 28) = 1, "28 Feb -> 1 Mar 2026 is one day"
ok SEAS_day&(2024, 3, 1) - SEAS_day&(2024, 2, 28) = 2, "2024 is a leap year"
ok SEAS_day&(2027, 1, 1) - SEAS_day&(2026, 1, 1) = 365, "2026 has 365 days"

' -- seasons: first / last day in, the days either side out --
ok SEAS_in_season%("CHRISTMAS", 2026, 12, 1), "Christmas: 1 Dec in"
ok SEAS_in_season%("christmas", 2026, 12, 31), "Christmas: 31 Dec in (case ignored)"
ok SEAS_in_season%("CHRISTMAS", 2026, 11, 30) = 0, "Christmas: 30 Nov out"
ok SEAS_in_season%("CHRISTMAS", 2027, 1, 1) = 0, "Christmas: 1 Jan out"
ok SEAS_in_season%("EASTER", 2026, 3, 22), "Easter 2026: 22 Mar (two weeks before) in"
ok SEAS_in_season%("EASTER", 2026, 3, 21) = 0, "Easter 2026: 21 Mar out"
ok SEAS_in_season%("EASTER", 2026, 4, 6), "Easter 2026: Easter Monday in"
ok SEAS_in_season%("EASTER", 2026, 4, 7) = 0, "Easter 2026: the Tuesday out"
ok SEAS_in_season%("VALENTINES", 2026, 2, 14), "Valentine's: 14 Feb in"
ok SEAS_in_season%("VALENTINES", 2026, 2, 15) = 0, "Valentine's: 15 Feb out"
ok SEAS_in_season%("JULY4TH", 2026, 6, 28), "July 4th: 28 Jun in"
ok SEAS_in_season%("JULY4TH", 2026, 7, 6) = 0, "July 4th: 6 Jul out"
ok SEAS_in_season%("HALLOWEEN", 2026, 10, 31), "Halloween: 31 Oct in"
ok SEAS_in_season%("HALLOWEEN", 2026, 11, 1) = 0, "Halloween: 1 Nov out"
ok SEAS_in_season%("ROCKTOBER", 2026, 10, 10) = 0, "a folder with no dates is never in season"

' -- in season / next --
ok SEAS_current$(2026, 12, 13) = "CHRISTMAS", "13 Dec 2026: Christmas"
ok SEAS_current$(2026, 8, 1) = "", "1 Aug: nothing in season"
ok SEAS_next$(2026, 8, 1) = "HALLOWEEN", "1 Aug: next is Halloween"
ok SEAS_next$(2026, 11, 2) = "CHRISTMAS", "2 Nov: next is Christmas"
ok SEAS_next$(2027, 1, 5) = "VALENTINES", "5 Jan: next is Valentine's"
ok SEAS_next$(2027, 2, 20) = "EASTER", "20 Feb 2027: next is Easter (14 Mar on)"
ok SEAS_next$(2026, 4, 10) = "JULY4TH", "10 Apr: next is July 4th"
ok SEAS_next$(2026, 12, 25) = "CHRISTMAS", "in season: next is the current one"

' -- labels, emoji --
ok SEAS_label$("JULY4TH") = "JULY 4TH", "label: JULY 4TH"
ok SEAS_label$("rocktober") = "ROCKTOBER", "label: any other folder, upper case"
ok SEAS_short$("CHRISTMAS") = "XMAS", "short: XMAS"
ok SEAS_word$(SEAS_emoji_list$("CHRISTMAS"), 1) = "1F384", "Christmas emoji 1: the tree"
ok SEAS_word$(SEAS_emoji_list$("JULY4TH"), 3) = "1F1FA-1F1F8", "July 4th emoji 3: the flag"
ok SEAS_word$(SEAS_emoji_list$("HALLOWEEN"), 5) = "", "past the last emoji: none"
ok SEAS_emoji_list$("ROCKTOBER") = "", "no emoji for other folders"

' -- dates --
ok SEAS_parse_date%("2026-12-13", y, m, d) _ANDALSO y = 2026 _ANDALSO m = 12 _ANDALSO d = 13, "parse YYYY-MM-DD"
ok SEAS_parse_date%("12-13-2026", y, m, d) _ANDALSO y = 2026 _ANDALSO m = 12 _ANDALSO d = 13, "parse DATE$ MM-DD-YYYY"
ok SEAS_parse_date%("tomorrow", y, m, d) = 0, "parse: not a date"
ok SEAS_parse_date%(DATE$, y, m, d), "parse: today's DATE$"

PRINT: PRINT PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1 ELSE SYSTEM 0

onErr:
PRINT "ERROR"; ERR; "at line"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

SUB ok (cond AS INTEGER, what AS STRING)
    IF cond THEN
        PASSES = PASSES + 1: PRINT "PASS "; what
    ELSE
        FAILS = FAILS + 1: PRINT "FAIL "; what
    END IF
END SUB

'$INCLUDE:'../../CORE/SEASONS.BM'

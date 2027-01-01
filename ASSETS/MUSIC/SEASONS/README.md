# Seasonal music

<!-- films: 11.08 -->
<a href="https://youtu.be/bzyglW9KMn0" title="Music and sounds"><img src="../../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Music and sounds](https://youtu.be/bzyglW9KMn0)
<!-- /films -->

Music packs, one folder per holiday and year:

    ASSETS/MUSIC/SEASONS/<HOLIDAY>/<YEAR>/

The holidays DRAW knows (and their seasons):

| Folder | In season |
|--------|-----------|
| `CHRISTMAS`  | December |
| `EASTER`     | the two weeks before Easter Sunday, and the Monday after |
| `VALENTINES` | February 1 - 14 |
| `JULY4TH`    | June 28 - July 5 |
| `HALLOWEEN`  | October |

Any other folder shows up too (it is never "in season" - tick it in the menu).
Any music DRAW plays works: wav, ogg, mp3, flac, qoa, mod / s3m / xm / it, mid.

- **AUDIO > SEASONS** lists each holiday's years ("CHRISTMAS 2026"); tick the ones
  to play. With none ticked, the holiday in season plays.
- **AUDIO > SEASONAL MUSIC**, or a click on the holiday emoji in the menu bar,
  turns seasonal music on / off.
- **AUDIO > SEASONS > PLAY IN SEASON (WHEN MUSIC IS ON)** (on by default): while a holiday is in season and music is
  on, its music plays by itself. Clicking the emoji turns it off for that season.

EDIT > SETTINGS... > AUDIO has the same switches. `SEASONAL_MUSIC_DIR` in DRAW.cfg moves
the folder.

## Making a pack

Each year's folder has its own README listing what is in it. The packs so far
were made with [soundmon](https://github.com/grymmjack/soundmon)'s season tool:
public-domain carols arranged anew, chip music, original songs and
instrumentals, rated in a browser page, and the picks copied here:

    tools/season.py christmas --year 2026 --server <gpu box> all promote

Another holiday is another recipe (`seasons/<holiday>.json` in soundmon); see
soundmon's README, *Holiday music packs*.

# Emoji

Pixel emoji pictures for DRAW (read by `includes/QB64_GJ_LIB/EMOJI`). DRAW's font
engine cannot draw colour emoji fonts, so each emoji is a PNG here. An emoji with no
picture shows as text instead (its name, or the holiday's short name in the menu bar).

**Name:** the codepoints in hex, then a name, e.g.

    1F384 christmas tree.png
    1F1FA-1F1F8 flag usa.png      (a sequence: codepoints joined by "-")

**Size:** up to 10 x 10, transparent background. The menu bar draws each at its own
pixel size, centred in a 10 px box (a 10 x 8 flag stays 10 x 8); only a picture
taller than 10 is scaled down to fit.

`SEASONAL-EMOJIS.DRAW` is the source drawing they were exported from.

## The holiday emoji (the menu bar picks one at random each run)

| Holiday | Codepoints |
|---------|------------|
| Christmas  | 1F384 christmas tree, 26C4 snowman, 2744 snowflake, 1F385 santa, 1F381 gift |
| Easter     | 1F423 hatching chick, 1F95A egg, 1F430 rabbit face, 1F337 tulip |
| Valentines | 2764 red heart, 1F498 heart with arrow, 1F49D heart with ribbon, 1F339 rose |
| July 4th   | 1F386 fireworks, 1F387 sparkler, 1F1FA-1F1F8 flag usa, 1F5FD statue of liberty |
| Halloween  | 1F383 jack-o-lantern, 1F47B ghost, 1F987 bat, 1F577 spider |

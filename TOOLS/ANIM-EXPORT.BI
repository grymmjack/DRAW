''
' DRAW - TOOLS/ANIM-EXPORT.BI
' =============================================================================
' Animation exports (Phase 3): the frames of the sheet out the door.
'
' 3.1 Animated GIF (ANIM_GIF_export%): one GIF frame per frame shown, in loop
' order (ping-pong written out, play once = no loop block), each up for its
' hold at the FPS; transparent pixels keep through (disposal 2); colour cycling
' runs along (a local colour table per change); every pixel scaled 1x / 2x / 4x
' (CFG.ANIM_EXPORT_SCALE). Pixels come from LAYERS_flatten&, so hidden and
' reference layers are left out, like every export. Colours are exact when the
' frames use 256 or fewer, else the document palette (nearest).
'
' 3.2 PNG sequence (ANIM_PNGSEQ_export%): what plays, one PNG per tick at the
' FPS (holds and ping-pong written out - the stand-in for a video export,
' Q-24): name_0001.png ... Sprite sheet (ANIM_SHEET_export%): the composite
' sheet as a PNG plus the frame rects - name.json (Aseprite's "array" layout:
' frames[] with frame {x,y,w,h} + duration ms, meta size / fps / loop and a
' frameTags entry with the direction) and name.bi (QB64 CONSTs + DATA x, y, w,
' h, ms per frame). Both scaled by ANIM_EXPORT_SCALE.
'
' 3.3 APNG (ANIM_APNG_export%): one APNG frame per frame shown in loop order,
' each up for hold / fps s exactly (fcTL delay_num / delay_den), RGBA (every
' alpha level keeps), plays once or loops, scaled. No colour cycling (GIF).
'
' 3.4 BAS player (ANIM_BAS_export%): a single .bas that plays the frames - in
' DATA (deflate + base64: "DANM" blob, ANIM_BAS_blob$) - at the FPS with the
' holds and the loop mode, colour cycling along (the cycle player's overlay
' palette rotation, an overlay per frame). SPACE / LEFT / RIGHT / + - / R / ESC;
' --frames DIR writes one loop as PNGs + frames.txt and exits.
' 3.5 (ANIM_BAS_sheet_export%): the same player as name.bas + name.png (the
' sheet, 1x; name-sheet.png when name.png is the open document) - the frames
' cut out at their rects (DATA in the .bas), the PNG looked for in the current
' folder, then beside the program.
' L.1: with a soundtrack, both copy it beside the .bas as name-sound.EXT
' (ANIM_BAS_sound$) and the player plays it in step with the frames
' (snd_follow; --frames also writes sound.txt).
'
' Uses the GIF writer in OUTPUT/FILE-GIF (LZW, sub-blocks, GCE, the cycle
' timeline GIF_cycle_ticks& / GIF_display_map).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST ANIM_ACT_EXPORT_GIF   = 2532 ' ANIM > Export Animated GIF...
CONST ANIM_ACT_EXPORT_SCALE = 2533 ' ANIM > Export Scale 1x / 2x / 4x
CONST ANIM_ACT_EXPORT_PNGS  = 2534 ' ANIM > Export PNG Sequence...
CONST ANIM_ACT_EXPORT_SHEET = 2535 ' ANIM > Export Sprite Sheet + Frame Data...
CONST ANIM_ACT_EXPORT_APNG  = 2536 ' ANIM > Export Animated PNG (APNG)...
CONST ANIM_ACT_EXPORT_BAS   = 2537 ' ANIM > Export BAS Player (DATA)...
CONST ANIM_ACT_EXPORT_BAS_SHEET = 2538 ' ANIM > Export BAS Player + Sprite Sheet PNG...
CONST ANIM_ACT_EXPORT_ANSI = 2599 ' ANIM > Export > ANSIMATION... (a TEXTMODE layer's frames as .ans / .cast / .bas: TOOLS/ANSIMATE-IO)
CONST ANIM_PNGSEQ_MAX = 20000      ' files one PNG sequence may write

CONST ANIM_GIF_MAX_TICKS  = 6000 ' with colour cycling the GIF loop is at most 120 s (2-cs ticks)
CONST ANIM_GIF_MAX_FRAMES = 2000

DIM SHARED ANIM_EXPORT_TAG AS INTEGER  ' the tag an export covers (4.4; 0 = all the frames)
DIM SHARED ANIM_EXPORT_INFO AS STRING ' summary of the last export ("6 frames, 1.2 s loop, 5 colours")
DIM SHARED ANIM_BAS_SND_NOTE AS STRING ' L.1: what became of the soundtrack in the last BAS export ("" = none)
DIM SHARED ANIM_BAS_SND_OFS AS DOUBLE ' s into that file where frame 1 starts (a mix: 0)

' exact colour table of an export: RGB -> index (hashed on the low 16 bits)
DIM SHARED ANIM_GH_HEAD(0 TO 65535) AS INTEGER
DIM SHARED ANIM_GH_RGB(1 TO 256) AS _UNSIGNED LONG
DIM SHARED ANIM_GH_NEXT(1 TO 256) AS INTEGER
DIM SHARED ANIM_GH_N AS INTEGER

''
' DRAW - OUTPUT/BATCH.BI
' =============================================================================
' Command-line batch conversion (no dialogs, exits when done):
'
'   DRAW in.png --palette p.gpl --cycle 16-31:8:rev --export out.draw
'   DRAW art.draw --export art.bas         (single-file color cycling program)
'   DRAW art.draw --export art.gif         (GIF + GrafX2 CRNG cycle ranges)
'   DRAW art.draw --export art.lbm         (DeluxePaint ILBM + CRNG)
'   DRAW art.draw --export art.png         (the picture flattened)
'   DRAW art.draw --export-anim art.gif    (animated GIF: the frames of a sheet with frames,
'                                          colour cycling along; else the colour cycle)
'   DRAW art.draw --export-anim art.png    (PNG sequence art_0001.png ..., one per tick at the FPS)
'   DRAW art.draw --export-anim art.json   (sprite sheet art.png + frame rects art.json + art.bi)
'   DRAW art.draw --export-anim art.apng   (animated PNG)
'   DRAW art.draw --export-anim art.bas    (QB64 animation player, frames in DATA)
'   DRAW art.draw --export-anim art.sheet.bas (the player + art.sheet.png it cuts the frames from)
'   DRAW art.draw --export-ansim art.ans   (ANSIMATION: a TEXTMODE layer's frames, only what changes;
'                                          .cast = asciinema, .bas = QB64 player; --option ANSIMATION_BAUD=N
'                                          / ANSIMATION_HIDE_CURSOR / ANSIMATION_LOOP / ANSIMATION_FX ...)
'   DRAW art.draw --export-take art.ans    (the TEXTMODE layer's RECORD TAKE, each change as it was made;
'                                          --option TAKE_TIMING=REAL|CAPPED|EVEN / TAKE_SPEED / TAKE_FPS ...)
'   DRAW art.draw --export-recording art.apng (the canvas recording, a time-lapse: animated PNG; .gif = GIF;
'                                          .png = a PNG sequence; --recording-fps N, --recording-scale N)
'
'   DRAW art.png --action "Default Actions/Gray Negative" --export out.png
'                                          (play an Actions palette action first; SET/NAME or NAME)
'   DRAW art.draw --export-layers DIR [--export-layers-preset NAME|FILE.elp] [--export-layers-set KEY=VALUE ...]
'                                          (every layer as its own file, named after it - File >
'                                          EXPORT LAYERS...; keys as in a .elp preset: TYPE=GIF SHEET=PACKED ...)
'   DRAW --action "My Set/Thumb" --batch-in DIR --batch-out OUT [--batch-format png|draw|gif|bmp...]
'                                          (the action on every image in DIR, each saved to OUT)
'
' --export and --export-anim repeat (one run, several files). The formats only
' frames have (.apng .json .sheet.bas) work from --export too; .gif and .bas
' mean the frames only with --export-anim. Each export prints one console line
' ("wrote PATH (summary)" / "FAILED PATH: why").
'
' --tag NAME (with --export-anim): just that tag's frames (GIF, APNG, PNG
' sequence, BAS player); the sprite sheet has them all and lists every tag.
' An unknown name fails the run before anything is written.
'
' --cycle lo-hi[:steps-per-second[:fwd|rev|ping]] adds a color cycling range
' (repeatable) after the document and --palette have loaded. All flags run on
' the first frame, in that order, then DRAW exits (code 0 = every export
' written, 1 = something failed). It runs in DRAW's window, so it needs a
' display (Xvfb on a server).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DIM SHARED BATCH_EXPORT_PATH      AS STRING ' --export paths, CHR$(0)-separated
DIM SHARED BATCH_EXPORT_ANIM_PATH AS STRING ' --export-anim paths, CHR$(0)-separated
DIM SHARED BATCH_EXPORT_ANSIM_PATH AS STRING ' --export-ansim paths: a TEXTMODE layer's frames as .ans / .cast / .bas (TOOLS/ANSIMATE-IO)
DIM SHARED BATCH_EXPORT_TAKE_PATH AS STRING  ' --export-take paths: a TEXTMODE layer's RECORD TAKE as .ans / .cast / .bas (TOOLS/TAKE)
DIM SHARED BATCH_CYCLE_SPECS      AS STRING ' --cycle specs, CHR$(0)-separated
DIM SHARED BATCH_TAG              AS STRING ' --tag NAME: the animated exports write just that tag's frames (4.4)
DIM SHARED BATCH_EXPORT_REC_PATH  AS STRING ' --export-recording paths, CHR$(0)-separated (TOOLS/CANVAS-REC)
DIM SHARED BATCH_REC_FPS          AS INTEGER ' --recording-fps N (default 10)
DIM SHARED BATCH_REC_RANGE        AS STRING  ' --recording-range A-B (the frames to export, "" = all)
DIM SHARED BATCH_REC_SCALE        AS INTEGER ' --recording-scale N (1 2 4 8, default 1)
DIM SHARED BATCH_WALK_OUT         AS STRING  ' --export-walkthrough paths, CHR$(0)-separated: the .walk that is opened as a video (TOOLS/WALK-VIDEO)
DIM SHARED BATCH_WALK_SOUND       AS STRING  ' --walkthrough-sound FILE: under it
DIM SHARED BATCH_WALK_FILE        AS STRING  ' the .walk (WALK_took%)
DIM SHARED BATCH_ACTION           AS STRING  ' --action SET/NAME (TOOLS/ACTIONS): played before the exports
DIM SHARED BATCH_IN_DIR           AS STRING  ' --batch-in DIR: the action on every image in it (needs --action)
DIM SHARED BATCH_OUT_DIR          AS STRING  ' --batch-out DIR (default DIR/batch-out)
DIM SHARED BATCH_OUT_FMT          AS STRING  ' --batch-format EXT (default png)
DIM SHARED BATCH_EXPL_DEST         AS STRING  ' --export-layers DIR: every layer as its own file (OUTPUT/EXPORT-LAYERS)
DIM SHARED BATCH_SLICES_DEST       AS STRING  ' --export-slices DIR: every slice as a PNG (TOOLS/SLICE)
DIM SHARED BATCH_EXPL_PRESET       AS STRING  ' --export-layers-preset NAME|FILE.elp: its settings (else the factory ones)
DIM SHARED BATCH_EXPL_SETS         AS STRING  ' --export-layers-set KEY=VALUE (repeatable, after the preset), CHR$(0)-separated
DIM SHARED BATCH_FAILED           AS INTEGER
DIM SHARED BATCH_EXPORT_PRESET AS STRING ' --export-preset NAME (or a .xep): what --export writes, and how (GUI/EXPORT-DIALOG)

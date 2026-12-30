# CODE LAYERS

Status: **built** (`TOOLS/CODE-LAYER`, `TOOLS/CODE-LAYER-RUN`), the EFFECTS SDK too.

A code layer lets us generate artwork on a layer that is procedurally created
using QB64 PE source, and is compiled, rendering it's output to the code layer.

When a code layer is rendered, show STATUS BAR message: RENDERING CODE LAYER: @LAYER_NAME@ (@SOURCEFILE.DRAW.BAS@)...

And update the button state on the code layer.


## LAYER GUI DESIGN CHANGES

### NEW IMAGES

- THEMES/DEFAULT/IMAGES/LAYERS/layer-code-error.png
- THEMES/DEFAULT/IMAGES/LAYERS/layer-code-nocache.png
- THEMES/DEFAULT/IMAGES/LAYERS/layer-code-refresh.png
- THEMES/DARK/IMAGES/LAYERS/layer-code-error.png
- THEMES/DARK/IMAGES/LAYERS/layer-code-nocache.png
- THEMES/DARK/IMAGES/LAYERS/layer-code-refresh.png

Which image to use depends on the state of the code layer. 

If has a cache file and no errors compiling:            layer-code-refresh.png
If errors compiling:                                    layer-code-error.png
If has no cache file:                                   layer-code-nocache.png

### NEW UX

Regardless of state, clicking the code layer button on the layer recompiles 
and refreshes the cache.

When it's processing rotate the button 90 degrees in the center using it's
current state image. When done, refresh the button to use the new state 
according to the refresh operation / recompile state.

Right click on code layer adds options to bottom of layer context menu stack:
---
EDIT SOURCE
REFRESH CACHE
---
[x] EMBED SOURCE

New LAYER -> menu options for code layer :
(only available in menu if selected code layer, otherwise show grayed out)
---
EDIT SOURCE
REFRESH CACHE
[x] EMBED SOURCE


## SETTINGS FOR CODE LAYERS (SETTINGS -> CODE (new category like TEXTMODE))

CACHE REFRESH `'$DRAW:REFRESH 'MANUAL, AUTO, EVERY n'`
  
  ( ) Manual
  (o) When file is modified    
  ( ) Every ___ seconds    

SOURCE EMBEDDING `'$DRAW:EMBED 'MANUAL, AUTO, SIZE < 1024KB, NETWORK'`

  [ ] Manual
  [x] Auto-embed .DRAW.BAS code layer sourcecode in DRAW file
      [ ] Only if size is less than [____]kB
      [ ] Always if linked from network file system

QB64PE COMPILER 

  PATH:        [___________________________________________] [BROWSE]
  ENVIRONMENT: [___________________________________________]
  ARGS:        [___________________________________________]

  ------------------------------------------------------------------------------

  (present this as a collapsed scrolling section with preformatted text right
  in the settings dialog pane for SETTINGS -> CODE)

  VARS (S = SOURCE .DRAW.BAS / D = DRAW MAIN / DO = DRAW DOC / DL = CODE LAYER):
  (enclosed in @'s e.g. @S_FQPN@)

  OUTPUT    Path for code layer source rendered file  (STRING) 
            read by cache, and delivered by DRAW on 
            refresh

  S_FQPN    Fully qualified path name .DRAW.BAS file  (STRING)
  S_PN      Path only to the .DRAW.BAS file           (STRING)
  S_FN      Filename only of the .DRAW.BAS file       (STRING)

  D_FQPN    Fully qualified path name to DRAW binary  (STRING)
  D_PN      Path only to the installed DRAW dir.      (STRING)
  D_FN      Filename of the installed DRAW binary     (STRING)

  DO_CW     Canvas width of the current DRAW file     (UNSIGNED INTEGER)
  DO_CH     Canvas height of the current DRAW file    (UNSIGNED INTEGER)
  DO_LGN    Group name of the code layer parent group (STRING)

  DO_NUMLAY Number of layers in DRAW file             (UNSIGNED BYTE)
  DO_C_G    RGBA Color of DRAW grid                   (UNSIGNED LONG)
  DO_C_PG   RGBA Color of DRAW pixel grid             (UNSIGNED LONG)
  DO_C_CG   RGBA Color of DRAW character grid         (UNSIGNED LONG)
  DO_C_T1   RGBA Color of DRAW transparency checker 1 (UNSIGNED LONG)
  DO_C_T2   RGBA Color of DRAW transparency checker 2 (UNSIGNED LONG)
  DO_C_APR  RGBA Color of DRAW apron / border         (UNSIGNED LONG)
  DO_HAS_TM Does the DRAW file contain ANY TEXTMODE?  (BIT: 0=NO, 1=YES)  
  DO_HAS_RI State of reference image                  (BIT: 0=NO, 1=YES)
  DO_ZOOM   Zoom level of DRAW canvas                 (SINGLE)
  DO_OP_OVR Over-riden opacity for grids and checkers (SINGLE: 0.0 - 1.0)

  DO_RI_O   Reference image Opacity                   (SINGLE: 0.0 - 1.0)
  DO_RI_X   Reference image x position                (SINGLE: 0.0 ...)
  DO_RI_Y   Reference image y position                (SINGLE: 0.0 ...)
  DO_RI_S   Reference image scale                     (SINGLE: 0.0 ...)
  DO_RI_IMG Reference image file FQPN                 (STRING)
  
  DO_GRD    State of DRAW grid                        (BIT: 0=OFF, 1=ON)
  DO_GRD_W  Width of DRAW grid cell                   (BYTE)
  DO_GRD_H  Height of DRAW grid cell                  (BYTE)
  DO_GRD_O  Opacity of DRAW grids                     (SINGLE: 0.0 - 1.0)
  DO_GRD_P  State of DRAW pixel grid                  (BIT: 0=OFF, 1=ON)
  DO_GRD_C  State of DRAW character grid              (BIT: 0=OFF, 1=ON)
  
  DL_NAME   Layer name                                (STRING)
  DL_INGRP  Is code layer a child of a group layer    (BIT:     0|1)
  DL_VIS    Layer visibility                          (BIT:     0|1)
  DL_ALOCK  Alpha lock state                          (BIT:     0|1)
  DL_BMODE  Blend mode                                (BYTE:    0-20 - 0 = NORMAL)
  DL_OPAC   Opacity                                   (SINGLE:  0.0 - 1.0)
  DL_ZINDEX z-index                                   (BYTE:    0...)
  DL_XPOS   x position                                (SINGLE:  0.0 ...)
  DL_YPOS   y position                                (SINGLE:  0.0 ...)
  DL_IMG_A  Alpha channel image cache file            (STRING)
  DL_IMG_P  Pixel data (non transparent) cache file   (STRING)
  DL_CACHED Code layer has cache?                     (BIT:     0|1)
  DL_CTIME  UNIX timestamp cache data created at      (UNSIGNED LONG)


## PROPERTIES OF CODE LAYERS

A code layer inherits all the normal layer properties including:

- Layer name
- Visibility (eye)
- Alpha lock (lock)
- Blend mode
- Opacity
- z-index in layer stack
- Position X, Y
- Alpha channel
- Pixel data

But also has a:
  - .DRAW.BAS file located on disk
  - That renders it's output to a cache either on demand, or automatically
    as regular pixel layer data
  - A cache file of the RGBA 32 bit image content it OUTPUTs

It is only rendered as needed if:
- The user manually clicks the refresh button on the layer in the layer panel
- The source to the linked .BAS file is changed and ...
  [x] Auto-refresh code layer changes is enabled in Settings -> CODE
  Refresh: 
    ( ) Manually via layer operation
    (o) When file is modified    
    ( ) Every ___ seconds    
  - This means that we need to watch the modification time on the linked .BAS
- Any time the cache is invalidated
- The code layer output cache should be included as a drAw chunk and always
  saved so that even if the source .BAS file disappears, the cached data exists
  to rescue it.
- The source of the code layer can be included as a drAw chunk, in Settings -> CODE
  [x] Auto-embed .BAS code layer sourcecode in file
      [ ] Manually via layer operation
      [ ] Only if size is less than [____]kB
      [ ] Always if linked from network file system


### HOW CODE LAYERS ARE CREATED

A code layer is created in the following ways:

1. The user chooses Layer -> New Code Layer
   This should open a file picker looking for .draw.bas, or .DRAW.BAS

2. A .DRAW.BAS file:
   - is attached by dragging a .DRAW.BAS file onto DRAW
   - is attached by dragging a .DRAW.BAS onto layer panel stack 
     (like current image layer drag and drop works)

3. A .DRAW.BAS file:
  - is opened directly from File -> Open 
  - is imported to a new layer via File -> Import


### VALIDATION OF CODE LAYERS

When a code layer is added, we need to make sure it's valid. 

- CHECK .DRAW.BAS source for: '$DRAW:LAYER magic comment directive
- CHECK has OUTPUT$ assignment (for rendered file string)

If not valid show alert dialog: 

  @FILENAME@ 
  - is not a valid code layer (missing '$DRAW:LAYER magic comment directive)
  - is missing OUTPUT$ RGBA 32bit image render file

  [ADD TO SOURCE]                                                       [OK]

Clicking ADD TO SOURCE simply adds what's missing to the source code:
```bas

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
DIM OUTPUT AS STRING
DIM AS UNSIGNED LONG OUTPUT_IMAGE, DO_CW, DO_CH

IF _COMMANDCOUNT > 0 THEN 
  OUTPUT$ = COMMAND$(1)
  IF _COMMANDCOUNT > 1 THEN 
    DO_CW& = COMMAND$(2)
    DO_CH& = COMMAND$(3)
  ELSE
    DO_CW& = 1
    DO_CH& = 1
  END IF
END IF

OUTPUT_IMAGE~& = _NEWIMAGE(DO_CW&, DO_CH&, 32)

' DRAW CODE LAYER processing here...
_DEST OUTPUT_IMAGE~&
CLS, &H000000FF
_SAVEIMAGE OUTPUT$, "PNG"
SYSTEM 0

```

## DRAW CONVENTIONS FOR CODE LAYERS IN SOURCE

A code layer file contains magic comment directives. They are one line comments
starting at column 1. They do not have to be at the head of the file.

By default a DRAW code layers settings come from SETTINGS -> CODE

The file extension for DRAW code layers is .DRAW.BAS or .draw.bas (insensitive)
as the postfix/extension end of the file.

### MAGIC COMMENT DIRECTIVES 

1. '$DRAW:LAYER 
   'The source is a DRAW code layer, REQUIRED
   'REQUIRED because it should be deliberate action to build a code layer

2. '$DRAW:OVERRIDES 'ALLOW, DENY'
   'Can SETTINGS -> CODE override this files magic-comment directives?
   'ONE of ALLOW or DENY - DEFAULT = ALLOW

3. '$DRAW:REFRESH 'MANUAL, AUTO, EVERY n'
   'Cache refresh setting (overrides SETTINGS -> CODE specific to this file)
   'ANY of MANUAL, AUTO, EVERY - DEFAULT = INHERIT from SETTINGS -> CODE

4. '$DRAW:EMBED 'MANUAL, AUTO, SIZE < 1024KB, NETWORK'
   'Embed source setting (overrides SETTINGS -> CODE specific to this file)
   'ANY OF MANUAL, AUTO, SIZE, NETWORK - DEFAULT = INHERIT from SETTINGS -> CODE

### SENDING OUTPUT BACK TO DRAW FOR CACHING

Simply populate the OUTPUT image as a rendered RGBA 32bit image on disk.

## DECISIONS (Rick, 2026-12-14 — before implementation)

1. **Branch** `code-layers` from `main` (048970db). The unrelated uncommitted work from
   `system-rules` (.nip CHAR_SNAP edits, THEME-USES.BM, TEXTMODE ART.md deletion, memory,
   SAMPLES, DEV/*.psd) stays in the tree and is never staged by this work.
2. **Trust — ask once per document.** Opening a .draw that holds code layers asks before
   anything compiles: "This file contains N code layers. Run their code?" [RUN] [NOT NOW].
   Until allowed the layers show their saved cached pixels. Code saved on this machine is
   trusted, keyed by a hash of the source (trust list in the data dir).
3. **Variables — environment + @VAR@ templates.** DRAW sets `DRAW_<VAR>` (DRAW_S_FQPN,
   DRAW_DO_CW, ...) in the child's environment and substitutes `@VAR@` in the ARGS /
   ENVIRONMENT settings. Default run ARGS = `"@OUTPUT@" @DO_CW@ @DO_CH@`, so the plan's
   COMMAND$ template works. A shipped include (`DRAW-LAYER.BI`) reads them all for the program.
4. **Painting — read-only + RASTERIZE.** Paint tools refuse a code layer (status bar
   "CODE LAYER - RASTERIZE TO PAINT"); context-menu RASTERIZE turns it into a normal image
   layer (undoable).
5. **File > Open of a bare .DRAW.BAS** — optional directive `'$DRAW:SIZE W H`, else the NEW
   IMAGE default size. Import / drag-drop onto an open document use the current canvas size.
6. **Compile errors** — hover tooltip on the error button shows the first compiler error line;
   context menu SHOW COMPILE LOG opens a scrollable dialog with the full qb64pe output; status
   bar "CODE LAYER FAILED: name".
7. **Busy icon** — spins in 90° steps (~150 ms) while compiling / running, drawn after
   SkipToPointer so it does not defeat the scene cache.
8. **Recompile only when the source changed.** The binary is kept in
   `<cache>/CODE/<source hash>/`; AUTO and EVERY n re-run it and recompile only on a hash
   change. Clicking the button always forces recompile + run (as specced above).

### Implementation notes (Claude, same day — not decisions, veto any)

- The ADD TO SOURCE template above does not compile as written (`OUTPUT` is a keyword,
  `DIM AS UNSIGNED LONG` needs `_UNSIGNED`, `COMMAND$` needs `VAL`, image handles are signed
  LONG, `&H000000FF` is transparent blue, and a normal QB64 program opens a window). The
  inserted block is a corrected, windowless equivalent with the same shape.
- One RGBA cache PNG per layer (the output). `DL_IMG_A` / `DL_IMG_P` both name it.
- DRAW layers have no X / Y position: `DL_XPOS` / `DL_YPOS` are 0; output larger than the
  canvas is cropped, smaller is placed top-left.
- One code job runs at a time (queue), async like AI layers (`SHELL _DONTWAIT` + sentinel),
  keyed by the layer's `historyId` so a deleted / re-tenanted slot never gets pixels.
- EDIT SOURCE uses a CODE editor setting (default: the OS opener).

### Probe findings (CL-01, [Linux] QB64-PE v4.8.0)

- `$CONSOLE:ONLY` programs can `_NEWIMAGE` + `_SAVEIMAGE` an RGBA PNG with no window — the
  template uses it. (`SCREEN` in a code layer would then fail: draw on an image instead.)
- `DIM OUTPUT AS STRING` is "Name already in use"; `DIM OUTPUT$` and `OUTPUT$ = ...` compile.
- `qb64pe -m -w -x -o <abs out> <src>`: exit 0 / 1. With `-m` no colour codes. Progress lines
  start with `[`; on failure the first non-progress line after "Beginning C++ output from QB64
  code..." is the message, then "Caused by (or after):...", then "LINE n:<source>".
- A small program compiles in ~2 s once qb64pe's libs are cached.
- Shipped: `ASSETS/CODE/DRAW-LAYER.BI` (every var as `DRAW_<NAME>`, from the environment,
  falling back to COMMAND$ / 320 x 200 outside DRAW) and `ASSETS/CODE/NEW-CODE-LAYER.draw.bas`.

### Next phase: the EFFECTS SDK (Rick, 2026-12-14)

Code layers are the beginning of the Effects SDK. Next phase: a GUI form toolkit so a
program can ask for more arguments; an effect is the same machinery, but DRAW passes the
canvas (an INPUT image) in and expects an image back. So the CL job runner is generic
from day one: source + vars + optional INPUT image + extra args -> OUTPUT image, and
nothing in it assumes a layer beyond the caller that places the result. Samples that ship
with DRAW: `SAMPLES/CODE-LAYERS/`.

''
' DRAW - AI/AI.BI
' =============================================================================
' AI image-generation integration: external generator tools, argument macro
' expansion, and the AI layer data pool.
'
' DRAW does not talk to any model directly. It shells out to a user-configured
' command-line tool (pixelmon, or a test script) whose arguments are a template
' expanded by DRAW_InfoParser$. The tool writes PNG(s) into a per-run temp
' directory that DRAW supplies via {outdir}; DRAW imports the newest PNG found
' there when the run finishes. See AI/AI-JOB.BM for the async runner.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

CONST AI_MAX_TOOLS   = 16             ' Configured generator tools
CONST AI_MAX_STYLES  = 48             ' Configured style guides
CONST AI_MAX_PROMPTS = 64             ' Saved prompt presets
' One slot per layer slot: every layer in a document may be an AI layer, so a
' smaller pool cannot describe them all. At 64 against MAX_LAYERS = 128, loading
' a project with more than 64 AI layers left the surplus typed LAYER_TYPE_AI
' (restored from the v24+ layer section) with aiDataIdx = 0 — no prompt, no
' tooltip, Regenerate refused, and re-saving dropped their metadata for good.
' AI_LAYER_gc cannot help there: on load the pool starts empty and every slot is
' genuinely claimed. ~680 bytes per slot, so the extra 64 costs ~44 KB.
CONST AI_LAYER_POOL_SIZE = MAX_LAYERS ' Concurrent AI layers per project

' Position presets for placing a generated layer (3x3 grid + explicit)
CONST AI_POS_TL     = 0
CONST AI_POS_T      = 1
CONST AI_POS_TR     = 2
CONST AI_POS_L      = 3
CONST AI_POS_M      = 4
CONST AI_POS_R      = 5
CONST AI_POS_BL     = 6
CONST AI_POS_B      = 7
CONST AI_POS_BR     = 8
CONST AI_POS_CUSTOM = 9

' Job states (AI_JOB.state)
CONST AI_JOB_IDLE      = 0
CONST AI_JOB_RUNNING   = 1
CONST AI_JOB_IMPORTING = 2
CONST AI_JOB_DONE      = 3
CONST AI_JOB_FAILED    = 4
CONST AI_JOB_CANCELLED = 5

' Where the generated image lands
CONST AI_TARGET_NEW_LAYER = 0         ' Create a new AI layer
CONST AI_TARGET_REGEN     = 1         ' Replace the pixels of an existing AI layer
CONST AI_TARGET_PATCH     = 2         ' Paint Out / Paint In: a canvas-sized patch on a plain new layer

' A configured external generator
TYPE AI_TOOL_OBJ
    used     AS INTEGER
    toolName AS STRING * 48  ' Display name, e.g. "pixelmon"
    exePath  AS STRING * 256 ' Executable (absolute, or on PATH)
    workDir  AS STRING * 256 ' Working directory ("" = DRAW's own)
    argsTmpl AS STRING * 512 ' Argument template, expanded by DRAW_InfoParser$
    outTmpl  AS STRING * 512 ' PAINT_OUT: arguments for AI > Paint Out Selection ("" = the tool can't)
    inTmpl   AS STRING * 512 ' PAINT_IN: arguments for AI > Paint In Selection ("" = the tool can't)
END TYPE

' Per-AI-layer generation metadata. Embedded in the .draw file so a layer can
' be regenerated (or reproduced exactly, via the stored seed) after reload.
TYPE AI_LAYER_OBJ
    used      AS INTEGER
    prompt    AS STRING * 512
    styleName AS STRING * 48
    toolName  AS STRING * 48 ' Tool NAME, not index — indices shift between sessions
    seedVal   AS LONG        ' 0 = random / not recorded
    modelName AS STRING * 64 ' Reported by the tool, informational
    genW      AS INTEGER     ' Requested generation size
    genH      AS INTEGER
    placed    AS INTEGER     ' TRUE = the fields below are known (this session only: not in the .draw)
    genX      AS INTEGER     ' Where its picture was put
    genY      AS INTEGER
    boxX      AS INTEGER     ' ... and what is not see-through of it, to notice a layer that was moved
    boxY      AS INTEGER
    boxW      AS INTEGER
    boxH      AS INTEGER
END TYPE
DIM SHARED AI_SIZE_W AS INTEGER, AI_SIZE_H AS INTEGER ' {sw} {sh} while a command is made: the SIZE asked for (0 = the selection's)

' The single in-flight generation job. One at a time: a second request while
' one is running is refused rather than queued.
TYPE AI_JOB_OBJ
    state      AS INTEGER
    toolIdx    AS INTEGER
    layerIdx   AS INTEGER      ' Target layer SLOT — a live hint only (panel progress). Re-resolve from layerId& before writing.
    layerId    AS LONG         ' Target layer's STABLE historyId&. Generation is async: the target slot can be freed
                                ' and re-tenanted (LAYERS_new%) mid-run, so a slot index alone would land pixels on the
                                ' wrong layer. AI_JOB_finish resolves this id to the current slot; missing = target gone.
    target     AS INTEGER      ' AI_TARGET_*
    outDir     AS STRING * 256 ' Temp dir handed to the tool as {outdir}
    outName    AS STRING * 64  ' Filename base handed to the tool as {outname}
    doneFile   AS STRING * 256 ' Sentinel written by the wrapper when the run exits
    startTime  AS DOUBLE
    timeoutSec AS DOUBLE
    lastPoll   AS DOUBLE
    statusMsg  AS STRING * 128
    destX      AS INTEGER      ' Where the result lands on the canvas
    destY      AS INTEGER
    destW      AS INTEGER      ' Requested generation size
    destH      AS INTEGER
END TYPE

' A style guide: text wrapped around the user's prompt, plus an optional seed
' lock. Styles may be scoped to one tool (a pixelmon --style name means nothing
' to another generator) or left global.
TYPE AI_STYLE_OBJ
    used       AS INTEGER
    styleName  AS STRING * 48
    toolName   AS STRING * 48  ' "" = applies to any tool
    prefixText AS STRING * 256 ' Prepended to the prompt text
    suffixText AS STRING * 256 ' Appended to the prompt text
    argsExtra  AS STRING * 256 ' Extra CLI arguments, appended to the tool's
                                ' template (e.g. pixelmon's --style ega). These
                                ' are NOT prompt text — putting a flag in
                                ' prefix/suffix would bury it inside the quoted
                                ' prompt where the tool never sees it.
    descText   AS STRING * 128 ' Shown in the editor / picker
    seedVal    AS LONG         ' 0 = don't force a seed
END TYPE

' A saved prompt preset — plain text for steering, picked from the dialog.
TYPE AI_PROMPT_OBJ
    used     AS INTEGER
    label    AS STRING * 48
    textBody AS STRING * 512
END TYPE

DIM SHARED AI_TOOLS(1 TO AI_MAX_TOOLS) AS AI_TOOL_OBJ
DIM SHARED AI_TOOL_COUNT%
DIM SHARED AI_STYLES(1 TO AI_MAX_STYLES) AS AI_STYLE_OBJ
DIM SHARED AI_STYLE_COUNT%
DIM SHARED AI_PROMPTS(1 TO AI_MAX_PROMPTS) AS AI_PROMPT_OBJ
DIM SHARED AI_PROMPT_COUNT%
DIM SHARED AI_LAYER_DATA(1 TO AI_LAYER_POOL_SIZE) AS AI_LAYER_OBJ
DIM SHARED AI_JOB AS AI_JOB_OBJ
' How an AI layer's picture was made (the INSPECTOR shows it; the .draw's drAI chunk): the command, the
' home folder in it as ~, and when. "" = not recorded.
DIM SHARED AI_LAYER_CMD(1 TO AI_LAYER_POOL_SIZE) AS STRING, AI_LAYER_MADE(1 TO AI_LAYER_POOL_SIZE) AS STRING
DIM SHARED AI_JOB_CMD AS STRING ' ... the running job's
CONST AI_MAX_BATCH = 20 ' Most generations one batch may queue

' A queued multi-generation. The runner is deliberately single-job, so a batch
' is a QUEUE: each item starts only when the previous one has imported. That
' keeps the one-at-a-time invariant, gives per-item progress, and lets Cancel
' stop the remainder — and it works with any tool, not just those with a
' count flag of their own.
TYPE AI_BATCH_OBJ
    active    AS INTEGER
    total     AS INTEGER
    done      AS INTEGER      ' Items already imported
    groupIdx  AS INTEGER      ' Destination group SLOT — a live hint; re-resolve from groupId& before each item.
    groupId   AS LONG         ' Destination group's STABLE historyId& (0 = top-level). The batch spans many async
                                ' jobs, so the group's slot can be recycled between items — resolve this id per item.
    toolIdx   AS INTEGER
    styleIdx  AS INTEGER
    promptRaw AS STRING * 512 ' Every item shares these parameters...
    genW      AS INTEGER
    genH      AS INTEGER
    dstX      AS INTEGER
    dstY      AS INTEGER
    seedBase  AS LONG         ' ...and differs only by seed
END TYPE
DIM SHARED AI_BATCH AS AI_BATCH_OBJ

' Set when an item finishes and the next should start. Consumed by the main
' loop so a new job is never launched from inside AI_JOB_tick.
DIM SHARED AI_BATCH_NEXT%

' Raised when a run fails; the main loop shows the dialog, so a modal is never
' opened from inside AI_JOB_tick (which runs mid-frame, before render).
DIM SHARED AI_FAIL_PENDING%

' Last prompt / style / seed used, so the dialog can pre-fill on reopen.
' AI_LAST_PROMPT$ is the COMPOSED prompt handed to the generator (style prefix +
' raw + suffix); AI_LAST_PROMPT_RAW$ is what the user typed, and is what gets
' stored on the layer so editing later shows their words, not the style's.
DIM SHARED AI_LAST_PROMPT$
DIM SHARED AI_LAST_PROMPT_RAW$
DIM SHARED AI_LAST_STYLE$
DIM SHARED AI_LAST_SEED&
' The generate dialog's USE SEED box (remembered in [LAST] as USE_SEED): off =
' a fresh random seed on every Generate, on = the seed in the dialog.
DIM SHARED AI_USE_SEED%
DIM SHARED AI_MACRO_FOR_SH% ' TRUE while AI_JOB_start expands ARGS for sh -c (Linux / macOS): values escaped for the shell
DIM SHARED AI_LAST_TOOL%
' Paint Out / Paint In (AI/AI-PAINT.BM). While a job starts, AI_PAINT_ARGS$ stands in
' for the tool's own ARGS, and AI_PAINT_SRC% is the layer {limg} exports: the new layer
' for the patch is the current one by then.
DIM SHARED AI_PAINT_ARGS$
DIM SHARED AI_PAINT_SRC%
DIM SHARED AI_PAINT_WORDS$ ' what was painted in last, offered again
DIM SHARED AI_LAST_STYLE_IDX%
' Remembered-by-name choices read from [LAST]; resolved to indices after load
DIM SHARED AI_LAST_TOOL_NAME$
DIM SHARED AI_LAST_STYLE_NAME$

' The AI window (AI/AI-DIALOG, AIW_).
CONST AIW_W = 600, AIW_H = 400, AIW_WORDS = 14 ' (the macro words shown before MORE...)
TYPE AIW_OBJ
    page    AS INTEGER ' 0 GENERATE, 1 TOOLS, 2 STYLES, 3 PROMPTS
    sel     AS INTEGER ' the one picked in the page's list
    prompt  AS STRING
    saved   AS INTEGER ' SAVED, TOOL, STYLE: numbers in their lists (0 = none)
    tool    AS INTEGER
    style   AS INTEGER
    w       AS INTEGER
    h       AS INTEGER
    x       AS INTEGER
    y       AS INTEGER
    at      AS INTEGER ' AI_POS_*
    seed    AS LONG
    useSeed AS INTEGER
    count   AS INTEGER
    group   AS STRING
    fold    AS INTEGER ' SHOW COMMAND is open (it stays as it was left)
    more    AS INTEGER ' all macro words show
    field   AS STRING  ' the field typed in last
    dirty   AS INTEGER ' AIW_fill is due
    stale   AS INTEGER ' the dropdowns name things that have changed
    rev     AS INTEGER ' QA
    qa      AS STRING
END TYPE
DIM SHARED AIW AS AIW_OBJ

' Results of the generate dialog (AI_DLG_generate%). Shared rather than BYREF
' params because QB64 passes by reference and the dialog calls into code that
' touches the same globals — copying out once, here, keeps that unambiguous.
DIM SHARED AI_DLG_TOOL%
DIM SHARED AI_DLG_STYLE%
DIM SHARED AI_DLG_PROMPT$
DIM SHARED AI_DLG_W%
DIM SHARED AI_DLG_H%
DIM SHARED AI_DLG_X%
DIM SHARED AI_DLG_Y%
DIM SHARED AI_DLG_SEED&
DIM SHARED AI_DLG_COUNT%
DIM SHARED AI_DLG_GROUP$
' Set by a caller (Regenerate) to open the dialog with USE SEED ticked, so it
' reproduces by default. Not remembered; the dialog clears it.
DIM SHARED AI_DLG_REUSE_SEED%

' Poll interval for the running job, in seconds. Generation takes tens of
' seconds to minutes, so checking every frame would be pure syscall waste.
CONST AI_POLL_INTERVAL#   = 0.5
CONST AI_DEFAULT_TIMEOUT# = 600 ' 10 minutes

AI_init

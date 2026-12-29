# Spare Page (an idea, never finished)

A second canvas beside the document: toggle it, copy the canvas to it, copy it back as a layer.
Saved from a stash of 2026-04-18 (on 6d1882a). Only the command handlers were written: `SPARE_PAGE_ACTIVE%`
and `SPARE_PAGE_IMG&` are declared nowhere, nothing draws the page, and new action ids are needed
(1805-1807 were taken by other commands since; ask `DEV/check-action-ids.py --free 5`).

```diff
diff --git a/GUI/COMMAND.BM b/GUI/COMMAND.BM
index 786a4a75..79ce34ee 100644
--- a/GUI/COMMAND.BM
+++ b/GUI/COMMAND.BM
@@ -240,6 +240,9 @@ SUB CMD_init ()
     CMD_register "Crop Canvas", "", CMD_CAT_CANVAS, 1802
     CMD_register "Flip Canvas Horizontal", "", CMD_CAT_CANVAS, 1803
     CMD_register "Flip Canvas Vertical", "", CMD_CAT_CANVAS, 1804
+    CMD_register "Spare Page: Toggle", "", CMD_CAT_CANVAS, 1805
+    CMD_register "Spare Page: Copy Canvas to Spare", "", CMD_CAT_CANVAS, 1806
+    CMD_register "Spare Page: Copy Spare to Layer", "", CMD_CAT_CANVAS, 1807
 
     ' ========== IMAGE ==========
     CMD_register "Brightness/Contrast...", "", CMD_CAT_IMAGE, 2001
@@ -4140,6 +4143,76 @@ SUB CMD_execute_action (action_id AS INTEGER)
             INVALIDATE_layers
             FRAME_IDLE% = FALSE
 
+        CASE 1805  ' Spare Page: Toggle on/off
+            SPARE_PAGE_ACTIVE% = NOT SPARE_PAGE_ACTIVE%
+            BLEND_invalidate_cache
+            SCENE_DIRTY% = TRUE
+            GUI_NEEDS_REDRAW% = TRUE
+            FRAME_IDLE% = FALSE
+            IF SPARE_PAGE_ACTIVE% THEN
+                _LOGINFO "CMD 1805: Spare page ON"
+            ELSE
+                _LOGINFO "CMD 1805: Spare page OFF"
+            END IF
+
+        CASE 1806  ' Spare Page: Copy flat canvas composite → spare page
+            DIM spFlat AS LONG
+            spFlat& = LAYERS_flatten&
+            IF spFlat& < -1 THEN
+                DIM spOldDest AS LONG
+                spOldDest& = _DEST
+                _DEST SPARE_PAGE_IMG&
+                _DONTBLEND SPARE_PAGE_IMG&
+                CLS , _RGBA32(0, 0, 0, 0)
+                _BLEND SPARE_PAGE_IMG&
+                _PUTIMAGE , spFlat&, SPARE_PAGE_IMG&
+                _DEST spOldDest&
+                _FREEIMAGE spFlat&
+                SOUND_play SND_CLIPBOARD
+                _LOGINFO "CMD 1806: Canvas copied to spare page"
+            END IF
+            FRAME_IDLE% = FALSE
+
+        CASE 1807  ' Spare Page: Copy spare page → SCRATCH layer (find or create)
+            DIM scratchIdx AS INTEGER
+            DIM scratchI AS INTEGER
+            scratchIdx% = 0
+            ' Find existing SCRATCH layer
+            FOR scratchI% = 1 TO MAX_LAYERS
+                IF LAYERS(scratchI%).imgHandle& < -1 THEN
+                    IF _TRIM$(LAYERS(scratchI%).name) = "SCRATCH" THEN
+                        scratchIdx% = scratchI%
+                        EXIT FOR
+                    END IF
+                END IF
+            NEXT scratchI%
+            ' If no SCRATCH layer found, create one at the top
+            IF scratchIdx% = 0 THEN
+                scratchIdx% = LAYERS_new_at_top%
+            END IF
+            IF scratchIdx% > 0 THEN
+                DIM spScrOld AS LONG
+                HISTORY_begin_group
+                ' Copy spare page pixels onto SCRATCH layer
+                spScrOld& = _DEST
+                _DEST LAYERS(scratchIdx%).imgHandle&
+                _DONTBLEND LAYERS(scratchIdx%).imgHandle&
+                CLS , _RGBA32(0, 0, 0, 0)
+                _BLEND LAYERS(scratchIdx%).imgHandle&
+                _PUTIMAGE , SPARE_PAGE_IMG&, LAYERS(scratchIdx%).imgHandle&
+                _DEST spScrOld&
+                LAYERS(scratchIdx%).name = "SCRATCH"
+                LAYERS(scratchIdx%).contentDirty% = TRUE
+                HISTORY_end_group
+                BLEND_invalidate_cache
+                CANVAS_DIRTY% = TRUE
+                SCENE_DIRTY% = TRUE
+                GUI_NEEDS_REDRAW% = TRUE
+                FRAME_IDLE% = FALSE
+                SOUND_play SND_CLIPBOARD
+                _LOGINFO "CMD 1807: Spare page copied to SCRATCH layer (slot " + STR$(scratchIdx%) + ")"
+            END IF
+
         ' ========== IMAGE ==========
         CASE 2001, 2002, 2003, 2004, 2005, 2006, 2009, 2010, 2011
             DIM grpExpImgAdj AS INTEGER
```

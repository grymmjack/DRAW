'$INCLUDEONCE

' Symbol layers (GUI/SYMBOL.BM): what an original looked like when its instances were drawn last.
TYPE SYM_BOX_OBJ
    id  AS LONG                         ' its historyId (0 = nothing known about this slot)
    h   AS DOUBLE                       ' a hash of its pixels
    x   AS INTEGER                      ' its content's box, canvas px
    y   AS INTEGER
    w   AS INTEGER
    ht  AS INTEGER
END TYPE

DIM SHARED SYM_BOX(1 TO MAX_LAYERS) AS SYM_BOX_OBJ
DIM SHARED SYM_SEEN AS STRING ' the history state the instances were compared with last (SYMBOL_tick)

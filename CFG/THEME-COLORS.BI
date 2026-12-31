''
' DRAW - CFG/THEME-COLORS.BI
' =============================================================================
' SETTINGS > COLORS: the theme's colors, changed by the user. Eight main colors,
' ten parts that follow one of them or have their own, and ALL COLORS AT ONCE
' (hue, saturation, brightness, contrast, button shade, invert) on top.
' The theme's files stay as they are: what is changed is CFG.THEME_COLORS, a
' line per theme ("DARK:ACCENT=FF8800,HUE=20|TEAL:..."), put over the values
' THEME_load read. Nothing set = every color exactly the theme's.
' Which color a theme key follows: THEMEP_color_table$ (DEV/theme-props-gen.py).
'
$INCLUDEONCE

CONST THC_MAX   = 1000 ' color keys (THEMEP_color_table$ has 651)
CONST THC_MAINS = 8    ' 1 to 8: the main colors
CONST THC_SLOTS = 18   ' 9 to 18: the parts
CONST THC_KNOBS = 6    ' HUE SATURATION BRIGHTNESS CONTRAST SHADE INVERT

TYPE THC_OBJ
    n      AS INTEGER ' color keys (0 = the table is not read yet)
    isOn   AS INTEGER ' something is changed
    gen    AS LONG    ' counts each change that reached the theme (forms made before it are stale)
    spec   AS STRING  ' what is applied now ("ACCENT=FF8800,HUE=20")
    recipe AS STRING  ' the theme file's own COLORS= line
    basis  AS STRING  ' the theme file's BASE= (its pictures and the keys it leaves out come from there)
    shade  AS INTEGER ' BUTTON SHADE now, percent
    shade0 AS INTEGER ' the recipe's
    icons  AS INTEGER ' BUTTON ICONS: 0 = AS DRAWN, 1 = TINTED
    icons0 AS INTEGER ' the recipe's
    icoSig AS STRING  ' what the loaded icons were made with (THC_icons_fresh)
    pick   AS INTEGER ' the color window was opened from the COLORS page: it shows its color live
    apWas  AS _UNSIGNED LONG ' AROUND CANVAS: the config's color and what it became
    apNow  AS _UNSIGNED LONG
    apGen  AS LONG
END TYPE
DIM SHARED THC AS THC_OBJ
DIM SHARED THC_KEY(1 TO THC_MAX) AS STRING
DIM SHARED THC_KIND(1 TO THC_MAX) AS INTEGER ' 0 = never touched, 1 = follows, 2 = only ALL COLORS AT ONCE
DIM SHARED THC_MAIN(1 TO THC_MAX) AS INTEGER ' 1 to 8
DIM SHARED THC_PART(1 TO THC_MAX) AS INTEGER ' 1 to 10: the surface of that part (slot 8 + it), 0 = none
DIM SHARED THC_BACK(1 TO THC_MAX) AS INTEGER ' a text: the key it is read on
DIM SHARED THC_RAW(1 TO THC_MAX) AS _UNSIGNED LONG ' as the theme's files have it
DIM SHARED THC_NOW(1 TO THC_MAX) AS _UNSIGNED LONG ' as it is in THEME
DIM SHARED THC_SET(1 TO THC_SLOTS) AS _UNSIGNED LONG ' the color given to a slot (0 = none)
DIM SHARED THC_DEF(1 TO THC_SLOTS) AS _UNSIGNED LONG ' the theme's
DIM SHARED THC_KNOB(1 TO THC_KNOBS) AS INTEGER

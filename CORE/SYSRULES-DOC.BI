''
' DRAW - CORE/SYSRULES-DOC.BI
' =============================================================================
' The document's SYSTEM (PLANS/SYSTEM-RULES.md 5.3a / 5.6, branch system-rules):
' a picture made from a SYSTEMS preset with rule keys keeps them - the system's
' name, its rules ON / OFF, the screen-wide colours (BG / BORDER / AUX palette
' entries) and the rule keys themselves (CORE/SYSRULES) - in SYSD_KEYS, a key
' blob (SYSR_kv_*). Shown as the [SYSTEM] chip beside the menu bar's last root
' (click: rules on / off), in the title ("[ZX SPECTRUM]" / "[ZX SPECTRUM - RULES
' OFF]") and as the apron's colour (the border, Rick's D7). Saved in the .draw's
' "drSy" chunk (an older DRAW skips it); reset by every document-creation path.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SYSD_ACT_TOGGLE = 3040  ' the [SYSTEM] chip / SYSTEM RULES ON / OFF
CONST SYSD_ACT_BORDER = 3041  ' the border colour = the FG colour's palette entry
CONST SYSD_ACT_BG = 3042      ' the screen background = the FG colour's entry
CONST SYSD_ACT_AUX = 3043     ' the auxiliary colour = the FG colour's entry
CONST SYSD_TIP_ID = 850       ' the chip's tooltip id (TOOLTIP_update: 850-899 free)

DIM SHARED SYSD_KEYS AS STRING     ' the document's system keys ("" = no system)
DIM SHARED SYSD_RULES AS SYSR_RULES ' ... its rule set (SYSR_rules_load of SYSD_KEYS)
DIM SHARED SYSD_CHIP_X AS INTEGER, SYSD_CHIP_W AS INTEGER ' the menu bar chip (W 0 = none)
DIM SHARED SYSD_CHIP_SHORT AS INTEGER ' TRUE: the bar is narrow, the chip shows SYSTEM_SHORT

''
' DRAW - GUI/PALETTE-PICKER.BI
' =============================================================================
' Palette picker dialog
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE


' Set TRUE by PALETTE_PICKER_show when user clicks the Transparent button
DIM SHARED PALETTE_PICKER_CHOSE_TRANSPARENT%
' Set it before the call where transparent makes no sense (outline, shadow): no such button
DIM SHARED PALETTE_PICKER_NO_CLEAR%

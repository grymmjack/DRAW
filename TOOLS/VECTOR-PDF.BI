''
' DRAW - TOOLS/VECTOR-PDF.BI
' =============================================================================
' A picture as PDF 1.4 or EPS (PostScript level 3), written by hand (VPD_; pure: it reads the
' model VEC_O and images, no DRAW global). Both take the same path text and the same shading
' dictionaries, so one writer does both:
'   VPD_begin w, h, eps    then, bottom to top:
'   VPD_layer_begin / VPD_model (the objects in VEC_O) / VPD_image img / VPD_layer_end op, blend
'   VPD_end$(title, thumb) the file
' PDF: opacity by ExtGState, groups and layers as transparency groups, a gradient's alpha as a
' soft mask, repeated / reflected / conical gradients spelled out, pictures as image objects
' with their alpha. EPS has no transparency: colours are mixed with white instead (VPD_NOTE says
' so), a picture's pixels are there from half covered on.
' QA: vector-pdf.sh (rendered by pdftoppm / gs against DRAW's own picture); vector-unit.bas.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DIM SHARED VPD_W AS LONG, VPD_H AS LONG, VPD_EPS AS INTEGER
DIM SHARED VPD_PLAIN AS INTEGER   ' TRUE = streams not compressed (the unit test reads them)
DIM SHARED VPD_NOTE AS STRING     ' what the format could not say
REDIM SHARED VPD_O(1 TO 64) AS STRING ' the PDF's objects; 1 catalog, 2 pages, 3 page, 4 resources, 5 info
DIM SHARED VPD_ON AS LONG
DIM SHARED VPD_B(0 TO 140) AS STRING, VPD_BL(0 TO 140) AS LONG, VPD_LV AS INTEGER ' content being written: a form in a form ...
DIM SHARED VPD_GSN AS LONG, VPD_GSK AS STRING, VPD_GSR AS STRING ' graphics states: how many, their keys, their resource entries
DIM SHARED VPD_PN AS LONG, VPD_PR AS STRING ' patterns
DIM SHARED VPD_XN AS LONG, VPD_XR AS STRING ' forms and images
DIM SHARED VPD_OP(0 TO 140) AS DOUBLE ' EPS: how much of a colour is left over white
REDIM SHARED VPD_SP(0 TO 8) AS DOUBLE, VPD_SC(0 TO 8) AS _UNSIGNED LONG ' a gradient's stops, spelled out
DIM SHARED VPD_SN AS LONG

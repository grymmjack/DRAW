'' GAMUT - an arcade game's title screen, with a form that uses every control the UX
'' library has: text, password, search, email / url / tel, number, range (both ways),
'' checkbox, switch, radio, segmented, radiogroup, toggle button, colour, file, folder,
'' save, key, hidden, textarea, select with groups, a list, a list of many, a tree, two
'' tables (one sortable, one filled from the textarea), a menu and a right-click menu,
'' an accordion, fieldsets, a picture browser, a meter, a progress bar, outputs,
'' on-click buttons and a DRAW command. Its form is GAMUT.html (with GAMUT.css) beside
'' this file: the comment at its top says where each control is and what it changes.
''
'' Every value changes something on the screen:
''   TITLE  the title: its words, font, size, height, wave, style, colours; the menu:
''          GLOW, SPARKLE, ALIGN, TCASE
''   SCENE  the background (BG: SOLID / FADE / STARS / GRID / PICTURE), SKY1 / SKY2,
''          STARS, PICTURE + PICFIT + DIM, SCANLINES, CRT
''   CAST   the EMBLEM over the title, DECOR (SUN RAYS BORDER CONFETTI GROUND MOON),
''          the marchers along the bottom (SPRITES, SPRITESIZE, SPRITEDIR, SEED, SPRCOL)
''   SCORE  the high score box (SHOWSCORES, HILITE, PLAYER, MYSCORE, FIND), LIVES, CHEAT
''   MORE   PRESS [STARTKEY] TO START (BLINK), the HUD, the coin-op corner (COINOP,
''          COINTEXT, COINS), the credit line (CREDITS, STAR, EMAIL, WEB, PHONE),
''          the boxes' LOOK / FACE / INK / ACCENT / ZOOM / SHADOW / SHSOFT, COPY + COPYTO
''   (hidden) VERSION, in the corner
'' An animated layer (ANIM frames) moves: the wave, the stars, the blinking, the march.
''
'' It also runs ON ITS OWN, with the same form beside the picture (DRAW-LAYER-FORM.BI):
'' set $Let STANDALONE = 1 below (it needs the QB64_GJ_LIB UX library from DRAW's source), then
''     qb64pe -x GAMUT.draw.bas  then  ./GAMUT.draw   (ESC quits, CTRL+S saves OUTPUT.PNG)
'' The drawing uses the UI samples' kit (UI/UI-KIT.BI): boxes in a LOOK, icons, fonts.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 480 360
$Console
$ScreenHide
' STANDALONE 1 = it also runs ON ITS OWN with its form (needs the QB64_GJ_LIB UX library: DRAW's source)
$Let STANDALONE = 0
$If STANDALONE = 1 Then
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BI'
    '$INCLUDE:'DRAW-LAYER-FORM.BI'
$End If
'$INCLUDE:'UI/UI-KIT.BI'
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
Dim copyTo$
On Error GoTo LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 480
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 360
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

$If STANDALONE = 1 Then
    ' run by hand: the window with the form, drawn again on each change
    If DRAW_FORM_standalone%(DO_CW&, DO_CH&) Then
        OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
        Do
            If DRAW_FORM_frame%(OUTPUT_IMAGE&) Then GamutDraw OUTPUT_IMAGE&
        Loop Until DRAW_FORM_done%
        System 0
    End If
$End If

' run by DRAW (or with an output file): draw once
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
GamutDraw OUTPUT_IMAGE&
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
' SAVE A COPY (the MORE tab): the same picture to a file of your choosing too
copyTo$ = DRAW_TEXT$("COPYTO", "")
If DRAW_NUM#("COPY", 0) <> 0 _AndAlso Len(copyTo$) > 0 Then
    If LCase$(Right$(copyTo$, 4)) <> ".png" Then copyTo$ = copyTo$ + ".png"
    _SaveImage copyTo$, OUTPUT_IMAGE&, "PNG"
End If
System 0
LayerFailed:
_Dest _Console ' the message to the console (DRAW's log), not into the picture
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' The whole screen into img. Everything is drawn on the kit's work picture (1/ZOOM of
' the layer), back to front; UI_end blows it up onto img.
Sub GamutDraw (img As Long)
    Dim oldDest As Long, oldSrc As Long, w As Single, h As Single, frm As Long
    Dim bodyF As Long, ttl$, tY As Single, tH As Single, tTop As Single, tBot As Single
    Dim y As Single, groundY As Single, footY As Single, decor$, prevFont As Long, room As Single
    oldDest = _Dest: oldSrc = _Source
    UI_begin img
    prevFont = _Font
    w = UI.w: h = UI.h
    frm = UI.frame
    decor$ = "|" + UCase$(DRAW_TEXT$("DECOR", "SUN|BORDER|GROUND")) + "|"

    ' the small letters: an 8 px arcade font - a smaller one when the pixels are bigger (the
    ' built-in 8 x 8 when DRAW's fonts are not there)
    If UI.zoom > 1 Then bodyF = LoadFontByName&("TINY5", 8, -1) Else bodyF = LoadFontByName&("PRESS START", 8, -1)
    If bodyF <= 0 Then bodyF = 8
    _Font bodyF

    ' where things go, top to bottom: HUD, title, subtitle, scores, prompt ... ground, footer
    footY = h - FooterHeight!
    groundY = footY - 4
    If InStr(decor$, "|GROUND|") Then groundY = footY - 12

    Background w, h, groundY, frm
    If InStr(decor$, "|CONFETTI|") Then Confetti w, groundY, frm
    ' the title: its height first (the emblem and the rest sit around it)
    ttl$ = TitleText$
    tH = TitleHeight!
    tY = h * (1 - UI_clamp!(DRAW_NUM#("TITLEY", 70), 0, 100) / 100)
    tTop = tY - tH / 2
    If tTop < EdgeY! + UI_texth! + 4 Then tTop = EdgeY! + UI_texth! + 4
    If tTop + tH > groundY Then tTop = groundY - tH
    tBot = tTop + tH
    If InStr(decor$, "|RAYS|") Then Rays w / 2, tTop + tH / 2, w, frm
    Emblem w / 2, tTop, frm
    TitleDraw ttl$, tTop, w, frm
    _Font bodyF
    y = tBot + 4
    y = Subtitle!(y, w)
    ' the scores when there is room for them, the prompt and the marchers under them
    room = groundY - 4
    If DRAW_NUM#("SPRITES", 6) > 0 Then room = room - DRAW_NUM#("SPRITESIZE", 22) / UI.zoom
    If DRAW_NUM#("SHOWSCORES", -1) <> 0 _AndAlso y + 6 + ScoreBoxHeight! + 8 + UI_texth! + 6 <= room Then y = ScoreBox!(y + 6, w, frm)
    Prompt y + 8, w, groundY, frm
    Marchers w, groundY, frm
    If InStr(decor$, "|BORDER|") Then Marquee w, h, frm
    If DRAW_NUM#("HUD", -1) <> 0 Then Hud w
    Footer w, footY, frm
    If DRAW_NUM#("SCANLINES", -1) <> 0 Then Scanlines w, h
    If DRAW_NUM#("CRT", -1) <> 0 Then Glass w, h

    _Font prevFont
    If bodyF > 32 Then _FreeFont bodyF
    UI_end
    _Dest oldDest: _Source oldSrc
End Sub

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' fonts
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' DRAW's fonts folder: from DRAW (DRAW_D_PN), else this sample's place in DRAW's tree.
Function FontDir$
    FontDir$ = UI_assets$
    If _DirExists(UI_assets$) = 0 Then FontDir$ = "../../ASSETS/FONTS/"
End Function

' One of DRAW's fonts by its name in the form, at size px (0 when it is not there).
' crisp: no smoothing (pixel fonts stay pixels).
Function LoadFontByName& (nm$, px As Integer, crisp As Integer)
    Dim f$, d$, o$
    d$ = FontDir$
    Select Case UCase$(nm$)
        Case "PRESS START": f$ = "ARCADE + GAMES/PressStart2P.ttf"
        Case "PUBLIC PIXEL": f$ = "RETRO/PublicPixel.ttf"
        Case "MINECRAFTIA": f$ = "ARCADE + GAMES/Minecraftia.ttf"
        Case "04B": f$ = "OLDSCHOOL/04B_03__.TTF"
        Case "TINY5": f$ = "Tiny5-Regular.ttf"
        Case "PICO-8": f$ = "PICO-8.ttf"
        Case "C64": f$ = "COMPUTERS/PetMe.ttf"
        Case "DPAINT": f$ = "DELUXE PAINT/dlxfont.ttf"
        Case "ALAGARD": f$ = "AMIGA/alagard.ttf"
        Case "HYPERSPACE": f$ = "VECTORISH/Hyperspace.otf"
        Case "VECTREX": f$ = "VECTORISH/vectrex-regular.ttf"
        Case "8X16": LoadFontByName& = 16: Exit Function
        Case Else: Exit Function
    End Select
    If crisp Then o$ = "DONTBLEND"
    LoadFontByName& = UI_loadfont&(d$ + f$, px, o$)
End Function

' The title's font: a file of your own (TFILE), else TFONT, at TSIZE / ZOOM.
Function TitleFont&
    Dim f As Long, px As Integer, ff$, crisp As Integer
    px = UI_clampi%(DRAW_NUM#("TSIZE", 24) / UI.zoom, 8, 96)
    crisp = (RTrim$(UI.look) = "PIXEL")
    ff$ = DRAW_TEXT$("TFILE", "")
    If Len(ff$) Then f = UI_loadfont&(ff$, px, IIF$(crisp, "DONTBLEND", ""))
    If f <= 0 Then f = LoadFontByName&(DRAW_IN$("TFONT", "PRESS START"), px, crisp)
    If f <= 0 Then f = 16
    TitleFont& = f
End Function

Function IIF$ (c As Integer, a$, b$)
    If c Then IIF$ = a$ Else IIF$ = b$
End Function

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' the background
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Sub Background (w As Single, h As Single, groundY As Single, frm As Long)
    Dim bg$, sky1 As _Unsigned Long, sky2 As _Unsigned Long, y As Long, horizon As Single
    Dim i As Long, gy As Single, t As Single, decor$, n As Long
    bg$ = UCase$(DRAW_IN$("BG", "GRID"))
    decor$ = "|" + UCase$(DRAW_TEXT$("DECOR", "SUN|BORDER|GROUND")) + "|"
    sky1 = UI_hex~&(DRAW_IN$("SKY1", "#120A2E"), 255)
    sky2 = UI_hex~&(DRAW_IN$("SKY2", "#FF2E97"), 255)
    horizon = Int(h * .62)
    Select Case bg$
        Case "SOLID": Line (0, 0)-(w - 1, h - 1), sky1, BF
        Case "FADE"
            For y = 0 To h - 1: Line (0, y)-(w - 1, y), UI_mix~&(sky1, sky2, y / (h - 1)): Next
        Case "STARS"
            Line (0, 0)-(w - 1, h - 1), sky1, BF
            StarField w, h, frm, sky2
        Case "PICTURE"
            Line (0, 0)-(w - 1, h - 1), sky1, BF
            Picture w, h
        Case Else ' GRID: a sky fading down to the horizon, a floor of lines running away
            For y = 0 To horizon: Line (0, y)-(w - 1, y), UI_mix~&(sky1, UI_mix~&(sky1, sky2, .45), y / horizon): Next
            Line (0, horizon)-(w - 1, h - 1), UI_mix~&(sky1, _RGB32(0, 0, 0), .4), BF
            StarField w, horizon * .8, frm, _RGB32(255, 255, 255)
    End Select
    ' the sun / the moon sit on the horizon (the GRID's, else two thirds down)
    If InStr(decor$, "|SUN|") Then Sun w / 2, horizon, h * .2, sky2, bg$
    If InStr(decor$, "|MOON|") Then Moon w * .82, h * .2, h * .07
    If bg$ = "GRID" Then
        ' lines toward the middle of the horizon, and lines across that close up far away
        For i = -12 To 12
            Line (w / 2 + i * w / 24, horizon)-(w / 2 + i * w * .3, h), UI_alpha~&(sky2, 200)
        Next
        n = 10
        For i = 0 To n
            t = ((i + (frm Mod 4) / 4) / n) ^ 2 ' (the floor rolls toward you, frame by frame)
            gy = horizon + t * (h - horizon)
            Line (0, gy)-(w - 1, gy), UI_alpha~&(sky2, 80 + 175 * t)
        Next
        Line (0, horizon)-(w - 1, horizon), UI_lit~&(sky2, .5)
    End If
    If InStr(decor$, "|GROUND|") Then Ground w, groundY
End Sub

' n stars (STARS), the same each time for a seed; every other frame some of them dim.
Sub StarField (w As Single, h As Single, frm As Long, tint As _Unsigned Long)
    Dim n As Long, i As Long, x As Single, y As Single, b As Single, k As _Unsigned Long
    n = DRAW_NUM#("STARS", 120)
    Randomize Using 1977
    For i = 1 To n
        x = Rnd * w: y = Rnd * h: b = .3 + Rnd * .7
        If ((i + frm) Mod 7) = 0 Then b = b * .3 ' a twinkle
        k = UI_mix~&(tint, _RGB32(255, 255, 255), .6)
        PSet (x, y), UI_alpha~&(k, 255 * b)
        If b > .9 Then PSet (x + 1, y), UI_alpha~&(k, 120): PSet (x - 1, y), UI_alpha~&(k, 120): PSet (x, y + 1), UI_alpha~&(k, 120): PSet (x, y - 1), UI_alpha~&(k, 120)
    Next
End Sub

' The picture chosen in the browser (PICTURE), fitted (PICFIT) and darkened (DIM).
Sub Picture (w As Single, h As Single)
    Dim p$, pic As Long, fit$, k As Single, pw As Single, ph As Single, x As Single, y As Single
    p$ = DRAW_TEXT$("PICTURE", "")
    If InStr(p$, "|") Then p$ = Left$(p$, InStr(p$, "|") - 1)
    If Len(p$) = 0 Then Exit Sub
    If _FileExists(p$) = 0 Then p$ = DRAW_IN$("S_PN", "") + p$ ' (relative: from the form's folder)
    If _FileExists(p$) = 0 Then Exit Sub
    pic = _LoadImage(p$, 32)
    If pic >= -1 Then Exit Sub
    fit$ = UCase$(DRAW_IN$("PICFIT", "FILL"))
    Select Case fit$
        Case "STRETCH": _PutImage (0, 0)-(w - 1, h - 1), pic
        Case "TILE"
            For y = 0 To h - 1 Step _Height(pic)
                For x = 0 To w - 1 Step _Width(pic)
                    _PutImage (x, y), pic
                Next
            Next
        Case Else ' FIT: all of it shows; FILL: no gaps
            k = UI_mn!(w / _Width(pic), h / _Height(pic))
            If fit$ = "FILL" Then k = UI_mx!(w / _Width(pic), h / _Height(pic))
            pw = _Width(pic) * k: ph = _Height(pic) * k
            _PutImage ((w - pw) / 2, (h - ph) / 2)-((w + pw) / 2 - 1, (h + ph) / 2 - 1), pic
    End Select
    _FreeImage pic
    Line (0, 0)-(w - 1, h - 1), _RGBA32(0, 0, 0, 255 * UI_clamp!(DRAW_NUM#("DIM", 40), 0, 90) / 100), BF
End Sub

' A striped sunset sun, its bottom cut off by the horizon.
Sub Sun (cx As Single, cy As Single, r As Single, tint As _Unsigned Long, bg$)
    Dim y As Long, hw As Single, top As _Unsigned Long, bot As _Unsigned Long, gap As Single
    top = _RGB32(255, 230, 90): bot = tint
    For y = cy - r To cy
        hw = Sqr(UI_mx!(0, r * r - (y - cy) * (y - cy)))
        gap = (cy - y) / r ' the stripes get thicker toward the bottom
        If gap < .45 _AndAlso ((y Mod 6) < (1 + (.45 - gap) * 8)) Then _Continue
        Line (cx - hw, y)-(cx + hw, y), UI_mix~&(top, bot, (y - (cy - r)) / r)
    Next
    If bg$ <> "GRID" Then Line (cx - r * 1.4, cy)-(cx + r * 1.4, cy), UI_alpha~&(tint, 160)
End Sub

' A crescent: the pixels inside one circle and outside another, a little up and right.
Sub Moon (cx As Single, cy As Single, r As Single)
    Dim x As Long, y As Long, d1 As Single, d2 As Single
    For y = cy - r - 1 To cy + r + 1
        For x = cx - r - 1 To cx + r + 1
            d1 = Sqr((x - cx) ^ 2 + (y - cy) ^ 2)
            d2 = Sqr((x - cx - r * .45) ^ 2 + (y - cy + r * .2) ^ 2)
            If d1 <= r _AndAlso d2 > r * .85 Then PSet (x, y), _RGB32(240, 240, 220)
        Next
    Next
End Sub

' Rays from behind the title, turning a little each frame.
Sub Rays (cx As Single, cy As Single, w As Single, frm As Long)
    Dim i As Long, a As Single, a2 As Single, rr As Single, c As _Unsigned Long
    rr = w
    c = UI_alpha~&(UI_hex~&(DRAW_IN$("TCOL1", "#FFE45C"), 255), 40)
    For i = 0 To 15
        a = i * 6.2831853 / 16 + frm * .05: a2 = a + .12
        UI_PX!(1) = cx: UI_PY!(1) = cy
        UI_PX!(2) = cx + Cos(a) * rr: UI_PY!(2) = cy + Sin(a) * rr
        UI_PX!(3) = cx + Cos(a2) * rr: UI_PY!(3) = cy + Sin(a2) * rr
        UI_poly 3, c
    Next
End Sub

' A checkered strip for the marchers to walk on.
Sub Ground (w As Single, y0 As Single)
    Dim x As Long, k As Long, a As _Unsigned Long, b As _Unsigned Long
    a = _RGB32(70, 50, 30): b = _RGB32(110, 80, 40)
    For x = 0 To w Step 8
        k = k + 1
        Line (x, y0)-(x + 7, y0 + 7), IIF_c~&(k Mod 2, a, b), BF
    Next
    Line (0, y0)-(w - 1, y0), _RGB32(160, 220, 90)
End Sub

Function IIF_c~& (c As Long, a As _Unsigned Long, b As _Unsigned Long)
    If c Then IIF_c~& = a Else IIF_c~& = b
End Function

' Bits of colour falling (they move down with the frames).
Sub Confetti (w As Single, h As Single, frm As Long)
    Dim i As Long, x As Single, y As Single, c As _Unsigned Long
    Randomize Using 4242
    For i = 1 To 70
        x = Rnd * w: y = Rnd * h
        y = y + frm * (1 + Rnd * 2): y = y - Int(y / h) * h
        c = _RGB32(80 + Rnd * 175, 80 + Rnd * 175, 80 + Rnd * 175)
        If Rnd < .5 Then Line (x, y)-(x + 2, y + 1), c, BF Else Line (x, y)-(x + 1, y + 2), c, BF
    Next
End Sub

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' the title
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' TITLE in its letter case (TCASE: UPPER, ASIS, SPACED).
Function TitleText$
    Dim t$, i As Long, s$
    t$ = DRAW_TEXT$("TITLE", "GAMUT")
    Select Case UCase$(DRAW_IN$("TCASE", "UPPER"))
        Case "ASIS"
        Case "SPACED"
            t$ = UCase$(t$)
            For i = 1 To Len(t$): s$ = s$ + Mid$(t$, i, 1) + IIF$(i < Len(t$), " ", ""): Next
            t$ = s$
        Case Else: t$ = UCase$(t$)
    End Select
    TitleText$ = t$
End Function

Function TitleHeight!
    Dim f As Long, old As Long
    old = _Font
    f = TitleFont&
    _Font f
    TitleHeight! = _FontHeight + 6 + DRAW_NUM#("WAVE", 3) * 2 / UI.zoom
    _Font old
    If f > 32 Then _FreeFont f
End Function

' The title, its top at y0: the letters drawn white on a see-through picture (the mask),
' then laid on the screen column by column - each column raised by the wave, each row
' its colour between TCOL1 and TCOL2 - in the style (TSTYLE) with GLOW and SPARKLE.
Sub TitleDraw (t$, y0 As Single, w As Single, frm As Long)
    Dim f As Long, m As Long, old As Long, oldFont As Long, mw As Long, mh As Long, x0 As Single, al$
    Dim st$, c1 As _Unsigned Long, c2 As _Unsigned Long, wave As Single, i As Long
    Dim dk As _Unsigned Long, depth As Long
    If Len(t$) = 0 Then Exit Sub
    old = _Dest: oldFont = _Font
    f = TitleFont&
    _Font f
    mw = _PrintWidth(t$) + 4: mh = _FontHeight + 4
    _Font oldFont
    m = _NewImage(mw, mh, 32)
    _Dest m: _Font f
    Cls , _RGBA32(0, 0, 0, 0)
    _PrintMode _KeepBackground
    Color _RGB32(255, 255, 255)
    _PrintString (2, 2), t$
    _Font 16 ' (f is let go of before it is freed)
    _Dest old
    If f > 32 Then _FreeFont f

    al$ = UCase$(DRAW_IN$("ALIGN", "CENTER"))
    x0 = (w - mw) / 2
    If al$ = "LEFT" Then x0 = 10
    If al$ = "RIGHT" Then x0 = w - mw - 10
    st$ = UCase$(DRAW_IN$("TSTYLE", "3D"))
    c1 = UI_hex~&(DRAW_IN$("TCOL1", "#FFE45C"), 255)
    c2 = UI_hex~&(DRAW_IN$("TCOL2", "#FF4F8B"), 255)
    wave = DRAW_NUM#("WAVE", 3) / UI.zoom
    dk = UI_mix~&(c2, _RGB32(0, 0, 0), .55)
    y0 = y0 + wave

    If DRAW_NUM#("GLOW", -1) <> 0 Then ' a soft halo: the mask spread out, faint
        For i = 0 To 11
            MaskPut m, x0 + Cos(i * .5236) * 3, y0 + Sin(i * .5236) * 3, wave, frm, UI_alpha~&(c2, 34), UI_alpha~&(c2, 34), 0
        Next
    End If
    Select Case st$
        Case "OUTLINE" ' a dark edge all round, then the letters
            For i = 0 To 7
                MaskPut m, x0 + Sgn(Int(Cos(i * .785) * 1.5)), y0 + Sgn(Int(Sin(i * .785) * 1.5)), wave, frm, dk, dk, 0
            Next
            MaskPut m, x0, y0, wave, frm, c1, c2, 0
        Case "SHADOW"
            MaskPut m, x0 + 3, y0 + 3, wave, frm, _RGBA32(0, 0, 0, 150), _RGBA32(0, 0, 0, 150), 0
            MaskPut m, x0, y0, wave, frm, c1, c2, 0
        Case "3D" ' copies stepping down and right, darker: the letters stand out
            depth = UI_clampi%(_Height(m) / 8, 2, 8)
            For i = depth To 1 Step -1
                MaskPut m, x0 + i, y0 + i, wave, frm, UI_mix~&(dk, _RGB32(0, 0, 0), i / depth / 2), UI_mix~&(dk, _RGB32(0, 0, 0), i / depth / 2), 0
            Next
            MaskPut m, x0, y0, wave, frm, c1, c2, 0
        Case "CHROME" ' sky above a hard horizon, ground below: an 80s logo
            MaskPut m, x0 + 1, y0 + 1, wave, frm, dk, dk, 0
            MaskPut m, x0, y0, wave, frm, c1, c2, 1
        Case Else
            MaskPut m, x0, y0, wave, frm, c1, c2, 0
    End Select
    If DRAW_NUM#("SPARKLE", 0) <> 0 Then Sparkles x0, y0, mw, mh, frm
    _FreeImage m
End Sub

' The mask m onto the screen at x0, y0: each column raised by the wave, each row a
' colour between c1 (top) and c2 (bottom) - chrome: white to c1 down to the middle,
' then c2 to dark - its alpha the mask's.
Sub MaskPut (m As Long, x0 As Single, y0 As Single, wave As Single, frm As Long, c1 As _Unsigned Long, c2 As _Unsigned Long, chrome As Integer)
    Dim x As Long, y As Long, a As Long, mw As Long, mh As Long, dy As Single, c As _Unsigned Long, t As Single
    Dim oldSrc As Long
    oldSrc = _Source
    _Source m
    mw = _Width(m): mh = _Height(m)
    For x = 0 To mw - 1
        dy = Sin(x / 14 + frm * .7) * wave
        For y = 0 To mh - 1
            a = _Alpha32(Point(x, y))
            If a > 0 Then
                t = y / (mh - 1)
                If chrome Then
                    If t < .55 Then c = UI_mix~&(_RGB32(255, 255, 255), c1, t / .55) Else c = UI_mix~&(c2, _RGB32(20, 0, 40), (t - .55) / .45)
                Else
                    c = UI_mix~&(c1, c2, t)
                End If
                PSet (x0 + x, y0 + y + dy), _RGBA32(_Red32(c), _Green32(c), _Blue32(c), _Alpha32(c) * a / 255)
            End If
        Next
    Next
    _Source oldSrc
End Sub

' Four-point stars around the title, a few of them lit each frame.
Sub Sparkles (x0 As Single, y0 As Single, mw As Long, mh As Long, frm As Long)
    Dim i As Long, x As Single, y As Single, r As Single
    Randomize Using 777
    For i = 1 To 9
        x = x0 + Rnd * mw: y = y0 + Rnd * mh: r = 2 + Rnd * 3
        If ((i + frm) Mod 3) <> 0 Then
            UI_seg x - r, y, x + r, y, 1, _RGB32(255, 255, 255)
            UI_seg x, y - r, x, y + r, 1, _RGB32(255, 255, 255)
        End If
    Next
End Sub

' The EMBLEM (an icon chosen in the tree) over the title, in its glow.
Sub Emblem (cx As Single, titleTop As Single, frm As Long)
    Dim nm$, s As Single, c As _Unsigned Long, cy As Single
    nm$ = UCase$(DRAW_IN$("EMBLEM", "STAR"))
    If UI_is_icon%(nm$) = 0 Then Exit Sub
    s = 28 / UI.zoom + 4
    cy = titleTop - s / 2 - 4
    If cy - s / 2 < 14 Then Exit Sub ' (no room above the title)
    c = UI_hex~&(DRAW_IN$("EMBCOL", "#7CF6FF"), 255)
    UI_soft cx - s * .6, cy - s * .6, s * 1.2, s * 1.2, s * .6, 6, UI_alpha~&(c, 90 + 40 * (frm Mod 2))
    UI_icon nm$, cx, cy, s, c
End Sub

' The subtitle under the title; returns the y under it.
Function Subtitle! (y As Single, w As Single)
    Dim s$
    s$ = UCase$(DRAW_TEXT$("SUBTITLE", "THE EVERY-CONTROL EDITION"))
    Subtitle! = y
    If Len(s$) = 0 Then Exit Function
    UI_textin 0, y + 1, w, UI_texth!, s$, _RGBA32(0, 0, 0, 160), "C"
    UI_textin 0, y, w, UI_texth!, s$, UI.text, "C"
    Subtitle! = y + UI_texth! + 2
End Function

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' the scores, the prompt, the marchers
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' The high score box: five names from the table, you among them by your score. The row
' chosen in the form's table (HILITE) blinks in the ACCENT colour; names with FIND in
' them are underlined. Returns the y under the box.
Function ScoreBox! (y0 As Single, w As Single, frm As Long)
    Dim nm$(1 To 6), sc(1 To 6) As Long, i As Long, j As Long, n As Long, me$, my As Long
    Dim lh As Single, bw As Single, bh As Single, bx As Single, y As Single, hi$, fnd$
    Dim rowC As _Unsigned Long, tmpS As Long, tmpN$, shown As Long
    nm$(1) = "ACE": sc(1) = 98000: nm$(2) = "BOB": sc(2) = 75500: nm$(3) = "CAT": sc(3) = 51250
    nm$(4) = "DAN": sc(4) = 30000: nm$(5) = "EVE": sc(5) = 12100
    me$ = UCase$(Left$(DRAW_TEXT$("PLAYER", "YOU"), 3)): If Len(me$) = 0 Then me$ = "YOU"
    my = DRAW_NUM#("MYSCORE", 64000)
    nm$(6) = me$: sc(6) = my: n = 6
    For i = 2 To n ' (a few rows: a plain insertion sort, highest first)
        For j = i To 2 Step -1
            If sc(j) <= sc(j - 1) Then Exit For
            Swap sc(j), sc(j - 1): Swap nm$(j), nm$(j - 1)
        Next
    Next
    hi$ = UCase$(DRAW_IN$("HILITE", "BOB"))
    fnd$ = UCase$(DRAW_TEXT$("FIND", ""))
    lh = UI_texth! + 3
    bw = UI_mn!(w - 20, UI_textw!("8TH  WWW  999999") + 24)
    shown = 5
    bh = ScoreBoxHeight!
    bx = (w - bw) / 2
    UI_surface bx, y0, bw, bh, "PANEL", "NORMAL"
    y = y0 + 4
    UI_textin bx, y, bw, lh, "HIGH SCORES", UI.accent, "C"
    y = y + lh
    For i = 1 To shown
        rowC = UI.text
        If nm$(i) = me$ _AndAlso sc(i) = my Then rowC = UI_mix~&(UI.text, UI.accent, .5) ' (you)
        If nm$(i) = hi$ Then
            If (frm Mod 2) = 0 Then
                Line (bx + 3, y - 1)-(bx + bw - 4, y + lh - 3), UI.accent, BF
                rowC = UI_on~&(UI.accent)
            Else
                rowC = UI.accent
            End If
        End If
        UI_textin bx + 8, y, bw - 16, lh, Ordinal$(i), rowC, "L"
        UI_textin bx, y, bw, lh, nm$(i), rowC, "C"
        UI_textin bx + 8, y, bw - 16, lh, LTrim$(Str$(sc(i))), rowC, "R"
        If Len(fnd$) _AndAlso InStr(nm$(i), fnd$) > 0 Then
            tmpN$ = nm$(i): tmpS = UI_textw!(tmpN$)
            Line (bx + (bw - tmpS) / 2, y + UI_texth! + 1)-(bx + (bw + tmpS) / 2, y + UI_texth! + 1), UI.accent
        End If
        y = y + lh
    Next
    ScoreBox! = y0 + bh
End Function

Function ScoreBoxHeight!
    ScoreBoxHeight! = (UI_texth! + 3) * 6 + 8
End Function

Function Ordinal$ (i As Long)
    Select Case i
        Case 1: Ordinal$ = "1ST"
        Case 2: Ordinal$ = "2ND"
        Case 3: Ordinal$ = "3RD"
        Case Else: Ordinal$ = LTrim$(Str$(i)) + "TH"
    End Select
End Function

' PRESS [KEY] TO START, the key drawn as a keycap; it blinks (BLINK) frame by frame.
Sub Prompt (y As Single, w As Single, groundY As Single, frm As Long)
    Dim k$, a$, b$, kw As Single, kh As Single, tw As Single, x As Single, c As _Unsigned Long
    If y + UI_texth! + 6 > groundY - 2 Then Exit Sub ' (no room left)
    k$ = UCase$(DRAW_TEXT$("STARTKEY", "ENTER")): If Len(k$) = 0 Then k$ = "ANY KEY"
    a$ = "PRESS ": b$ = " TO START"
    kw = UI_textw!(k$) + 10: kh = UI_texth! + 6
    tw = UI_textw!(a$) + kw + UI_textw!(b$)
    x = (w - tw) / 2
    c = UI.text
    If DRAW_NUM#("BLINK", -1) <> 0 _AndAlso (frm Mod 2) = 1 Then c = UI_alpha~&(UI.text, 70)
    UI_text x, y + 3, a$, c
    x = x + UI_textw!(a$)
    UI_surface x, y, kw, kh, "BUTTON", "NORMAL"
    UI_textin x, y, kw, kh, k$, UI.accent, "C"
    UI_text x + kw, y + 3, b$, c
End Sub

' The marchers: SPRITES of them along the ground, SPRITESIZE big - pictures from the
' folder SPRITEDIR, else invaders made from the SEED (their legs swap each frame).
Sub Marchers (w As Single, groundY As Single, frm As Long)
    Dim n As Long, sz As Single, i As Long, x As Single, gap As Single, dir$, f$, pics As Long
    Dim pic(1 To 12) As Long, k As Long, c As _Unsigned Long, seed As Long
    n = UI_clampi%(DRAW_NUM#("SPRITES", 6), 0, 12)
    If n = 0 Then Exit Sub
    sz = UI_clamp!(DRAW_NUM#("SPRITESIZE", 22), 8, 40) / UI.zoom
    If sz < 5 Then sz = 5
    seed = DRAW_NUM#("SEED", 64)
    c = UI_hex~&(DRAW_IN$("SPRCOL", "#8CFF6A"), 255)
    dir$ = DRAW_TEXT$("SPRITEDIR", "")
    If Len(dir$) _AndAlso _DirExists(dir$) Then ' the pictures in it (the first twelve)
        If Right$(dir$, 1) <> "/" _AndAlso Right$(dir$, 1) <> "\" Then dir$ = dir$ + "/"
        f$ = _Files$(dir$)
        Do While Len(f$) _AndAlso pics < 12
            Select Case LCase$(Right$(f$, 4))
                Case ".png", ".gif", ".bmp", ".jpg"
                    k = _LoadImage(dir$ + f$, 32)
                    If k < -1 Then pics = pics + 1: pic(pics) = k
            End Select
            f$ = _Files$
        Loop
    End If
    gap = (w - n * sz) / (n + 1)
    x = gap + (frm Mod 8) * gap / 8 - gap / 2 ' (they shuffle along frame by frame)
    For i = 1 To n
        If pics > 0 Then
            k = pic(((i - 1) Mod pics) + 1)
            _PutImage (x, groundY - sz)-(x + sz - 1, groundY - 1), k
        Else
            Invader x, groundY - sz, sz, seed + i Mod 3, (frm + i) Mod 2, UI_mix~&(c, _RGB32(255, 255, 255), (i Mod 3) * .15)
        End If
        x = x + sz + gap
    Next
    For i = 1 To pics: _FreeImage pic(i): Next
End Sub

' A space invader made from a seed: 5 columns of random cells mirrored to 9, 8 rows;
' legs (the last row) in one of two poses.
Sub Invader (x0 As Single, y0 As Single, sz As Single, seed As Long, pose As Long, c As _Unsigned Long)
    Dim r As Long, q As Long, cell As Single, filled As Long
    cell = sz / 9
    Randomize Using seed * 31 + 7
    For r = 0 To 6
        For q = 0 To 4
            filled = (Rnd < .55)
            If r = 2 _AndAlso q = 2 Then filled = 0 ' (eyes)
            If r = 3 _AndAlso q = 4 Then filled = -1 ' (a solid middle)
            If filled Then
                Line (x0 + q * cell, y0 + r * cell)-(x0 + (q + 1) * cell - 1, y0 + (r + 1) * cell - 1), c, BF
                Line (x0 + (8 - q) * cell, y0 + r * cell)-(x0 + (9 - q) * cell - 1, y0 + (r + 1) * cell - 1), c, BF
            End If
        Next
    Next
    For q = 0 To 8 ' the legs: every other column, the other ones in the other pose
        If q <> 4 _AndAlso ((q + pose) Mod 2) = 1 Then
            Line (x0 + q * cell, y0 + 7 * cell)-(x0 + (q + 1) * cell - 1, y0 + 8 * cell - 1), c, BF
        End If
    Next
End Sub

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' the frame: marquee lights, HUD, footer, scanlines, glass
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' A border of bulbs round the edge, every third one lit (they chase each frame).
Sub Marquee (w As Single, h As Single, frm As Long)
    Dim i As Long, n As Long, p As Single, x As Single, y As Single, per As Single, lit As _Unsigned Long, unlit As _Unsigned Long
    lit = UI.accent: unlit = UI_mix~&(UI.accent, _RGB32(0, 0, 0), .7)
    Line (1, 1)-(w - 2, h - 2), UI_alpha~&(UI.accent, 120), B
    per = 2 * (w + h) - 8
    n = Int(per / 10)
    For i = 0 To n - 1
        p = i * per / n
        If p < w - 4 Then
            x = 2 + p: y = 2
        ElseIf p < w - 4 + h - 4 Then
            x = w - 3: y = 2 + p - (w - 4)
        ElseIf p < 2 * (w - 4) + h - 4 Then
            x = w - 3 - (p - (w - 4 + h - 4)): y = h - 3
        Else
            x = 2: y = h - 3 - (p - (2 * (w - 4) + h - 4))
        End If
        If ((i + frm) Mod 3) = 0 Then UI_disc x, y, 1.6, lit Else UI_disc x, y, 1.2, unlit
    Next
End Sub

' 1UP and the score, HI and the best score, the lives (hearts; CHEAT: for ever).
Sub Hud (w As Single)
    Dim my As Long, best As Long, lives As Long, i As Long, s As Single, x As Single, y As Single, ch$
    my = DRAW_NUM#("MYSCORE", 64000)
    best = 98000: If my > best Then best = my
    lives = UI_clampi%(DRAW_NUM#("LIVES", 3), 0, 9)
    ch$ = DRAW_TEXT$("CHEAT", "")
    y = EdgeY!
    UI_text EdgeX!, y, "1UP", _RGB32(255, 70, 70)
    UI_text EdgeX! + UI_textw!("1UP "), y, Right$("000000" + LTrim$(Str$(my)), 6), UI.text
    UI_textin 0, y, w, UI_texth!, "HI " + Right$("000000" + LTrim$(Str$(best)), 6), UI.text, "C"
    s = UI_texth! + 1
    x = w - EdgeX! - s / 2
    If Len(ch$) Then
        UI_icon "HEART", x, y + s / 2 - 1, s, _RGB32(255, 70, 110)
        UI_text x - s / 2 - UI_textw!("99X") - 2, y, "99X", _RGB32(255, 70, 110)
        UI_textin 0, y + s + 2, w - EdgeX!, UI_texth!, "CHEAT MODE", _RGB32(255, 70, 110), "R"
    Else
        For i = 1 To lives
            UI_icon "HEART", x, y + s / 2 - 1, s, _RGB32(255, 70, 110)
            x = x - s - 1
        Next
    End If
End Sub

Function FooterHeight!
    FooterHeight! = (UI_texth! + 3) * 3 + EdgeY!
End Function

' How far the HUD and the footer keep from the edges: more behind curved glass (CRT).
Function EdgeX!
    If DRAW_NUM#("CRT", -1) <> 0 Then EdgeX! = UI.w * .06 Else EdgeX! = 8 / UI.zoom + 2
End Function

Function EdgeY!
    If DRAW_NUM#("CRT", -1) <> 0 Then EdgeY! = UI.h * .035 Else EdgeY! = 5 / UI.zoom + 1
End Function

' Three lines at the bottom: the coin-op corner (COINTEXT, CREDIT n), the credit line
' chosen in the form's table (STAR; else the first of CREDITS), the small print
' (EMAIL, WEB, PHONE, VERSION).
Sub Footer (w As Single, y0 As Single, frm As Long)
    Dim lh As Single, cr$, star$, small$, line1$, coins As Long, y As Single, dimC As _Unsigned Long
    lh = UI_texth! + 3
    y = y0 + 2
    dimC = UI_mix~&(UI.text, _RGB32(0, 0, 0), .35)
    If DRAW_NUM#("COINOP", -1) <> 0 Then
        coins = UI_clampi%(DRAW_NUM#("COINS", 0), 0, 99)
        If coins > 0 _OrElse (frm Mod 2) = 0 Then UI_text EdgeX!, y, UCase$(DRAW_TEXT$("COINTEXT", "INSERT COIN")), UI.accent
        UI_textin 0, y, w - EdgeX!, lh, "CREDIT" + Str$(coins), UI.text, "R"
    End If
    y = y + lh
    cr$ = DRAW_TEXT$("CREDITS", "(C) 1987 GAMUT SOFT")
    star$ = DRAW_TEXT$("STAR", "")
    line1$ = cr$
    If InStr(line1$, Chr$(10)) Then line1$ = Left$(line1$, InStr(line1$, Chr$(10)) - 1)
    If Len(star$) Then line1$ = star$
    UI_textin 0, y, w, lh, UCase$(line1$), UI.text, "C"
    y = y + lh
    small$ = DRAW_TEXT$("EMAIL", "")
    If Len(DRAW_TEXT$("WEB", "")) Then small$ = small$ + IIF$(Len(small$) > 0, "  ", "") + DRAW_TEXT$("WEB", "")
    If Len(DRAW_TEXT$("PHONE", "")) Then small$ = small$ + IIF$(Len(small$) > 0, "  ", "") + DRAW_TEXT$("PHONE", "")
    UI_textin 0, y, w, lh, UCase$(small$), dimC, "C"
    UI_textin 0, y, w - EdgeX!, lh, "V" + DRAW_TEXT$("VERSION", "1.2.0"), UI_alpha~&(dimC, 140), "R"
End Sub

' Every other line darker.
Sub Scanlines (w As Single, h As Single)
    Dim y As Long
    For y = 1 To h - 1 Step 2
        Line (0, y)-(w - 1, y), _RGBA32(0, 0, 0, 50)
    Next
End Sub

' A curved glass screen: the corners rounded off in black, the edges darker.
Sub Glass (w As Single, h As Single)
    Dim x As Long, y As Long, dx As Single, dy As Single, e As Single, a As Long
    For y = 0 To h - 1
        dy = (y - h / 2) / (h / 2)
        For x = 0 To w - 1
            dx = (x - w / 2) / (w / 2)
            e = (dx * dx) ^ 4 + (dy * dy) ^ 4 ' (a rounded square: 1 on its edge)
            If e > 1.3 Then
                PSet (x, y), _RGB32(0, 0, 0)
            ElseIf e > .8 Then
                a = (e - .8) / .5 * 190
                PSet (x, y), _RGBA32(0, 0, 0, a)
            End If
        Next
    Next
End Sub

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI/UI-KIT.BM'
$If STANDALONE = 1 Then
    '$INCLUDE:'DRAW-LAYER-FORM.BM'
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BM'
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'
$End If

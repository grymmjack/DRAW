'' ICICLES - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > SHAPE > ICICLES): icicles
'' hang from the lower edges of what is drawn, on a coat of ice along those edges.
'' LENGTH / WIDTH size them, COUNT is how close together they hang, VARIETY mixes long
'' ones with stubs, ICE COAT is the ice along the edge, BEND blows them sideways.
'' COLOURS: ICE, GLACIER, CRYSTAL (clear), the shape's own colour, DRAW's FG or your own.

'$DRAW:EFFECT
'$UX:INPUT LENGTH RANGE 4 300 70 1 "LENGTH"
'$UX:INPUT THICK RANGE 2 60 12 1 "WIDTH"
'$UX:INPUT COUNT RANGE 0 100 60 1 "COUNT"
'$UX:INPUT VARIETY RANGE 0 100 65 1 "VARIETY"
'$UX:INPUT COAT RANGE 0 100 45 1 "ICE COAT"
'$UX:INPUT BEND RANGE -100 100 0 1 "BEND"
'$UX:INPUT OPACITY RANGE 10 100 85 1 "OPACITY"
'$UX:INPUT COLORS SELECT ICE|GLACIER|CRYSTAL|SHAPE|FG|COLOUR ICE "COLOURS"
'$UX:INPUT C1 COLOR #A8DCF8 "COLOUR"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM lenP!, thick!, cnt!, variety!, coat!, bend!, opac!, cols$
DIM x&, y&, i&, n&, nx!, ny!, gap!, wid!, ln!, r!, cl!, iceC~&, rimT!, d!, u!, t!
DIM a!, lt!, c~&, glassy!
lenP! = FX_Num!("LENGTH", 70)
thick! = _MAX(1, FX_Num!("THICK", 12))
cnt! = FX_Num!("COUNT", 60) / 100
variety! = FX_Num!("VARIETY", 65) / 100
coat! = FX_Num!("COAT", 45) / 100
bend! = FX_Num!("BEND", 0) / 100
opac! = FX_Num!("OPACITY", 85) / 100
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "ICE"))
glassy! = 1
SELECT CASE cols$
    CASE "GLACIER": iceC~& = &HFF5EB4E0~&
    CASE "CRYSTAL": iceC~& = &HFFE8F4FF~&: glassy! = 1.6
    CASE "FG": iceC~& = FX_FG~&
    CASE "COLOUR": iceC~& = FX_Color~&("C1", "#A8DCF8")
    CASE ELSE: iceC~& = &HFFB4E2FA~&
END SELECT

n& = W& * H&
FX_Distances
DIM ins(0 TO n& - 1) AS _BYTE
DIM IA(0 TO n& - 1) AS SINGLE, IL(0 TO n& - 1) AS SINGLE, IC(0 TO n& - 1) AS _UNSIGNED LONG
DIM taken(0 TO n& - 1) AS _BYTE ' near an icicle already
FOR i& = 0 TO n& - 1
    IF _ALPHA32(FX_ORIG(i&)) >= 128 THEN ins(i&) = 1
NEXT i&

' the ice coat: the see-through pixels just under a downward-facing edge
IF coat! > 0 THEN
    FOR y& = 1 TO H& - 1
        FOR x& = 0 TO W& - 1
            i& = y& * W& + x&
            d! = FX_DOUT(i&)
            IF ins(i&) = 0 _ANDALSO d! > 0 _ANDALSO d! < 2 + thick! * 0.6 * coat! + 3 THEN
                FX_Normal x&, y&, nx!, ny!
                IF ny! > 0.5 THEN
                    rimT! = (1 + thick! * 0.45 * coat!) * (0.55 + 0.9 * FX_Fbm!(x& / (thick! * 1.5), 3.3, 3, 0.5)) * FX_Smooth!(0.5, 0.85, ny!)
                    IF d! < rimT! + 0.5 THEN
                        u! = d! / _MAX(rimT!, 0.5)
                        a! = FX_Clamp!(rimT! + 0.5 - d!, 0, 1) * (0.75 + 0.25 * (1 - u!))
                        IF a! > IA(i&) THEN
                            IA(i&) = a!: IL(i&) = 0.45 + 0.35 * u! + 0.25 * FX_Smooth!(0.5, 0.9, u!)
                            IC(i&) = IC_Root~&(x&, y&, iceC~&, cols$)
                        END IF
                    END IF
                END IF
            END IF
        NEXT x&
    NEXT y&
END IF

' the icicles: roots along the downward-facing edges, a gap between them
FOR x& = 0 TO W& - 1
    FOR y& = 0 TO H& - 2
        i& = y& * W& + x&
        IF ins(i&) _ANDALSO ins(i& + W&) = 0 THEN
            FX_Normal x&, y& + 1, nx!, ny!
            IF ny! > 0.7 THEN
                IF taken(i&) = 0 _ANDALSO IC_Under%(_MAX(0, x& - INT(thick! * 0.3)), y&, 3) _ANDALSO IC_Under%(_MIN(W& - 1, x& + INT(thick! * 0.3)), y&, 3) THEN
                    ' how far to the next one (COUNT), how wide and long this one is
                    gap! = thick! * (0.5 + (1 - cnt!) * 2.6) * (0.6 + 0.8 * FX_Rnd!)
                    IC_Take x&, y&, gap!, taken()
                    wid! = thick! * (0.55 + 0.6 * FX_Rnd!) * (ny! - 0.4) / 0.6
                    r! = FX_Rnd!
                    cl! = FX_Fbm!(x& / (thick! * 6 + 20), 9.1, 2, 0.5) ' long ones come in clusters
                    ln! = lenP! * ((1 - variety!) + variety! * (0.08 + 0.92 * r! * r!) * (0.4 + 1.4 * cl!))
                    ln! = _MAX(ln!, wid! * 0.9)
                    IC_Spike x& + 0.5, y& + 0.5, wid!, ln!, bend!, IC_Root~&(x&, y& + 1, iceC~&, cols$), IA(), IL(), IC()
                END IF
            END IF
        END IF
    NEXT y&
NEXT x&

' light -> colour: the ice is darker and see-through inside, light at its rim and its glint
FOR i& = 0 TO n& - 1
    a! = IA(i&)
    IF a! > 0.003 _ANDALSO ins(i&) = 0 THEN
        lt! = IL(i&): c~& = IC(i&)
        IF lt! < 0.5 THEN
            c~& = FX_Mix~&(FX_Shade~&(c~&, 0.55), c~&, lt! * 2)
        ELSE
            c~& = FX_Mix~&(c~&, &HFFFFFFFF~&, (lt! - 0.5) * 2)
        END IF
        t! = FX_Clamp!(a! * opac! * (1 - (1 - lt!) * 0.35 * glassy!), 0, 1)
        PX(i&) = FX_Over~&(FX_Fade~&(c~&, t!), FX_ORIG(i&))
    END IF
NEXT i&
FX_Done

'' The ice's colour for a root at (x, y): the shape's own colour there (SHAPE), else base.
FUNCTION IC_Root~& (x&, y&, iceC~&, cols$)
    DIM yy&, c~&
    IF cols$ <> "SHAPE" THEN IC_Root~& = iceC~&: EXIT FUNCTION
    FOR yy& = y& TO _MAX(0, y& - 8) STEP -1
        c~& = FX_ORIG(yy& * W& + x&)
        IF _ALPHA32(c~&) >= 128 THEN IC_Root~& = c~& OR &HFF000000~&: EXIT FUNCTION
    NEXT yy&
    IC_Root~& = iceC~&
END FUNCTION

'' TRUE when the shape is at (x, y) or up to k pixels above it.
FUNCTION IC_Under% (x&, y&, k&)
    DIM yy&
    FOR yy& = y& TO _MAX(0, y& - k&) STEP -1
        IF _ALPHA32(FX_ORIG(yy& * W& + x&)) >= 128 THEN IC_Under% = -1: EXIT FUNCTION
    NEXT yy&
END FUNCTION

'' Mark the pixels within r! of (x, y): no other icicle starts there.
SUB IC_Take (x&, y&, r!, taken() AS _BYTE)
    DIM xx&, yy&, rr&
    rr& = INT(r!)
    FOR yy& = _MAX(0, y& - rr&) TO _MIN(H& - 1, y& + rr&)
        FOR xx& = _MAX(0, x& - rr&) TO _MIN(W& - 1, x& + rr&)
            IF (xx& - x&) * (xx& - x&) + (yy& - y&) * (yy& - y&) <= r! * r! THEN taken(yy& * W& + xx&) = 1
        NEXT xx&
    NEXT yy&
END SUB

'' One icicle: a tapering, rippled spike from (x, y) down ln! pixels, wid! wide at the root.
SUB IC_Spike (x!, y!, wid!, ln!, bend!, c~&, IA() AS SINGLE, IL() AS SINGLE, IC() AS _UNSIGNED LONG)
    DIM yy&, xx&, i&, t!, hw!, hb!, cx!, u!, cov!, a!, lt!, ph!, rip!, top&, bot&, d!
    ph! = FX_Rnd! * 6.283
    rip! = 0.04 + 0.07 * FX_Rnd!
    top& = INT(y! - 2): bot& = INT(y! + ln!)
    FOR yy& = top& TO bot&
        IF yy& >= 0 _ANDALSO yy& < H& THEN
            t! = FX_Clamp!((yy& + 0.5 - y!) / ln!, 0, 1)
            hb! = wid! * 0.5 * (1 - t!) ^ 0.9 * (1 + rip! * SIN(yy& * 0.55 + ph!)) + 0.35
            hw! = hb!
            IF t! < 0.15 THEN hw! = hb! * (1 + 0.5 * (1 - t! / 0.15) ^ 2) ' it flares into the ice above
            cx! = x! + bend! * ln! * 0.35 * t! * t!
            FOR xx& = INT(cx! - hw! - 1) TO INT(cx! + hw! + 1)
                IF xx& >= 0 _ANDALSO xx& < W& THEN
                    d! = ABS(xx& + 0.5 - cx!)
                    cov! = FX_Cov!(hw! + 0.5 - d!)
                    ' where it flares, only under the shape (not past the end of an edge)
                    IF cov! > 0 _ANDALSO d! > hb! - 0.5 THEN ' (the flare: only under the shape)
                        IF IC_Under%(xx&, yy&, INT(ln! * 0.2) + 4) = 0 THEN cov! = FX_Cov!(hb! + 0.5 - d!)
                    END IF
                    IF cov! > 0 THEN
                        i& = yy& * W& + xx&
                        u! = FX_Clamp!((xx& + 0.5 - cx!) / _MAX(hw!, 0.6), -1, 1)
                        ' a round rod lit from the upper left: a bright rim, a glint, a dim core
                        lt! = 0.42 + 0.3 * ABS(u!) ^ 3 + 0.55 * EXP(-((u! + 0.45) / 0.22) ^ 2) - 0.12 * u!
                        lt! = FX_Clamp!(lt! + t! * 0.12 + (FX_Noise!(xx& * 0.3, yy& * 0.25) - 0.5) * 0.22, 0, 1)
                        a! = cov! * (0.7 + 0.3 * ABS(u!)) * (1 - 0.25 * t!)
                        IF a! > IA(i&) THEN IA(i&) = a!: IL(i&) = lt!: IC(i&) = c~&
                    END IF
                END IF
            NEXT xx&
        END IF
    NEXT yy&
END SUB

'$INCLUDE:'../FX-KIT.BM'

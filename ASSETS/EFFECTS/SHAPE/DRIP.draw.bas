'' DRIP - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > SHAPE > DRIP): what is drawn
'' runs - drips of it hang off its lower edges, each with a rounded drop at its end.
'' LENGTH / WIDTH size the drips, AMOUNT is how many, VARIETY mixes long runs with short
'' ones, DROP is the size of the drop at the end, SAG the wet bead along the edge, GLOSS
'' the wet shine. COLOURS: the shape's own (paint), DRAW's FG, yours, or a ready look.

'$DRAW:EFFECT
'$UX:INPUT LENGTH RANGE 4 400 90 1 "LENGTH"
'$UX:INPUT THICK RANGE 2 60 10 1 "WIDTH"
'$UX:INPUT AMOUNT RANGE 0 100 50 1 "AMOUNT"
'$UX:INPUT VARIETY RANGE 0 100 70 1 "VARIETY"
'$UX:INPUT BULB RANGE 0 100 50 1 "DROP"
'$UX:INPUT SAG RANGE 0 100 35 1 "SAG"
'$UX:INPUT GLOSS RANGE 0 100 60 1 "GLOSS"
'$UX:INPUT COLORS SELECT SHAPE|FG|COLOUR|BLOOD|SLIME|CHOCOLATE|HONEY SHAPE "COLOURS"
'$UX:INPUT C1 COLOR #D02020 "COLOUR"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM lenP!, thick!, amt!, variety!, bulb!, sag!, gloss!, cols$, dripC~&
DIM x&, y&, i&, n&, nx!, ny!, gap!, r!, ln!, rr!, cl!, c~&, f!, cov!, q!, gx!, gy!, gl!
DIM lx!, ly!, lz!, hx!, hy!, hz!, nz!, dif!, spec!, l!, band!
lenP! = FX_Num!("LENGTH", 90)
thick! = _MAX(1, FX_Num!("THICK", 10))
amt! = FX_Num!("AMOUNT", 50) / 100
variety! = FX_Num!("VARIETY", 70) / 100
bulb! = FX_Num!("BULB", 50) / 100
sag! = FX_Num!("SAG", 35) / 100
gloss! = FX_Num!("GLOSS", 60) / 100
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "SHAPE"))
SELECT CASE cols$
    CASE "FG": dripC~& = FX_FG~&
    CASE "COLOUR": dripC~& = FX_Color~&("C1", "#D02020")
    CASE "BLOOD": dripC~& = &HFF8A0A0E~&
    CASE "SLIME": dripC~& = &HFF7CC81E~&
    CASE "CHOCOLATE": dripC~& = &HFF4A2614~&
    CASE "HONEY": dripC~& = &HFFE0A020~&
END SELECT

n& = W& * H&
FX_Distances
DIM ins(0 TO n& - 1) AS _BYTE, taken(0 TO n& - 1) AS _BYTE
DIM F(0 TO n& - 1) AS SINGLE, RL(0 TO n& - 1) AS SINGLE, DC(0 TO n& - 1) AS _UNSIGNED LONG
FOR i& = 0 TO n& - 1
    IF _ALPHA32(FX_ORIG(i&)) >= 128 THEN ins(i&) = 1
    ' the liquid: + outside it, - inside (first: just the shape)
    F(i&) = FX_DOUT(i&) - FX_DIN(i&)
    RL(i&) = thick! * 0.5
NEXT i&

' SAG: a wet bead along the downward-facing edges, thicker here and there
IF sag! > 0 THEN
    FOR y& = 0 TO H& - 1
        FOR x& = 0 TO W& - 1
            i& = y& * W& + x&
            IF ins(i&) = 0 _ANDALSO FX_DOUT(i&) < thick! * sag! * 1.2 + 2 THEN
                FX_Normal x&, y&, nx!, ny!
                IF ny! > 0.3 THEN
                    band! = thick! * sag! * 0.6 * FX_Smooth!(0.3, 0.8, ny!) * (0.4 + 1.2 * FX_Fbm!(x& / (thick! * 3 + 6), 5.5, 2, 0.5))
                    F(i&) = F(i&) - band!
                    DC(i&) = DP_Root~&(x&, y&, dripC~&)
                END IF
            END IF
        NEXT x&
    NEXT y&
END IF

FX_BlurMap F(), 1 ' (smooths the pixel steps of the edge)

' the drips: from the downward-facing edges, AMOUNT sets the gap between them
FOR x& = 0 TO W& - 1
    FOR y& = 0 TO H& - 2
        i& = y& * W& + x&
        IF ins(i&) _ANDALSO ins(i& + W&) = 0 _ANDALSO taken(i&) = 0 THEN
            FX_Normal x&, y& + 1, nx!, ny!
            IF ny! > 0.75 THEN
                r! = thick! * 0.5 * (0.6 + 0.7 * FX_Rnd!)
                gap! = thick! * (0.9 + (1 - amt!) * 6) * (0.6 + 0.9 * FX_Rnd!)
                DP_Take x&, y&, gap!, taken()
                IF FX_Rnd! < 0.35 + amt! * 0.65 THEN
                    rr! = FX_Rnd!
                    cl! = FX_Fbm!(x& / (thick! * 8 + 30), 2.7, 2, 0.5)
                    ln! = lenP! * ((1 - variety!) + variety! * (0.06 + 0.94 * rr! * rr!) * (0.5 + 1.2 * cl!))
                    DP_Drip x& + 0.5, y& + 1, r!, _MAX(ln!, r!), bulb!, DP_Root~&(x&, y& + 1, dripC~&), F(), RL(), DC()
                END IF
            END IF
        END IF
    NEXT y&
NEXT x&

' shade it as a wet, rounded liquid lit from the upper left, behind the shape
lx! = -0.45: ly! = -0.6: lz! = 0.66
hx! = lx!: hy! = ly!: hz! = lz! + 1: l! = SQR(hx! * hx! + hy! * hy! + hz! * hz!): hx! = hx! / l!: hy! = hy! / l!: hz! = hz! / l!
FOR y& = 1 TO H& - 2
    FOR x& = 1 TO W& - 2
        i& = y& * W& + x&
        f! = F(i&)
        IF ins(i&) = 0 _ANDALSO f! < 0.5 _ANDALSO DC(i&) <> 0 THEN
            cov! = FX_Cov!(0.5 - f!)
            ' the surface: flat at the middle of the run, turning down toward its edge
            q! = FX_Clamp!(-f! / _MAX(RL(i&), 1), 0, 1)
            gx! = (F(i& + 1) - F(i& - 1)) * 0.5: gy! = (F(i& + W&) - F(i& - W&)) * 0.5
            gl! = SQR(gx! * gx! + gy! * gy!): IF gl! > 0 THEN gx! = gx! / gl!: gy! = gy! / gl!
            nz! = SQR(q! * (2 - q!))
            nx! = gx! * SQR(1 - nz! * nz!): ny! = gy! * SQR(1 - nz! * nz!)
            dif! = nx! * lx! + ny! * ly! + nz! * lz!
            spec! = (_MAX(0, nx! * hx! + ny! * hy! + nz! * hz!)) ^ 40 * gloss! * 1.3
            c~& = FX_Shade~&(DC(i&), 0.62 + 0.5 * FX_Clamp!(dif!, 0, 1))
            c~& = FX_Mix~&(c~&, &HFFFFFFFF~&, FX_Clamp!(spec!, 0, 1))
            PX(i&) = FX_Over~&(FX_Fade~&(c~&, cov!), FX_ORIG(i&))
        END IF
    NEXT x&
NEXT y&
FX_Done

'' The liquid's colour at a root (x, y): the shape's own colour just above it, else dripC.
FUNCTION DP_Root~& (x&, y&, dripC~&)
    DIM yy&, xx&, r&, c~&
    IF dripC~& <> 0 THEN DP_Root~& = dripC~&: EXIT FUNCTION
    FOR yy& = y& TO _MAX(0, y& - 80) STEP -1
        c~& = FX_ORIG(yy& * W& + x&)
        IF _ALPHA32(c~&) >= 128 THEN DP_Root~& = c~& OR &HFF000000~&: EXIT FUNCTION
    NEXT yy&
    ' none straight above (past the end of an edge): the nearest drawn pixel around
    FOR r& = 1 TO 40
        FOR yy& = _MAX(0, y& - r&) TO _MIN(H& - 1, y& + r&)
            FOR xx& = _MAX(0, x& - r&) TO _MIN(W& - 1, x& + r&)
                c~& = FX_ORIG(yy& * W& + xx&)
                IF _ALPHA32(c~&) >= 128 THEN DP_Root~& = c~& OR &HFF000000~&: EXIT FUNCTION
            NEXT xx&
        NEXT yy&
    NEXT r&
    DP_Root~& = &HFF808080~&
END FUNCTION

'' A smooth minimum of a and b (k: how far it rounds the join).
FUNCTION DP_SMin! (a!, b!, k!)
    DIM h!
    h! = FX_Clamp!(0.5 + 0.5 * (a! - b!) / k!, 0, 1)
    DP_SMin! = a! * (1 - h!) + b! * h! - k! * h! * (1 - h!)
END FUNCTION

'' Mark the pixels within r! of (x, y): no other drip starts there.
SUB DP_Take (x&, y&, r!, taken() AS _BYTE)
    DIM xx&, yy&, rr&
    rr& = INT(r!)
    FOR yy& = _MAX(0, y& - rr&) TO _MIN(H& - 1, y& + rr&)
        FOR xx& = _MAX(0, x& - rr&) TO _MIN(W& - 1, x& + rr&)
            IF (xx& - x&) * (xx& - x&) + (yy& - y&) * (yy& - y&) <= r! * r! THEN taken(yy& * W& + xx&) = 1
        NEXT xx&
    NEXT yy&
END SUB

'' One drip: a run from (x, y) down ln!, r! wide (half), a drop at its end, melted into
'' the liquid already there (a smooth union: it fillets where it leaves the edge).
SUB DP_Drip (x!, y!, r!, ln!, bulb!, c~&, F() AS SINGLE, RL() AS SINGLE, DC() AS _UNSIGNED LONG)
    DIM xx&, yy&, i&, k!, rb!, ty!, rt!, d!, t!, qy!, h!, f0!, f1!, ex!, wob!, ph!
    k! = r! * 1.6
    rb! = r! * (0.75 + bulb! * 0.85)
    ty! = y! + ln!
    ph! = FX_Rnd! * 6.283
    ex! = rb! + k! + 2
    FOR yy& = INT(y! - r! - k!) TO INT(ty! + rb! + 2)
        IF yy& >= 0 _ANDALSO yy& < H& THEN
            FOR xx& = INT(x! - ex!) TO INT(x! + ex!)
                IF xx& >= 0 _ANDALSO xx& < W& THEN
                    i& = yy& * W& + xx&
                    ' the run: a vertical capsule, a little thinner and wavier as it goes
                    qy! = FX_Clamp!(yy& + 0.5, y!, ty!)
                    t! = (qy! - y!) / _MAX(ln!, 1)
                    wob! = SIN(qy! * 0.08 + ph!) * r! * 0.25 * t!
                    rt! = r! * (1 - 0.3 * t!)
                    d! = SQR((xx& + 0.5 - x! - wob!) ^ 2 + (yy& + 0.5 - qy!) ^ 2) - rt!
                    ' the drop at its end
                    h! = SQR((xx& + 0.5 - x! - wob!) ^ 2 + (yy& + 0.5 - (ty! - rb! * 0.3)) ^ 2) - rb!
                    d! = DP_SMin!(d!, h!, r! * 0.9) ' (a teardrop: the drop melts into the run)
                    f0! = F(i&)
                    f1! = DP_SMin!(f0!, d!, k!)
                    IF f1! < f0! THEN
                        F(i&) = f1!
                        IF d! < f0! + 1 _ORELSE DC(i&) = 0 THEN DC(i&) = c~&: RL(i&) = rb!
                    END IF
                END IF
            NEXT xx&
        END IF
    NEXT yy&
END SUB

'$INCLUDE:'../FX-KIT.BM'

#!/usr/bin/env python3
"""x16_show.py - the Commander X16 programs that show a picture, put together from their source here.

  x16_show.py header OUT.h        the two programs as bytes for native/retro_micros.h (native/x16_show.h)
  x16_show.py prg NAME OUT.prg    a program that shows the .bmx called NAME, from the folder / disk it is on

VIEW: opens a .bmx (1, 2, 4 or 8 bits a dot, up to 640 x 480), sets VERA's layer 0 to it, waits for a key.
PIC:  16 colors at 320 x 240, the picture in the program itself: it just fits below $9F00.
Facts: X16 Programmer's Reference Guide (VERA registers, KERNAL calls, the BMX header).
"""
import re
import sys

OPS = {  # mnemonic: {mode: opcode}; modes: i immediate, z zero page, a absolute, x abs,x, y abs,y, n (zp),y, r relative, _ none
    'lda': dict(i=0xA9, z=0xA5, a=0xAD, x=0xBD, y=0xB9), 'sta': dict(z=0x85, a=0x8D, x=0x9D, y=0x99), 'stz': dict(z=0x64, a=0x9C),
    'ldx': dict(i=0xA2, z=0xA6, a=0xAE), 'ldy': dict(i=0xA0, z=0xA4, a=0xAC), 'stx': dict(z=0x86, a=0x8E), 'sty': dict(z=0x84, a=0x8C),
    'adc': dict(i=0x69, z=0x65, a=0x6D), 'sbc': dict(i=0xE9, z=0xE5, a=0xED), 'cmp': dict(i=0xC9, z=0xC5, a=0xCD), 'cpx': dict(i=0xE0),
    'and': dict(i=0x29, z=0x25, a=0x2D), 'ora': dict(i=0x09, z=0x05, a=0x0D), 'lsr': dict(z=0x46, _=0x4A), 'ror': dict(z=0x66, _=0x6A),
    'asl': dict(z=0x06, _=0x0A), 'rol': dict(z=0x26, _=0x2A), 'inc': dict(z=0xE6, a=0xEE), 'dec': dict(z=0xC6, a=0xCE),
    'jmp': dict(a=0x4C), 'jsr': dict(a=0x20), 'bne': dict(r=0xD0), 'beq': dict(r=0xF0), 'bcs': dict(r=0xB0), 'bcc': dict(r=0x90), 'bra': dict(r=0x80),
    'bpl': dict(r=0x10), 'bmi': dict(r=0x30),
    'clc': dict(_=0x18), 'sec': dict(_=0x38), 'iny': dict(_=0xC8), 'inx': dict(_=0xE8), 'dex': dict(_=0xCA), 'dey': dict(_=0x88), 'rts': dict(_=0x60),
    'tax': dict(_=0xAA), 'txa': dict(_=0x8A), 'tay': dict(_=0xA8), 'tya': dict(_=0x98), 'pha': dict(_=0x48), 'pla': dict(_=0x68), 'sei': dict(_=0x78), 'cli': dict(_=0x58)}


def assemble(src, org):
    lab = {}
    out = b''
    for last in (0, 1):
        pc, out = org, bytearray()

        def val(s):
            s = s.strip()
            if s[0] == '<': return val(s[1:]) & 255
            if s[0] == '>': return val(s[1:]) >> 8
            m = re.match(r'(.+)([+-])(\w+|\$\w+)$', s)
            if m: return val(m[1]) + (val(m[3]) if m[2] == '+' else -val(m[3]))
            if s[0] == '$': return int(s[1:], 16)
            if s[0] == "'": return ord(s[1])
            if s.isdigit(): return int(s)
            if s in lab: return lab[s]
            if last: raise SystemExit('unknown: ' + s)
            return 0x1234
        for line in src.splitlines():
            line = line.split(';')[0].rstrip()
            m = re.match(r'(\w+)\s*=\s*(.+)$', line)
            if m: lab[m[1]] = val(m[2]); continue
            m = re.match(r'(\w+):(.*)$', line)
            if m: lab[m[1]] = pc; line = m[2]
            w = line.split(None, 1)
            if not w: continue
            op, arg = w[0].lower(), (w[1] if len(w) > 1 else '')
            if op == '.byte':
                b = bytes(v for a in re.findall(r'"[^"]*"|[^,\s]+', arg) for v in (a[1:-1].encode() if a[0] == '"' else [val(a) & 255]))
            elif op == '.res': b = bytes(val(arg))
            else:
                t = OPS[op]
                if not arg: b = bytes([t['_']])
                elif 'r' in t:
                    d = val(arg) - pc - 2
                    if last and not -128 <= d < 128: raise SystemExit('too far: ' + line)
                    b = bytes([t['r'], d & 255])
                elif arg[0] == '#': b = bytes([t['i'], val(arg[1:]) & 255])
                else:
                    k = 'a'
                    if arg[-2:].lower() in (',x', ',y'): k, arg = arg[-1].lower(), arg[:-2]
                    v = val(arg)
                    if k == 'a' and 'z' in t and re.match(r'z\w+', arg.strip()): b = bytes([t['z'], v])
                    else: b = bytes([t[k], v & 255, v >> 8])
            out += b; pc += len(b)
    return bytes(out)


COMMON = '''
CTRL = $9F25
CHRIN = $FFCF
; a BASIC line: 10 SYS2061
 .byte <next,>next,10,0,$9E,"2061",0
next: .byte 0,0
'''

VIEW = COMMON + '''
zp = $22
zw = $22      ; bytes in a row of the picture
zs = $24      ; ... of the screen
za = $26      ; where the row goes in video memory, 3 bytes
zn = $29      ; a count, 2 bytes
zh = $2B      ; rows left
zb = $2D
hdr = $0400
 jmp main
 .byte "DRAWX16V"
main: lda nlen
 ldx #<name
 ldy #>name
 jsr $FFBD    ; SETNAM
 lda #2
 ldx #8
 ldy #2
 jsr $FFBA    ; SETLFS
 jsr $FFC0    ; OPEN
 bcs quit0
 ldx #2
 jsr $FFC6    ; CHKIN
 bcs quit0
 ldy #0
h1: jsr get
 sta hdr,y
 iny
 tya
 cmp #32
 bne h1
 lda hdr
 cmp #'B'
 bne quit0
 lda hdr+2
 cmp #'X'
 beq good
quit0: jmp quit
good: stz CTRL
; the colors
 lda hdr+11
 asl
 sta $9F20
 lda #$FA
 adc #0
 sta $9F21
 lda #$11
 sta $9F22
 ldy hdr+10
p1: jsr get
 sta $9F23
 jsr get
 sta $9F23
 dey
 bne p1
; what is between them and the picture (at least 32 + colors x 2: some files say 32)
 lda hdr+10
 stz zn+1
 asl
 rol zn+1
 bne p2
 cmp #0
 bne p2
 lda #2       ; 0 = 256 colors
 sta zn+1
 lda #0
p2: clc
 adc #32
 sta zn
 bcc p3
 inc zn+1
p3: sec
 lda hdr+12
 sbc zn
 sta zn
 lda hdr+13
 sbc zn+1
 sta zn+1
 bcc rows0
p4: lda zn
 ora zn+1
 beq rows0
 jsr get
 lda zn
 bne p5
 dec zn+1
p5: dec zn
 bra p4
; bytes in a row, of the picture and of the screen
rows0: lda hdr+6
 sta zw
 lda hdr+7
 sta zw+1
 ldy #<320
 sty zs
 ldy #>320
 sty zs+1
 stz zb       ; 0: 320 across, 1: 640
 cmp #1
 bcc r1
 bne wide
 lda hdr+6
 cmp #65
 bcc r1
wide: inc zb
 asl zs
 rol zs+1
r1: lda hdr+5
 and #3
 eor3 = 0
 sta zn
 lda #3
 sec
 sbc zn
 tax
 beq r3
r2: lsr zw+1
 ror zw
 lsr zs+1
 ror zs
 dex
 bne r2
r3: stz za
 stz za+1
 stz za+2
 lda hdr+8
 sta zh
 lda hdr+9
 sta zh+1
; the screen: layer 0 only, in the middle
 lda $9F29
 and #$0F
 ora #$10
 sta $9F29
 lda #64
 ldx zb
 beq s1
 asl
s1: sta $9F2A
 sta $9F2B
 stz $9F2C
 lda hdr+5
 and #3
 ora #4
 sta $9F2D
 lda zb
 sta $9F2F
 stz $9F30
 stz $9F31
 stz $9F32
 stz $9F33
 lda #2       ; the other set of registers
 sta CTRL
 lda hdr+9    ; half the lines it has on the screen: h, or h / 2
 lsr
 lda hdr+8
 ror
 ldx zb
 bne s2
 lda hdr+8
s2: sta zn
 lda #240
 sec
 sbc zn
 lsr
 sta $9F2B
 clc
 adc zn
 sta $9F2C
 lda hdr+7    ; a quarter of the dots it has across: w / 2, or w / 4
 lsr
 sta zn+1
 lda hdr+6
 ror
 ldx zb
 beq s3
 lsr zn+1
 ror
s3: sta zn
 lda #160
 sec
 sbc zn
 lsr
 sta $9F29
 clc
 adc zn
 sta $9F2A
 stz CTRL
; row by row
row: stz CTRL
 lda za
 sta $9F20
 lda za+1
 sta $9F21
 lda za+2
 ora #$10
 sta $9F22
 lda zw
 sta zn
 lda zw+1
 sta zn+1
b1: jsr get
 sta $9F23
 lda zn
 bne b2
 dec zn+1
b2: dec zn
 lda zn
 ora zn+1
 bne b1
 clc
 lda za
 adc zs
 sta za
 lda za+1
 adc zs+1
 sta za+1
 bcc b3
 inc za+2
b3: lda zh
 bne b4
 dec zh+1
b4: dec zh
 lda zh
 ora zh+1
 bne row
 lda #2
 jsr $FFC3    ; CLOSE
 jsr $FFCC    ; CLRCHN
key: jsr $FFE4 ; GETIN
 cmp #0
 beq key
 lda #2       ; as it was
 sta CTRL
 stz $9F29
 lda #160
 sta $9F2A
 stz $9F2B
 lda #240
 sta $9F2C
 stz CTRL
 jmp $FF81    ; CINT
quit: lda #2
 jsr $FFC3
 jmp $FFCC
get: phy0 = 0
 sty keepy
 jsr CHRIN
 ldy keepy
 ldx #0
 rts
keepy: .byte 0
nlen: .byte 0
name: .res 48
'''.replace(' eor3 = 0\n', '').replace('get: phy0 = 0\n', 'get:\n')

PIC = COMMON + '''
 jmp main
 .byte "DRAWX16P"
main: stz CTRL
 lda $9F29
 and #$0F
 ora #$10
 sta $9F29
 lda #64
 sta $9F2A
 sta $9F2B
 stz $9F2C
 lda #6       ; a bitmap, 4 bits a dot
 sta $9F2D
 stz $9F2F
 stz $9F31
 stz $9F20
 lda #$FA
 sta $9F21
 lda #$11
 sta $9F22
 ldy #0
c1: lda pal,y
 sta $9F23
 iny
 tya
 cmp #32
 bne c1
 stz $9F20
 stz $9F21
 lda #$10
 sta $9F22
 ldx #150
 ldy #0
c2: lda pic,y
 sta $9F23
 iny
 bne c2
 inc c2+2
 dex
 bne c2
key: jsr $FFE4
 cmp #0
 beq key
 lda #>pic    ; (it can be RUN again)
 sta c2+2
 jmp $FF81
pal:
pic = pal+32
'''


def prg(src): return b'\x01\x08' + assemble(src, 0x0801)


def view(name):
    """the program for one file; name as the X16 will ask for it"""
    b = bytearray(prg(VIEW))
    n = name.upper().encode('latin-1', 'replace')[:48]
    b[-49] = len(n)
    b[-48:-48 + len(n) if len(n) < 48 else None] = n
    return bytes(b)


if __name__ == '__main__':
    if sys.argv[1] == 'prg': open(sys.argv[3], 'wb').write(view(sys.argv[2]))
    else:
        v, p = prg(VIEW), prg(PIC)
        assert len(p) - 2 + 0x801 + 32 + 38400 <= 0x9F00, 'too long: %d' % len(p)
        with open(sys.argv[2], 'w') as f:
            f.write('#pragma once\n// Made by DEV/retro/x16_show.py: the source is there, do not edit this.\n')
            for n, b, t in (('X16V', v, "shows the .bmx named at its end (a length, 48 letters)"), ('X16P', p, 'the program before 16 colors and a 320 x 240 picture')):
                f.write('// %s\nstatic const uint8_t RFU_%s[%d] = {%s};\n' % (t, n, len(b), ', '.join(map(str, b))))
        print(len(v), len(p))

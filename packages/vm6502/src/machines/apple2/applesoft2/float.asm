; The float library: the ROM's 5-byte floats and its algorithms (the rounding byte FACEXT, the truncations), ported from
; native/applesoft.traps.ts (itself checked against the ROM), FIN and FOUT from the ROM's code. Same zero page as the
; ROM's, so what a routine leaves there is what the ROM leaves (the tests compare the two).
;
; FAC $9D (exponent, mantissa $9E-$A1, sign $A2), ARG $A5 (mantissa $A6-$A9, sign $AA), SGNCPR $AB, FACEXT $AC.
; A packed float in memory: exponent, mantissa (4 bytes, its top bit the sign), the exponent 0 for zero.
; The ones that take a pointer: A = low, Y = high (MOVFM, FADD, FSUB, FMULT, FDIV, FCOMP), X = low, Y = high (MOVMF).
; An error (?OVERFLOW, ?DIVISION BY ZERO) is the runtime's: E_OVER, E_DIV.

FAC    .equ $9D
FACS   .equ $A2
ARG    .equ $A5
ARGS   .equ $AA
SGNCPR .equ $AB
FACEXT .equ $AC
SAVEXT .equ $92            ; FACEXT kept by FADD
SHIFTIN .equ $A4           ; the byte shifted in from the left by SHIFTB (the sign extension); QINT's overflow byte
TEMP2  .equ $93            ; MOV1F's, MOV2F's temporaries (the ROM's TEMP2, TEMP3)
TEMP3  .equ $98
FORPNT .equ $85            ; the variable FOR and MOVVF write
INTLO  .equ $0D            ; INT leaves the mantissa's low byte here
DPNT   .equ $99            ; FIN: the digits after the point; FOUT: the decimal exponent counter
EXPON  .equ $9A            ; FIN: the exponent read; FOUT: the exponent to print
DPFLG  .equ $9B            ; FIN: the point was seen
EXPSGN .equ $9C            ; FIN: the exponent's sign
SGNFLG .equ $A3            ; FIN: the number's sign
OUTLEN .equ $AD            ; FOUT: the text's length so far
POWIDX .equ $83            ; FOUT: the index in POWTAB

SIGN_BIT .equ $80          ; the sign bit of a byte; HIDDEN: the mantissa's top bit (implied in the packed form)
HIDDEN   .equ $80
MAG_MASK .equ $7F          ; a byte without its sign bit
EXP_BIAS .equ $80          ; an exponent byte is 128 + the binary exponent (value = 0.1xxx * 2^(exp-128))
EXP_8    .equ EXP_BIAS+8   ; the exponents of a value of 8, 16, 32 bits (FLOAT, GIVAYF, QINT, INT)
EXP_16   .equ EXP_BIAS+16
EXP_32   .equ EXP_BIAS+32
SHIFT_MAX .equ $F9         ; SHIFTR: a shift of -7 bits or less is done by bits, a bigger one by bytes first
QLAST    .equ $40          ; FDIV: the quotient's last bits, the marker of the byte's end
INDEX  .equ $5E            ; the pointer MOVFM, MOVMF, CONUPK read through
INDEX2 .equ $60            ; FCOMP's
RES    .equ $62            ; FMULT's product ($62-$65)
CHRGET .equ $B1            ; the ROM's, in the zero page: FIN reads its text through it (TXTPTR $B8)
TXTPTR .equ $B8
STACK  .equ $0100          ; FOUT's text: the ROM builds it in the stack page, at STACK-1 + Y

; --- Moves ---

MOVFM:                  ; FAC = the packed float at (A,Y)
    sta INDEX
    sty INDEX+1
    ldy #4
    lda (INDEX),y
    sta FAC+4
    dey
    lda (INDEX),y
    sta FAC+3
    dey
    lda (INDEX),y
    sta FAC+2
    dey
    lda (INDEX),y
    sta FACS
    ora #HIDDEN
    sta FAC+1
    dey
    lda (INDEX),y
    sta FAC
    sty FACEXT
    rts

MOV2F:                  ; the FAC, rounded, to TEMP3 ($98)
    ldx #TEMP3
    bra MOVMF0
MOV1F:                  ; to TEMP2 ($93)
    ldx #TEMP2
MOVMF0:
    ldy #0
    bra MOVMF
MOVVF:                  ; to the variable at FORPNT ($85)
    ldx FORPNT
    ldy FORPNT+1
MOVMF:                  ; the FAC, rounded, packed at (X,Y)
    jsr ROUND
    stx INDEX
    sty INDEX+1
    ldy #4
    lda FAC+4
    sta (INDEX),y
    dey
    lda FAC+3
    sta (INDEX),y
    dey
    lda FAC+2
    sta (INDEX),y
    dey
    lda FACS
    ora #MAG_MASK
    and FAC+1
    sta (INDEX),y
    dey
    lda FAC
    sta (INDEX),y
    sty FACEXT
    rts

MOVFA:                  ; FAC = ARG
    lda ARGS
    sta FACS
    ldx #5
:l
    lda ARG-1,x
    sta FAC-1,x
    dex
    bne :l
    stx FACEXT
    rts

MOVAF:                  ; ARG = FAC, rounded
    jsr ROUND
MOVAF2:                 ; unrounded
    ldx #6
:l
    lda FAC-1,x
    sta ARG-1,x
    dex
    bne :l
    stx FACEXT
    rts

CONUPK:                 ; ARG = the packed float at (A,Y); SGNCPR the signs compared
    sta INDEX
    sty INDEX+1
    ldy #4
    lda (INDEX),y
    sta ARG+4
    dey
    lda (INDEX),y
    sta ARG+3
    dey
    lda (INDEX),y
    sta ARG+2
    dey
    lda (INDEX),y
    sta ARGS
    eor FACS
    sta SGNCPR
    lda ARGS
    ora #HIDDEN
    sta ARG+1
    dey
    lda (INDEX),y
    sta ARG
    lda FAC
    rts

ROUND:                  ; FAC rounded by FACEXT
    lda FAC
    beq RTS1
    asl FACEXT
    bcc RTS1
    jsr INCRM
    bne RTS1
    sec                 ; the mantissa wrapped: one more bit
    bra NORMC1

; --- Normalizing, complementing, shifting ---

NORMC:                  ; the mantissa's carry out (C) shifted back in, the exponent up
    bcc RTS1
NORMC1:
    inc FAC
    bne :ok
    jmp E_OVER
:ok
    ror FAC+1
    ror FAC+2
    ror FAC+3
    ror FAC+4
    ror FACEXT
RTS1:
    rts

ZEROFAC:
    lda #0
    sta FAC
    sta FACS
    rts

NORMFAC:                ; the mantissa shifted left to its top bit, the exponent down by as much
    ldy #0
    tya
    clc
:byte
    ldx FAC+1
    bne :bits
    ldx FAC+2           ; a whole byte
    stx FAC+1
    ldx FAC+3
    stx FAC+2
    ldx FAC+4
    stx FAC+3
    ldx FACEXT
    stx FAC+4
    sty FACEXT
    adc #8
    cmp #4*8            ; four bytes shifted out: the mantissa was zero
    bne :byte
    bra ZEROFAC
:bits
    bmi :done
:shift
    adc #1
    asl FACEXT
    rol FAC+4
    rol FAC+3
    rol FAC+2
    rol FAC+1
    bpl :shift
:done
    sec
    sbc FAC
    bcs ZEROFAC
    eor #$FF
    adc #1
    sta FAC
    bcc RTS1
    bra NORMC1

NORM829:                ; C clear: a negative mantissa, complemented first
    bcs NORMFAC
    jsr COMPL
    bra NORMFAC

COMPL:                  ; the FAC's sign and mantissa complemented
    lda FACS
    eor #$FF
    sta FACS
COMPM:                  ; the mantissa and FACEXT complemented (two's complement)
    lda FAC+1
    eor #$FF
    sta FAC+1
    lda FAC+2
    eor #$FF
    sta FAC+2
    lda FAC+3
    eor #$FF
    sta FAC+3
    lda FAC+4
    eor #$FF
    sta FAC+4
    lda FACEXT
    eor #$FF
    sta FACEXT
    inc FACEXT
    bne RTS1
INCRM:                  ; the mantissa + 1
    inc FAC+4
    bne :r
    inc FAC+3
    bne :r
    inc FAC+2
    bne :r
    inc FAC+1
:r
    rts

SHIFTB:                 ; the float at X (its exponent's address) right by one byte
    ldy 4,x
    sty FACEXT
    ldy 3,x
    sty 4,x
    ldy 2,x
    sty 3,x
    ldy 1,x
    sty 2,x
    ldy SHIFTIN
    sty 1,x
SHIFTR:                 ; right by -A bits, the extension in FACEXT
    adc #8
    bmi SHIFTB
    beq SHIFTB
    sbc #8
    tay
    lda FACEXT
    bcs SHRC
SHRBIT:
    asl 1,x             ; a signed shift: the top bit kept
    bcc SHRNC
    inc 1,x
SHRNC:
    ror 1,x
    ror 1,x
SHRB2:
    ror 2,x
    ror 3,x
    ror 4,x
    ror
    iny
    bne SHRBIT
SHRC:
    clc
    rts

; --- Addition ---

FSUB:                   ; FAC = (A,Y) - FAC
    jsr CONUPK
FSUBT:                  ; FAC = ARG - FAC
    lda FACS
    eor #$FF
    sta FACS
    eor ARGS
    sta SGNCPR
    lda FAC
    bra FADDT
FADD:                   ; FAC = (A,Y) + FAC
    jsr CONUPK
FADDT:                  ; FAC = ARG + FAC, A and Z the FAC's exponent
    bne :a
    jmp MOVFA
:a
    ldx FACEXT
    stx SAVEXT
    ldx #ARG
    lda ARG
FADDX:                  ; as FADDT, A the ARG's exponent, X the float to shift if it is ARG
    tay
    bne :go
    rts
:go
    sec
    sbc FAC
    beq :fa
    bcc :lt
    sty FAC             ; ARG the bigger: the FAC is the one shifted
    ldy ARGS
    sty FACS
    eor #$FF
    adc #0
    ldy #0
    sty SAVEXT
    ldx #FAC
    bne :sh
:lt
    ldy #0
    sty FACEXT
:sh
    cmp #SHIFT_MAX
    bpl :near
    jsr SHIFTR
    bra :fa
:near
    tay
    lda FACEXT
    lsr 1,x
    jsr SHRB2
:fa
    bit SGNCPR
    bpl :add
    cpx #ARG            ; the signs differ: the mantissas subtracted, the other - the shifted one (X)
    beq :xarg
    sec                 ; the FAC is shifted: ARG - FAC
    eor #$FF
    adc SAVEXT
    sta FACEXT
    lda ARG+4
    sbc FAC+4
    sta FAC+4
    lda ARG+3
    sbc FAC+3
    sta FAC+3
    lda ARG+2
    sbc FAC+2
    sta FAC+2
    lda ARG+1
    sbc FAC+1
    sta FAC+1
    bra :sd
:xarg                   ; ARG is shifted: FAC - ARG
    sec
    eor #$FF
    adc SAVEXT
    sta FACEXT
    lda FAC+4
    sbc ARG+4
    sta FAC+4
    lda FAC+3
    sbc ARG+3
    sta FAC+3
    lda FAC+2
    sbc ARG+2
    sta FAC+2
    lda FAC+1
    sbc ARG+1
    sta FAC+1
:sd
    bcs :nf
    jsr COMPL
:nf
    jmp NORMFAC
:add
    adc SAVEXT
    sta FACEXT
    lda FAC+4
    adc ARG+4
    sta FAC+4
    lda FAC+3
    adc ARG+3
    sta FAC+3
    lda FAC+2
    adc ARG+2
    sta FAC+2
    lda FAC+1
    adc ARG+1
    sta FAC+1
    jmp NORMC

FADDH:                  ; FAC + 0.5
    lda #<HALF
    ldy #>HALF
    jmp FADD

; --- Multiplication, division ---

ADDEXP:                 ; the exponents added (FMULT, FDIV); an underflow zeroes the FAC and returns to the caller's caller
    lda ARG
    beq :under
    clc
    adc FAC
    bcc :nc
    bmi :over
    clc
    bra :add
:nc
    bpl :under
:add
    adc #EXP_BIAS
    sta FAC
    beq :z
    lda SGNCPR
    sta FACS
    rts
:z
    sta FACS
    rts
:under
    pla
    pla
    jmp ZEROFAC
:over
    jmp E_OVER

FMULT:                  ; FAC = (A,Y) * FAC
    jsr CONUPK
FMULTT:                 ; FAC = ARG * FAC, A and Z the FAC's exponent
    bne :a
    rts
:a
    jsr ADDEXP
    lda #0
    sta RES
    sta RES+1
    sta RES+2
    sta RES+3
    lda FACEXT
    jsr MULTIPLY1
    lda FAC+4
    jsr MULTIPLY1
    lda FAC+3
    jsr MULTIPLY1
    lda FAC+2
    jsr MULTIPLY1
    lda FAC+1
    jsr MULTIPLY2
RESULT:                 ; the product to the FAC, normalized
    lda RES
    sta FAC+1
    lda RES+1
    sta FAC+2
    lda RES+2
    sta FAC+3
    lda RES+3
    sta FAC+4
    jmp NORMFAC

MULTIPLY1:              ; the product + ARG times the byte in A, shifted right 8 bits
    bne MULTIPLY2
    ldx #RES-1
    jmp SHIFTB
MULTIPLY2:
    lsr
    ora #HIDDEN
:l
    tay
    bcc :nc
    clc
    lda RES+3
    adc ARG+4
    sta RES+3
    lda RES+2
    adc ARG+3
    sta RES+2
    lda RES+1
    adc ARG+2
    sta RES+1
    lda RES
    adc ARG+1
    sta RES
:nc
    ror RES
    ror RES+1
    ror RES+2
    ror RES+3
    ror FACEXT
    tya
    lsr
    bne :l
    rts

FDIV:                   ; FAC = (A,Y) / FAC
    jsr CONUPK
FDIVT:                  ; FAC = ARG / FAC, A and Z the FAC's exponent
    bne :a
    jmp E_DIV
:a
    jsr ROUND
    lda #0
    sec
    sbc FAC
    sta FAC
    jsr ADDEXP
    inc FAC
    bne :b
    jmp E_OVER
:b
    ldx #-4             ; the quotient's bytes, counted up to 0
    lda #1
:cmp                    ; ARG's mantissa against the FAC's
    ldy ARG+1
    cpy FAC+1
    bne :bit
    ldy ARG+2
    cpy FAC+2
    bne :bit
    ldy ARG+3
    cpy FAC+3
    bne :bit
    ldy ARG+4
    cpy FAC+4
:bit
    php
    rol
    bcc :a3
    inx
    sta RES+3,x         ; a byte of the quotient ($62-$65: X is $FD..$00)
    beq :z
    bpl :fin
    lda #1
    bra :a3
:z
    lda #QLAST
:a3
    plp
    bcs :sub
:shift
    asl ARG+4
    rol ARG+3
    rol ARG+2
    rol ARG+1
    bcs :bit
    bmi :cmp
    bra :bit
:sub
    tay
    lda ARG+4
    sbc FAC+4
    sta ARG+4
    lda ARG+3
    sbc FAC+3
    sta ARG+3
    lda ARG+2
    sbc FAC+2
    sta ARG+2
    lda ARG+1
    sbc FAC+1
    sta ARG+1
    tya
    bra :shift
:fin                    ; the last 2 bits go to FACEXT
    asl
    asl
    asl
    asl
    asl
    asl
    sta FACEXT
    plp
    jmp RESULT

MUL10:                  ; FAC * 10: FAC * 4 + FAC, then * 2
    jsr MOVAF
    tax
    beq :r
    clc
    adc #2
    bcs :over
    ldx #0
    stx SGNCPR
    jsr FADDX
    inc FAC
    bne :r
:over
    jmp E_OVER
:r
    rts

DIV10:                  ; FAC / 10
    jsr MOVAF
    lda #<TEN
    ldy #>TEN
    ldx #0
    stx SGNCPR
    jsr MOVFM
    jmp FDIVT

; --- Sign, comparison, integers ---

SIGN:                   ; A = 0, 1 or $FF
    lda FAC
    bne SIGN1
    rts
SIGN1:
    lda FACS
SIGN2:
    rol                 ; A's top bit (and C) to 1 or $FF
    lda #$FF
    bcs :r
    lda #1
:r
    rts

SGN:
    jsr SIGN
FLOAT:                  ; FAC = A, a signed byte
    sta FAC+1
    stz FAC+2
    ldx #EXP_8
FLOAT1:
    lda FAC+1
    eor #$FF
    rol
    lda #0
    sta FAC+4
    sta FAC+3
    stx FAC
    sta FACEXT
    sta FACS
    jmp NORM829

GIVAYF:                 ; FAC = the signed 16 bits A (high) Y (low)
    sta FAC+1
    sty FAC+2
    ldx #EXP_16
    bra FLOAT1

FCOMP:                  ; the packed float at (A,Y) against the FAC: A = 0 (equal), 1 (FAC above) or $FF
    sta INDEX2
    sty INDEX2+1
    ldy #0
    lda (INDEX2),y
    iny
    tax
    bne :nz
    jmp SIGN
:nz
    lda (INDEX2),y
    eor FACS
    bpl :same
    jmp SIGN1
:same
    cpx FAC
    bne :diff
    lda (INDEX2),y
    ora #HIDDEN
    cmp FAC+1
    bne :diff
    iny
    lda (INDEX2),y
    cmp FAC+2
    bne :diff
    iny
    lda (INDEX2),y
    cmp FAC+3
    bne :diff
    iny
    lda #MAG_MASK
    cmp FACEXT
    lda (INDEX2),y
    sbc FAC+4
    beq :r
:diff
    lda FACS
    bcc :s
    eor #$FF
:s
    jmp SIGN2
:r
    rts

QINT:                   ; the FAC to a 32-bit integer in its mantissa ($9E-$A1, two's complement)
    lda FAC
    beq :zero
    sec
    sbc #EXP_32
    bit FACS
    bpl :p
    tax
    lda #$FF
    sta SHIFTIN
    jsr COMPM
    txa
:p
    ldx #FAC
    cmp #SHIFT_MAX
    bpl :near
    jsr SHIFTR
    sty SHIFTIN
    rts
:near
    tay
    lda FACS
    and #SIGN_BIT
    lsr FAC+1
    ora FAC+1
    sta FAC+1
    jsr SHRB2
    sty SHIFTIN
    rts
:zero
    sta FAC+1
    sta FAC+2
    sta FAC+3
    sta FAC+4
    tay
    rts

INT:                    ; FAC = INT(FAC)
    lda FAC
    cmp #EXP_32
    bcs :r
    jsr QINT
    sty FACEXT
    lda FACS
    sty FACS
    eor #SIGN_BIT
    rol
    lda #EXP_32
    sta FAC
    lda FAC+4
    sta INTLO
    jmp NORM829
:r
    rts

NEGOP:                  ; FAC = -FAC
    lda FAC
    beq :r
    lda FACS
    eor #$FF
    sta FACS
:r
    rts

; --- Text to float (FIN) and float to text (FOUT) ---

ADDACC:                 ; FAC = FAC + A, FIN's digit
    pha
    jsr MOVAF
    pla
    jsr FLOAT
    lda ARGS
    eor FACS
    sta SGNCPR
    ldx FAC
    jmp FADDT

; FIN: the text at TXTPTR into the FAC. The caller has read the first character with CHRGET: A, and C clear for a digit.
; Its zero page: DPNT the digits after the point, EXPON the exponent, DPFLG the point seen, EXPSGN the exponent's sign,
; SGNFLG the sign.
FIN:
    ldy #0
    ldx #SGNFLG-DPNT
:clr
    sty DPNT,x
    dex
    bpl :clr
    bcc :first
    cmp #'-'
    bne :plus
    stx SGNFLG
    beq :next
:plus
    cmp #'+'
    bne :c66
:next
    jsr CHRGET
    bcc :first
:c66
    cmp #'.'
    beq :point
    cmp #'E'
    bne :scale
    jsr CHRGET
    bcc :exp
    cmp #TOK_MINUS            ; the tokens - and +, or the characters
    beq :eneg
    cmp #'-'
    beq :eneg
    cmp #TOK_PLUS
    beq :esign
    cmp #'+'
    beq :esign
    bne :nexp
:eneg
    ror EXPSGN
:esign
    jsr CHRGET
:exp
    bcc :edigit
:nexp
    bit EXPSGN
    bpl :scale
    lda #0
    sec
    sbc EXPON
    bra :sc2
:point
    ror DPFLG
    bit DPFLG
    bvc :next
:scale
    lda EXPON
:sc2
    sec
    sbc DPNT
    sta EXPON
    beq :sign
    bpl :mul
:div
    jsr DIV10
    inc EXPON
    bne :div
    beq :sign
:mul
    jsr MUL10
    dec EXPON
    bne :mul
:sign
    lda SGNFLG
    bmi :neg
    rts
:neg
    jmp NEGOP
:first                  ; a digit of the mantissa
    pha
    bit DPFLG
    bpl :nd
    inc DPNT
:nd
    jsr MUL10
    pla
    sec
    sbc #'0'
    jsr ADDACC
    bra :next
:edigit                 ; a digit of the exponent
    lda EXPON
    cmp #10
    bcc :e10
    lda #100
    bit EXPSGN
    bmi :est
    jmp E_OVER
:e10
    asl
    asl
    clc
    adc EXPON
    asl
    clc
    ldy #0
    adc (TXTPTR),y
    sec
    sbc #'0'
:est
    sta EXPON
    bra :esign

; FOUT: the FAC as text at $0100, ended by a 0; A = 0, Y = 1 on return (the string's address, $0100).
FOUT:
    ldy #1
    lda #'-'
    dey
    bit FACS
    bpl :pos
    iny
    sta STACK-1,y
:pos
    sta FACS
    sty OUTLEN
    iny
    lda #'0'
    ldx FAC
    bne :nz
    jmp :end0
:nz
    lda #0
    cpx #EXP_BIAS
    beq :lt1
    bcs :big
:lt1
    lda #<E9
    ldy #>E9
    jsr FMULT
    lda #-9
:big
    sta DPNT
:r62
    lda #<N999999999
    ldy #>N999999999
    jsr FCOMP
    beq :r89
    bpl :r7f
:r6d
    lda #<N99999999
    ldy #>N99999999
    jsr FCOMP
    beq :r78
    bpl :r86
:r78
    jsr MUL10
    dec DPNT
    bne :r6d
:r7f
    jsr DIV10
    inc DPNT
    bne :r62
:r86
    jsr FADDH
:r89
    jsr QINT
    ldx #1
    lda DPNT
    clc
    adc #10
    bmi :r9e
    cmp #11
    bcs :r9f
    adc #$FF
    tax
    lda #2
:r9e
    sec
:r9f
    sbc #2
    sta EXPON
    stx DPNT
    txa
    beq :ra
    bpl :rbd
:ra
    ldy OUTLEN
    lda #'.'
    iny
    sta STACK-1,y
    txa
    beq :rbb
    lda #'0'
    iny
    sta STACK-1,y
:rbb
    sty OUTLEN
:rbd
    ldy #0
    ldx #SIGN_BIT
:rc1
    lda FAC+4
    clc
    adc POWTAB+3,y
    sta FAC+4
    lda FAC+3
    adc POWTAB+2,y
    sta FAC+3
    lda FAC+2
    adc POWTAB+1,y
    sta FAC+2
    lda FAC+1
    adc POWTAB,y
    sta FAC+1
    inx
    bcs :re5
    bpl :rc1
    bmi :re7
:re5
    bmi :rc1
:re7
    txa
    bcc :ree
    eor #$FF
    adc #10
:ree
    adc #'0'-1
    iny
    iny
    iny
    iny
    sty POWIDX
    ldy OUTLEN
    iny
    tax
    and #MAG_MASK
    sta STACK-1,y
    dec DPNT
    bne :r09
    lda #'.'
    iny
    sta STACK-1,y
:r09
    sty OUTLEN
    ldy POWIDX
    txa
    eor #$FF
    and #SIGN_BIT
    tax
    cpy #POWEND-POWTAB
    bne :rc1
    ldy OUTLEN
:trim
    lda STACK-1,y
    dey
    cmp #'0'
    beq :trim
    cmp #'.'
    beq :r26
    iny
:r26
    lda #'+'
    ldx EXPON
    beq :r5a
    bpl :r36
    lda #0
    sec
    sbc EXPON
    tax
    lda #'-'
:r36
    sta STACK+1,y
    lda #'E'
    sta STACK+0,y
    txa
    ldx #'0'-1
    sec
:r42
    inx
    sbc #10
    bcs :r42
    adc #'0'+10
    sta STACK+3,y
    txa
    sta STACK+2,y
    lda #0
    sta STACK+4,y
    beq :r5f
:end0
    sta STACK-1,y
:r5a
    lda #0
    sta STACK+0,y
:r5f
    lda #0
    ldy #1
    rts

; The constants
HALF:        .db $80, 0, 0, 0, 0                  ; 0.5
TEN:         .db $84, $20, 0, 0, 0                ; 10
N99999999:   .db DPFLG, $3E, $BC, $1F, $FD          ; 99999999.9
N999999999:  .db $9E, $6E, $6B, $27, $FD          ; 999999999
E9:          .db $9E, $6E, $6B, $28, 0            ; 1E9
POWTAB:      .db $FA, $0A, $1F, 0                 ; -100000000, 10000000, -1000000, 100000, -10000, 1000, -100, 10, -1
             .db 0, $98, $96, $80
             .db $FF, $F0, $BD, $C0
             .db 0, 1, $86, $A0
             .db $FF, $FF, $D8, $F0
             .db 0, 0, 3, $E8
             .db $FF, $FF, $FF, $9C
             .db 0, 0, 0, $0A
             .db $FF, $FF, $FF, $FF
POWEND:

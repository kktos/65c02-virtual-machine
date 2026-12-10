; The transcendental functions and ^: the ROM's own code and constants (Applesoft's LOG, SQR, FPWRT, EXP, the polynomial
; evaluation, RND, COS/SIN/TAN, ATN: $E941, $EE8D..$F10B), the calls renamed to the float library's. Same algorithms, same
; constants, same zero page ($8A, $92, $93, $98, $A3, $AD/$AE, $16, the RND seed at $C9): the digits are the ROM's
; (applesoft2Float.test.ts compares them). In: the argument in the FAC (FPWRT: ARG = the base, FAC = the exponent, A = the FAC's
; exponent); out: the result in the FAC.

EXPOVF:                 ; EXP's argument is beyond +-256: positive, ?OVERFLOW; negative, the result is 0 and EXP returns
    lda FACS
    eor #$FF
    bmi :over
    pla
    pla
    jmp ZEROFAC
:over
    jmp E_OVER

FDIVX:                  ; FAC = ARG / the packed float at (A,Y), X = SGNCPR
    stx SGNCPR
    jsr MOVFM
    jmp FDIVT

; --- LOG, SQR, ^, EXP ---
LOG:
    jsr SIGN
    beq RE948
    bpl RE94B
RE948:
    jmp E_QUANT
RE94B:
    lda $9D
    sbc #$7F
    pha
    lda #$80
    sta $9D
    lda #<LOGA
    ldy #>LOGA
    jsr FADD
    lda #<LOGB
    ldy #>LOGB
    jsr FDIV
    lda #<ONE
    ldy #>ONE
    jsr FSUB
    lda #<LOGPOLY
    ldy #>LOGPOLY
    jsr POLYO
    lda #<LOGC
    ldy #>LOGC
    jsr FADD
    pla
    jsr ADDACC
    lda #<LN2
    ldy #>LN2
    jmp FMULT

SQR:
    jsr MOVAF
    lda #<HALF
    ldy #>HALF
    jsr MOVFM
FPWRT:
    beq EXP
    lda $A5
    bne REEA0
    jmp ZEROFAC
REEA0:
    ldx #$8A
    ldy #$00
    jsr MOVMF
    lda $AA
    bpl REEBA
    jsr INT
    lda #$8A
    ldy #$00
    jsr FCOMP
    bne REEBA
    tya
    ldy $0D
REEBA:
    jsr MOVFA1
    tya
    pha
    jsr LOG
    lda #$8A
    ldy #$00
    jsr FMULT
    jsr EXP
    pla
    lsr a
    bcc :r
    jmp NEGOP
:r
    rts

EXP:
    lda #<LOG2E
    ldy #>LOG2E
    jsr FMULT
    lda $AC
    adc #$50
    bcc REF19
    jsr ROUNDUP
REF19:
    sta $92
    jsr MOVAF2
    lda $9D
    cmp #$88
    bcc REF27
REF24:
    jsr EXPOVF
REF27:
    jsr INT
    lda $0D
    clc
    adc #$81
    beq REF24
    sec
    sbc #$01
    pha
    ldx #$05
REF37:
    lda $A5,X
    ldy $9D,X
    sta $9D,X
    sty $A5,X
    dex
    bpl REF37
    lda $92
    sta $AC
    jsr FSUBT
    jsr NEGOP
    lda #<EXPPOLY
    ldy #>EXPPOLY
    jsr POLY
    lda #$00
    sta $AB
    pla
    jsr ADDEXP1
    rts

; --- the polynomial evaluation: POLYO (odd powers: x * POLY(x*x)), POLY ((A,Y) -> the table: its count, then the coefficients) ---
POLYO:
    sta $AD
    sty $AE
    jsr MOV1F
    lda #$93
    jsr FMULT
    jsr POLYX
    lda #$93
    ldy #$00
    jmp FMULT
POLY:
    sta $AD
    sty $AE
POLYX:
    jsr MOV2F
    lda ($AD),Y
    sta $A3
    ldy $AD
    iny
    tya
    bne REF85
    inc $AE
REF85:
    sta $AD
    ldy $AE
REF89:
    jsr FMULT
    lda $AD
    ldy $AE
    clc
    adc #$05
    bcc REF96
    iny
REF96:
    sta $AD
    sty $AE
    jsr FADD
    lda #$98
    ldy #$00
    dec $A3
    bne REF89
POLYRTS:
    rts

; --- RND ---
RND:
    jsr SIGN
    tax
    bmi REFCC
    lda #$C9
    ldy #$00
    jsr MOVFM
    txa
    beq POLYRTS
    lda #<RMUL
    ldy #>RMUL
    jsr FMULT
    lda #<RADD
    ldy #>RADD
    jsr FADD
REFCC:
    ldx $A1
    lda $9E
    sta $A1
    stx $9E
    lda #$00
    sta $A2
    lda $9D
    sta $AC
    lda #$80
    sta $9D
    jsr NORMFAC
    ldx #$C9
    ldy #$00
    jmp MOVMF

; --- COS, SIN, TAN ---
COS:
    lda #<HALFPI
    ldy #>HALFPI
    jsr FADD
SIN:
    jsr MOVAF
    lda #<TWOPI
    ldy #>TWOPI
    ldx $AA
    jsr FDIVX
    jsr MOVAF
    jsr INT
    lda #$00
    sta $AB
    jsr FSUBT
    lda #<QUARTER
    ldy #>QUARTER
    jsr FSUB
    lda $A2
    pha
    bpl RF023
    jsr FADDH
    lda $A2
    bmi RF026
    lda $16
    eor #$FF
    sta $16
RF023:
    jsr NEGOP
RF026:
    lda #<QUARTER
    ldy #>QUARTER
    jsr FADD
    pla
    bpl RF033
    jsr NEGOP
RF033:
    lda #<SINPOLY
    ldy #>SINPOLY
    jmp POLYO
TAN:
    jsr MOV1F
    lda #$00
    sta $16
    jsr SIN
    ldx #$8A
    ldy #$00
    jsr MOVMF
    lda #$93
    ldy #$00
    jsr MOVFM
    lda #$00
    sta $A2
    lda $16
    jsr TANX
    lda #$8A
    ldy #$00
    jmp FDIV
TANX:
    pha
    jmp RF023

; --- ATN ---
ATN:
    lda $A2
    pha
    bpl RF0A6
    jsr NEGOP
RF0A6:
    lda $9D
    pha
    cmp #$81
    bcc RF0B4
    lda #<ONE
    ldy #>ONE
    jsr FDIV
RF0B4:
    lda #<ATNPOLY
    ldy #>ATNPOLY
    jsr POLYO
    pla
    cmp #$81
    bcc RF0C7
    lda #<HALFPI
    ldy #>HALFPI
    jsr FSUB
RF0C7:
    pla
    bpl RF0CD
    jmp NEGOP
RF0CD:
    rts

; --- the constants ---
LOGA:      .db $80, $35, $04, $F3, $34   ; 0.7071
LOGB:      .db $81, $35, $04, $F3, $34   ; 1.4142
LOGC:      .db $80, $80, $00, $00, $00   ; -0.5
LN2:       .db $80, $31, $72, $17, $F8   ; 0.6931
LOGPOLY:   .db $03
    .db $7F, $5E, $56, $CB, $79
    .db $80, $13, $9B, $0B, $64
    .db $80, $76, $38, $93, $16
    .db $82, $38, $AA, $3B, $20
SEED0:     .db $80, $4F, $C7, $52, $58   ; RND's first value (the ROM's)
LOG2E:     .db $81, $38, $AA, $3B, $29   ; 1.4427
EXPPOLY:   .db $07
    .db $71, $34, $58, $3E, $56
    .db $74, $16, $7E, $B3, $1B
    .db $77, $2F, $EE, $E3, $85
    .db $7A, $1D, $84, $1C, $2A
    .db $7C, $63, $59, $58, $0A
    .db $7E, $75, $FD, $E7, $C6
    .db $80, $31, $72, $18, $10
    .db $81, $00, $00, $00, $00
RMUL:      .db $98, $35, $44, $7A, $68   ; 11879546 (the ROM reads its 5th byte from the next constant)
RADD:      .db $68, $28, $B1, $46, $20   ; 3.92E-8 (and its 5th from the byte after: $20)
HALFPI:    .db $81, $49, $0F, $DA, $A2   ; pi/2
TWOPI:     .db $83, $49, $0F, $DA, $A2   ; 2 pi
QUARTER:   .db $7F, $00, $00, $00, $00   ; 0.25
SINPOLY:   .db $05
    .db $84, $E6, $1A, $2D, $1B
    .db $86, $28, $07, $FB, $F8
    .db $87, $99, $68, $89, $01
    .db $87, $23, $35, $DF, $E1
    .db $86, $A5, $5D, $E7, $28
    .db $83, $49, $0F, $DA, $A2          ; (the count is the degree: 6 coefficients)
ATNPOLY:   .db $0B
    .db $76, $B3, $83, $BD, $D3
    .db $79, $1E, $F4, $A6, $F5
    .db $7B, $83, $FC, $B0, $10
    .db $7C, $0C, $1F, $67, $CA
    .db $7C, $DE, $53, $CB, $C1
    .db $7D, $14, $64, $70, $4C
    .db $7D, $B7, $EA, $51, $7A
    .db $7D, $63, $30, $88, $7E
    .db $7E, $92, $44, $99, $3A
    .db $7E, $4C, $CC, $91, $C7
    .db $7F, $AA, $AA, $AA, $13
    .db $81, $00, $00, $00, $00

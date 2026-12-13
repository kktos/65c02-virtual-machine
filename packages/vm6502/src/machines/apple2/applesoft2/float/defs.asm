.once
; The float library's names: the ROM's zero page (FAC, ARG...) and its constants.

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
RNDSEED .equ $C9           ; RND's last value (a packed real), where the ROM keeps it
STACK  .equ $0100          ; FOUT's text: the ROM builds it in the stack page, at STACK-1 + Y


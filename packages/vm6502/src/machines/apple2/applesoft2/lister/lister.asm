/*
 * Applesoft2's lister: LIST, from the fast form (docs/apple2/APPLESOFT2.md). The fast form holds no text: the keywords come
 * from the ROM's table, the variables from the header's declaration table, the numbers from the constants. What it dropped
 * stays dropped: a REM's text, a variable's characters past the second, how a number was typed (1.5E3 is 1500), and THEN GOTO n
 * lists as THEN n.
 *
 * It lives in main RAM, at LISTER (built apart: tsasm lister/lister.yaml, installed beside the command line by ASOFT2.SYSTEM):
 * the runtime's card is full. The runtime's LIST statement and the command line's LIST call it with the aux zero page in
 * place (ALTZP: the stub's), so it reads the runtime's own: HDR (the program), LSTART and LEND (the range of lines).
 * Lines are printed as the ROM prints them: a space, the number, a space, the text; a keyword with a space each side, a
 * string as it is; a line wraps at column LIST_WRAP, indented by LIST_INDENT.
 */
    .include "../core/defs.asm"
    .include "../float/defs.asm"
    .include "../core/tokens.asm"

LIST_WRAP   .equ 33
LIST_INDENT .equ 5
TK_DATA     .equ $83
FM_INT8     .equ $EB            ; the fast form's markers
FM_INT16    .equ $EC
FM_REAL     .equ $ED
FM_VAR      .equ $EE            ; $EE-$F0 a simple variable, $F1-$F3 an array
FM_ESCAPE   .equ $F4
FM_STRING   .equ $F5
FM_FN       .equ $F6
CLASS_FN    .equ 6
HDR_LINES   .equ 2              ; the header's offsets: the first line, the declaration table
HDR_NAMES   .equ 6
TABLE_END   .equ $FF
TABLE_ENTRY .equ 4              ; class, the 2 characters, the slot
TABLE_SLOT  .equ 3
LINE_HEAD   .equ 4              ; a line: its next line, its number
TARGET_ADDR .equ 2              ; a jump's address, before the line number
REAL_BYTES  .equ 5
HIGHBIT     .equ $80
SPACE       .equ $A0
FOUTBUF     .equ $0100
LCLASS      .equ L              ; the variable being named: its class, its slot
LSLOT       .equ L+1
TOKNO       .equ TMP            ; the keyword, the length of a text

    .org LISTER
LISTSTART:
    ldy #HDR_LINES      ; the first line
    lda (HDR),y
    sta LPT
    iny
    lda (HDR),y
    sta LPT+1
    bne :each
    rts                 ; (a program with no line)
:each
    ldy #2
    lda (LPT),y
    sta V0
    iny
    lda (LPT),y
    sta V1
    lda LEND            ; beyond the range: done
    cmp V0
    lda LEND+1
    sbc V1
    bcc :done
    lda V0              ; before it: next
    cmp LSTART
    lda V1
    sbc LSTART+1
    bcc :next
    jsr LISTLINE
:next
    ldy #0
    lda (LPT),y
    tax
    iny
    lda (LPT),y
    beq :done           ; the last line's next is 0
    sta LPT+1
    stx LPT
    bra :each
:done
    rts

/* the line at LPT (V0/V1 = its number) */
LISTLINE:
    lda CH              ; from the start of a line
    beq :start
    lda #CR
    jsr COUT
:start
    lda #SPACE
    jsr PUTCH
    jsr PRINT16
    lda #SPACE
    jsr PUTCH
    clc                 ; DA = the line's items
    lda LPT
    adc #LINE_HEAD
    sta DA
    lda LPT+1
    adc #0
    sta DA+1
:body
    lda CH
    cmp #LIST_WRAP
    bcc :fits
    lda #CR
    jsr COUT
    lda #LIST_INDENT
    sta CH
:fits
    jsr GETDA
    cmp #0
    beq :end
    bmi :marked
:plain
    ora #HIGHBIT
    jsr PUTCH
    bra :body
:end
    lda #CR
    jmp COUT
:marked
    cmp #FM_INT8
    bcs :constant
    sta TOKNO           ; a keyword
    sec
    sbc #HIGHBIT
    jsr PRTOKEN
    lda TOKNO
    cmp #TOK_THEN
    bne :notthen
    lda (DA)            ; THEN n is compiled as THEN GOTO n
    cmp #TOK_GOTO
    bne :body
    jsr GETDA
    jsr TARGET
    bra :body
:notthen
    cmp #TOK_GOTO
    beq :jump
    cmp #TOK_GOSUB
    beq :jump
    cmp #TK_DATA
    bne :body
    jsr GETDA           ; its length, then its text as it was
    sta TOKNO
    lda TOKNO           ; (STA leaves the flags: the length's zero test)
    beq :body
:data
    jsr GETDA
    ora #HIGHBIT
    jsr PUTCH
    dec TOKNO
    bne :data
    bra :body
:jump
    jsr TARGET
:more                   ; ON x GOTO a,b,c: the commas stay, each followed by a target
    lda (DA)
    cmp #','
    bne :body
    jsr GETDA
    lda #','+HIGHBIT
    jsr PUTCH
    jsr TARGET
    bra :more
:constant
    cmp #FM_INT8
    bne :notint8
    jsr GETDA
    sta V0
    stz V1
    jsr PRINT16
    jmp :body
:notint8
    cmp #FM_INT16
    bne :notint16
    jsr GETDA
    sta V0
    jsr GETDA
    sta V1
    jsr PRINT16
    jmp :body
:notint16
    cmp #FM_REAL
    bne :notreal
    jsr PRREAL
    jmp :body
:notreal
    cmp #FM_STRING
    bne :notstring
    lda #'"'+HIGHBIT
    jsr PUTCH
    jsr GETDA
    sta TOKNO
    lda TOKNO
    beq :close
:text
    jsr GETDA
    ora #HIGHBIT
    jsr PUTCH
    dec TOKNO
    bne :text
:close
    lda #'"'+HIGHBIT
    jsr PUTCH
    jmp :body
:notstring
    cmp #FM_FN
    bne :notfn
    lda #CLASS_FN
    bra :name
:notfn
    cmp #FM_ESCAPE
    bne :variable
    jsr GETDA           ; (the compiler never makes it: a class holds 256 slots) class, slot
    jsr GETDA
    jsr GETDA
    jmp :body
:variable
    sec
    sbc #FM_VAR         ; the class
:name
    sta LCLASS
    jsr GETDA
    sta LSLOT
    jsr PRNAME
    jmp :body

/* A = a character (high bit set) printed, a new line first, indented, when the cursor is at the wrap column: as the ROM, a
   character at a time (it breaks a string or a number where the column falls) */
PUTCH:
    pha
    lda CH
    cmp #LIST_WRAP
    bcc :ok
    lda #CR
    jsr COUT
    lda #LIST_INDENT
    sta CH
:ok
    pla
    jmp COUT

/* A = the byte at DA, DA moved on */
GETDA:
    lda (DA)
    inc DA
    bne :done
    inc DA+1
:done
    rts

/* a jump's target at DA (its address, then the line number): the number */
TARGET:
    clc
    lda DA
    adc #TARGET_ADDR
    sta DA
    bcc :ok
    inc DA+1
:ok
    jsr GETDA
    sta V0
    jsr GETDA
    sta V1
    /* falls into PRINT16 */

/* V0/V1 (0-65535) in decimal */
PRINT16:
    lda #0
    pha                 ; the end of the digits
:next
    lda #0              ; V / 10: the quotient in V0/V1, the remainder in A
    ldx #16
:bit
    asl V0
    rol V1
    rol
    cmp #10
    bcc :keep
    sbc #10
    inc V0
:keep
    dex
    bne :bit
    clc
    adc #'0'
    pha
    lda V0
    ora V1
    bne :next
:out
    pla
    beq :end
    ora #HIGHBIT
    jsr PUTCH
    bra :out
:end
    rts

/* the real at DA (5 bytes: the exponent, the mantissa with its sign in the top bit): the FAC, then the ROM's FOUT */
PRREAL:
    ldy #REAL_BYTES-1
    lda (DA),y
    sta FAC+4
    dey
    lda (DA),y
    sta FAC+3
    dey
    lda (DA),y
    sta FAC+2
    dey
    lda (DA),y
    sta FACS
    ora #HIGHBIT
    sta FAC+1
    dey
    lda (DA),y
    sta FAC
    stz FACEXT
    clc
    lda DA
    adc #REAL_BYTES
    sta DA
    bcc :fout
    inc DA+1
:fout
    jsr FOUT            ; the text at $0100, ended by 0 (a positive number may start with a space)
    ldx #0
    lda FOUTBUF
    cmp #' '
    bne :digit
    inx
:digit
    lda FOUTBUF,x
    beq :end
    ora #HIGHBIT
    phx
    jsr PUTCH
    plx
    inx
    bra :digit
:end
    rts

/* the variable LCLASS/LSLOT: its 2 characters from the header's table, then its type's suffix */
PRNAME:
    ldy #HDR_NAMES
    lda (HDR),y
    sta OD
    iny
    lda (HDR),y
    sta OD+1
:entry
    lda (OD)
    cmp #TABLE_END
    beq :none
    cmp LCLASS
    bne :next
    ldy #TABLE_SLOT
    lda (OD),y
    cmp LSLOT
    beq :found
:next
    clc
    lda OD
    adc #TABLE_ENTRY
    sta OD
    bcc :entry
    inc OD+1
    bra :entry
:none
    lda #'?'+HIGHBIT
    jmp PUTCH
:found
    ldy #1
    lda (OD),y
    ora #HIGHBIT
    jsr PUTCH
    ldy #2
    lda (OD),y
    beq :suffix         ; a one character name
    ora #HIGHBIT
    jsr PUTCH
:suffix
    ldx LCLASS
    lda SUFFIXES,x
    beq :end
    jmp PUTCH
:end
    rts
SUFFIXES:               ; by class: REAL INT STR, their arrays, FN
    .db 0, '%'+HIGHBIT, '$'+HIGHBIT, 0, '%'+HIGHBIT, '$'+HIGHBIT, 0

/* A = a keyword's number (the token - $80): its name from the ROM's table, a space each side */
PRTOKEN:
    tax
    lda #<ROMTOKS
    sta OD
    lda #>ROMTOKS
    sta OD+1
:find
    cpx #0
    beq :found
:skip
    jsr :next
    bpl :skip           ; the last character has its high bit
    dex
    bra :find
:found
    lda #SPACE
    jsr COUT
:word
    jsr :next
    pha
    ora #HIGHBIT        ; (the last one has it already)
    jsr COUT
    pla
    bpl :word
    lda #SPACE
    jmp COUT
:next                   ; the ROM's next byte (N = its bit 7)
    ldy #0
    jsr ROMGETOD
    inc OD
    bne :ok
    inc OD+1
:ok
    tay                 ; (sets N)
    rts
LISTEREND:

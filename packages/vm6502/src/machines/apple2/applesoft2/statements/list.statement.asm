; LIST [first][-|,][last]: the lines of the standard program (from TXTTAB; the fast form holds no text) in the range, as
; the ROM prints them: a space, the number, a space, then the line; a keyword is " WORD ", a string or a REM's text as it is.
; LIST n is the line n alone, LIST n- (or n,) from n on, LIST -n up to n. The program goes on after it (the ROM does).
; A line starts on a new line if the cursor is not at the start of one. A line wraps when the cursor is at column 33 or more: a new line, indented by 5.

LIST_WRAP   .equ 33
LIST_INDENT .equ 5
LINE_MAX    .equ 63999          ; the highest line number (a bigger one is ?SYNTAX ERROR)

.proc S_LIST
    stz LSTART
    stz LSTART+1
    lda #$FF
    sta LEND
    sta LEND+1
    jsr number
    bcc nofirst
    lda V0              ; a number alone: that line
    sta LSTART
    sta LEND
    lda V1
    sta LSTART+1
    sta LEND+1
    lda (TP)
    cmp #TOK_MINUS
    beq range
    cmp #','
    beq range
    bra args
nofirst:
    lda (TP)
    cmp #TOK_MINUS
    beq range
    cmp #','
    bne args
range:                  ; to the end, or to the number that follows
    jsr INCTP
    lda #$FF
    sta LEND
    sta LEND+1
    jsr number
    bcc args
    lda V0
    sta LEND
    lda V1
    sta LEND+1
args:
    lda (TP)
    beq go
    cmp #':'
    beq go
    jmp E_SYNTAX
go:
    lda TXTTAB
    sta LPT
    lda TXTTAB+1
    sta LPT+1
eachline:
    ldy #1
    lda (LPT),y
    beq finish          ; the link's high byte is 0: the end of the program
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
    bcc finish
    lda V0              ; before it: next
    cmp LSTART
    lda V1
    sbc LSTART+1
    bcc next
    jsr LISTLINE
next:
    ldy #0
    lda (LPT),y
    tax
    iny
    lda (LPT),y
    sta LPT+1
    stx LPT
    bra eachline
finish:
    jmp STMT
number:                 ; a line number constant at TP: C set and V0/V1 = it, TP past it
    lda (TP)
    cmp #$EB
    beq byte
    cmp #$EC
    beq word
    clc
    rts
byte:
    jsr INCTP
    lda (TP)
    sta V0
    stz V1
    jsr INCTP
    sec
    rts
word:
    jsr INCTP
    lda (TP)
    sta V0
    jsr INCTP
    lda (TP)
    sta V1
    jsr INCTP
    lda V1
    cmp #>(LINE_MAX+1)
    bcc fine
    jmp E_SYNTAX
fine:
    sec
    rts
.end

.proc LISTLINE          ; the line at LPT (V0/V1 = its number)
    lda CH              ; from the start of a line
    beq start
    lda #$8D
    jsr COUT
start:
    lda #$A0
    jsr COUT
    jsr PRTINT
    lda #$A0
    jsr COUT
    clc                 ; DA = the line's text
    lda LPT
    adc #4
    sta DA
    lda LPT+1
    adc #0
    sta DA+1
    stz QF
body:
    lda CH
    cmp #LIST_WRAP
    bcc fits
    lda #$8D
    jsr COUT
    lda #LIST_INDENT
    sta CH
fits:
    lda (DA)
    beq end
    inc DA
    bne got
    inc DA+1
got:
    cmp #'"'
    bne plainq
    tax
    lda QF
    eor #1
    sta QF
    txa
    bra plain
plainq:
    tax                 ; (sets N: a token has bit 7)
    bpl plain
    ldy QF
    bne plain
    txa
    sec
    sbc #$80
    cmp #TOKEN_COUNT
    bcs plain
    jsr PRTOKEN
    bra body
plain:
    ora #$80
    jsr COUT
    bra body
end:
    lda #$8D
    jmp COUT
.end

.proc PRTOKEN           ; A = the token - $80: its name, from the ROM's table, with a space each side
    tax
    lda #<ROMTOKS
    sta OD
    lda #>ROMTOKS
    sta OD+1
find:
    cpx #0
    beq found
skip:
    jsr next
    bpl skip            ; the last character has bit 7 set
    dex
    bra find
found:
    lda #$A0
    jsr COUT
word:
    jsr next
    pha
    ora #$80            ; (the last one has it already)
    jsr COUT
    pla
    bpl word
end:
    lda #$A0
    jmp COUT
next:                   ; the ROM's next byte (N = its bit 7)
    ldy #0
    jsr ROMGETOD
    inc OD
    bne :ok
    inc OD+1
:ok
    tay                 ; (sets N)
    rts
.end

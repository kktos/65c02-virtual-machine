; Applesoft2's runtime, stage 3: the statement loop over the fast form (docs/apple2/APPLESOFT2.md).
; First slice: END, GOTO, PRINT of string literals. The rest of the statements are ?SYNTAX ERROR until written.
;
; Entry: JSR START with A/X = the fast program's address (lo/hi). END, or an error, RTS back to the caller.
; Everything is reached by JMP, so the caller's return address stays on top of the stack.

COUT   = $FDED          ; the monitor's, through CSW (what DOS hooks)
CURLIN = $75            ; the line running, as programs read it (Level 2)
NOCR   = $06            ; PRINT: a ';' ended it, no carriage return
LP     = $FA            ; the line running (its address in the fast form)
TP     = $FC            ; the statement pointer
VEC    = $FE            ; the handler a token dispatches to

START:
    sta LP
    stx LP+1
    ldy #2              ; header: the first line's address
    lda (LP),y
    tax
    iny
    lda (LP),y
    sta LP+1
    stx LP

LINE:
    ldy #2
    lda (LP),y
    sta CURLIN
    iny
    lda (LP),y
    sta CURLIN+1
    clc
    lda LP
    adc #4
    sta TP
    lda LP+1
    adc #0
    sta TP+1

STMT:
    ldy #0
    lda (TP),y
    beq EOL
    cmp #':'
    beq :colon
    cmp #$80
    bcs :token
    jmp S_SYNTAX        ; below $80: LET and the rest are not written yet
:token
    tax
    jsr INCTP           ; past the token
    lda JLO-$80,x
    sta VEC
    lda JHI-$80,x
    sta VEC+1
    jmp (VEC)
:colon
    jsr INCTP
    bra STMT

EOL:                    ; the next line, or the end of the program
    ldy #0
    lda (LP),y
    tax
    iny
    lda (LP),y
    beq S_END
    sta LP+1
    stx LP
    jmp LINE

INCTP:
    inc TP
    bne :done
    inc TP+1
:done
    rts

S_END:
    rts

S_GOTO:                 ; address (2), line number (2): the address is 0 for a line that does not exist
    ldy #0
    lda (TP),y
    tax
    iny
    lda (TP),y
    beq E_UNDEF
    sta LP+1
    stx LP
    jmp LINE

S_PRINT:
    stz NOCR
:item
    ldy #0
    lda (TP),y
    beq :end
    cmp #':'
    beq :end
    cmp #';'
    beq :semi
    cmp #$F5            ; a string literal: its length, its bytes
    bne E_SYNTAX
    jsr INCTP
    lda (TP),y
    tax
    jsr INCTP
    stz NOCR
:char
    txa
    beq :item
    lda (TP),y
    ora #$80
    phx
    jsr COUT
    plx
    jsr INCTP
    dex
    bra :char
:semi
    lda #1
    sta NOCR
    jsr INCTP
    bra :item
:end
    lda NOCR
    bne :done
    lda #$8D
    jsr COUT
:done
    jmp STMT

; Errors: the message, then back to the caller
E_SYNTAX:
S_SYNTAX:
    ldx #0
:loop
    lda MSG_SYNTAX,x
    beq FAIL
    ora #$80
    jsr COUT
    inx
    bra :loop
E_UNDEF:
    ldx #0
:loop
    lda MSG_UNDEF,x
    beq FAIL
    ora #$80
    jsr COUT
    inx
    bra :loop
FAIL:
    lda #$8D
    jsr COUT
    rts

MSG_SYNTAX: .cstr "?SYNTAX ERROR"
MSG_UNDEF:  .cstr "?UNDEF'D STATEMENT ERROR"

; The dispatch: a token's handler, $80-$EA, two tables (lo, hi) the statement loop indexes by the token.
; The tokens' order is the tokenizer's (TOKENS in src/lib/disk/applesoft.utils.ts): END FOR NEXT DATA ...
handlers = []
handlers = .push(handlers, S_END, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_GOTO, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_PRINT, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX)
JLO: .db ... .map(handlers, .lobyte)
JHI: .db ... .map(handlers, .hibyte)

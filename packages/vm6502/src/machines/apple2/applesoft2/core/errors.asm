; Errors: "?" the message " ERROR", then back to the caller (START's: the stack is unwound to where START found it).
; The messages share one block under 256 bytes, so an error is an offset in it (X): no address, no high byte.

; The ROM's error codes (ERRNUM, PEEK(222)): by the message's order in MESSAGES (CODES).
ERR_NEXT      .equ 0
ERR_SYNTAX    .equ 16
ERR_CANT      .equ 17
ERR_RETURN    .equ 22
ERR_DATA      .equ 42
ERR_QUANT     .equ 53
ERR_OVER      .equ 69
ERR_MEM       .equ 77
ERR_UNDEF     .equ 90
ERR_SUBSCRIPT .equ 107
ERR_REDIM     .equ 120
ERR_DIV       .equ 133
ERR_TYPE      .equ 163
ERR_LONG      .equ 176
ERR_FORMULA   .equ 191
ERR_UNDEFFN   .equ 224
ERR_REENTER   .equ 254
ERR_EXTRA     .equ 0           ; (a notice, not an error: never raised)
ERR_BREAK     .equ 255
ONERR_ON      .equ $80      ; the value ONERR leaves in $D8 (the ROM sets the high bit; POKE 216,0 turns it off)

E_SYNTAX:
S_SYNTAX:
    ldx #MSG_SYNTAX-MESSAGES
    bra ERROR
E_UNDEF:
    ldx #MSG_UNDEF-MESSAGES
    bra ERROR
E_TYPE:
    ldx #MSG_TYPE-MESSAGES
    bra ERROR
E_QUANT:
    ldx #MSG_QUANT-MESSAGES
    bra ERROR
E_OVER:
    ldx #MSG_OVER-MESSAGES
    bra ERROR
E_DIV:
    ldx #MSG_DIV-MESSAGES
    bra ERROR
E_FORMULA:
    ldx #MSG_FORMULA-MESSAGES
    bra ERROR
E_LONG:
    ldx #MSG_LONG-MESSAGES
    bra ERROR
E_MEM:
    ldx #MSG_MEM-MESSAGES
    bra ERROR
E_SUBSCRIPT:
    ldx #MSG_SUBSCRIPT-MESSAGES
    bra ERROR
E_REDIM:
    ldx #MSG_REDIM-MESSAGES
    bra ERROR
E_UNDEFFN:
    ldx #MSG_UNDEFFN-MESSAGES
    bra ERROR
E_DATA:
    ldx #MSG_DATA-MESSAGES
ERROR:
    stx TMP             ; the code: the message's ordinal (the 0s before it in MESSAGES) in CODES
    ldy #0
    ldx #0
:ord
    cpx TMP
    beq :got
    lda MESSAGES,x
    bne :next
    iny
:next
    inx
    bra :ord
:got
    lda CODES,y
    sta ERRNUM
    ldx TMP
    lda CURLIN
    sta ERRLIN
    lda CURLIN+1
    sta ERRLIN+1
    lda ONERRF
    beq :print
    jmp TRAP            ; ONERR GOTO is active: the handler's line, nothing printed
:print
    lda CH              ; a new line, unless the cursor is at the start of one
    beq :msg
    phx
    lda #$8D
    jsr COUT
    plx
:msg
    jsr PRTMSG
    ldx #0
    jsr SUFFIXOUT
    jsr INLINE
    jmp FAIL

SUFFIXOUT:              ; " ERROR"
:suffix
    lda SUFFIX,x
    beq :done
    ora #$80
    jsr COUT
    inx
    bra :suffix
:done
    rts

INLINE:                 ; " IN " and the line number (CURLIN)
    ldx #0
:in
    lda INTXT,x
    beq :num
    ora #$80
    jsr COUT
    inx
    bra :in
:num
    lda CURLIN
    sta V0
    lda CURLIN+1
    sta V1
    jmp PRTINT

TRAP:                   ; the error is handled: back to START's depth, the statement and line kept for RESUME, then the handler's line
    ldx SP0
    txs
    stz ES
    stz BASE
    lda STMTP
    sta ERRTP
    lda STMTP+1
    sta ERRTP+1
    lda LP
    sta ERRLP
    lda LP+1
    sta ERRLP+1
    lda ONERRH
    sta LP
    lda ONERRH+1
    sta LP+1
    jmp LINE

E_CANT:                 ; CONT with nothing to continue (CONTINUE's, no line: "?CAN'T CONTINUE ERROR")
    lda #ERR_CANT
    sta ERRNUM
    lda CH
    beq :q
    lda #$8D
    jsr COUT
:q
    lda #"?" | $80
    jsr COUT
    ldx #0
:text
    lda CANTTXT,x
    beq :err
    ora #$80
    jsr COUT
    inx
    bra :text
:err
    ldx #0
    jsr SUFFIXOUT
    jmp FAIL

E_BREAK:                ; STOP (ONERR does not trap it, the ROM's): "BREAK IN n", no "?" nor " ERROR"; CONT goes on after it
    lda TP
    sta CONTTP
    lda TP+1
    sta CONTTP+1
    lda LP
    sta CONTLP
    lda LP+1
    sta CONTLP+1
    lda CH
    beq :msg
    lda #$8D
    jsr COUT
:msg
    ldx #0
:text
    lda BREAKTXT,x
    beq :line
    ora #$80
    jsr COUT
    inx
    bra :text
:line
    jsr INLINE
    jmp FAIL

PRTMSG:                 ; "?" and the message at MESSAGES+X
    lda #"?" | $80
    phx
    jsr COUT
    plx
:text
    lda MESSAGES,x
    beq :done
    ora #$80
    phx
    jsr COUT
    plx
    inx
    bra :text
:done
    rts

NOTICE:                 ; the message at MESSAGES+X on a line of its own, no error: INPUT's ?REENTER, ?EXTRA IGNORED
    jsr PRTMSG
    lda #$8D
    jmp COUT

FAIL:
    lda #$8D
    jsr COUT
    ldx SP0             ; back to START's caller, from whatever depth
    txs
    rts

MESSAGES:
MSG_SYNTAX:  .cstr "SYNTAX"
MSG_UNDEF:   .cstr "UNDEF'D STATEMENT"
MSG_TYPE:    .cstr "TYPE MISMATCH"
MSG_QUANT:   .cstr "ILLEGAL QUANTITY"
MSG_OVER:    .cstr "OVERFLOW"
MSG_DIV:     .cstr "DIVISION BY ZERO"
MSG_FORMULA: .cstr "FORMULA TOO COMPLEX"
MSG_MEM:     .cstr "OUT OF MEMORY"
MSG_LONG:    .cstr "STRING TOO LONG"
MSG_NEXT:    .cstr "NEXT WITHOUT FOR"
MSG_RETURN:  .cstr "RETURN WITHOUT GOSUB"
MSG_SUBSCRIPT: .cstr "BAD SUBSCRIPT"
MSG_REDIM:   .cstr "REDIM'D ARRAY"
MSG_UNDEFFN: .cstr "UNDEF'D FUNCTION"
MSG_DATA:    .cstr "OUT OF DATA"
MSG_REENTER: .cstr "REENTER"
MSG_EXTRA:   .cstr "EXTRA IGNORED"

MESSAGES_END:
    .assert MESSAGES_END-MESSAGES < 256, "the error messages must fit one 256-byte block"
; the codes, in the order of the messages above
CODES:  .db ERR_SYNTAX, ERR_UNDEF, ERR_TYPE, ERR_QUANT, ERR_OVER, ERR_DIV, ERR_FORMULA, ERR_MEM, ERR_LONG, ERR_NEXT, ERR_RETURN
        .db ERR_SUBSCRIPT, ERR_REDIM, ERR_UNDEFFN, ERR_DATA, ERR_REENTER, ERR_EXTRA
SUFFIX: .cstr " ERROR"
INTXT:  .cstr " IN "
BREAKTXT: .cstr "BREAK"
CANTTXT: .cstr "CAN'T CONTINUE"

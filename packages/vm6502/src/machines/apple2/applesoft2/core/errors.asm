; Errors: "?" the message " ERROR", then back to the caller (START's: the stack is unwound to where START found it).
; The messages share one block under 256 bytes, so an error is an offset in it (X): no address, no high byte.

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
    lda CH              ; a new line, unless the cursor is at the start of one
    beq :msg
    phx
    lda #$8D
    jsr COUT
    plx
:msg
    jsr PRTMSG
    ldx #0
:suffix
    lda SUFFIX,x
    beq FAIL
    ora #$80
    jsr COUT
    inx
    bra :suffix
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
SUFFIX: .cstr " ERROR"

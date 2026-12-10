; IF, FOR/NEXT, GOSUB/RETURN, ON. The control stack CSTK holds the FOR and GOSUB frames, the tag last:
;   FOR   var (2), limit (2), step (2), TP (2), LP (2), tag  (11 bytes)
;   GOSUB TP (2), LP (2), tag                                 (5 bytes)
; A FOR on a real variable has a frame of 17 bytes: var (2), limit (5), step (5), TP (2), LP (2), tag. A frame's TP and LP
; are where to go on (after the FOR, after the GOSUB).

S_IF:
    jsr EVAL
    lda TYPE
    cmp #1
    bne :num
    jmp E_TYPE
:num
    jsr RTRUE
    beq :false
    lda (TP)
    cmp #TOK_GOTO       ; IF x GOTO n
    beq :go
    cmp #TOK_THEN
    beq :then
    jmp E_SYNTAX
:then
    jsr INCTP
:go
    jmp STMT
:false
    jmp EOL             ; the rest of the line is skipped

S_REM:                  ; after THEN
    jmp EOL

INTCHK:                 ; the value just evaluated must be an integer (V0/V1): a real is floored, ?ILLEGAL QUANTITY beyond 16 bits
    lda TYPE
    beq :ok
    cmp #1
    bne :real
    jmp E_TYPE
:real
    jmp FACINT
:ok
    rts

FSIZE:                  ; X = the end of a frame: A = its size
    lda CSTK-1,x
    cmp #TAG_FORR
    beq :real
    cmp #TAG_FOR
    beq :int
    lda #5
    rts
:real
    lda #17
    rts
:int
    lda #11
    rts

FVAR:                   ; X = the end of a FOR frame: TMP = its variable's address
    lda CSTK-1,x
    cmp #TAG_FORR
    beq :real
    lda CSTK-11,x
    sta TMP
    lda CSTK-10,x
    sta TMP+1
    rts
:real
    lda CSTK-17,x
    sta TMP
    lda CSTK-16,x
    sta TMP+1
    rts

DROPFOR:                ; a FOR on DST already open: its frame, and what is above it, goes
    ldx CS
:old
    beq :done
    lda CSTK-1,x
    cmp #TAG_FOR
    beq :for
    cmp #TAG_FORR
    bne :done
:for
    jsr FVAR
    lda TMP
    cmp DST
    bne :next
    lda TMP+1
    cmp DST+1
    bne :next
    jsr FSIZE
    sta PRI
    txa
    sec
    sbc PRI
    sta CS
    rts
:next
    jsr FSIZE
    sta PRI
    txa
    sec
    sbc PRI
    tax
    bra :old
:done
    rts

PUSHC:                  ; A onto the control stack
    ldx CS
    sta CSTK,x
    inc CS
    rts

SETCUR:                 ; CURLIN from LP
    ldy #2
    lda (LP),y
    sta CURLIN
    iny
    lda (LP),y
    sta CURLIN+1
    rts

S_FOR:
    lda (TP)
    cmp #$EE
    bne :notreal
    jmp FORREAL
:notreal
    cmp #$EF
    beq :var
    jmp E_SYNTAX
:var
    jsr INCTP
    lda (TP)
    ldx #$EF
    jsr VARADR
    lda PTR
    sta DST
    lda PTR+1
    sta DST+1
    jsr INCTP
    lda (TP)
    cmp #EQ
    beq :eq
    jmp E_SYNTAX
:eq
    jsr INCTP
    jsr EVAL
    jsr INTCHK
    lda V0
    sta (DST)
    ldy #1
    lda V1
    sta (DST),y
    jsr DROPFOR         ; a FOR on the same variable replaces its frame (and what is above it)
    lda (TP)
    cmp #TOK_TO
    beq :to
    jmp E_SYNTAX
:to
    jsr INCTP
    jsr EVAL
    jsr INTCHK
    lda CS
    cmp #240
    bcc :room
    jmp E_MEM
:room
    lda DST
    jsr PUSHC
    lda DST+1
    jsr PUSHC
    lda V0
    jsr PUSHC
    lda V1
    jsr PUSHC
    lda (TP)
    cmp #TOK_STEP
    bne :one
    jsr INCTP
    jsr EVAL
    jsr INTCHK
    bra :step
:one
    lda #1
    sta V0
    stz V1
:step
    lda V0
    jsr PUSHC
    lda V1
    jsr PUSHC
    lda TP
    jsr PUSHC
    lda TP+1
    jsr PUSHC
    lda LP
    jsr PUSHC
    lda LP+1
    jsr PUSHC
    lda #TAG_FOR
    jsr PUSHC
    jmp STMT

S_NEXT:
    stz MSK             ; 0: the innermost FOR, 1: the one on DST
    lda (TP)
    cmp #$EF
    beq :var
    cmp #$EE
    bne :find
:var
    tax                 ; the marker
    jsr INCTP
    lda (TP)
    jsr VARADR
    lda PTR
    sta DST
    lda PTR+1
    sta DST+1
    jsr INCTP
    inc MSK
:find
    ldx CS
:f
    beq :err
    lda CSTK-1,x
    cmp #TAG_FOR
    beq :chk
    cmp #TAG_FORR
    bne :err            ; a GOSUB in the way: the NEXT belongs to the caller
:chk
    lda MSK
    beq :found
    jsr FVAR
    lda TMP
    cmp DST
    bne :skip
    lda TMP+1
    cmp DST+1
    beq :found
:skip
    jsr FSIZE
    sta TMP
    txa
    sec
    sbc TMP
    tax
    bra :f
:err
    ldx #MSG_NEXT-MESSAGES
    jmp ERROR
:found                  ; X = the end of the frame: what is above it goes
    stx CS
    lda CSTK-1,x
    cmp #TAG_FORR
    bne :int
    jmp NEXTREAL
:int
    lda CSTK-11,x
    sta DST
    lda CSTK-10,x
    sta DST+1
    clc                 ; var + step
    lda (DST)
    adc CSTK-7,x
    sta L
    ldy #1
    lda (DST),y
    adc CSTK-6,x
    sta L+1
    bvs :done           ; past 32767: over the limit, which cannot be above it
    lda L
    sta (DST)
    lda L+1
    sta (DST),y
    lda CSTK-9,x        ; against the limit
    sta V0
    lda CSTK-8,x
    sta V1
    jsr CMP16
    ldx CS
    ldy CSTK-6,x        ; the step's sign
    bmi :down
    cmp #4              ; up: goes on unless var > limit
    beq :done
    bra :again
:down
    cmp #1              ; down: goes on unless var < limit
    beq :done
:again
    ldx CS
    jsr RESTORE
    jmp STMT
:done                   ; the frame goes
    lda #11
NEXTPOP:                ; A = the size of the frame that ends the loop: it goes, and NEXT I,J goes on
    sta TMP
    sec
    lda CS
    sbc TMP
    sta CS
    lda (TP)
    cmp #','
    bne :end
    jsr INCTP           ; NEXT I,J
    jmp S_NEXT
:end
    jmp STMT

NEXTREAL:               ; X = the end of a real FOR frame (CS too)
    lda CSTK-17,x
    sta DST
    lda CSTK-16,x
    sta DST+1
    txa                 ; FAC = the step
    sec
    sbc #10
    ldy #>CSTK
    jsr MOVFM
    jsr SIGN
    sta MSK
    lda DST             ; var + step
    ldy DST+1
    jsr FADD
    ldx DST
    ldy DST+1
    jsr MOVMF
    lda CS
    sec
    sbc #15
    ldy #>CSTK
    jsr FCOMP           ; against the limit: 1 above, $FF below
    sec
    sbc MSK
    beq :done           ; the step's sign: reached or past the limit
    ldx CS
    jsr RESTORE
    jmp STMT
:done
    lda #17
    jmp NEXTPOP

FORREAL:                ; FOR on a real variable (TP at its marker)
    jsr INCTP
    lda (TP)
    ldx #$EE
    jsr VARADR
    lda PTR
    sta DST
    lda PTR+1
    sta DST+1
    jsr INCTP
    lda (TP)
    cmp #EQ
    beq :eq
    jmp E_SYNTAX
:eq
    jsr INCTP
    jsr EVAL
    jsr TOFAC
    ldx DST
    ldy DST+1
    jsr MOVMF
    jsr DROPFOR
    lda (TP)
    cmp #TOK_TO
    beq :to
    jmp E_SYNTAX
:to
    jsr INCTP
    jsr EVAL
    jsr TOFAC
    lda CS
    cmp #230
    bcc :room
    jmp E_MEM
:room
    lda DST
    jsr PUSHC
    lda DST+1
    jsr PUSHC
    ldx CS              ; the limit, 5 bytes
    ldy #>CSTK
    jsr MOVMF
    lda CS
    clc
    adc #5
    sta CS
    lda (TP)
    cmp #TOK_STEP
    bne :one
    jsr INCTP
    jsr EVAL
    jsr TOFAC
    bra :step
:one
    lda #<ONE
    ldy #>ONE
    jsr MOVFM
:step
    ldx CS
    ldy #>CSTK
    jsr MOVMF
    lda CS
    clc
    adc #5
    sta CS
    lda TP
    jsr PUSHC
    lda TP+1
    jsr PUSHC
    lda LP
    jsr PUSHC
    lda LP+1
    jsr PUSHC
    lda #TAG_FORR
    jsr PUSHC
    jmp STMT

RESTORE:                ; X = the end of a frame: TP and LP from it
    lda CSTK-5,x
    sta TP
    lda CSTK-4,x
    sta TP+1
    lda CSTK-3,x
    sta LP
    lda CSTK-2,x
    sta LP+1
    jmp SETCUR

PUSHGO:                 ; a GOSUB frame returning to TMP
    lda CS
    cmp #250
    bcc :room
    jmp E_MEM
:room
    lda TMP
    jsr PUSHC
    lda TMP+1
    jsr PUSHC
    lda LP
    jsr PUSHC
    lda LP+1
    jsr PUSHC
    lda #TAG_GOSUB
    jmp PUSHC

S_GOSUB:                ; TP at the target (4 bytes)
    clc
    lda TP
    adc #4
    sta TMP
    lda TP+1
    adc #0
    sta TMP+1
    jsr PUSHGO
    jmp S_GOTO

S_RETURN:
    ldx CS
:r
    beq :err
    lda CSTK-1,x
    cmp #TAG_GOSUB
    beq :found
    jsr FSIZE           ; a FOR left open inside the subroutine: dropped
    sta TMP
    txa
    sec
    sbc TMP
    tax
    bra :r
:err
    ldx #MSG_RETURN-MESSAGES
    jmp ERROR
:found
    jsr RESTORE
    txa
    sec
    sbc #5
    sta CS
    jmp STMT

S_ON:                   ; ON x GOTO / GOSUB a,b,c
    jsr EVAL
    jsr INTCHK
    lda V1
    beq :ok
    jmp E_QUANT         ; negative or above 255
:ok
    lda V0
    sta MSK             ; the index wanted
    lda (TP)
    sta OP
    cmp #TOK_GOTO
    beq :kind
    cmp #TOK_GOSUB
    beq :kind
    jmp E_SYNTAX
:kind
    jsr INCTP
    stz L               ; L: the address of the target wanted, none yet
    stz L+1
    lda #1
    sta PRI
:scan
    lda PRI
    cmp MSK
    bne :skip
    lda TP
    sta L
    lda TP+1
    sta L+1
:skip
    clc
    lda TP
    adc #4
    sta TP
    bcc :c
    inc TP+1
:c
    lda (TP)
    cmp #','
    bne :end
    jsr INCTP
    inc PRI
    bra :scan
:end                    ; TP is past the list
    lda L+1
    bne :take
    jmp STMT            ; x is 0 or beyond the list: the next statement
:take
    lda OP
    cmp #TOK_GOSUB
    bne :goto
    lda TP
    sta TMP
    lda TP+1
    sta TMP+1
    jsr PUSHGO
:goto
    lda L
    sta TP
    lda L+1
    sta TP+1
    jmp S_GOTO

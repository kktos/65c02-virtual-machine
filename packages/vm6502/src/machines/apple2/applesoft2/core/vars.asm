; The variable banks: their layout from the program's header, a slot's address.

INITVARS:               ; the banks' addresses from the header's counts (REAL 5 bytes, INT 2, STR 3), all cleared
    ldy #8
    lda (HDR),y         ; REAL slots * 5
    sta TMP
    stz TMP+1
    asl TMP
    rol TMP+1
    asl TMP
    rol TMP+1
    clc
    lda TMP
    adc (HDR),y
    sta TMP
    bcc :a
    inc TMP+1
:a
    clc
    lda TMP
    adc #<BANKS
    sta INTB
    lda TMP+1
    adc #>BANKS
    sta INTB+1
    ldy #9
    lda (HDR),y         ; INT slots * 2
    sta TMP
    stz TMP+1
    asl TMP
    rol TMP+1
    clc
    lda INTB
    adc TMP
    sta STRB
    lda INTB+1
    adc TMP+1
    sta STRB+1
    ldy #10
    lda (HDR),y         ; STR slots * 3
    sta TMP
    stz TMP+1
    asl TMP
    rol TMP+1
    clc
    lda TMP
    adc (HDR),y
    sta TMP
    bcc :b
    inc TMP+1
:b
    clc
    lda TMP
    adc STRB
    sta TMP             ; the banks' end
    lda TMP+1
    adc STRB+1
    sta TMP+1
    lda #<BANKS         ; clear BANKS .. the end
    sta PTR
    lda #>BANKS
    sta PTR+1
:clear
    lda PTR
    cmp TMP
    bne :z
    lda PTR+1
    cmp TMP+1
    beq :done
:z
    lda #0
    sta (PTR)
    inc PTR
    bne :clear
    inc PTR+1
    bra :clear
:done
    lda PTR             ; the heap's floor, the heap empty
    sta STREND
    lda PTR+1
    sta STREND+1
    jmp INITHEAP

VARADR:                 ; A = slot, X = marker ($EE real, $EF integer, $F0 string): PTR = the variable's address
    sta TMP
    stz TMP+1
    cpx #$F0
    beq :str
    cpx #$EE
    beq :real
    asl TMP             ; 2 * slot
    rol TMP+1
    clc
    lda INTB
    adc TMP
    sta PTR
    lda INTB+1
    adc TMP+1
    sta PTR+1
    rts
:str
    lda TMP             ; 3 * slot
    asl TMP
    rol TMP+1
    clc
    adc TMP
    sta TMP
    lda TMP+1
    adc #0
    sta TMP+1
    clc
    lda STRB
    adc TMP
    sta PTR
    lda STRB+1
    adc TMP+1
    sta PTR+1
    rts

:real                   ; 5 * slot
    lda TMP
    asl TMP
    rol TMP+1
    asl TMP
    rol TMP+1
    clc
    adc TMP
    sta TMP
    lda TMP+1
    adc #0
    sta TMP+1
    clc
    lda TMP
    adc #<BANKS
    sta PTR
    lda TMP+1
    adc #>BANKS
    sta PTR+1
    rts

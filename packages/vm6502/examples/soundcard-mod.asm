asm $6000
; A MOD player for the sound card (docs/apple2/SOUNDCARD.md): the 6502 runs the song, the card plays its voices,
; as the Amiga's 68000 and its Paula did. ProTracker's 4-channel MODs (M.K.), 31 samples.
;
; 1. Put the sound card in a slot (the slots' panel), drop a .mod on the emulator: it goes in the card's RAM at 0.
; 2. Drop this file on the emulator (or paste it in the console): it assembles at $6000.
; 3. 6000G in the console, CALL 24576 from BASIC: it starts the song and returns, the song playing on its
;    interrupts. 6003G (CALL 24579) stops it.
;
; How it runs: the Mockingboard's first VIA (on the card) interrupts at the song's tempo (T1, free-running: 50 Hz at
; 125 BPM), through the //e's $3FE vector. Each interrupt is a tick: on the first of a row (every SPEED ticks), the
; row's 4 notes are read from the card's RAM through its DATA port; then the effects; then one command list for
; the 4 voices (PLAY a note, else SET its period, volume, pan), run by GO. The periods go to the card as they are
; (Amiga periods: PLAY / SET's PERIOD): no division here.
;
; The effects: 0 arpeggio, 1 / 2 portamento, 3 tone portamento, 4 vibrato, 5 / 6 those with a volume slide, 8 pan
; (the card's: 0 left, $80 the centre, $FF right), 9 sample offset, A volume slide, B position jump, C volume,
; D pattern break, E1 / E2 fine portamento, E6 pattern loop, E9 retrigger, EA / EB fine volume slide, EC note cut,
; ED note delay, EE pattern delay, F speed / tempo. Not: 7 tremolo, E3 E4 E5 E7 EF. The song loops at its end.
; Its channels on the card's voices 0-3, panned as the Amiga's (left, right, right, left), not fully.
;
; Memory: the code and its tables at $6000-$6FFF, its variables at $7C00-$7E3F (not saved: set by START).
; Under ProDOS too: the interrupts not the player's go on to the handler $3FE had (STOP puts it back).
;
; The card's registers, at $C080 + slot * $10 (X = slot * $10)
:ADDR_LO EQU $C081
:ADDR_MID EQU $C082
:ADDR_HI EQU $C083
:DATA EQU $C084
:CMD_LO EQU $C08A
:CMD_HI EQU $C08B
:GO EQU $C08C
:ID0 EQU $C08E
:ID1 EQU $C08F
; The card's commands
:C_SAMPLE EQU $02
:C_PLAY EQU $03
:C_SET EQU $04
:C_STOP EQU $05
; The //e's IRQ: the ROM saves A in $45, then jumps through $3FE
:IRQVEC EQU $03FE
:SAVEDA EQU $45
;
; The variables
:ORDERS EQU $7C00
:NOTES EQU $7C80
:LIST EQU $7C90
; The samples (1-31): length, finetune, volume, loop start, loop length (lengths in words)
:SLENLO EQU $7CC0
:SLENHI EQU $7CE0
:SFINE EQU $7D00
:SVOL EQU $7D20
:SLSLO EQU $7D40
:SLSHI EQU $7D60
:SLLLO EQU $7D80
:SLLHI EQU $7DA0
; The channels (0-3), from $7DC0 to $7E1B
:CHANNELS EQU $7DC0
:CSMP EQU $7DC0
:CPERLO EQU $7DC4
:CPERHI EQU $7DC8
:COUTLO EQU $7DCC
:COUTHI EQU $7DD0
:CVOL EQU $7DD4
:CPAN EQU $7DD8
:CFINE EQU $7DDC
:CNOTE EQU $7DE0
:CEFF EQU $7DE4
:CPAR EQU $7DE8
:CTRIG EQU $7DEC
:CTGTLO EQU $7DF0
:CTGTHI EQU $7DF4
:CPSPD EQU $7DF8
:CVIBPOS EQU $7DFC
:CVIBSPD EQU $7E00
:CVIBDEP EQU $7E04
:COFFS EQU $7E08
:COFFNOW EQU $7E0C
:CDELAY EQU $7E10
:CDLYLO EQU $7E14
:CDLYHI EQU $7E18
; The song, from $7E20 to $7E3F
:TMP EQU $7E20
:T2 EQU $7E22
:PLO EQU $7E25
:PHI EQU $7E26
:EX EQU $7E27
:ARPM EQU $7E28
:SADR EQU $7E2A
:LATLO EQU $7E2D
:LATHI EQU $7E2E
:SPEED EQU $7E2F
:TICK EQU $7E30
:ROW EQU $7E31
:POS EQU $7E32
:SONGLEN EQU $7E33
:NPAT EQU $7E34
:BREAKF EQU $7E35
:BRKROW EQU $7E36
:JMPPOS EQU $7E37
:LOOPJMP EQU $7E38
:LOOPROW EQU $7E39
:LOOPCNT EQU $7E3A
:PATDLY EQU $7E3B
:INDELAY EQU $7E3C
; INTCXROM as START / STOP found it (bit 7: the //e's internal ROM in $C100-$CFFF); the IRQ handler before ours
:CXSAVE EQU $7E3D
:OLDVEC EQU $7E3E
; The //e's switches: INTCXROM read, off (the slots' ROMs, the VIA at $Cn00), on
:RDCXROM EQU $C015
:SLOTCXROM EQU $C006
:INTCXROM EQU $C007
;
; $6000: START, $6003: STOP
 JMP :START
 JMP :STOP
; The card's slot * $10, 0 until found
:SLOTX .DB 0
;
; Finds the card, loads the song, starts its interrupts. C set: no card.
; The slots' ROMs in meanwhile: called from the console (G), INTCXROM is on (the //e's keyboard loop runs there).
:START JSR :CXOFF
 JSR :FIND
 BCC :ST1
 JSR :CXBACK
 SEC
 RTS
:ST1 SEI
 JSR :LOADMOD
 JSR :RESETSONG
; The IRQ vector ours, the one before kept (not if it is ours already: START again)
 LDA :IRQVEC
 CMP #<:IRQ
 BNE :ST2
 LDA :IRQVEC+1
 CMP #>:IRQ
 BEQ :ST3
:ST2 LDA :IRQVEC
 STA :OLDVEC
 LDA :IRQVEC+1
 STA :OLDVEC+1
:ST3 LDA #<:IRQ
 STA :IRQVEC
 LDA #>:IRQ
 STA :IRQVEC+1
; The VIA: its interrupts off, T1 free-running, its interrupt on
 LDA #$7F
 LDY #$0E
 JSR :VIAW
 LDA #$40
 LDY #$0B
 JSR :VIAW
 LDA #$C0
 LDY #$0E
 JSR :VIAW
; 125 BPM, T1 started (T1C-L, then T1C-H loads it)
 LDA #125
 JSR :SETBPM
 LDA :LATLO
 LDY #$04
 JSR :VIAW
 LDA :LATHI
 LDY #$05
 JSR :VIAW
 JSR :CXBACK
 CLI
 CLC
 RTS
;
; INTCXROM saved, then off; put back as it was
:CXOFF LDA :RDCXROM
 STA :CXSAVE
 STA :SLOTCXROM
 RTS
:CXBACK BIT :CXSAVE
 BPL :CX1
 STA :INTCXROM
:CX1 RTS
;
; Stops the song: the VIA's interrupt off, the 4 voices stopped, the IRQ vector back
:STOP LDX :SLOTX
 BEQ :SP1
 SEI
 JSR :CXOFF
 LDA #$40
 LDY #$0E
 JSR :VIAW
 LDA :OLDVEC
 STA :IRQVEC
 LDA :OLDVEC+1
 STA :IRQVEC+1
 LDA #:C_STOP
 STA :LIST
 LDA #$0F
 STA :LIST+1
 LDA #0
 STA :LIST+2
 STA :LIST+3
 STA :LIST+4
 STA :LIST+5
 JSR :RUNLIST
 JSR :CXBACK
 CLI
:SP1 RTS
;
; A VIA register (Y) written / read: the high byte of their address patched by FIND ($Cn)
:VIAW STA $C400,Y
 RTS
:VIAR LDA $C400,Y
 RTS
;
; The card: from slot 7 down, a VIA at $Cn00 (its T1 counting: two reads differ), then "SC" at $C08E + slot * $10
:FIND LDX #7
:FI1 TXA
 ORA #$C0
 STA :VIAW+2
 STA :VIAR+2
 LDY #$04
 JSR :VIAR
 STA :TMP
 JSR :VIAR
 CMP :TMP
 BEQ :FI2
 STX :TMP
 TXA
 ASL A
 ASL A
 ASL A
 ASL A
 TAX
 LDA :ID0,X
 CMP #$53
 BNE :FI3
 LDA :ID1,X
 CMP #$43
 BNE :FI3
 STX :SLOTX
 CLC
 RTS
:FI3 LDX :TMP
:FI2 DEX
 BNE :FI1
 SEC
 RTS
;
; The MOD in the card's RAM at 0: its samples' headers, its orders; each sample defined (SAMPLE)
:LOADMOD LDX :SLOTX
 LDA #20
 STA :ADDR_LO,X
 LDA #0
 STA :ADDR_MID,X
 STA :ADDR_HI,X
 LDY #1
:LM1 LDA #22
 STA :TMP
:LM2 LDA :DATA,X
 DEC :TMP
 BNE :LM2
 LDA :DATA,X
 STA :SLENHI,Y
 LDA :DATA,X
 STA :SLENLO,Y
 LDA :DATA,X
 AND #$0F
 STA :SFINE,Y
 LDA :DATA,X
 CMP #65
 BCC :LM3
 LDA #64
:LM3 STA :SVOL,Y
 LDA :DATA,X
 STA :SLSHI,Y
 LDA :DATA,X
 STA :SLSLO,Y
 LDA :DATA,X
 STA :SLLHI,Y
 LDA :DATA,X
 STA :SLLLO,Y
 INY
 CPY #32
 BCC :LM1
; At 950: the song's length, its restart (not used), its 128 orders; the patterns: the highest order + 1
 LDA :DATA,X
 STA :SONGLEN
 LDA :DATA,X
 LDY #0
 STY :NPAT
:LM4 LDA :DATA,X
 STA :ORDERS,Y
 CMP :NPAT
 BCC :LM5
 STA :NPAT
:LM5 INY
 BPL :LM4
 INC :NPAT
; The samples after the patterns: 1084 + patterns * 1024
 LDA :NPAT
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 STA :SADR+2
 LDA :NPAT
 ASL A
 ASL A
 CLC
 ADC #$04
 STA :SADR+1
 BCC :LM6
 INC :SADR+2
:LM6 LDA #$3C
 STA :SADR
; Each sample: SAMPLE n, its address, its length, its loop (if longer than a word, inside the sample), format 0
 LDY #1
:LM7 LDA #:C_SAMPLE
 STA :LIST
 TYA
 STA :LIST+1
 LDA :SADR
 STA :LIST+2
 LDA :SADR+1
 STA :LIST+3
 LDA :SADR+2
 STA :LIST+4
 LDA :SLENLO,Y
 ASL A
 STA :LIST+5
 LDA :SLENHI,Y
 ROL A
 STA :LIST+6
 LDA #0
 ROL A
 STA :LIST+7
 LDA #0
 STA :LIST+8
 STA :LIST+9
 STA :LIST+10
 STA :LIST+11
 STA :LIST+12
 STA :LIST+13
 STA :LIST+14
 STA :LIST+15
 LDA :SLLHI,Y
 BNE :LM8
 LDA :SLLLO,Y
 CMP #2
 BCC :LM9
; Loop start + length, at most the length
:LM8 CLC
 LDA :SLSLO,Y
 ADC :SLLLO,Y
 STA :TMP
 LDA :SLSHI,Y
 ADC :SLLHI,Y
 STA :TMP+1
 BCS :LM9
 LDA :SLENLO,Y
 CMP :TMP
 LDA :SLENHI,Y
 SBC :TMP+1
 BCC :LM9
 LDA :SLSLO,Y
 ASL A
 STA :LIST+8
 LDA :SLSHI,Y
 ROL A
 STA :LIST+9
 LDA #0
 ROL A
 STA :LIST+10
 LDA :SLLLO,Y
 ASL A
 STA :LIST+11
 LDA :SLLHI,Y
 ROL A
 STA :LIST+12
 LDA #0
 ROL A
 STA :LIST+13
:LM9 JSR :RUNLIST
; The next one's address
 CLC
 LDA :SADR
 ADC :LIST+5
 STA :SADR
 LDA :SADR+1
 ADC :LIST+6
 STA :SADR+1
 LDA :SADR+2
 ADC :LIST+7
 STA :SADR+2
 INY
 CPY #32
 BCS :LM10
 JMP :LM7
:LM10 RTS
;
; The song from its start: the channels' and the song's variables cleared
:RESETSONG LDX #0
 LDA #0
:RS1 STA :CHANNELS,X
 INX
 CPX #$5C
 BCC :RS1
 STA :TICK
 STA :ROW
 STA :POS
 LDX #6
:RS4 STA :BREAKF+1,X
 DEX
 BPL :RS4
 STA :BREAKF
 LDX #3
:RS2 LDA :PANS,X
 STA :CPAN,X
 DEX
 BPL :RS2
 LDA #6
 STA :SPEED
 LDA #$FF
 STA :JMPPOS
 LDA :SONGLEN
 BNE :RS3
 INC :SONGLEN
:RS3 RTS
:PANS .DB $40,$C0,$C0,$40
;
; The tempo: BPM (A, 32-255) to the VIA's T1 latch (from its next period)
:SETBPM SEC
 SBC #32
 TAY
 LDA :BPMLO,Y
 STA :LATLO
 LDA :BPMHI,Y
 STA :LATHI
 LDA :LATLO
 LDY #$06
 JSR :VIAW
 LDA :LATHI
 LDY #$07
 JMP :VIAW
;
; The interrupt: T1's, a tick; another's, to the handler before. The //e's ROM turned INTCXROM on before calling
; it: off for the VIA, back on for the ROM's return (in its $C4xx)
:IRQ PHX
 PHY
 CLD
 STA :SLOTCXROM
 LDY #$0D
 JSR :VIAR
 AND #$40
 BEQ :IR1
 LDY #$04
 JSR :VIAR
 JSR :PLAYTICK
 STA :INTCXROM
 PLY
 PLX
 LDA :SAVEDA
 RTI
:IR1 STA :INTCXROM
 PLY
 PLX
 JMP (:OLDVEC)
;
; A tick: a row's notes on its first (unless a pattern delay repeats it), else the effects; the voices set
:PLAYTICK LDA :TICK
 BNE :PT1
 LDA :INDELAY
 BNE :PT2
 JSR :NEWROW
 BRA :PT2
:PT1 JSR :TICKFX
:PT2 JSR :SEND
 INC :TICK
 LDA :TICK
 CMP :SPEED
 BCC :PT3
 LDA #0
 STA :TICK
 JSR :NEXTROW
:PT3 RTS
;
; The next row: a pattern delay's repeat, a break / jump / loop, or the next one (the next position after 64)
:NEXTROW LDA :PATDLY
 BEQ :NX1
 DEC :PATDLY
 LDA #1
 STA :INDELAY
 RTS
:NX1 LDA #0
 STA :INDELAY
 LDA :BREAKF
 BEQ :NX3
 LDA #0
 STA :BREAKF
 LDA :BRKROW
 STA :ROW
 LDA #0
 STA :BRKROW
 LDA :LOOPJMP
 BEQ :NX2
 LDA #0
 STA :LOOPJMP
 RTS
:NX2 LDA :JMPPOS
 BMI :NXPOS
 STA :POS
 LDA #$FF
 STA :JMPPOS
 BRA :NXCHK
:NX3 INC :ROW
 LDA :ROW
 CMP #64
 BCC :NX9
 LDA #0
 STA :ROW
:NXPOS INC :POS
; Past the song's end: from its start
:NXCHK LDA :POS
 CMP :SONGLEN
 BCC :NX9
 LDA #0
 STA :POS
:NX9 RTS
;
; A row's notes: 16 bytes at 1084 + pattern * 1024 + row * 16, read through DATA; each channel's
:NEWROW LDY :POS
 LDA :ORDERS,Y
 STA :TMP
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 STA :T2+2
 LDA :ROW
 LSR A
 LSR A
 LSR A
 LSR A
 STA :T2+1
 LDA :TMP
 ASL A
 ASL A
 CLC
 ADC :T2+1
 STA :T2+1
 LDA :ROW
 ASL A
 ASL A
 ASL A
 ASL A
 CLC
 ADC #$3C
 STA :T2
 LDA :T2+1
 ADC #$04
 STA :T2+1
 BCC :NR0
 INC :T2+2
:NR0 LDX :SLOTX
 LDA :T2
 STA :ADDR_LO,X
 LDA :T2+1
 STA :ADDR_MID,X
 LDA :T2+2
 STA :ADDR_HI,X
 LDY #0
:NR1 LDA :DATA,X
 STA :NOTES,Y
 INY
 CPY #16
 BCC :NR1
 LDX #0
:NR2 JSR :CHROW
 INX
 CPX #4
 BCC :NR2
 RTS
;
; A channel's note (X): its sample (its volume, finetune), its period (a note, or a tone portamento's target, or a
; note delayed), its effect at the row's first tick
:CHROW TXA
 ASL A
 ASL A
 TAY
 LDA :NOTES+2,Y
 AND #$0F
 STA :CEFF,X
 LDA :NOTES+3,Y
 STA :CPAR,X
 LDA :NOTES+2,Y
 LSR A
 LSR A
 LSR A
 LSR A
 STA :TMP
 LDA :NOTES,Y
 AND #$F0
 ORA :TMP
 BEQ :CR1
 CMP #32
 BCS :CR1
 STA :CSMP,X
 PHY
 TAY
 LDA :SVOL,Y
 STA :CVOL,X
 LDA :SFINE,Y
 STA :CFINE,X
 PLY
:CR1 LDA :NOTES+1,Y
 STA :PLO
 LDA :NOTES,Y
 AND #$0F
 STA :PHI
 ORA :PLO
 BEQ :CR5
 JSR :FINDNOTE
 STA :CNOTE,X
 TAY
 LDA :CFINE,X
 JSR :GETPER
 LDA :CEFF,X
 CMP #$03
 BEQ :CR3
 CMP #$05
 BEQ :CR3
 CMP #$0E
 BNE :CR2
 LDA :CPAR,X
 AND #$F0
 CMP #$D0
 BNE :CR2
; ED: the note at its tick (ED0: now)
 LDA :PLO
 STA :CDLYLO,X
 LDA :PHI
 STA :CDLYHI,X
 LDA :CPAR,X
 AND #$0F
 STA :CDELAY,X
 BNE :CR5
:CR2 LDA :PLO
 STA :CPERLO,X
 LDA :PHI
 STA :CPERHI,X
 LDA #1
 STA :CTRIG,X
 LDA #0
 STA :COFFNOW,X
 STA :CVIBPOS,X
 BRA :CR5
:CR3 LDA :PLO
 STA :CTGTLO,X
 LDA :PHI
 STA :CTGTHI,X
:CR5 LDA :CPERLO,X
 STA :COUTLO,X
 LDA :CPERHI,X
 STA :COUTHI,X
 LDY :CEFF,X
 LDA :T0HI,Y
 PHA
 LDA :T0LO,Y
 PHA
:NOFX RTS
;
; The effects at a row's first tick (X: the channel)
:F0_3 LDA :CPAR,X
 BEQ :F039
 STA :CPSPD,X
:F039 RTS
:F0_4 LDA :CPAR,X
 AND #$0F
 BEQ :F041
 STA :CVIBDEP,X
:F041 LDA :CPAR,X
 LSR A
 LSR A
 LSR A
 LSR A
 BEQ :F049
 STA :CVIBSPD,X
:F049 RTS
:F0_8 LDA :CPAR,X
 STA :CPAN,X
 RTS
:F0_9 LDA :CPAR,X
 BEQ :F091
 STA :COFFS,X
:F091 LDA :CTRIG,X
 BEQ :F099
 LDA :COFFS,X
 STA :COFFNOW,X
:F099 RTS
:F0_B LDA :CPAR,X
 STA :JMPPOS
 LDA #1
 STA :BREAKF
 RTS
:F0_C LDA :CPAR,X
 CMP #65
 BCC :F0C1
 LDA #64
:F0C1 STA :CVOL,X
 RTS
; D: the next pattern's row, in BCD
:F0_D LDA :CPAR,X
 LSR A
 LSR A
 LSR A
 LSR A
 STA :TMP
 ASL A
 ASL A
 CLC
 ADC :TMP
 ASL A
 STA :TMP
 LDA :CPAR,X
 AND #$0F
 CLC
 ADC :TMP
 CMP #64
 BCC :F0D1
 LDA #0
:F0D1 STA :BRKROW
 LDA #1
 STA :BREAKF
 RTS
:F0_F LDA :CPAR,X
 BEQ :F0F9
 CMP #32
 BCS :F0F1
 STA :SPEED
 RTS
:F0F1 JMP :SETBPM
:F0F9 RTS
; E: by its high nibble, x (its low one) in EX
:F0_E LDA :CPAR,X
 AND #$0F
 STA :EX
 LDA :CPAR,X
 LSR A
 LSR A
 LSR A
 LSR A
 TAY
 LDA :E0HI,Y
 PHA
 LDA :E0LO,Y
 PHA
 RTS
:E0_1 LDA :EX
 JMP :SLIDEUP
:E0_2 LDA :EX
 JMP :SLIDEDN
:E0_6 LDA :EX
 BNE :E061
 LDA :ROW
 STA :LOOPROW
 RTS
:E061 LDA :LOOPCNT
 BNE :E062
 LDA :EX
 STA :LOOPCNT
 BRA :E063
:E062 DEC :LOOPCNT
 BEQ :E069
:E063 LDA :LOOPROW
 STA :BRKROW
 LDA #1
 STA :BREAKF
 STA :LOOPJMP
:E069 RTS
:E0_A LDA :EX
 JMP :VOLUP
:E0_B LDA :EX
 JMP :VOLDN
:E0_C LDA :EX
 BNE :E0C9
 STA :CVOL,X
:E0C9 RTS
:E0_E LDA :EX
 STA :PATDLY
 RTS
;
; The effects at the other ticks: from the channel's period, each its own
:TICKFX LDA :TICK
:TF0 CMP #3
 BCC :TF1
 SBC #3
 BRA :TF0
:TF1 STA :ARPM
 LDX #0
:TF2 LDA :CPERLO,X
 STA :COUTLO,X
 LDA :CPERHI,X
 STA :COUTHI,X
 JSR :TFXCALL
 INX
 CPX #4
 BCC :TF2
 RTS
:TFXCALL LDY :CEFF,X
 LDA :TNHI,Y
 PHA
 LDA :TNLO,Y
 PHA
 RTS
; 0: the note, + x semitones, + y, a tick each
:FN_0 LDA :CPAR,X
 BEQ :FN09
 LDY :ARPM
 BEQ :FN09
 CPY #1
 BNE :FN01
 LSR A
 LSR A
 LSR A
 LSR A
 BRA :FN02
:FN01 AND #$0F
:FN02 CLC
 ADC :CNOTE,X
 CMP #36
 BCC :FN03
 LDA #35
:FN03 TAY
 LDA :CFINE,X
 JSR :GETPER
 LDA :PLO
 STA :COUTLO,X
 LDA :PHI
 STA :COUTHI,X
:FN09 RTS
:FN_1 LDA :CPAR,X
 JMP :SLIDEUP
:FN_2 LDA :CPAR,X
 JMP :SLIDEDN
:FN_5 JSR :PORTA
 JMP :VOLSLIDE
:FN_6 JSR :VIBRATO
 JMP :VOLSLIDE
; E: E9 retrigger (every x ticks), EC cut (at tick x), ED delay (at tick x)
:FN_E LDA :CPAR,X
 AND #$0F
 STA :EX
 LDA :CPAR,X
 LSR A
 LSR A
 LSR A
 LSR A
 CMP #$09
 BEQ :EN9
 CMP #$0C
 BEQ :ENC
 CMP #$0D
 BEQ :ENDL
 RTS
:EN9 LDA :EX
 BEQ :ENR
 LDA :TICK
:EN91 CMP :EX
 BCC :EN92
 SBC :EX
 BRA :EN91
:EN92 CMP #0
 BNE :ENR
:ENTRIG LDA #1
 STA :CTRIG,X
 LDA #0
 STA :COFFNOW,X
 STA :CVIBPOS,X
:ENR RTS
:ENC LDA :EX
 CMP :TICK
 BNE :ENR
 LDA #0
 STA :CVOL,X
 RTS
:ENDL LDA :CDELAY,X
 BEQ :ENR
 CMP :TICK
 BNE :ENR
 LDA #0
 STA :CDELAY,X
 LDA :CDLYLO,X
 STA :CPERLO,X
 STA :COUTLO,X
 LDA :CDLYHI,X
 STA :CPERHI,X
 STA :COUTHI,X
 BRA :ENTRIG
;
; The period down (A: by how much), at most 113 (B-3)
:SLIDEUP STA :TMP
 SEC
 LDA :CPERLO,X
 SBC :TMP
 STA :CPERLO,X
 LDA :CPERHI,X
 SBC #0
 STA :CPERHI,X
 BMI :SU1
 BNE :SETOUT
 LDA :CPERLO,X
 CMP #113
 BCS :SETOUT
:SU1 LDA #113
 STA :CPERLO,X
 LDA #0
 STA :CPERHI,X
 BRA :SETOUT
; The period up (A: by how much), at most 856 (C-1)
:SLIDEDN CLC
 ADC :CPERLO,X
 STA :CPERLO,X
 LDA :CPERHI,X
 ADC #0
 STA :CPERHI,X
 CMP #$03
 BCC :SETOUT
 BNE :SD1
 LDA :CPERLO,X
 CMP #$59
 BCC :SETOUT
:SD1 LDA #$58
 STA :CPERLO,X
 LDA #$03
 STA :CPERHI,X
; The period played: the channel's
:SETOUT LDA :CPERLO,X
 STA :COUTLO,X
 LDA :CPERHI,X
 STA :COUTHI,X
 RTS
;
; 3: the period toward the target, by the portamento's speed, not past it
:PORTA LDA :CTGTLO,X
 ORA :CTGTHI,X
 BEQ :PO9
 LDA :CPSPD,X
 STA :TMP
 LDA :CPERLO,X
 CMP :CTGTLO,X
 LDA :CPERHI,X
 SBC :CTGTHI,X
 BCC :PO1
 SEC
 LDA :CPERLO,X
 SBC :TMP
 STA :CPERLO,X
 LDA :CPERHI,X
 SBC #0
 STA :CPERHI,X
 BCC :PO2
 LDA :CPERLO,X
 CMP :CTGTLO,X
 LDA :CPERHI,X
 SBC :CTGTHI,X
 BCS :SETOUT
 BRA :PO2
:PO1 CLC
 LDA :CPERLO,X
 ADC :TMP
 STA :CPERLO,X
 LDA :CPERHI,X
 ADC #0
 STA :CPERHI,X
 LDA :CTGTLO,X
 CMP :CPERLO,X
 LDA :CTGTHI,X
 SBC :CPERHI,X
 BCS :SETOUT
:PO2 LDA :CTGTLO,X
 STA :CPERLO,X
 LDA :CTGTHI,X
 STA :CPERHI,X
 BRA :SETOUT
:PO9 RTS
;
; 4: the period played, the channel's + sine * depth / 128 (- on the sine's second half); the sine moved on
:VIBRATO LDA :CVIBPOS,X
 AND #$1F
 TAY
 LDA :SINE,Y
 STA :TMP
 LDA #0
 STA :T2
 STA :T2+1
 LDY :CVIBDEP,X
 BEQ :VB3
:VB1 CLC
 LDA :T2
 ADC :TMP
 STA :T2
 BCC :VB2
 INC :T2+1
:VB2 DEY
 BNE :VB1
:VB3 ASL :T2
 ROL :T2+1
 LDA :T2+1
 STA :TMP
 LDA :CVIBPOS,X
 AND #$20
 BNE :VB4
 CLC
 LDA :CPERLO,X
 ADC :TMP
 STA :COUTLO,X
 LDA :CPERHI,X
 ADC #0
 STA :COUTHI,X
 BRA :VB5
:VB4 SEC
 LDA :CPERLO,X
 SBC :TMP
 STA :COUTLO,X
 LDA :CPERHI,X
 SBC #0
 STA :COUTHI,X
:VB5 LDA :CVIBPOS,X
 CLC
 ADC :CVIBSPD,X
 AND #$3F
 STA :CVIBPOS,X
 RTS
;
; A: the volume up by the parameter's high nibble, else down by its low one
:VOLSLIDE LDA :CPAR,X
 LSR A
 LSR A
 LSR A
 LSR A
 BNE :VOLUP
 LDA :CPAR,X
 AND #$0F
; The volume down (A: by how much), at least 0
:VOLDN STA :TMP
 LDA :CVOL,X
 SEC
 SBC :TMP
 BCS :VD1
 LDA #0
:VD1 STA :CVOL,X
 RTS
; The volume up (A: by how much), at most 64
:VOLUP CLC
 ADC :CVOL,X
 CMP #65
 BCC :VD1
 LDA #64
 BRA :VD1
;
; The note (A, 0-35) of a period (PLO, PHI): the first not above it, finetune 0's
:FINDNOTE LDY #0
:FD1 LDA :PLO
 CMP :PERLO,Y
 LDA :PHI
 SBC :PERHI,Y
 BCS :FD2
 INY
 CPY #35
 BCC :FD1
:FD2 TYA
 RTS
;
; The period (PLO, PHI) of a finetune (A) and a note (Y); X kept
:GETPER PHX
 TAX
 CLC
 LDA :FT36LO,X
 ADC #<:PERLO
 STA :GP1+1
 LDA :FT36HI,X
 ADC #>:PERLO
 STA :GP1+2
 CLC
 LDA :FT36LO,X
 ADC #<:PERHI
 STA :GP2+1
 LDA :FT36HI,X
 ADC #>:PERHI
 STA :GP2+2
:GP1 LDA $FFFF,Y
 STA :PLO
:GP2 LDA $FFFF,Y
 STA :PHI
 PLX
 RTS
;
; The voices: a channel with a sample and a period, PLAY if it starts a note (from its offset), else SET
:SEND LDY #0
 LDX #0
:SE1 LDA :CSMP,X
 BEQ :SE5
 LDA :COUTLO,X
 ORA :COUTHI,X
 BEQ :SE5
 LDA :CTRIG,X
 BEQ :SE3
 LDA #:C_PLAY
 STA :LIST,Y
 INY
 TXA
 STA :LIST,Y
 INY
 LDA :CSMP,X
 STA :LIST,Y
 INY
 JSR :SECOMMON
 LDA #1
 STA :LIST,Y
 INY
 LDA #0
 STA :LIST,Y
 INY
 LDA :COFFNOW,X
 STA :LIST,Y
 INY
 LDA #0
 STA :LIST,Y
 INY
 STA :CTRIG,X
 BRA :SE5
:SE3 LDA #:C_SET
 STA :LIST,Y
 INY
 TXA
 STA :LIST,Y
 INY
 LDA #$0F
 STA :LIST,Y
 INY
 JSR :SECOMMON
:SE5 INX
 CPX #4
 BCC :SE1
 LDA #0
 STA :LIST,Y
 CPY #0
 BEQ :SE6
 JSR :RUNLIST
:SE6 RTS
; The period, volume, pan
:SECOMMON LDA :COUTLO,X
 STA :LIST,Y
 INY
 LDA :COUTHI,X
 STA :LIST,Y
 INY
 LDA :CVOL,X
 STA :LIST,Y
 INY
 LDA :CPAN,X
 STA :LIST,Y
 INY
 RTS
;
; The list at LIST run by the card (X lost)
:RUNLIST LDX :SLOTX
 LDA #<:LIST
 STA :CMD_LO,X
 LDA #>:LIST
 STA :CMD_HI,X
 STA :GO,X
 RTS
;
; The effects' routines, minus 1 (pushed, then RTS): at a row's first tick, at the others, E's at the first
:T0LO .DB <(:NOFX-1),<(:NOFX-1),<(:NOFX-1),<(:F0_3-1),<(:F0_4-1),<(:NOFX-1),<(:NOFX-1),<(:NOFX-1)
 .DB <(:F0_8-1),<(:F0_9-1),<(:NOFX-1),<(:F0_B-1),<(:F0_C-1),<(:F0_D-1),<(:F0_E-1),<(:F0_F-1)
:T0HI .DB >(:NOFX-1),>(:NOFX-1),>(:NOFX-1),>(:F0_3-1),>(:F0_4-1),>(:NOFX-1),>(:NOFX-1),>(:NOFX-1)
 .DB >(:F0_8-1),>(:F0_9-1),>(:NOFX-1),>(:F0_B-1),>(:F0_C-1),>(:F0_D-1),>(:F0_E-1),>(:F0_F-1)
:TNLO .DB <(:FN_0-1),<(:FN_1-1),<(:FN_2-1),<(:PORTA-1),<(:VIBRATO-1),<(:FN_5-1),<(:FN_6-1),<(:NOFX-1)
 .DB <(:NOFX-1),<(:NOFX-1),<(:VOLSLIDE-1),<(:NOFX-1),<(:NOFX-1),<(:NOFX-1),<(:FN_E-1),<(:NOFX-1)
:TNHI .DB >(:FN_0-1),>(:FN_1-1),>(:FN_2-1),>(:PORTA-1),>(:VIBRATO-1),>(:FN_5-1),>(:FN_6-1),>(:NOFX-1)
 .DB >(:NOFX-1),>(:NOFX-1),>(:VOLSLIDE-1),>(:NOFX-1),>(:NOFX-1),>(:NOFX-1),>(:FN_E-1),>(:NOFX-1)
:E0LO .DB <(:NOFX-1),<(:E0_1-1),<(:E0_2-1),<(:NOFX-1),<(:NOFX-1),<(:NOFX-1),<(:E0_6-1),<(:NOFX-1)
 .DB <(:NOFX-1),<(:NOFX-1),<(:E0_A-1),<(:E0_B-1),<(:E0_C-1),<(:NOFX-1),<(:E0_E-1),<(:NOFX-1)
:E0HI .DB >(:NOFX-1),>(:E0_1-1),>(:E0_2-1),>(:NOFX-1),>(:NOFX-1),>(:NOFX-1),>(:E0_6-1),>(:NOFX-1)
 .DB >(:NOFX-1),>(:NOFX-1),>(:E0_A-1),>(:E0_B-1),>(:E0_C-1),>(:NOFX-1),>(:E0_E-1),>(:NOFX-1)
;
; The periods: 16 finetunes (0-7, then -8 to -1) of 36 notes (C-1 to B-3), low bytes then high bytes
:PERLO .DB $58,$28,$FA,$D0,$A6,$80,$5C,$3A,$1A,$FC,$E0,$C5,$AC,$94,$7D,$68,$53,$40
.DB $2E,$1D,$0D,$FE,$F0,$E2,$D6,$CA,$BE,$B4,$AA,$A0,$97,$8F,$87,$7F,$78,$71
.DB $52,$22,$F5,$CB,$A1,$7B,$58,$36,$16,$F8,$DD,$C2,$A9,$91,$7A,$65,$51,$3E
.DB $2C,$1B,$0B,$FC,$EE,$E0,$D4,$C9,$BD,$B3,$A9,$9F,$96,$8E,$86,$7E,$77,$70
.DB $4C,$1C,$EF,$C6,$9C,$77,$53,$32,$12,$F5,$D9,$BF,$A6,$8E,$78,$63,$4E,$3B
.DB $2A,$19,$09,$FA,$ED,$DF,$D3,$C7,$BB,$B1,$A8,$9E,$95,$8D,$85,$7D,$76,$6F
.DB $46,$17,$EA,$C1,$97,$72,$4F,$2E,$0E,$F1,$D6,$BB,$A3,$8B,$75,$60,$4C,$39
.DB $28,$17,$07,$F9,$EB,$DD,$D1,$C6,$BA,$B0,$A6,$9D,$94,$8C,$84,$7C,$75,$6F
.DB $40,$11,$E4,$BC,$93,$6E,$4B,$2A,$0B,$EE,$D2,$B8,$A0,$88,$72,$5E,$49,$37
.DB $25,$15,$05,$F7,$E9,$DC,$D0,$C4,$B9,$AF,$A5,$9B,$93,$8B,$83,$7B,$75,$6E
.DB $3A,$0B,$DF,$B6,$8E,$69,$47,$26,$07,$EA,$CF,$B5,$9D,$86,$6F,$5B,$47,$35
.DB $23,$13,$03,$F5,$E7,$DA,$CE,$C3,$B7,$AE,$A4,$9A,$92,$8A,$82,$7A,$74,$6D
.DB $34,$06,$DA,$B1,$89,$65,$42,$22,$03,$E6,$CC,$B2,$9A,$83,$6D,$59,$45,$32
.DB $21,$11,$02,$F3,$E6,$D8,$CD,$C1,$B6,$AC,$A3,$99,$91,$89,$81,$7A,$73,$6C
.DB $2E,$00,$D4,$AD,$85,$60,$3E,$1E,$FF,$E3,$C8,$AF,$97,$80,$6A,$56,$42,$30
.DB $1F,$0F,$00,$F1,$E4,$D7,$CB,$C0,$B5,$AB,$A2,$98,$90,$88,$80,$79,$72,$6B
.DB $8B,$58,$27,$FB,$CE,$A6,$80,$5C,$3A,$1A,$FD,$E0,$C5,$AC,$94,$7D,$67,$53
.DB $40,$2E,$1D,$0D,$FE,$EF,$E3,$D6,$C9,$BF,$B4,$AA,$A0,$98,$8F,$87,$7F,$78
.DB $84,$52,$22,$F5,$C9,$A1,$7B,$58,$36,$16,$F9,$DC,$C2,$A9,$91,$7B,$65,$51
.DB $3E,$2C,$1B,$0B,$FC,$EE,$E1,$D4,$C8,$BD,$B3,$A8,$9F,$96,$8E,$86,$7E,$77
.DB $7E,$4C,$1C,$F0,$C4,$9C,$77,$53,$32,$12,$F5,$D9,$BF,$A6,$8E,$78,$62,$4E
.DB $3B,$2A,$19,$09,$FB,$EC,$DF,$D3,$C6,$BC,$B2,$A7,$9E,$95,$8D,$85,$7D,$76
.DB $77,$46,$16,$EA,$BF,$98,$72,$4F,$2E,$0F,$F2,$D6,$BC,$A3,$8B,$75,$5F,$4C
.DB $39,$27,$17,$07,$F9,$EA,$DE,$D1,$C5,$BB,$B0,$A6,$9D,$94,$8C,$84,$7C,$75
.DB $71,$40,$10,$E5,$BA,$93,$6E,$4B,$2A,$0B,$EE,$D2,$B9,$A0,$88,$73,$5D,$49
.DB $37,$25,$15,$05,$F7,$E9,$DC,$D0,$C4,$B9,$AF,$A5,$9B,$93,$8B,$83,$7C,$74
.DB $6B,$3A,$0B,$E0,$B5,$8E,$69,$46,$26,$07,$EB,$CF,$B5,$9D,$85,$70,$5A,$47
.DB $35,$23,$13,$04,$F5,$E7,$DB,$CE,$C2,$B8,$AE,$A4,$9A,$92,$8A,$82,$7B,$73
.DB $64,$34,$05,$DA,$B0,$89,$65,$42,$22,$03,$E7,$CC,$B2,$9A,$83,$6D,$58,$45
.DB $32,$21,$11,$02,$F3,$E5,$D9,$CD,$C1,$B7,$AC,$A2,$99,$91,$89,$81,$7A,$73
.DB $5E,$2E,$00,$D5,$AB,$85,$60,$3E,$1E,$00,$E3,$C8,$AF,$97,$80,$6B,$55,$42
.DB $30,$1F,$0F,$00,$F2,$E4,$D8,$CB,$BF,$B5,$AB,$A1,$98,$90,$88,$80,$79,$72
:PERHI .DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
.DB $03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01
.DB $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; A finetune's first note in the period tables: finetune * 36
:FT36LO .DB $00,$24,$48,$6C,$90,$B4,$D8,$FC,$20,$44,$68,$8C,$B0,$D4,$F8,$1C
:FT36HI .DB $00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01,$02
; The VIA's T1 latch a tempo (BPM 32-255): the //e's clock / (BPM * 2 / 5) - 2, at most $FFFF
:BPMLO .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$86,$22,$0F,$45,$C0,$7C,$74,$A3,$07
.DB $9C,$60,$4E,$66,$A4,$06,$8B,$30,$F3,$D4,$D0,$E7,$16,$5D,$BB,$2D
.DB $B5,$4F,$FD,$BC,$8C,$6C,$5C,$5B,$67,$82,$AA,$DE,$1F,$6B,$C2,$24
.DB $90,$06,$86,$0F,$A2,$3C,$DF,$8A,$3D,$F7,$B9,$81,$51,$26,$03,$E5
.DB $CD,$BB,$AF,$A8,$A6,$AA,$B2,$BF,$D1,$E7,$02,$21,$44,$6C,$97,$C6
.DB $F9,$2F,$69,$A6,$E7,$2B,$72,$BD,$0A,$5A,$AE,$04,$5C,$B8,$16,$76
.DB $D9,$3F,$A7,$11,$7D,$EC,$5D,$D0,$45,$BC,$35,$B0,$2D,$AC,$2C,$AF
.DB $33,$B9,$40,$C9,$54,$E0,$6E,$FD,$8E,$21,$B4,$49,$E0,$78,$11,$AB
.DB $47,$E4,$82,$22,$C2,$64,$07,$AB,$50,$F6,$9D,$45,$EF,$99,$44,$F0
.DB $9E,$4C,$FB,$AB,$5B,$0D,$C0,$73,$27,$DC,$92,$49,$00,$B8,$71,$2B
.DB $E6,$A1,$5D,$19,$D6,$94,$53,$12,$D2,$93,$54,$16,$D8,$9B,$5F,$23
.DB $E7,$AD,$73,$39,$00,$C8,$90,$58,$21,$EB,$B5,$7F,$4A,$16,$E2,$AE
.DB $7B,$49,$17,$E5,$B4,$83,$52,$22,$F3,$C3,$95,$66,$38,$0B,$DD,$B1
.DB $84,$58,$2C,$01,$D6,$AB,$81,$57,$2D,$04,$DB,$B2,$8A,$62,$3A,$13
:BPMHI .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F9,$F3,$ED,$E7,$E2,$DD,$D8,$D4
.DB $CF,$CB,$C7,$C3,$BF,$BC,$B8,$B5,$B1,$AE,$AB,$A8,$A6,$A3,$A0,$9E
.DB $9B,$99,$96,$94,$92,$90,$8E,$8C,$8A,$88,$86,$84,$83,$81,$7F,$7E
.DB $7C,$7B,$79,$78,$76,$75,$73,$72,$71,$6F,$6E,$6D,$6C,$6B,$6A,$68
.DB $67,$66,$65,$64,$63,$62,$61,$60,$5F,$5E,$5E,$5D,$5C,$5B,$5A,$59
.DB $58,$58,$57,$56,$55,$55,$54,$53,$53,$52,$51,$51,$50,$4F,$4F,$4E
.DB $4D,$4D,$4C,$4C,$4B,$4A,$4A,$49,$49,$48,$48,$47,$47,$46,$46,$45
.DB $45,$44,$44,$43,$43,$42,$42,$41,$41,$41,$40,$40,$3F,$3F,$3F,$3E
.DB $3E,$3D,$3D,$3D,$3C,$3C,$3C,$3B,$3B,$3A,$3A,$3A,$39,$39,$39,$38
.DB $38,$38,$37,$37,$37,$37,$36,$36,$36,$35,$35,$35,$35,$34,$34,$34
.DB $33,$33,$33,$33,$32,$32,$32,$32,$31,$31,$31,$31,$30,$30,$30,$30
.DB $2F,$2F,$2F,$2F,$2F,$2E,$2E,$2E,$2E,$2D,$2D,$2D,$2D,$2D,$2C,$2C
.DB $2C,$2C,$2C,$2B,$2B,$2B,$2B,$2B,$2A,$2A,$2A,$2A,$2A,$2A,$29,$29
.DB $29,$29,$29,$29,$28,$28,$28,$28,$28,$28,$27,$27,$27,$27,$27,$27
; The vibrato's sine, ProTracker's: half a period (the other half negated)
:SINE .DB $00,$18,$31,$4A,$61,$78,$8D,$A1,$B4,$C5,$D4,$E0,$EB,$F4,$FA,$FD
.DB $FF,$FD,$FA,$F4,$EB,$E0,$D4,$C5,$B4,$A1,$8D,$78,$61,$4A,$31,$18
.

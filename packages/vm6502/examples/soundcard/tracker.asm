asm $2000
; TRACKER: the MOD player's viewer (docs/apple2/TRACKER.md) on the video card's 320x200x8, in the //e's aux
; memory: the song's patterns scrolling as they play, each channel's sample (its name, its shape) and level.
; MODPLAYER (examples/soundcard/modplayer.asm) plays; the tracker follows it through its STATUS.
;
; Making it: at the BASIC prompt, drop this file on the emulator (or paste it in the console): it assembles at
; $2000; then BSAVE TRACKER,A$2000,L<length> (the length the assembler reports).
; Installing it: BRUN TRACKER (after BRUN MODPLAYER): its installer copies it to aux $4000. Running it: the
; library's XCALL $4000 (examples/soundcard/play.mod.bas): a song playing, its view; none loaded, the browser
; first. The installer uses the bridge registered by MODPLAYER. ESC returns to BASIC. Error $F9 means
; no video card, and $F7 means MODPLAYER is missing.
;
; Its keys: ESC back; space PAUSE / RESUME; return STEP (paused, the next row played); 1-4 a channel muted or not;
; the arrows the previous / next position; L the browser.
;
; The browser: a directory's entries (the library's CATALOG), fullscreen: the current directory at first, then the
; last one shown. The arrows up / down an entry, return opens it (a directory listed, a file LOADed and STARTed),
; ← (or delete) the parent directory, ESC back (to the song playing, or to BASIC).
;
; The screen (Pixelon's 5x7 glyphs in the card's font 7, 6 dots a character): the title and the song's state;
; each channel's sample (its number, its name), its shape (64x16), its level; the pattern, 19 rows, the row playing
; in the middle's bar. The VRAM: rows 200-455 a ring of 32 rows of the pattern (8 dots each, a row of the song
; drawn once, as it comes in at the bottom), 456-567 the samples' shapes. Each frame (the VBL), one list: the
; window COPYed from the ring (TRANSPARENT: the bar behind), the row playing in the bar, the pattern moving a row at a
; time as the song does (a row is played or it isn't); the channels' shapes, headers, levels; the state.
;
; The video card's registers, at $C080 + slot * $10 (X = slot * $10)
:V_MODE EQU $C080
:V_ADDRL EQU $C081
:V_ADDRM EQU $C082
:V_ADDRH EQU $C083
:V_STEPL EQU $C084
:V_STEPH EQU $C085
:V_DATA EQU $C086
:V_VBL EQU $C087
:V_PALI EQU $C088
:V_PALD EQU $C089
:V_CMDL EQU $C08A
:V_CMDH EQU $C08B
:V_GO EQU $C08C
; The sound card's: its RAM's address, its data
:S_ADDRL EQU $C081
:S_ADDRM EQU $C082
:S_ADDRH EQU $C083
:S_DATA EQU $C084
; The library: DISPATCH (in both banks); its commands
:INTTABLE EQU $BF80
:ROMBRIDGE EQU $9800
:A2BRIDGE EQU $9000
:K_LOAD EQU $01
:K_START EQU $02
:K_PAUSE EQU $04
:K_RESUME EQU $05
:K_SETPOS EQU $06
:K_MUTE EQU $07
:K_STATUS EQU $08
:K_STEP EQU $0A
:K_CATALOG EQU $0B
; Errors
:E_NOPLAYER EQU $F7
:E_NOVIDEO EQU $F9
:E_NOLOAD EQU $FC
; The //e: the keyboard, its strobe; INTCXROM read, off, on; RAMWRT main, aux
:KBD EQU $C000
:KBDSTRB EQU $C010
:RDCXROM EQU $C015
:SLOTCXROM EQU $C006
:INTCXROM EQU $C007
:RAMWRM EQU $C004
:RAMWRA EQU $C005
; The font: the card's font 7 (VRAM row 755), its glyph $A0 (an ASCII space, TEXT's) on: $3AFC0 + $A0 * 8
:FONT EQU 7
:GLYPHA0 EQU $3B4C0
; The colours: palette entries 32-45 (the //e's text keeps the first 16's)
:C_BG EQU 32
:C_BAR EQU 33
:C_NOTE EQU 34
:C_SOFT EQU 35
:C_ROW EQU 36
:C_ROW4 EQU 37
:C_HEAD EQU 38
:C_WAVE EQU 39
:C_VU EQU 40
:C_VUBG EQU 41
:C_TITLE EQU 42
:C_MUTED EQU 43
:C_LINE EQU 44
:C_LABEL EQU 45
; Zero page (BASIC's free bytes; the main memory's, ALTZP off): a pointer; the installer's source, destination,
; length
:OUT EQU $06
:SRC EQU $06
:DST EQU $08
:LEN EQU $EB
;
; The variables, aux $7000-$75FF. STATUS's buffer: its count, then its 40 bytes
:SB EQU $7000
:POS EQU $7001
:ROW EQU $7002
:TICK EQU $7003
:SPEED EQU $7004
:BPM EQU $7005
:PATTERN EQU $7006
:SONGLEN EQU $7007
:NPAT EQU $7008
:ROWSEQ EQU $7009
:SFLAGS EQU $700A
:MUTED EQU $700B
:SSLOT EQU $700C
:CSMP EQU $700D
:CVOL EQU $7011
:CHITS EQU $7025
; A command's parameter: its count, then it
:P1 EQU $7030
; The cards' slots * $10; the line in the middle (a counter: its slot in the ring its low 5 bits); the row in the
; middle (its position, its row) and ROWSEQ then; the window's top in the ring
:VX EQU $7040
:SX EQU $7041
:CURL EQU $7042
:LASTSEQ EQU $7043
:LPOS EQU $7044
:LROW EQU $7045
:RINGY EQU $7047
; Temporaries: a 24-bit value; a row (y); a VRAM address; a count; a top; a sample; an index; the sample RAM's
; address and step; a line's offset, position, row, slot
:T0 EQU $7048
:YLO EQU $704B
:YHI EQU $704C
:VA EQU $704D
:CNT EQU $7050
:TOP EQU $7051
:N EQU $7052
:I EQU $7053
:PA EQU $7054
:STEPL EQU $7057
:STEPH EQU $7058
:K EQU $7059
:RP EQU $705A
:RR EQU $705B
:RS EQU $705C
:TMP EQU $705D
:PLO EQU $705E
:PHI EQU $705F
; Each channel's level, its HITS last seen
:LVL EQU $7060
:LHITS EQU $7064
:CXSAVE EQU $7068
; The samples' start in the card's RAM, running
:SA EQU $7069
; The song's orders; its samples' lengths (words); their shapes' x, y in the VRAM; their names' addresses
:ORDERS EQU $7100
:SLENLO EQU $7180
:SLENHI EQU $71A0
:TXLO EQU $71C0
:TXHI EQU $71E0
:TYLO EQU $7200
:TYHI EQU $7220
:NPLO EQU $7240
:NPHI EQU $7260
; The title (20); a row's 16 bytes; a line's text (38); the channels' headers (4 x 10)
:TITLE EQU $7280
:NOTES EQU $72A0
:LBUF EQU $72B0
:HB EQU $72E0
; The samples' names, 22 bytes each (0-31)
:NAMES EQU $7300
; The browser's: the directory's list (CATALOG's: its full pathname, 65; the count; the entries, 20 bytes each),
; 128 entries at most; the rows' texts (16 of 32)
:LIST EQU $5800
:LCOUNT EQU $5841
:LENT EQU $5842
:MAXENT EQU 128
:RTXT EQU $6300
; The directory shown (its full pathname: its length, then it); the entry selected, the first shown, their count;
; a command's parameters (their count, a pathname, CATALOG's list and most); the path's line (up to a 0)
:BPATH EQU $7600
:BSEL EQU $7641
:BTOP EQU $7642
:BCNT EQU $7643
:BP EQU $7650
:BPTXT EQU $76A0
;
; ---- The installer, at $2000 (BRUN): the tracker to aux $4000 ----
; The live ProDOS handler identifies the bridge in both banks.
:INSTALL LDX #0
:IRQSCAN LDA :INTTABLE,X
 CMP #3
 BNE :IRQNEXT
 LDA :INTTABLE+1,X
 CMP #>:ROMBRIDGE
 BEQ :ROMPLAYER
 CMP #>:A2BRIDGE
 BNE :IRQNEXT
:ROMPLAYER STA :BRIDGEPAGE
 STA :SRC+1
 STZ :SRC
 LDY #$12
 LDA (:SRC),Y
 CMP #$4D
 BNE :IRQNEXT
 INY
 LDA (:SRC),Y
 CMP #$50
 BEQ :COPY
:IRQNEXT INX
 INX
 CPX #8
 BCC :IRQSCAN
 STZ :BRIDGEPAGE
:COPY LDA #<:IMG
 STA :SRC
 LDA #>:IMG
 STA :SRC+1
 LDA #<$4000
 STA :DST
 LDA #>$4000
 STA :DST+1
 LDA #<(:IMGEND-:IMG)
 STA :LEN
 LDA #>(:IMGEND-:IMG)
 STA :LEN+1
 STA :RAMWRA
:IC1 LDA :LEN
 ORA :LEN+1
 BEQ :IC9
 LDA (:SRC)
 STA (:DST)
 INC :SRC
 BNE :IC2
 INC :SRC+1
:IC2 INC :DST
 BNE :IC3
 INC :DST+1
:IC3 LDA :LEN
 BNE :IC4
 DEC :LEN+1
:IC4 DEC :LEN
 BRA :IC1
:IC9 LDA :BRIDGEPAGE
 STA :DISPATCH+2
 STA :RAMWRM
 RTS
:BRIDGEPAGE .DB 0
;
; ---- The tracker, at aux $4000 (XCALL): A 0 and C clear back, or A the error and C set ----
:IMG
 .PHASE $4000
:MAIN JSR :FINDVC
 BCC :MA1
 LDA #:E_NOVIDEO
 SEC
 RTS
; No song loaded: the browser first (the current directory)
:MA1 LDA :DISPATCH+2
 BNE :HAVEPLAYER
 LDA #:E_NOPLAYER
 SEC
 RTS
:HAVEPLAYER JSR :SCREEN
 STZ :BPATH
 JSR :GETSTAT
 LDA :SFLAGS
 LSR A
 BCS :MA2
 JSR :BROWSE
; Still none (ESC): back
:MA2 JSR :GETSTAT
 LDA :SFLAGS
 LSR A
 BCS :MA6
 JMP :QUIT
:MA6 LDA :SSLOT
 STA :SX
 JSR :READSONG
 JSR :TABLES
 LDA #<:SLIST
 LDY #>:SLIST
 JSR :VRUN
 JSR :SHAPES
; The rows: those around the one playing drawn; the levels from 0
 STZ :CURL
 JSR :SETCUR
 JSR :REDRAW
 LDX #3
:MA3 STZ :LVL,X
 LDA :CHITS,X
 STA :LHITS,X
 DEX
 BPL :MA3
; A frame: the VBL waited for, the state read, the rows come drawn, the list run; a key
:LOOP JSR :WAITVBL
 JSR :GETSTAT
 JSR :ROWS
 JSR :FRAME
 LDA #<:FLIST
 LDY #>:FLIST
 JSR :VRUN
 LDA :KBD
 BPL :LOOP
 STA :KBDSTRB
 AND #$7F
 CMP #$1B
 BEQ :QUIT
 CMP #$4C
 BEQ :MA4
 CMP #$6C
 BNE :MA5
; L: the browser, then the song (another, or the same)
:MA4 JSR :BROWSE
 JMP :MA2
:MA5 JSR :KEY
 BRA :LOOP
; Back: the //e's modes, the port's step 1
:QUIT LDX :VX
 STZ :V_MODE,X
 LDA #1
 STA :V_STEPL,X
 STZ :V_STEPH,X
 LDA #0
 CLC
 RTS
;
; Tail jump keeps the inline arguments adjacent to the caller's JSR.
:DISPATCH JMP :ROMBRIDGE
;
; A key (A, its ASCII): space PAUSE / RESUME, return STEP, 1-4 MUTE, the arrows SETPOS
:KEY CMP #$0D
 BNE :KY0
 JSR :DISPATCH
 .DB :K_STEP
 .DW :P0
 RTS
:KY0 CMP #$20
 BNE :KY2
 LDA :SFLAGS
 AND #$40
 BNE :KY1
 JSR :DISPATCH
 .DB :K_PAUSE
 .DW :P0
 RTS
:KY1 JSR :DISPATCH
 .DB :K_RESUME
 .DW :P0
 RTS
:KY2 CMP #$31
 BCC :KY4
 CMP #$35
 BCS :KY4
 SBC #$30
 TAX
 LDA :MUTED
 EOR :BITS,X
 STA :P1+1
 LDA #1
 STA :P1
 JSR :DISPATCH
 .DB :K_MUTE
 .DW :P1
 RTS
:KY4 CMP #$08
 BNE :KY6
 LDA :POS
 BEQ :KY9
 DEC A
 BRA :KY7
:KY6 CMP #$15
 BNE :KY9
 LDA :POS
 INC A
 CMP :SONGLEN
 BCC :KY7
 LDA #0
:KY7 STA :P1+1
 LDA #1
 STA :P1
 JSR :DISPATCH
 .DB :K_SETPOS
 .DW :P1
:KY9 RTS
:P0 .DB 0
:BITS .DB 1,2,4,8
;
; STATUS, to SB (its count, 40)
:GETSTAT LDA #40
 STA :SB
 JSR :DISPATCH
 .DB :K_STATUS
 .DW :SB
 RTS
;
; The video card: from slot 7 down, its ROM's "VC" at $CnF0 and its class ($A1) at $Cn0C; VX its slot * $10, C
; clear. INTCXROM off for the scan, back as it was
:FINDVC LDA :RDCXROM
 STA :CXSAVE
 STA :SLOTCXROM
 LDX #7
:FV1 TXA
 ORA #$C0
 STA :OUT+1
 STZ :OUT
 LDY #$F0
 LDA (:OUT),Y
 CMP #$56
 BNE :FV2
 INY
 LDA (:OUT),Y
 CMP #$43
 BNE :FV2
 LDY #$0C
 LDA (:OUT),Y
 CMP #$A1
 BEQ :FV3
:FV2 DEX
 BNE :FV1
 JSR :CXBACK
 SEC
 RTS
:FV3 TXA
 ASL A
 ASL A
 ASL A
 ASL A
 STA :VX
 JSR :CXBACK
 CLC
 RTS
:CXBACK BIT :CXSAVE
 BPL :CB1
 STA :INTCXROM
:CB1 RTS
;
; The song's header from the card's RAM, from 0: its title (20), its 31 samples (a name, 22; the length in words,
; high byte first; 6 more), its length, its restart, its 128 orders. The card's ADDR moves on by itself (the
; player's ticks put it back)
:READSONG LDX :SX
 STZ :S_ADDRL,X
 STZ :S_ADDRM,X
 STZ :S_ADDRH,X
 LDY #0
:RS1 LDA :S_DATA,X
 JSR :PRINTABLE
 STA :TITLE,Y
 INY
 CPY #20
 BCC :RS1
 LDA #<(:NAMES+22)
 STA :OUT
 LDA #>(:NAMES+22)
 STA :OUT+1
 LDA #1
 STA :N
:RS2 LDY #0
:RS3 LDA :S_DATA,X
 JSR :PRINTABLE
 STA (:OUT),Y
 INY
 CPY #22
 BCC :RS3
 JSR :STRIP
 LDY :N
 LDA :S_DATA,X
 STA :SLENHI,Y
 LDA :S_DATA,X
 STA :SLENLO,Y
 LDY #6
:RS4 LDA :S_DATA,X
 DEY
 BNE :RS4
 CLC
 LDA :OUT
 ADC #22
 STA :OUT
 BCC :RS5
 INC :OUT+1
:RS5 INC :N
 LDA :N
 CMP #32
 BCC :RS2
; The song's length, its restart, its orders
 LDA :S_DATA,X
 LDA :S_DATA,X
 LDY #0
:RS6 LDA :S_DATA,X
 STA :ORDERS,Y
 INY
 BPL :RS6
; Sample 0: no name, no length
 LDY #21
 LDA #$20
:RS7 STA :NAMES,Y
 DEY
 BPL :RS7
 STZ :SLENLO
 STZ :SLENHI
 RTS
; A name's character: a space for what Pixelon hasn't ($20-$7E only)
:PRINTABLE CMP #$20
 BCC :PR1
 CMP #$7F
 BCC :PR2
:PR1 LDA #$20
:PR2 RTS
; A name that's a path (HD:Audio/instr/kick, st-01:kick): only what's after its last /, : or \, one followed by
; a character, before the first space (a message, "Greets: ...", kept), moved to the start, spaces after it
:STRIP LDY #0
 STZ :K
:SP1 LDA (:OUT),Y
 CMP #$20
 BEQ :SP3
 INY
 CPY #22
 BCS :SP3
 CMP #$2F
 BEQ :SP2
 CMP #$3A
 BEQ :SP2
 CMP #$5C
 BNE :SP1
:SP2 LDA (:OUT),Y
 CMP #$20
 BEQ :SP3
 STY :K
 BRA :SP1
:SP3 LDY :K
 BEQ :SP6
 STZ :TMP
:SP4 LDA (:OUT),Y
 PHY
 LDY :TMP
 STA (:OUT),Y
 INC :TMP
 PLY
 INY
 CPY #22
 BCC :SP4
 LDY :TMP
 LDA #$20
:SP5 STA (:OUT),Y
 INY
 CPY #22
 BCC :SP5
:SP6 RTS
;
; Each sample's (0-31) shape in the VRAM, 5 a band: x 64 * (n mod 5), y 456 + 16 * (n / 5); its name's address
:TABLES LDX #0
 STZ :T0
 STZ :T0+1
 LDA #<456
 STA :YLO
 LDA #>456
 STA :YHI
 LDA #<:NAMES
 STA :OUT
 LDA #>:NAMES
 STA :OUT+1
:TB1 LDA :T0
 STA :TXLO,X
 LDA :T0+1
 STA :TXHI,X
 LDA :YLO
 STA :TYLO,X
 LDA :YHI
 STA :TYHI,X
 LDA :OUT
 STA :NPLO,X
 LDA :OUT+1
 STA :NPHI,X
 CLC
 LDA :OUT
 ADC #22
 STA :OUT
 BCC :TB2
 INC :OUT+1
; x + 64; at 320, 0 and the next band
:TB2 CLC
 LDA :T0
 ADC #64
 STA :T0
 LDA :T0+1
 ADC #0
 STA :T0+1
 CMP #>320
 BNE :TB3
 LDA :T0
 CMP #<320
 BNE :TB3
 STZ :T0
 STZ :T0+1
 CLC
 LDA :YLO
 ADC #16
 STA :YLO
 BCC :TB3
 INC :YHI
:TB3 INX
 CPX #32
 BCC :TB1
 RTS
;
; The screen: 320x200x8, the palette's entries, the font
:SCREEN LDX :VX
 LDA #1
 STA :V_MODE,X
 LDA #:C_BG
 STA :V_PALI,X
 LDY #0
:SC1 LDA :PALETTE,Y
 STA :V_PALD,X
 INY
 CPY #42
 BCC :SC1
; Pixelon's 96 glyphs to font 7's $A0-$FF, the port's step 1
 LDA #1
 STA :V_STEPL,X
 STZ :V_STEPH,X
 LDA #<:GLYPHA0
 STA :V_ADDRL,X
 LDA #>:GLYPHA0
 STA :V_ADDRM,X
 LDA #^:GLYPHA0
 STA :V_ADDRH,X
 LDA #<:GLYPHS
 STA :OUT
 LDA #>:GLYPHS
 STA :OUT+1
 LDY #0
:SC2 LDA (:OUT),Y
 STA :V_DATA,X
 INY
 BNE :SC2
 INC :OUT+1
 LDA :OUT+1
 CMP #>(:GLYPHS+768)
 BNE :SC2
 RTS
;
; The samples' shapes: 64 of each one's bytes, evenly spaced, a column each from the middle (row 8) to the byte /
; 16, through the port (its step 320: down a column). The samples after the patterns, 1084 + patterns * 1024
:SHAPES LDX :VX
 LDA #<320
 STA :V_STEPL,X
 LDA #>320
 STA :V_STEPH,X
 LDA #$3C
 STA :SA
 LDA :NPAT
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 STA :SA+2
 LDA :NPAT
 ASL A
 ASL A
 CLC
 ADC #$04
 STA :SA+1
 BCC :SH0
 INC :SA+2
:SH0 LDA #1
 STA :N
:SH1 LDY :N
 LDA :SLENHI,Y
 BNE :SH2
 LDA :SLENLO,Y
 CMP #2
 BCS :SH2
 JMP :SH8
; The step: the length (words) / 32; the shape's VRAM address: its y * 320 + its x
:SH2 LDA :SLENLO,Y
 STA :STEPL
 LDA :SLENHI,Y
 STA :STEPH
 LDX #5
:SH3 LSR :STEPH
 ROR :STEPL
 DEX
 BNE :SH3
 LDA :TYLO,Y
 STA :YLO
 LDA :TYHI,Y
 STA :YHI
 JSR :MUL320
 CLC
 LDA :VA
 ADC :TXLO,Y
 STA :VA
 LDA :VA+1
 ADC :TXHI,Y
 STA :VA+1
 BCC :SH4
 INC :VA+2
:SH4 LDA :SA
 STA :PA
 LDA :SA+1
 STA :PA+1
 LDA :SA+2
 STA :PA+2
 STZ :I
; A column: the byte at PA, signed, / 16 (-8 to 7)
:SH5 LDX :SX
 LDA :PA
 STA :S_ADDRL,X
 LDA :PA+1
 STA :S_ADDRM,X
 LDA :PA+2
 STA :S_ADDRH,X
 LDA :S_DATA,X
 CMP #$80
 ROR A
 CMP #$80
 ROR A
 CMP #$80
 ROR A
 BMI :SH5B
 CMP #8
 BCC :SH5C
 LDA #7
 BRA :SH5C
:SH5B CMP #$F8
 BCS :SH6
 LDA #$F8
 BRA :SH6
:SH5C
 STA :TMP
 INC A
 STA :CNT
 LDA #8
 SEC
 SBC :TMP
 STA :TOP
 BRA :SH7
:SH6 EOR #$FF
 INC A
 STA :CNT
 LDA #8
 STA :TOP
; Its pixels: VA + I + TOP * 320, CNT of them down
:SH7 LDA :TOP
 ASL A
 TAY
 LDX :VX
 CLC
 LDA :VA
 ADC :I
 STA :T0
 LDA :VA+1
 ADC #0
 STA :T0+1
 LDA :VA+2
 ADC #0
 STA :T0+2
 CLC
 LDA :T0
 ADC :ROW320,Y
 STA :V_ADDRL,X
 LDA :T0+1
 ADC :ROW320+1,Y
 STA :V_ADDRM,X
 LDA :T0+2
 ADC #0
 STA :V_ADDRH,X
 LDY :CNT
 LDA #:C_WAVE
:SH7A STA :V_DATA,X
 DEY
 BNE :SH7A
; The next byte
 CLC
 LDA :PA
 ADC :STEPL
 STA :PA
 LDA :PA+1
 ADC :STEPH
 STA :PA+1
 BCC :SH7B
 INC :PA+2
:SH7B INC :I
 LDA :I
 CMP #64
 BCS :SH7C
 JMP :SH5
; The next sample's start: + its length * 2
:SH7C LDY :N
:SH8 LDA :SLENLO,Y
 ASL A
 STA :TMP
 LDA :SLENHI,Y
 ROL A
 TAX
 LDA #0
 ROL A
 PHA
 CLC
 LDA :SA
 ADC :TMP
 STA :SA
 TXA
 ADC :SA+1
 STA :SA+1
 PLA
 ADC :SA+2
 STA :SA+2
 INC :N
 LDA :N
 CMP #32
 BCS :SH9
 JMP :SH1
:SH9 RTS
;
; VA (24 bits) = YLO, YHI * 320 (256 + 64)
:MUL320 LDA :YLO
 STA :T0
 LDA :YHI
 STA :T0+1
 STZ :T0+2
 LDX #6
:MU1 ASL :T0
 ROL :T0+1
 ROL :T0+2
 DEX
 BNE :MU1
 LDA :T0
 STA :VA
 CLC
 LDA :T0+1
 ADC :YLO
 STA :VA+1
 LDA :T0+2
 ADC :YHI
 STA :VA+2
 RTS
;
; The middle row the one playing: its position, its row, ROWSEQ
:SETCUR LDA :POS
 STA :LPOS
 LDA :ROW
 STA :LROW
 LDA :ROWSEQ
 STA :LASTSEQ
 RTS
;
; The rows: one more since the last frame, the one expected: the ring's line at the bottom drawn; else all drawn
:ROWS LDA :ROWSEQ
 CMP :LASTSEQ
 BEQ :RW9
 SEC
 SBC :LASTSEQ
 CMP #1
 BNE :RW8
 LDA :LPOS
 STA :RP
 LDA :LROW
 INC A
 CMP #64
 BCC :RW1
 LDA #0
 INC :RP
 LDX :RP
 CPX :SONGLEN
 BCC :RW1
 STZ :RP
:RW1 CMP :ROW
 BNE :RW8
 LDA :RP
 CMP :POS
 BNE :RW8
 INC :CURL
 JSR :SETCUR
 LDA #10
 JMP :RENDERK
:RW8 INC :CURL
 JSR :SETCUR
 JMP :REDRAW
:RW9 RTS
;
; All the ring's lines shown: the middle's - 10 to + 10 (the top one half shown)
:REDRAW LDA #$F6
:RD1 PHA
 JSR :RENDERK
 PLA
 INC A
 CMP #11
 BNE :RD1
 RTS
;
; The ring's line CURL + A (A -10 to 10): the row that far from the middle's, the next position's past the
; pattern's end; before its start, nothing
:RENDERK STA :K
 CLC
 ADC :CURL
 AND #31
 STA :RS
 LDA :LPOS
 STA :RP
 CLC
 LDA :LROW
 ADC :K
 BMI :RK3
 CMP #64
 BCC :RK2
 SBC #64
 INC :RP
 LDX :RP
 CPX :SONGLEN
 BCC :RK2
 STZ :RP
:RK2 STA :RR
 JMP :DRAWLINE
:RK3 JSR :LINEY
 LDA #0
 STA :LLIST+10
 JMP :DL9
;
; Its y in the ring (200 + slot * 8) in LLIST's FILL and TEXTs
:LINEY LDA :RS
 ASL A
 ASL A
 ASL A
 CLC
 ADC #200
 STA :YLO
 LDA #0
 ADC #0
 STA :YHI
 LDX #9
:LY1 LDY :LYOFF,X
 LDA :YLO
 STA :LLIST,Y
 LDA :YHI
 STA :LLIST+1,Y
 DEX
 BPL :LY1
 RTS
:LYOFF .DB 3,13,26,39,52,65,78,91,104,117
;
; A line: the row RR of the position RP's pattern, from the card's RAM (1084 + pattern * 1024 + row * 16): its
; number, each channel's note, sample, effect
:DRAWLINE JSR :LINEY
 LDA #12
 STA :LLIST+10
 LDY :RP
 LDA :ORDERS,Y
 STA :TMP
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 STA :T0+2
 LDA :RR
 LSR A
 LSR A
 LSR A
 LSR A
 STA :T0+1
 LDA :TMP
 ASL A
 ASL A
 CLC
 ADC :T0+1
 STA :T0+1
 LDA :RR
 ASL A
 ASL A
 ASL A
 ASL A
 CLC
 ADC #$3C
 STA :T0
 LDA :T0+1
 ADC #$04
 STA :T0+1
 BCC :DL1
 INC :T0+2
:DL1 LDX :SX
 LDA :T0
 STA :S_ADDRL,X
 LDA :T0+1
 STA :S_ADDRM,X
 LDA :T0+2
 STA :S_ADDRH,X
 LDY #0
:DL2 LDA :S_DATA,X
 STA :NOTES,Y
 INY
 CPY #16
 BCC :DL2
; Its text: the number (brighter every 4 rows), then the channels
 LDA #<:LBUF
 STA :OUT
 LDA #>:LBUF
 STA :OUT+1
 LDY #0
 LDA :RR
 JSR :PUTHEX
 LDA #:C_ROW
 LDX :RR
 TXA
 AND #3
 BNE :DL3
 LDA #:C_ROW4
 BRA :DL4
:DL3 LDA #:C_ROW
:DL4 STA :LLIST+20
 LDX #0
:DL5 JSR :CELL
 INX
 CPX #4
 BCC :DL5
:DL9 LDA #<:LLIST
 LDY #>:LLIST
 JMP :VRUN
;
; A channel's cell (X), its 4 bytes at NOTES + X * 4, in LBUF at Y (on 2 + X * 9): the note (C-1 to B-3, ---),
; then its sample (--), its effect and parameter
:CELL PHX
 TXA
 ASL A
 ASL A
 TAX
 LDA :NOTES+1,X
 STA :PLO
 LDA :NOTES,X
 AND #$0F
 STA :PHI
 ORA :PLO
 BNE :CE1
 LDA #$2D
 STA (:OUT),Y
 INY
 STA (:OUT),Y
 INY
 STA (:OUT),Y
 INY
 BRA :CE3
:CE1 JSR :FINDNOTE
 LDX #0
:CE2 CMP #12
 BCC :CE2A
 SBC #12
 INX
 BRA :CE2
:CE2A ASL A
 PHX
 TAX
 LDA :NNAMES,X
 STA (:OUT),Y
 INY
 LDA :NNAMES+1,X
 STA (:OUT),Y
 INY
 PLA
 CLC
 ADC #$31
 STA (:OUT),Y
 INY
; The sample: the high nibbles of bytes 0 and 2
:CE3 PLX
 PHX
 TXA
 ASL A
 ASL A
 TAX
 LDA :NOTES+2,X
 LSR A
 LSR A
 LSR A
 LSR A
 STA :TMP
 LDA :NOTES,X
 AND #$F0
 ORA :TMP
 BNE :CE4
 LDA #$2D
 STA (:OUT),Y
 INY
 STA (:OUT),Y
 INY
 BRA :CE5
:CE4 JSR :PUTHEX
:CE5 LDA #$20
 STA (:OUT),Y
 INY
 LDA :NOTES+2,X
 AND #$0F
 JSR :PUTNIB
 LDA :NOTES+3,X
 JSR :PUTHEX
 PLX
 RTS
;
; The note (A, 0-35) of a period (PLO, PHI): the first not above it, finetune 0's (X kept)
:FINDNOTE PHX
 LDX #0
:FD1 LDA :PLO
 CMP :PERLO,X
 LDA :PHI
 SBC :PERHI,X
 BCS :FD2
 INX
 CPX #35
 BCC :FD1
:FD2 TXA
 PLX
 RTS
;
; A in hex at (OUT),Y, Y moved on; PUTNIB its low nibble only (X kept)
:PUTHEX PHA
 LSR A
 LSR A
 LSR A
 LSR A
 JSR :PUTNIB
 PLA
:PUTNIB PHX
 AND #$0F
 TAX
 LDA :HEX,X
 STA (:OUT),Y
 INY
 PLX
 RTS
;
; The frame's list: the window from the ring, the channels, the state
; The window's top in the ring: (CURL - 9) * 8, the row playing in the bar (a row at a time: played or not, no
; scrolling between), the ring 256 rows; across its end, two COPYs
:FRAME LDA :CURL
 SEC
 SBC #9
 ASL A
 ASL A
 ASL A
 STA :RINGY
 CLC
 ADC #200
 STA :FLIST+31
 LDA #0
 ADC #0
 STA :FLIST+32
 LDA :RINGY
 BEQ :FM4
 LDA #0
 SEC
 SBC :RINGY
 CMP #152
 BCC :FM5
:FM4 LDA #152
 STA :FLIST+27
 STZ :FLIST+42
 BRA :FM6
:FM5 STA :FLIST+27
 CLC
 ADC #47
 STA :FLIST+38
 LDA #152
 SEC
 SBC :FLIST+27
 STA :FLIST+42
; Each channel: its sample's shape, its header (dim muted), its level (its volume at each note, then down)
:FM6 LDX #0
:FM7 STX :I
 LDA :CHOFF,X
 TAY
 LDA :CSMP,X
 AND #31
 STA :N
 PHX
 LDX :N
 LDA :TXLO,X
 STA :FLIST+9,Y
 LDA :TXHI,X
 STA :FLIST+10,Y
 LDA :TYLO,X
 STA :FLIST+11,Y
 LDA :TYHI,X
 STA :FLIST+12,Y
 PLX
 LDA :MUTED
 AND :BITS,X
 BEQ :FM8
 LDA #:C_MUTED
 STA :FLIST+25,Y
 STZ :LVL,X
 BRA :FM10
:FM8 LDA #:C_NOTE
 STA :FLIST+25,Y
 LDA :CHITS,X
 CMP :LHITS,X
 BEQ :FM9
 STA :LHITS,X
 LDA :CVOL,X
 STA :LVL,X
 BRA :FM10
:FM9 LDA :LVL,X
 BEQ :FM10
 DEC :LVL,X
:FM10 LDA :LVL,X
 STA :FLIST+43,Y
 JSR :HEADER
 LDX :I
 INX
 CPX #4
 BCC :FM7
 JMP :STATE
:CHOFF .DB 50,98,146,194
;
; Channel I's header, HB + I * 10: its sample (--), its name's first 7 characters
:HEADER LDA :I
 ASL A
 STA :TMP
 ASL A
 ASL A
 CLC
 ADC :TMP
 CLC
 ADC #<:HB
 STA :OUT
 LDA #>:HB
 ADC #0
 STA :OUT+1
 LDY #0
 LDA :N
 BNE :HD1
 LDA #$2D
 STA (:OUT),Y
 INY
 STA (:OUT),Y
 INY
 BRA :HD2
:HD1 JSR :PUTHEX
:HD2 LDA #$20
 STA (:OUT),Y
 INY
 LDX :N
 LDA :NPLO,X
 STA :HD3+1
 LDA :NPHI,X
 STA :HD3+2
 LDX #0
:HD3 LDA $FFFF,X
 STA (:OUT),Y
 INY
 INX
 CPY #10
 BCC :HD3
 RTS
;
; The state's text: POS 03/53 PAT 07 SPD 06 BPM 125
:STATE LDA #<:STXT
 STA :OUT
 LDA #>:STXT
 STA :OUT+1
 LDY #4
 LDA :POS
 JSR :PUTHEX
 INY
 LDA :SONGLEN
 JSR :PUTHEX
 LDY #14
 LDA :PATTERN
 JSR :PUTHEX
 LDY #21
 LDA :SPEED
 JSR :PUTHEX
 LDY #28
 LDA :BPM
 LDX #0
:ST1 CMP #100
 BCC :ST2
 SBC #100
 INX
 BRA :ST1
:ST2 PHA
 TXA
 JSR :PUTNIB
 PLA
 LDX #0
:ST3 CMP #10
 BCC :ST4
 SBC #10
 INX
 BRA :ST3
:ST4 PHA
 TXA
 JSR :PUTNIB
 PLA
 JMP :PUTNIB
;
;
; ---- The browser: a directory's entries (the library's CATALOG), one opened: a directory listed, a song loaded
; and started. Its keys: the arrows up / down an entry, return opens it, ← (or delete) the parent directory, ESC
; back. C clear: a song started; C set: none (ESC) ----
:BROWSE CLC
 JSR :BMAKE
 JSR :BCAT
:BR1 JSR :BDRAW
:BR2 LDA :KBD
 BPL :BR2
 STA :KBDSTRB
 AND #$7F
 PHA
 JSR :BHINT
 PLA
 CMP #$1B
 BNE :BR3
 SEC
 RTS
; Up, down: the selection; the rows shown follow it
:BR3 CMP #$0B
 BNE :BR4
 LDA :BSEL
 BEQ :BR2
 DEC :BSEL
 LDA :BSEL
 CMP :BTOP
 BCS :BR1
 STA :BTOP
 BRA :BR1
:BR4 CMP #$0A
 BNE :BR5
 LDA :BSEL
 INC A
 CMP :BCNT
 BCS :BR2
 STA :BSEL
 SEC
 SBC :BTOP
 CMP #16
 BCC :BR1
 INC :BTOP
 BRA :BR1
:BR5 CMP #$08
 BEQ :BR6
 CMP #$7F
 BNE :BR7
:BR6 JSR :BUP
 BRA :BR1
:BR7 CMP #$0D
 BNE :BR2
 LDA :BCNT
 BEQ :BR2
; Return: the entry's pathname (the directory's, /, its name); a directory listed, a file loaded
 JSR :ENTRY
 SEC
 JSR :BMAKE
 BCC :BR8
 LDA #$40
 JSR :BERROR
 JMP :BR1
:BR8 LDY #16
 JSR :ELDA
 CMP #$0F
 BNE :BR9
 JSR :BCAT
 JMP :BR1
:BR9 LDA #<:SLOAD
 LDY #>:SLOAD
 JSR :BSTATUS
 JSR :BDRAW
 LDA :BP+1
 INC A
 STA :BP
 JSR :DISPATCH
 .DB :K_LOAD
 .DW :BP
 BCS :BR10
 JSR :DISPATCH
 .DB :K_START
 .DW :P0
 BCS :BR10
 JSR :BHINT
 CLC
 RTS
:BR10 JSR :BERROR
 JMP :BR1
;
; BP's pathname: BPATH's; C set, then / and the selected entry's name (ENTRY): C set, too long (64 at most)
:BMAKE PHP
 LDX #0
:BM1 CPX :BPATH
 BCS :BM2
 LDA :BPATH+1,X
 STA :BP+2,X
 INX
 BRA :BM1
:BM2 PLP
 BCC :BM5
 LDY #0
 JSR :ELDA
 AND #$0F
 STA :TMP
 SEC
 ADC :BPATH
 CMP #65
 BCS :BM9
 LDA #$2F
 STA :BP+2,X
 INX
:BM3 INY
 JSR :ELDA
 STA :BP+2,X
 INX
 CPY :TMP
 BCC :BM3
:BM5 STX :BP+1
 CLC
:BM9 RTS
;
; The directory at BP's pathname listed (CATALOG to LIST): its full pathname to BPATH, its first entry selected.
; C set: an error, in the status line (the list as it was)
:BCAT LDX :BP+1
 LDA #<:LIST
 STA :BP+2,X
 LDA #>:LIST
 STA :BP+3,X
 LDA #:MAXENT
 STA :BP+4,X
 TXA
 CLC
 ADC #4
 STA :BP
 JSR :DISPATCH
 .DB :K_CATALOG
 .DW :BP
 BCC :BC1
 JMP :BERROR
:BC1 LDX #64
:BC2 LDA :LIST,X
 STA :BPATH,X
 DEX
 BPL :BC2
 LDA :LCOUNT
 STA :BCNT
 STZ :BSEL
 STZ :BTOP
 JSR :BHINT
 CLC
 RTS
;
; The parent directory: BPATH up to its last / (the volume's directory: no parent)
:BUP LDX :BPATH
:BU1 CPX #2
 BCC :BU9
 LDA :BPATH,X
 DEX
 CMP #$2F
 BNE :BU1
 PHX
 CLC
 JSR :BMAKE
 PLX
 STX :BP+1
 JMP :BCAT
:BU9 RTS
;
; The status line: the hint, the text at A (low), Y (high); an error (A): its text, or ERROR $xx; C set
:BHINT LDA #<:SHINT
 LDY #>:SHINT
:BSTATUS STA :BSTA
 STY :BSTA+1
 RTS
:BERROR LDX #2
:BE1 CMP :ECODES,X
 BEQ :BE2
 DEX
 BPL :BE1
 PHA
 LDA #<:SERR
 STA :OUT
 LDA #>:SERR
 STA :OUT+1
 LDY #7
 PLA
 JSR :PUTHEX
 LDA #<:SERR
 LDY #>:SERR
 JSR :BSTATUS
 SEC
 RTS
:BE2 LDA :EMSGLO,X
 LDY :EMSGHI,X
 JSR :BSTATUS
 SEC
 RTS
; The errors told: not a MOD (the library's), over the sound card's RAM, ProDOS's file not found
:ECODES .DB $F8,$FD,$46
:EMSGLO .DB <:SNOTMOD,<:STOOBIG,<:SNOTFND
:EMSGHI .DB >:SNOTMOD,>:STOOBIG,>:SNOTFND
:SNOTMOD .DB "NOT A MOD (M.K.)",0
:STOOBIG .DB "TOO BIG FOR THE SOUND CARD (1M)",0
:SNOTFND .DB "FILE NOT FOUND",0
:BTITLE .DB "OPEN A SONG",0
:SHINT .DB "RETURN OPEN    <- UP    ESC BACK",0
:SLOAD .DB "LOADING...",0
:SERR .DB "ERROR $00",0
:BPOS .DB "00/00"
;
; ELDA: the entry's byte Y (X, Y kept); ENTRY points it to the selected entry, ENTRYA to entry A (LENT + A * 20)
:ENTRY LDA :BSEL
:ENTRYA STA :YLO
 STZ :YHI
 ASL :YLO
 ROL :YHI
 ASL :YLO
 ROL :YHI
 LDA :YLO
 STA :T0
 LDA :YHI
 STA :T0+1
 ASL :T0
 ROL :T0+1
 ASL :T0
 ROL :T0+1
 CLC
 LDA :T0
 ADC :YLO
 STA :T0
 LDA :T0+1
 ADC :YHI
 STA :T0+1
 CLC
 LDA :T0
 ADC #<:LENT
 STA :ELDA+1
 LDA :T0+1
 ADC #>:LENT
 STA :ELDA+2
 RTS
:ELDA LDA $FFFF,Y
 RTS
;
; The browser's screen: the directory, the position (hex: the entry / the count), the rows (BTOP's 16), the bar
; on the one selected; the list run at the VBL
:BDRAW LDX #0
:BD1 CPX :BPATH
 BCS :BD2
 LDA :BPATH+1,X
 STA :BPTXT,X
 INX
 BRA :BD1
:BD2 STZ :BPTXT,X
 LDA #<:BPOS
 STA :OUT
 LDA #>:BPOS
 STA :OUT+1
 LDY #0
 LDA :BCNT
 BEQ :BD2A
 LDA :BSEL
 INC A
:BD2A JSR :PUTHEX
 INY
 LDA :BCNT
 JSR :PUTHEX
; The rows: RTXT + K * 32, 28 characters; their colours in BLIST (BROWS + 10, 13 bytes a TEXT)
 LDA #<(:BROWS+10)
 STA :BFG+1
 LDA #>(:BROWS+10)
 STA :BFG+2
 STZ :K
:BD3 LDA :K
 ASL A
 ASL A
 ASL A
 ASL A
 ASL A
 STA :OUT
 LDA :K
 LSR A
 LSR A
 LSR A
 CLC
 ADC #>:RTXT
 STA :OUT+1
 LDY #27
 LDA #$20
:BD4 STA (:OUT),Y
 DEY
 BPL :BD4
 LDA :BTOP
 CLC
 ADC :K
 CMP :BCNT
 BCS :BD5
 JSR :ENTRYA
 JSR :BROW
 BRA :BFG
:BD5 LDA #:C_NOTE
:BFG STA $FFFF
 CLC
 LDA :BFG+1
 ADC #13
 STA :BFG+1
 BCC :BD6
 INC :BFG+2
:BD6 INC :K
 LDA :K
 CMP #16
 BCC :BD3
; The bar: y 29 + (BSEL - BTOP) * 10; none, no entries
 LDA :BSEL
 SEC
 SBC :BTOP
 ASL A
 STA :TMP
 ASL A
 ASL A
 CLC
 ADC :TMP
 ADC #29
 STA :BBARY
 LDA #9
 LDX :BCNT
 BNE :BD7
 LDA #0
:BD7 STA :BBARH
 JSR :WAITVBL
 LDA #<:BLIST
 LDY #>:BLIST
 JMP :VRUN
;
; An entry's row at OUT (ELDA's entry): its name (15), its type (DIR, BIN, TXT, BAS, SYS; else $xx), its size in
; K (a file's: its EOF / 1024, rounded up). A its colour: a directory's gold, a file's white
:BROW LDY #0
 JSR :ELDA
 AND #$0F
 STA :TMP
 LDY #1
:BW1 JSR :ELDA
 DEY
 STA (:OUT),Y
 INY
 INY
 CPY :TMP
 BCC :BW1
 BEQ :BW1
 LDY #16
 JSR :ELDA
 STA :N
 LDX #4
:BW2 CMP :FTYPES,X
 BEQ :BW3
 DEX
 BPL :BW2
 LDY #17
 LDA #$24
 STA (:OUT),Y
 INY
 LDA :N
 JSR :PUTHEX
 BRA :BW4
:BW3 STX :I
 TXA
 ASL A
 ADC :I
 TAX
 LDY #17
 LDA :FTNAMES,X
 STA (:OUT),Y
 INY
 LDA :FTNAMES+1,X
 STA (:OUT),Y
 INY
 LDA :FTNAMES+2,X
 STA (:OUT),Y
:BW4 LDA :N
 CMP #$0F
 BNE :BW5
 LDA #:C_ROW4
 RTS
; EOF / 1024: (its high, middle bytes) / 4, + 1 for what's left
:BW5 LDY #18
 JSR :ELDA
 STA :PLO
 AND #3
 STA :TMP
 LDY #19
 JSR :ELDA
 STA :PHI
 LDY #17
 JSR :ELDA
 ORA :TMP
 STA :TMP
 LSR :PHI
 ROR :PLO
 LSR :PHI
 ROR :PLO
 LDA :TMP
 BEQ :BW6
 INC :PLO
 BNE :BW6
 INC :PHI
:BW6 LDY #21
 JSR :DEC16
 LDA #$4B
 STA (:OUT),Y
 LDA #:C_NOTE
 RTS
:FTYPES .DB $0F,$06,$04,$FC,$FF
:FTNAMES .DB "DIRBINTXTBASSYS"
;
; PLO, PHI in decimal at (OUT),Y, 5 characters, the leading zeros left out (spaces there); Y moved on
:DEC16 LDX #0
 STZ :I
:DC1 LDA #$30
 STA :CNT
:DC2 LDA :PLO
 CMP :D10LO,X
 LDA :PHI
 SBC :D10HI,X
 BCC :DC3
 STA :PHI
 LDA :PLO
 SBC :D10LO,X
 STA :PLO
 INC :CNT
 BRA :DC2
:DC3 LDA :CNT
 CMP #$30
 BNE :DC4
 LDA :I
 BEQ :DC5
 LDA #$30
:DC4 STA (:OUT),Y
 STA :I
:DC5 INY
 INX
 CPX #4
 BCC :DC1
 LDA :PLO
 ORA #$30
 STA (:OUT),Y
 INY
 RTS
:D10LO .DB <10000,<1000,<100,<10
:D10HI .DB >10000,>1000,>100,>10
;
; The VBL's start waited for: out of it, then in
:WAITVBL LDX :VX
:WV1 LDA :V_VBL,X
 LSR A
 BCS :WV1
:WV2 LDA :V_VBL,X
 LSR A
 BCC :WV2
 RTS
;
; The list at A (low), Y (high) run by the video card
:VRUN LDX :VX
 STA :V_CMDL,X
 TYA
 STA :V_CMDH,X
 STA :V_GO,X
 RTS
;
; The palette's entries 32-45: red, green, blue
:PALETTE .DB 14,18,34
 .DB 36,52,100
 .DB 235,235,240
 .DB 120,150,195
 .DB 100,104,130
 .DB 245,200,90
 .DB 24,30,56
 .DB 90,220,160
 .DB 90,225,110
 .DB 40,48,74
 .DB 250,210,110
 .DB 80,82,104
 .DB 56,66,108
 .DB 150,170,210
; ROW320: a row's offset (* 320), rows 0-15
:ROW320 .DW 0,320,640,960,1280,1600,1920,2240,2560,2880,3200,3520,3840,4160,4480,4800
:HEX .STR "0123456789ABCDEF"
:NNAMES .STR "C-C#D-D#E-F-F#G-G#A-A#B-"
; The periods of finetune 0, C-1 to B-3, low bytes then high bytes
:PERLO .DB $58,$28,$FA,$D0,$A6,$80,$5C,$3A,$1A,$FC,$E0,$C5,$AC,$94,$7D,$68,$53,$40
 .DB $2E,$1D,$0D,$FE,$F0,$E2,$D6,$CA,$BE,$B4,$AA,$A0,$97,$8F,$87,$7F,$78,$71
:PERHI .DB $03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
 .DB $01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; The state's text (31)
:STXT .STR "POS 00/00 PAT 00 SPD 00 BPM 000"
;
; The still parts: the screen's background, the title, the line under the channels, the ring and the shapes
; cleared
:SLIST .DB 1
 .DW 0,0,320,200
 .DB :C_BG
 .DB 12
 .DW 4,1,:TITLE
 .DB 15,:FONT,6,:C_TITLE,:C_BG,0
 .DB 1
 .DW 22,44,276,1
 .DB :C_LINE
 .DB 1
 .DW 0,200,320,256
 .DB 0
 .DB 1
 .DW 0,456,320,112
 .DB :C_HEAD
 .DB 0
;
; A ring's line (its y patched): cleared (colour 0, the COPY's transparent one), then its number and each
; channel's note and the rest (END at +10 for an empty line)
:LLIST .DB 1
 .DW 22,0,276,8
 .DB 0
 .DB 12
 .DW 22,0,:LBUF
 .DB 2,:FONT,6,:C_ROW,0,0
 .DB 12
 .DW 40,0,:LBUF+2
 .DB 3,:FONT,6,:C_NOTE,0,0
 .DB 12
 .DW 64,0,:LBUF+5
 .DB 6,:FONT,6,:C_SOFT,0,0
 .DB 12
 .DW 106,0,:LBUF+11
 .DB 3,:FONT,6,:C_NOTE,0,0
 .DB 12
 .DW 130,0,:LBUF+14
 .DB 6,:FONT,6,:C_SOFT,0,0
 .DB 12
 .DW 172,0,:LBUF+20
 .DB 3,:FONT,6,:C_NOTE,0,0
 .DB 12
 .DW 196,0,:LBUF+23
 .DB 6,:FONT,6,:C_SOFT,0,0
 .DB 12
 .DW 238,0,:LBUF+29
 .DB 3,:FONT,6,:C_NOTE,0,0
 .DB 12
 .DW 262,0,:LBUF+32
 .DB 6,:FONT,6,:C_SOFT,0,0
 .DB 0
;
; A frame: the window's background, the bar, the window from the ring (two COPYs, TRANSPARENT), each channel (its
; shape, header, level's background, level), the state
:FLIST .DB 1
 .DW 22,47,276,152
 .DB :C_BG
 .DB 1
 .DW 22,119,276,8
 .DB :C_BAR
 .DB 4
 .DW 22,47,276,152,22,200
 .DB $80,0
 .DB 4
 .DW 22,47,276,0,22,200
 .DB $80,0
 .DB 4
 .DW 40,21,64,16,0,456
 .DB 0,0
 .DB 12
 .DW 40,12,:HB
 .DB 10,:FONT,6,:C_NOTE,:C_BG,0
 .DB 1
 .DW 40,38,64,4
 .DB :C_VUBG
 .DB 1
 .DW 40,38,0,4
 .DB :C_VU
 .DB 4
 .DW 106,21,64,16,0,456
 .DB 0,0
 .DB 12
 .DW 106,12,:HB+10
 .DB 10,:FONT,6,:C_NOTE,:C_BG,0
 .DB 1
 .DW 106,38,64,4
 .DB :C_VUBG
 .DB 1
 .DW 106,38,0,4
 .DB :C_VU
 .DB 4
 .DW 172,21,64,16,0,456
 .DB 0,0
 .DB 12
 .DW 172,12,:HB+20
 .DB 10,:FONT,6,:C_NOTE,:C_BG,0
 .DB 1
 .DW 172,38,64,4
 .DB :C_VUBG
 .DB 1
 .DW 172,38,0,4
 .DB :C_VU
 .DB 4
 .DW 238,21,64,16,0,456
 .DB 0,0
 .DB 12
 .DW 238,12,:HB+30
 .DB 10,:FONT,6,:C_NOTE,:C_BG,0
 .DB 1
 .DW 238,38,64,4
 .DB :C_VUBG
 .DB 1
 .DW 238,38,0,4
 .DB :C_VU
 .DB 12
 .DW 99,1,:STXT
 .DB 31,:FONT,7,:C_LABEL,:C_BG,0
 .DB 0
;
;
; The browser's screen: its background, the title, the directory, the position, a line, the bar, the 16 rows
; (their colours patched), the status line (its text's address patched)
:BLIST .DB 1
 .DW 0,0,320,200
 .DB :C_BG
 .DB 12
 .DW 4,2,:BTITLE
 .DB 0,:FONT,7,:C_TITLE,0,$80
 .DB 12
 .DW 4,15,:BPTXT
 .DB 0,:FONT,7,:C_LABEL,0,$80
 .DB 12
 .DW 280,2,:BPOS
 .DB 5,:FONT,7,:C_LABEL,0,$80
 .DB 1
 .DW 4,26,312,1
 .DB :C_LINE
 .DB 1
 .DW 18
:BBARY .DW 29,284
:BBARH .DW 9
 .DB :C_BAR
:BROWS .DB 12
 .DW 22,30,:RTXT+0
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,40,:RTXT+32
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,50,:RTXT+64
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,60,:RTXT+96
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,70,:RTXT+128
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,80,:RTXT+160
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,90,:RTXT+192
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,100,:RTXT+224
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,110,:RTXT+256
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,120,:RTXT+288
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,130,:RTXT+320
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,140,:RTXT+352
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,150,:RTXT+384
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,160,:RTXT+416
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,170,:RTXT+448
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 22,180,:RTXT+480
 .DB 28,:FONT,7,:C_NOTE,0,$80
 .DB 12
 .DW 4,191
:BSTA .DW :SHINT
 .DB 0,:FONT,7,:C_SOFT,0,$80
 .DB 0
;
; Pixelon's glyphs, $20-$7F, 8 rows each (bit 7 the left dot): "Pixelon" by StudioAKTYPE (2024, freeware,
; non-commercial: https://www.fontspace.com/pixelon-font-f114977), as examples/videocard/font-pixelon.asm has it
:GLYPHS
 .DB %00000000,%00000000,%00000000,%00000000,%00000000,%00000000,%00000000,%00000000 ; $20 space
 .DB %00010000,%00010000,%00010000,%00010000,%00010000,%00000000,%00010000,%00000000 ; $21 !
 .DB %00101000,%01010000,%00000000,%00000000,%00000000,%00000000,%00000000,%00000000 ; $22 "
 .DB %00000000,%00101000,%01111100,%00101000,%01111100,%00101000,%00000000,%00000000 ; $23 #
 .DB %00010000,%00111100,%01000000,%00111000,%00000100,%01111000,%00010000,%00000000 ; $24 $
 .DB %01100000,%01100100,%00001000,%00010000,%00100000,%01001100,%00001100,%00000000 ; $25 %
 .DB %00111000,%01000100,%01000000,%00111110,%01000100,%01000100,%00111010,%00000000 ; $26 &
 .DB %00010000,%00100000,%00000000,%00000000,%00000000,%00000000,%00000000,%00000000 ; $27 '
 .DB %00010000,%00100000,%00100000,%00100000,%00100000,%00100000,%00100000,%00010000 ; $28 (
 .DB %00100000,%00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00100000 ; $29 )
 .DB %00101000,%00010000,%00101000,%00000000,%00000000,%00000000,%00000000,%00000000 ; $2A *
 .DB %00000000,%00010000,%00010000,%01111100,%00010000,%00010000,%00000000,%00000000 ; $2B +
 .DB %00000000,%00000000,%00000000,%00000000,%00000000,%00000000,%00010000,%00100000 ; $2C ,
 .DB %00000000,%00000000,%00000000,%01111000,%00000000,%00000000,%00000000,%00000000 ; $2D -
 .DB %00000000,%00000000,%00000000,%00000000,%00000000,%00000000,%00010000,%00000000 ; $2E .
 .DB %00000100,%00001000,%00001000,%00010000,%00100000,%00100000,%01000000,%00000000 ; $2F /
 .DB %00111000,%01000100,%01001100,%01010100,%01100100,%01000100,%00111000,%00000000 ; $30 0
 .DB %00110000,%00010000,%00010000,%00010000,%00010000,%00010000,%00111000,%00000000 ; $31 1
 .DB %00111000,%01000100,%00001000,%00010000,%00100000,%01000000,%01111100,%00000000 ; $32 2
 .DB %00111000,%01000100,%00000100,%00111000,%00000100,%01000100,%00111000,%00000000 ; $33 3
 .DB %00001000,%00011000,%00101000,%01001000,%01111100,%00001000,%00011100,%00000000 ; $34 4
 .DB %01111100,%01000000,%01000000,%00111000,%00000100,%01000100,%00111000,%00000000 ; $35 5
 .DB %00011000,%00100000,%01000000,%00111000,%01000100,%01000100,%00111000,%00000000 ; $36 6
 .DB %01111100,%01000100,%00001000,%00010000,%00100000,%00100000,%00100000,%00000000 ; $37 7
 .DB %00111000,%01000100,%01000100,%00111000,%01000100,%01000100,%00111000,%00000000 ; $38 8
 .DB %00111000,%01000100,%01000100,%00111100,%00000100,%00001000,%00110000,%00000000 ; $39 9
 .DB %00000000,%00000000,%00000000,%00000000,%00010000,%00000000,%00010000,%00000000 ; $3A :
 .DB %00000000,%00000000,%00000000,%00000000,%00010000,%00000000,%00010000,%00100000 ; $3B ;
 .DB %00000000,%00001000,%00010000,%00100000,%00010000,%00001000,%00000000,%00000000 ; $3C <
 .DB %00000000,%00000000,%01111000,%00000000,%01111000,%00000000,%00000000,%00000000 ; $3D =
 .DB %00000000,%00100000,%00010000,%00001000,%00010000,%00100000,%00000000,%00000000 ; $3E >
 .DB %00111000,%01000100,%00001000,%00010000,%00100000,%00000000,%00100000,%00000000 ; $3F ?
 .DB %01111100,%10000010,%10011010,%10101010,%10011100,%10000000,%01111100,%00000000 ; $40 @
 .DB %00111000,%01000100,%01000100,%01111100,%01000100,%01000100,%01000100,%00000000 ; $41 A
 .DB %01111000,%01000100,%01000100,%01111000,%01000100,%01000100,%01111000,%00000000 ; $42 B
 .DB %00111000,%01000100,%01000000,%01000000,%01000000,%01000100,%00111000,%00000000 ; $43 C
 .DB %01111000,%01000100,%01000100,%01000100,%01000100,%01000100,%01111000,%00000000 ; $44 D
 .DB %01111100,%01000000,%01000000,%01110000,%01000000,%01000000,%01111100,%00000000 ; $45 E
 .DB %01111100,%01000000,%01000000,%01110000,%01000000,%01000000,%01000000,%00000000 ; $46 F
 .DB %00111000,%01000100,%01000000,%01011100,%01000100,%01000100,%00111000,%00000000 ; $47 G
 .DB %01000100,%01000100,%01000100,%01111100,%01000100,%01000100,%01000100,%00000000 ; $48 H
 .DB %00111000,%00010000,%00010000,%00010000,%00010000,%00010000,%00111000,%00000000 ; $49 I
 .DB %00111100,%00000100,%00000100,%00000100,%00000100,%01000100,%00111000,%00000000 ; $4A J
 .DB %01000100,%01001000,%01010000,%01100000,%01010000,%01001000,%01000100,%00000000 ; $4B K
 .DB %01000000,%01000000,%01000000,%01000000,%01000000,%01000000,%01111100,%00000000 ; $4C L
 .DB %11000110,%10101010,%10010010,%10000010,%10000010,%10000010,%10000010,%00000000 ; $4D M
 .DB %01100100,%01010100,%01001100,%01000100,%01000100,%01000100,%01000100,%00000000 ; $4E N
 .DB %00111000,%01000100,%01000100,%01000100,%01000100,%01000100,%00111000,%00000000 ; $4F O
 .DB %01111000,%01000100,%01000100,%01111000,%01000000,%01000000,%01000000,%00000000 ; $50 P
 .DB %00111000,%01000100,%01000100,%01000100,%01010100,%01001000,%00110100,%00000000 ; $51 Q
 .DB %01111000,%01000100,%01000100,%01111000,%01010000,%01001000,%01000100,%00000000 ; $52 R
 .DB %00111000,%01000100,%01000000,%00111000,%00000100,%01000100,%00111000,%00000000 ; $53 S
 .DB %01111100,%00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00000000 ; $54 T
 .DB %01000100,%01000100,%01000100,%01000100,%01000100,%01000100,%00111000,%00000000 ; $55 U
 .DB %01000100,%01000100,%01000100,%01000100,%01000100,%00101000,%00010000,%00000000 ; $56 V
 .DB %10000010,%10000010,%10000010,%10000010,%10010010,%10101010,%01000100,%00000000 ; $57 W
 .DB %01000100,%01000100,%00101000,%00010000,%00101000,%01000100,%01000100,%00000000 ; $58 X
 .DB %01000100,%01000100,%01000100,%00101000,%00010000,%00010000,%00010000,%00000000 ; $59 Y
 .DB %01111100,%00000100,%00001000,%00010000,%00100000,%01000000,%01111100,%00000000 ; $5A Z
 .DB %00110000,%00100000,%00100000,%00100000,%00100000,%00100000,%00100000,%00110000 ; $5B [
 .DB %01000000,%00100000,%00100000,%00010000,%00001000,%00001000,%00000100,%00000000 ; $5C \
 .DB %00110000,%00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00110000 ; $5D ]
 .DB %00010000,%00101000,%01000100,%00000000,%00000000,%00000000,%00000000,%00000000 ; $5E ^
 .DB %00000000,%00000000,%00000000,%00000000,%00000000,%00000000,%00000000,%01111100 ; $5F _
 .DB %00100000,%00010000,%00000000,%00000000,%00000000,%00000000,%00000000,%00000000 ; $60 `
 .DB %00000000,%00000000,%01111000,%00000100,%00111100,%01000100,%00111100,%00000000 ; $61 a
 .DB %01000000,%01000000,%01111000,%01000100,%01000100,%01000100,%01111000,%00000000 ; $62 b
 .DB %00000000,%00000000,%00111000,%01000100,%01000000,%01000100,%00111000,%00000000 ; $63 c
 .DB %00000100,%00000100,%00111100,%01000100,%01000100,%01000100,%00111100,%00000000 ; $64 d
 .DB %00000000,%00000000,%00111000,%01000100,%01111100,%01000000,%00111000,%00000000 ; $65 e
 .DB %00011100,%00100000,%01111000,%00100000,%00100000,%00100000,%00100000,%00000000 ; $66 f
 .DB %00000000,%00000000,%00111100,%01000100,%01000100,%00111100,%00000100,%01111000 ; $67 g
 .DB %01000000,%01000000,%01111000,%01000100,%01000100,%01000100,%01000100,%00000000 ; $68 h
 .DB %00010000,%00000000,%00010000,%00010000,%00010000,%00010000,%00010000,%00000000 ; $69 i
 .DB %00001000,%00000000,%00001000,%00001000,%00001000,%00001000,%00001000,%00110000 ; $6A j
 .DB %01000000,%01000000,%01001000,%01010000,%01100000,%01010000,%01001000,%00000000 ; $6B k
 .DB %00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00000000 ; $6C l
 .DB %00000000,%00000000,%11111100,%10010010,%10010010,%10010010,%10010010,%00000000 ; $6D m
 .DB %00000000,%00000000,%01111000,%01000100,%01000100,%01000100,%01000100,%00000000 ; $6E n
 .DB %00000000,%00000000,%00111000,%01000100,%01000100,%01000100,%00111000,%00000000 ; $6F o
 .DB %00000000,%00000000,%01111000,%01000100,%01000100,%01111000,%01000000,%01000000 ; $70 p
 .DB %00000000,%00000000,%00111100,%01000100,%01000100,%00111100,%00000100,%00000100 ; $71 q
 .DB %00000000,%00000000,%00111000,%01000000,%01000000,%01000000,%01000000,%00000000 ; $72 r
 .DB %00000000,%00000000,%00111100,%01000000,%00111000,%00000100,%01111000,%00000000 ; $73 s
 .DB %00100000,%00100000,%01111000,%00100000,%00100000,%00100000,%00011000,%00000000 ; $74 t
 .DB %00000000,%00000000,%01000100,%01000100,%01000100,%01000100,%00111000,%00000000 ; $75 u
 .DB %00000000,%00000000,%01000100,%01000100,%01000100,%00101000,%00010000,%00000000 ; $76 v
 .DB %00000000,%00000000,%10000010,%10010010,%10010010,%10010010,%01101100,%00000000 ; $77 w
 .DB %00000000,%00000000,%01000100,%00101000,%00010000,%00101000,%01000100,%00000000 ; $78 x
 .DB %00000000,%00000000,%01000100,%01000100,%01000100,%00111100,%00000100,%01111000 ; $79 y
 .DB %00000000,%00000000,%01110100,%00001000,%00010000,%00100000,%01011100,%00000000 ; $7A z
 .DB %00001000,%00010000,%00010000,%00100000,%00010000,%00010000,%00010000,%00001000 ; $7B {
 .DB %00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00010000,%00010000 ; $7C |
 .DB %00100000,%00010000,%00010000,%00001000,%00010000,%00010000,%00010000,%00100000 ; $7D }
 .DB %00000000,%00000000,%00000000,%00100000,%01010100,%00001000,%00000000,%00000000 ; $7E ~
 .DB %01010100,%10101010,%01010100,%10101010,%01010100,%10101010,%01010100,%00000000 ; $7F DEL
 .DEPHASE
:IMGEND
.

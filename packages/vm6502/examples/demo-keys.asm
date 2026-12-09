asm $4000
; KEYS.FX: a sampled instrument's keyboard, the sound card and the video card together, the
; AppleMouse too (see docs/apple2/DEMOS.md, docs/apple2/SOUNDCARD.md, docs/apple2/VIDEOCARD.md).
;   - the //e's keys play a sample at their notes' periods (an Amiga's, PLAY's PERIOD): Z S X D C
;     V G B H N J M , L . ; / an octave and a third, Q 2 W 3 E R 5 T 6 Y 7 U I 9 O 0 P the next;
;     Up / Down move them an octave on the screen's keyboard (3, C-1 to B-3)
;   - 8 voices, taken in turn: a note rings on while its key is down (AKD, $C010), then fades (SET
;     its volume, 4 a frame); the notes before go on under it. Space: all of them fade
;   - <- and ->: the pitch bent while held, up to 2 semitones, back when let go (SET the rate,
;     a period, every voice sounding)
;   - the pan: the key's place on the keyboard, left to right
;   - the mouse (an AppleMouse, its firmware): the pointer a sprite; a click on a key plays it,
;     louder lower down on the key, a drag a glissando; a click on the sound's name, the previous
;     (its left half) or the next (its right half)
;   - the sounds: the song's samples (MODPLAYER's: SAMPLE 1-31 defined by its LOAD, their names
;     read from the MOD's header in the card's RAM), then 3 built in (a 32-frame cycle each,
;     looped, UPLOADed to the card's RAM at $F0000: an organ, a sawtooth, a flute). Tab: the next
;   - on screen: the keyboard, a key a palette entry (64 + its semitone): a key lights by its
;     entry's colour, as bright as its voice is loud, nothing redrawn; a bar a voice (its volume,
;     falling 2 rows a frame once it stops), its note under it
;
; Making it: at the BASIC prompt, drop this file on the emulator (or paste it in the console): it
; assembles at $4000; then BSAVE KEYS.FX,A$4000,L<the length the assembler reports> in the disk's
; EXAMPLES folder. examples/demo-keys.bas (KEYS) BLOADs it, installs MODPLAYER, loads a song for
; its samples (not played), CALLs it (16384). Without MODPLAYER ("MP" at $9812) or a song loaded,
; the built-in sounds alone: 4000G in the console works too.
; Esc returns: the voices stopped, the mixer back, the pointer hidden, the //e's modes.
; It finds the cards: the sound card (a VIA at $Cn00, then "SC" in its I/O), the video card (its
; ROM's ID bytes), without one of them it beeps and returns; the mouse (its ROM's ID bytes), the
; keys only without one.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; The video card's registers, at $C080 + slot * $10 + offset: read and written by the stubs at IO,
; patched for the card's slot
:MODE     EQU $C080
:VBL      EQU $C087
:PAL_IX   EQU $C088
:PAL_DAT  EQU $C089
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; The sound card's (X its slot * $10): ENDED, the RAM's address and data, CMD, GO, its ID
:S_ENDED  EQU $C080
:S_ADRL   EQU $C081
:S_ADRM   EQU $C082
:S_ADRH   EQU $C083
:S_DATA   EQU $C084
:S_CMDL   EQU $C08A
:S_CMDH   EQU $C08B
:S_GO     EQU $C08C
:S_ID0    EQU $C08E
:S_ID1    EQU $C08F
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the latch (the last key), the strobe and AKD (bit 7: a key is down)
:KBD      EQU $C000
:KSTRB    EQU $C010
; The mouse's screen holes (+ its slot): x, y (low, high), its status (bit 7 the button down)
:MXLO     EQU $0478
:MYLO     EQU $04F8
:MXHI     EQU $0578
:MYHI     EQU $05F8
:MSTAT    EQU $0778
; MODPLAYER: its entry point, its "MP"
:DISPATCH EQU $9800
:MPSIG    EQU $9812
;
; The memory: the sounds (their samples, their names: 16 characters each), the MOD's header (its
; 31 samples' 30 bytes), the sound card's list, the keys' levels, the sprites' table
:INSTS    EQU $7000
:INAMES   EQU $7040
:HDR      EQU $7400
:SLIST    EQU $7800
:KLAST    EQU $7900
:KLEV     EQU $7940
:TABLE    EQU $7C00
; Variables
:TMP      EQU $7B00
:CNT      EQU $7B01
:ICX      EQU $7B02
:SX       EQU $7B03
:MSLOT    EQU $7B04
:MCN      EQU $7B05
:MN0      EQU $7B06
:NINST    EQU $7B07
:CURI     EQU $7B08
:CURS     EQU $7B09
:OCT      EQU $7B0A
:OCT12    EQU $7B0B
:BEND     EQU $7B0C
:OLDB     EQU $7B0D
:BENDCH   EQU $7B0E
:AKD      EQU $7B0F
:HELDV    EQU $7B10
:HELDK    EQU $7B11
:MHELDV   EQU $7B12
:MKEY     EQU $7B13
:MBPREV   EQU $7B14
:NEXTV    EQU $7B15
:MXL      EQU $7B16
:MXH      EQU $7B17
:MY       EQU $7B18
:VEL      EQU $7B19
:NK       EQU $7B1A
:NV       EQU $7B1B
:SLEN     EQU $7B1C
:WHICH    EQU $7B1D
:BPL      EQU $7B1E
:BPH      EQU $7B1F
:FL       EQU $7B20
:FH       EQU $7B21
:P0       EQU $7B22
:P1       EQU $7B23
:P2       EQU $7B24
:P3       EQU $7B25
:TL       EQU $7B26
:TH       EQU $7B27
:CL       EQU $7B28
:CH       EQU $7B29
:HASMP    EQU $7B2A
:SNUM     EQU $7B2B
; The voices, 8 bytes each: their state (0 off, 1 held, 2 fading), volume, key, period (unbent),
; bar's height
:VSTAT    EQU $7B30
:VVOL     EQU $7B38
:VKEY     EQU $7B40
:VPERL    EQU $7B48
:VPERH    EQU $7B50
:VLEV     EQU $7B58
; STATUS' parameters: the count (40), then its bytes: ST+9 the flags
:STP      EQU $7B60
:ST       EQU $7B61
; The voices' notes (3 characters each), the sound's line, a name being made
:NNAME    EQU $7B90
:ILINE    EQU $7BB0
:NBUF     EQU $7BD0
; Zero page: two pointers (Applesoft's free bytes: BASIC goes on after it)
:PTR      EQU $06
:PTR2     EQU $08
;
:MAIN   LDA :RDCXROM
        STA :ICX
        STA :SLOTCX
        JSR :FINDSND
        BCS :NOCARD
        STX :SX
        JSR :FINDMOUSE
        JSR :FINDCARD
        BCC :FOUND
        ; No card: a beep
:NOCARD JSR :ICXBACK
        JMP $FF3A
:FOUND  JSR :PATCHIO
        JSR :INIT
        ; 320x200x8; the first list: the screen cleared, the images, the texts, the keyboard
        LDA #1
        JSR :WMODE
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; A bad command: the //e's modes back, a beep
        JSR :RGO
        AND #$40
        BEQ :SETUPOK
        JSR :QUIT
        JMP $FF3A
:SETUPOK
        JSR :SETPAL
        LDA #<:SINIT
        LDY #>:SINIT
        JSR :SRUN
        JSR :MKINST
        JSR :SHOWINST
        JSR :STRIP
        JSR :MSETUP
;
; A frame: wait for the VBL's start; the voices ended; the keys, the bend, the mouse; the voices'
; list sent to the sound card; the keys' glow, the bars; the frame's list
:FRAME  JSR :RVBL
        BPL :FRAME
        LDA #$80
        JSR :WVBL
        STZ :SLEN
        JSR :ENDED
        JSR :KEYS
        BCS :QUIT
        JSR :BENDUPD
        JSR :MOUSE
        JSR :VOICES
        JSR :SNDGO
        JSR :GLOW
        JSR :BARS
        LDA #<:FRAMELIST
        LDY #>:FRAMELIST
        JSR :RUN
        BRA :FRAME
;
; Back: the voices stopped, the mixer as at power on, the pointer hidden, the mouse off, the
; //e's modes
:QUIT   LDA #<:SQUIT
        LDY #>:SQUIT
        JSR :SRUN
        JSR :CLRTAB
        LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JSR :WMODE
        LDA :MSLOT
        BEQ :QU1
        LDA #0
        JSR :MSET
:QU1    JMP :ICXBACK
;
; INTCXROM as it was at the start
:ICXBACK
        BIT :ICX
        BPL :ICB
        STA :INTCX
:ICB    RTS
;
; The variables, the voices off, the table cleared (the pointer's entry ready)
:INIT   JSR :CLRTAB
        LDX #0
        STX :OCT
        STX :OCT12
        STX :BEND
        STX :NEXTV
        STX :MBPREV
        STX :CURI
        LDA #$FF
        STA :HELDV
        STA :MHELDV
        STA :MKEY
        LDX #7
:IN1    STZ :VSTAT,X
        STZ :VVOL,X
        STZ :VLEV,X
        DEX
        BPL :IN1
        LDX #35
        LDA #$FF
:IN2    STA :KLAST,X
        DEX
        BPL :IN2
        ; The notes' names: "---"
        LDX #23
        LDA #$2D
:IN3    STA :NNAME,X
        DEX
        BPL :IN3
        ; The sound's line: "<", 20 spaces, ">"
        LDX #21
        LDA #$20
:IN5    STA :ILINE,X
        DEX
        BPL :IN5
        LDA #$3C
        STA :ILINE
        LDA #$3E
        STA :ILINE+21
        LDA #40
        STA :STP
        ; The pointer: sprite 0, its image at VRAM (0, 200), 8x11, colour 0 left out; in the middle,
        ; shown if there is a mouse
        LDA #160
        STA :TABLE
        LDA #100
        STA :TABLE+2
        LDA #200
        STA :TABLE+6
        LDA #8
        STA :TABLE+8
        LDA #11
        STA :TABLE+9
        LDA :MSLOT
        BEQ :IN4
        LDA #$80
        STA :TABLE+11
:IN4    RTS
;
; The sprites' table cleared ($7C00-$7EFF): all hidden
:CLRTAB LDA #0
        TAX
:CT     STA :TABLE,X
        STA :TABLE+256,X
        STA :TABLE+512,X
        INX
        BNE :CT
        RTS
;
; Runs the video card's list at YA
:RUN    JSR :WCMDLO
        TYA
        JSR :WCMDHI
        JMP :WGO
;
; Runs the sound card's list at YA
:SRUN   LDX :SX
        STA :S_CMDL,X
        TYA
        STA :S_CMDH,X
        STA :S_GO,X
        RTS
;
; The frame's list for the sound card, if any: SLIST, its END added
:SNDGO  LDY :SLEN
        BEQ :SG9
        LDA #0
        STA :SLIST,Y
        LDA #<:SLIST
        LDY #>:SLIST
        JMP :SRUN
:SG9    RTS
;
; ---- The keys ----
; A key typed: Esc (C set: quit), Tab, Up / Down, Space, a note; then the note held released when
; no key is down. C clear
:KEYS   LDA :KBD
        BMI :KY0
        JMP :KY8
:KY0    STA :KSTRB
        AND #$7F
        CMP #$1B
        BNE :KY1
        SEC
        RTS
:KY1    CMP #$09
        BNE :KY2
        JSR :NEXTI
        BRA :KY8
:KY2    CMP #$0B
        BNE :KY3
        LDA #1
        BRA :KYOCT
:KY3    CMP #$0A
        BNE :KY4
        LDA #0
:KYOCT  CMP :OCT
        BEQ :KY8
        STA :OCT
        ; OCT12: 0 or 12
        TAX
        BEQ :KYO1
        LDA #12
:KYO1   STA :OCT12
        JSR :STRIP
        BRA :KY8
:KY4    CMP #$20
        BNE :KY5
        ; Space: every voice held fades
        LDX #7
:KYS    JSR :RELEASE
        DEX
        BPL :KYS
        LDA #$FF
        STA :HELDV
        BRA :KY8
        ; A note: lower case to upper, $20-$5F, its semitone
:KY5    CMP #$61
        BCC :KY6
        CMP #$7B
        BCS :KY6
        AND #$DF
:KY6    SEC
        SBC #$20
        BCC :KY8
        CMP #$40
        BCS :KY8
        TAY
        LDA :KEYMAP,Y
        BMI :KY8
        CLC
        ADC :OCT12
        CMP #36
        BCS :KY8
        STA :NK
        ; The key repeating (the same key, its note still held): nothing new
        LDX :HELDV
        BMI :KY7
        CMP :HELDK
        BEQ :KY8
        JSR :RELEASE
:KY7    LDA :NK
        STA :HELDK
        LDA #64
        STA :VEL
        LDA :NK
        JSR :NOTEON
        STX :HELDV
        ; AKD: no key down, the note held fades
:KY8    LDA :KSTRB
        STA :AKD
        BMI :KY9
        LDX :HELDV
        BMI :KY9
        JSR :RELEASE
        LDA #$FF
        STA :HELDV
:KY9    CLC
        RTS
;
; The bend: <- held (AKD, the latch's last key) down to -32, -> up to 32, a step a frame; let go,
; back to 0 by 2. Changed: BENDCH set, the voices' rates sent
:BENDUPD
        STZ :BENDCH
        LDA :BEND
        STA :OLDB
        LDA :AKD
        BPL :BU5
        LDA :KBD
        AND #$7F
        CMP #$08
        BNE :BU2
        LDA :BEND
        CMP #$E0
        BEQ :BU9
        DEC :BEND
        BRA :BU9
:BU2    CMP #$15
        BNE :BU5
        LDA :BEND
        CMP #32
        BEQ :BU9
        INC :BEND
        BRA :BU9
:BU5    LDA :BEND
        BEQ :BU9
        BMI :BU6
        SEC
        SBC #2
        BPL :BU8
        LDA #0
        BRA :BU8
:BU6    CLC
        ADC #2
        BMI :BU8
        LDA #0
:BU8    STA :BEND
:BU9    LDA :BEND
        CMP :OLDB
        BEQ :BU10
        INC :BENDCH
:BU10   RTS
;
; ---- The voices ----
; A note on key A, at VEL: the next voice (in turn; a note held there let go), PLAY added to the
; list. X the voice
:NOTEON STA :NK
        LDX :NEXTV
        STX :NV
        TXA
        CLC
        ADC #1
        AND #7
        STA :NEXTV
        CPX :HELDV
        BNE :NO1
        LDA #$FF
        STA :HELDV
:NO1    CPX :MHELDV
        BNE :NO2
        LDA #$FF
        STA :MHELDV
:NO2    LDA #1
        STA :VSTAT,X
        LDA :VEL
        STA :VVOL,X
        LDA :NK
        STA :VKEY,X
        TAY
        LDA :PERL,Y
        STA :VPERL,X
        LDA :PERH,Y
        STA :VPERH,X
        ; Its name under its bar: NOTES + key * 3
        LDA :NK
        ASL
        ADC :NK
        TAY
        LDA :V3,X
        TAX
        LDA :NOTES,Y
        STA :NNAME,X
        LDA :NOTES+1,Y
        STA :NNAME+1,X
        LDA :NOTES+2,Y
        STA :NNAME+2,X
        LDX :NV
        JSR :BENT
        ; PLAY: voice, sample, the period, volume, pan, PERIOD, offset 0
        LDY :SLEN
        LDA #3
        JSR :PUT
        LDA :NV
        JSR :PUT
        LDA :CURS
        JSR :PUT
        LDA :BPL
        JSR :PUT
        LDA :BPH
        JSR :PUT
        LDA :VEL
        JSR :PUT
        LDX :NK
        LDA :KPAN,X
        JSR :PUT
        LDA #1
        JSR :PUT
        LDA #0
        JSR :PUT
        JSR :PUT
        JSR :PUT
        STY :SLEN
        LDX :NV
        RTS
;
; A byte added to SLIST at Y
:PUT    STA :SLIST,Y
        INY
        RTS
;
; Voice X let go: held, it fades
:RELEASE
        LDA :VSTAT,X
        CMP #1
        BNE :RL9
        INC :VSTAT,X
:RL9    RTS
;
; The voices whose sample ended (ENDED, until $FF): off
:ENDED  LDX :SX
        LDA :S_ENDED,X
        CMP #$FF
        BEQ :EN9
        CMP #8
        BCS :ENDED
        TAY
        LDA #0
        STA :VSTAT,Y
        STA :VVOL,Y
        BRA :ENDED
:EN9    RTS
;
; Each voice sounding: fading, its volume down 4 (at 0, off); the bend changed, its rate. A SET
; for what changed
:VOICES LDX #7
:VO1    LDA :VSTAT,X
        BEQ :VO7
        STZ :WHICH
        CMP #2
        BNE :VO3
        LDA :VVOL,X
        SEC
        SBC #4
        BCS :VO2
        LDA #0
:VO2    STA :VVOL,X
        BNE :VO25
        STZ :VSTAT,X
:VO25   LDA #2
        STA :WHICH
:VO3    LDA :BENDCH
        BEQ :VO4
        LDA :WHICH
        ORA #9
        STA :WHICH
:VO4    LDA :WHICH
        BEQ :VO7
        JSR :BENT
        ; SET: voice, which, the period, volume, pan (unused)
        LDY :SLEN
        LDA #4
        JSR :PUT
        TXA
        JSR :PUT
        LDA :WHICH
        JSR :PUT
        LDA :BPL
        JSR :PUT
        LDA :BPH
        JSR :PUT
        LDA :VVOL,X
        JSR :PUT
        LDA #0
        JSR :PUT
        STY :SLEN
:VO7    DEX
        BPL :VO1
        RTS
;
; Voice X's period, bent: BPL/BPH = its period * BFL/BFH(bend + 32) / 32768. X kept
:BENT   LDA :VPERL,X
        STA :BPL
        LDA :VPERH,X
        STA :BPH
        LDA :BEND
        BEQ :BT9
        CLC
        ADC #32
        TAY
        LDA :BFL,Y
        STA :FL
        LDA :BFH,Y
        STA :FH
        ; P3..P0 = BPH:BPL * FH:FL, shift and add, from the multiplier's low bit
        STZ :P2
        STZ :P3
        LDY #16
:BT1    LSR :FH
        ROR :FL
        BCC :BT2
        LDA :P2
        CLC
        ADC :BPL
        STA :P2
        LDA :P3
        ADC :BPH
        STA :P3
:BT2    ROR :P3
        ROR :P2
        ROR :P1
        ROR :P0
        DEY
        BNE :BT1
        ; / 32768: bits 15-30
        ASL :P1
        ROL :P2
        ROL :P3
        LDA :P2
        STA :BPL
        LDA :P3
        STA :BPH
:BT9    RTS
;
; ---- The screen ----
; The keys' glow: each key's level, the loudest of its voices sounding (volume / 4, 0-16); a key's
; palette entry (64 + key) written when its level changed, from GLOWW (white) or GLOWB (black)
:GLOW   LDX #35
:GL1    STZ :KLEV,X
        DEX
        BPL :GL1
        LDX #7
:GL2    LDA :VSTAT,X
        BEQ :GL3
        LDY :VKEY,X
        LDA :VVOL,X
        LSR
        LSR
        CMP :KLEV,Y
        BCC :GL3
        STA :KLEV,Y
:GL3    DEX
        BPL :GL2
        LDX #35
:GL4    LDA :KLEV,X
        CMP :KLAST,X
        BEQ :GL6
        STA :KLAST,X
        ; Y: the level * 3
        STA :TMP
        ASL
        ADC :TMP
        TAY
        TXA
        CLC
        ADC #64
        JSR :WPALIX
        LDA :KBLK,X
        BNE :GL5
        LDA :GLOWW,Y
        JSR :WPALDT
        LDA :GLOWW+1,Y
        JSR :WPALDT
        LDA :GLOWW+2,Y
        JSR :WPALDT
        BRA :GL6
:GL5    LDA :GLOWB,Y
        JSR :WPALDT
        LDA :GLOWB+1,Y
        JSR :WPALDT
        LDA :GLOWB+2,Y
        JSR :WPALDT
:GL6    DEX
        BPL :GL4
        RTS
;
; The bars: each voice's height, its volume * 3 / 4 (0-48) while sounding, else 0; up at once,
; down 2 a frame; BARL patched (FILL's height 48 - it, TILE's y 96 - it and height); its note
; bright while sounding, dim after
:BARS   LDX #7
:BA1    LDA #0
        LDY :VSTAT,X
        BEQ :BA2
        LDA :VVOL,X
        LSR
        CLC
        ADC :VVOL,X
        LSR
:BA2    STA :TMP
        CMP :VLEV,X
        BCS :BA4
        LDA :VLEV,X
        SEC
        SBC #2
        BCC :BA3
        CMP :TMP
        BCS :BA4
:BA3    LDA :TMP
:BA4    STA :VLEV,X
        STA :TMP
        LDY :BOFS,X
        LDA #48
        SEC
        SBC :TMP
        STA :BARL+7,Y
        LDA #96
        SEC
        SBC :TMP
        STA :BARL+13,Y
        LDA :TMP
        STA :BARL+17,Y
        LDA #161
        LDY :VSTAT,X
        BNE :BA5
        LDA #162
:BA5    LDY :TOFS,X
        STA :TXL+10,Y
        DEX
        BPL :BA1
        RTS
;
; The keys the //e's keyboard plays, lit under the keyboard (OCT's list)
:STRIP  LDA :OCT
        BNE :SP1
        LDA #<:STRIP0
        LDY #>:STRIP0
        JMP :RUN
:SP1    LDA #<:STRIP1
        LDY #>:STRIP1
        JMP :RUN
;
; ---- The sounds ----
; The list: the song's samples first (MODPLAYER there, a song loaded: its header from the card's
; RAM, each sample not empty, a name once), then the 3 built in. The first chosen
:MKINST STZ :NINST
        STZ :HASMP
        LDA :MPSIG
        CMP #$4D
        BNE :MI5
        LDA :MPSIG+1
        CMP #$50
        BNE :MI5
        JSR :DISPATCH
        .DB 8
        .DW :STP
        BCS :MI5
        LDA :ST+9
        AND #1
        BEQ :MI5
        INC :HASMP
        JSR :RDHDR
        ; Each of the 31 samples: PTR2 its 30 bytes (its name, 22; its length in words, high first)
        LDA #<:HDR
        STA :PTR2
        LDA #>:HDR
        STA :PTR2+1
        LDA #1
        STA :SNUM
:MI1    LDY #22
        LDA (:PTR2),Y
        INY
        ORA (:PTR2),Y
        BEQ :MI3
        JSR :MODNAME
        JSR :NEWNAME
        BCS :MI3
        LDA :SNUM
        JSR :ADDINST
:MI3    LDA :PTR2
        CLC
        ADC #30
        STA :PTR2
        BCC :MI4
        INC :PTR2+1
:MI4    INC :SNUM
        LDA :SNUM
        CMP #32
        BCC :MI1
        ; The built-in sounds: samples 40-42, their names from BNAMES
:MI5    LDX #0
:MI6    STX :CNT
        TXA
        ASL
        ASL
        ASL
        ASL
        TAY
        LDX #0
:MI7    LDA :BNAMES,Y
        STA :NBUF,X
        INY
        INX
        CPX #16
        BNE :MI7
        LDA :CNT
        CLC
        ADC #40
        JSR :ADDINST
        LDX :CNT
        INX
        CPX #3
        BNE :MI6
        STZ :CURI
        RTS
;
; The MOD's header, its samples' part (bytes 20-949), from the card's RAM to HDR
:RDHDR  LDX :SX
        LDA #20
        STA :S_ADRL,X
        STZ :S_ADRM,X
        STZ :S_ADRH,X
        LDA #<:HDR
        STA :PTR
        LDA #>:HDR
        STA :PTR+1
        LDA #<930
        STA :CL
        LDA #>930
        STA :CH
        LDY #0
:RH1    LDA :S_DATA,X
        STA (:PTR),Y
        INC :PTR
        BNE :RH2
        INC :PTR+1
:RH2    LDA :CL
        BNE :RH3
        DEC :CH
:RH3    DEC :CL
        LDA :CL
        ORA :CH
        BNE :RH1
        RTS
;
; The name of the sample at PTR2 to NBUF: after its last ":" or "/" (an Amiga's path), up to a 0,
; upper case, other characters spaces, 16 at most, spaces after; none: "SAMPLE nn"
:MODNAME
        ; TL: where it starts
        STZ :TL
        LDY #0
:MN1    LDA (:PTR2),Y
        BEQ :MN3
        CMP #$3A
        BEQ :MN2
        CMP #$2F
        BNE :MN25
:MN2    INY
        STY :TL
        DEY
:MN25   INY
        CPY #22
        BCC :MN1
:MN3    LDX #0
        LDY :TL
:MN4    CPY #22
        BCS :MN7
        LDA (:PTR2),Y
        BEQ :MN7
        AND #$7F
        CMP #$61
        BCC :MN5
        CMP #$7B
        BCS :MN5
        AND #$DF
:MN5    CMP #$20
        BCC :MN6
        CMP #$7F
        BCC :MN65
:MN6    LDA #$20
:MN65   STA :NBUF,X
        INY
        INX
        CPX #16
        BCC :MN4
:MN7    CPX #16
        BCS :MN8
        LDA #$20
        STA :NBUF,X
        INX
        BRA :MN7
:MN8    LDA :NBUF
        CMP #$20
        BNE :MN9
        LDX #6
:MN85   LDA :SMPTXT,X
        STA :NBUF,X
        DEX
        BPL :MN85
        ; Its number, 2 digits
        LDA :SNUM
        LDX #$30
:MN86   CMP #10
        BCC :MN87
        SBC #10
        INX
        BRA :MN86
:MN87   ORA #$30
        STA :NBUF+8
        STX :NBUF+7
:MN9    RTS
;
; C set: NBUF is the name of a sound already in the list
:NEWNAME
        LDA #<:INAMES
        STA :PTR
        LDA #>:INAMES
        STA :PTR+1
        LDX :NINST
        BEQ :NN9
:NN1    LDY #15
:NN2    LDA (:PTR),Y
        CMP :NBUF,Y
        BNE :NN3
        DEY
        BPL :NN2
        SEC
        RTS
:NN3    LDA :PTR
        CLC
        ADC #16
        STA :PTR
        BCC :NN4
        INC :PTR+1
:NN4    DEX
        BNE :NN1
:NN9    CLC
        RTS
;
; A sound added: sample A, its name NBUF
:ADDINST
        LDX :NINST
        STA :INSTS,X
        JSR :NAMEPTR
        LDY #15
:AI1    LDA :NBUF,Y
        STA (:PTR),Y
        DEY
        BPL :AI1
        INC :NINST
        RTS
;
; PTR: sound X's name, INAMES + X * 16
:NAMEPTR
        STZ :PTR+1
        TXA
        ASL
        ROL :PTR+1
        ASL
        ROL :PTR+1
        ASL
        ROL :PTR+1
        ASL
        ROL :PTR+1
        CLC
        ADC #<:INAMES
        STA :PTR
        LDA :PTR+1
        ADC #>:INAMES
        STA :PTR+1
        RTS
;
; The next sound, the previous (wrapping)
:NEXTI  LDA :CURI
        CLC
        ADC #1
        CMP :NINST
        BCC :NX1
        LDA #0
:NX1    STA :CURI
        BRA :SHOWINST
:PREVI  LDA :CURI
        BNE :PV1
        LDA :NINST
:PV1    SEC
        SBC #1
        STA :CURI
;
; The sound chosen: its sample, its name in the line "<  NAME  >"
:SHOWINST
        LDX :CURI
        LDA :INSTS,X
        STA :CURS
        JSR :NAMEPTR
        LDY #15
:SI1    LDA (:PTR),Y
        STA :ILINE+3,Y
        DEY
        BPL :SI1
        LDA #<:ILIST
        LDY #>:ILIST
        JMP :RUN
;
; ---- The mouse ----
; The AppleMouse: its ROM's ID bytes; MSLOT its slot (0: none), MCN $Cn, MN0 $n0; its firmware's
; entry points (their low bytes at $Cn12-$Cn19) put in the stubs' JMPs
:FINDMOUSE
        STZ :MSLOT
        LDX #7
:FM1    TXA
        ORA #$C0
        STA :PTR+1
        STZ :PTR
        LDY #3
:FM2    STY :CNT
        LDA :MIDOFS,Y
        TAY
        LDA (:PTR),Y
        LDY :CNT
        CMP :MIDVAL,Y
        BNE :FM3
        DEY
        BPL :FM2
        STX :MSLOT
        LDA :PTR+1
        STA :MCN
        STA :MSETJ+2
        STA :MREADJ+2
        STA :MCLMPJ+2
        STA :MINITJ+2
        TXA
        ASL
        ASL
        ASL
        ASL
        STA :MN0
        LDY #$12
        LDA (:PTR),Y
        STA :MSETJ+1
        LDY #$14
        LDA (:PTR),Y
        STA :MREADJ+1
        LDY #$17
        LDA (:PTR),Y
        STA :MCLMPJ+1
        LDY #$19
        LDA (:PTR),Y
        STA :MINITJ+1
        RTS
:FM3    DEX
        BNE :FM1
        RTS
:MIDOFS .DB $05, $07, $0B, $0C
:MIDVAL .DB $38, $18, $01, $20
;
; The firmware's calls: X $Cn, Y $n0, A kept; SETMOUSE (A the mode), READMOUSE, CLAMPMOUSE (A 0
; x, 1 y), INITMOUSE
:MSET   JSR :MXY
:MSETJ  JMP $C000
:MREAD  JSR :MXY
:MREADJ JMP $C000
:MCLAMP JSR :MXY
:MCLMPJ JMP $C000
:MINIT  JSR :MXY
:MINITJ JMP $C000
:MXY    LDX :MCN
        LDY :MN0
        RTS
;
; The mouse on, clamped to the screen: x 0-319, y 0-199 (the bounds in slot 0's holes)
:MSETUP LDA :MSLOT
        BEQ :MS9
        JSR :MINIT
        STZ :MXLO
        STZ :MXHI
        LDA #<319
        STA :MYLO
        LDA #>319
        STA :MYHI
        LDA #0
        JSR :MCLAMP
        STZ :MXLO
        STZ :MXHI
        LDA #199
        STA :MYLO
        STZ :MYHI
        LDA #1
        JSR :MCLAMP
        LDA #1
        JSR :MSET
:MS9    RTS
;
; Each frame: the mouse read, the pointer moved. The button down: on a key, its note (another key
; than the last, a new note: a glissando); off the keys, the note let go, and a press on the
; sound's line chooses another. Up: the note let go
:MOUSE  LDA :MSLOT
        BNE :MO0
        RTS
:MO0    JSR :MREAD
        LDY :MSLOT
        LDA :MXLO,Y
        STA :MXL
        STA :TABLE
        LDA :MXHI,Y
        STA :MXH
        STA :TABLE+1
        LDA :MYLO,Y
        STA :MY
        STA :TABLE+2
        LDA :MSTAT,Y
        BMI :MO2
        ; Up
        LDX :MHELDV
        BMI :MO1
        JSR :RELEASE
        LDA #$FF
        STA :MHELDV
:MO1    STZ :MBPREV
        LDA #$FF
        STA :MKEY
        RTS
:MO2    JSR :HITKEY
        BCS :MO5
        CMP :MKEY
        BEQ :MO8
        STA :MKEY
        LDX :MHELDV
        BMI :MO3
        JSR :RELEASE
        ; Its volume by the place on the key: 28 at the top to 63 at the bottom
:MO3    LDA :MY
        SEC
        SBC #110
        LSR
        CLC
        ADC #28
        STA :VEL
        LDA :MKEY
        JSR :NOTEON
        STX :MHELDV
        BRA :MO8
:MO5    LDX :MHELDV
        BMI :MO6
        JSR :RELEASE
        LDA #$FF
        STA :MHELDV
:MO6    LDA #$FF
        STA :MKEY
        LDA :MBPREV
        BNE :MO8
        LDA :MY
        CMP #20
        BCC :MO8
        CMP #36
        BCS :MO8
        LDA :MXH
        BNE :MO7
        LDA :MXL
        CMP #160
        BCS :MO7
        JSR :PREVI
        BRA :MO8
:MO7    JSR :NEXTI
:MO8    LDA #1
        STA :MBPREV
        RTS
;
; The key under the pointer (MXL/MXH, MY): A, C clear; C set, none. The white key w (x - 13) / 14,
; r the rest; above y 154 r 9-13 is the black key after w, r 0-3 the one before
:HITKEY LDA :MY
        CMP #110
        BCC :HKN
        CMP #182
        BCS :HKN
        LDA :MXL
        SEC
        SBC #13
        STA :TL
        LDA :MXH
        SBC #0
        STA :TH
        BCC :HKN
        LDX #0
:HK1    LDA :TH
        BNE :HK2
        LDA :TL
        CMP #14
        BCC :HK3
:HK2    LDA :TL
        SEC
        SBC #14
        STA :TL
        LDA :TH
        SBC #0
        STA :TH
        INX
        BRA :HK1
:HK3    CPX #21
        BCS :HKN
        LDA :MY
        CMP #154
        BCS :HKW
        LDA :TL
        CMP #9
        BCC :HK4
        LDA :WBLKR,X
        BEQ :HKW
        LDA :WKEY,X
        INC
        CLC
        RTS
:HK4    CMP #4
        BCS :HKW
        LDA :WBLKL,X
        BEQ :HKW
        LDA :WKEY,X
        DEC
        CLC
        RTS
:HKW    LDA :WKEY,X
        CLC
        RTS
:HKN    SEC
        RTS
;
; ---- The cards ----
; The video card's registers, a stub each (4 bytes: the access, RTS); A kept on a write, the
; flags set on a read; X and Y untouched. PATCHIO puts the slot X in their addresses: $C080-$C08F,
; slot 0's, become $C080 + slot * $10
:IO
:WMODE  STA :MODE
        RTS
:RVBL   LDA :VBL
        RTS
:WVBL   STA :VBL
        RTS
:WPALIX STA :PAL_IX
        RTS
:WPALDT STA :PAL_DAT
        RTS
:WCMDLO STA :CMD_LO
        RTS
:WCMDHI STA :CMD_HI
        RTS
:WGO    STA :GO
        RTS
:RGO    LDA :GO
        RTS
:NIO    EQU 9
;
; Bits 4-6 cleared first: run again, from another slot, it patches them right
:PATCHIO
        TXA
        ASL
        ASL
        ASL
        ASL
        STA :TMP
        LDY #0
:PIO    LDA :IO+1,Y
        AND #$8F
        ORA :TMP
        STA :IO+1,Y
        INY
        INY
        INY
        INY
        CPY #:NIO*4
        BCC :PIO
        RTS
;
; The video card's slot in X (C clear), C set without one: its ROM's ID bytes (the slots' ROMs
; on, SLOTCXROM, since MAIN)
:FINDCARD
        LDX #7
:SLOT   TXA
        ORA #$C0
        STA :PTR+1
        LDA #0
        STA :PTR
        LDY #5
:CHECK  STY :CNT
        LDA :IDOFS,Y
        TAY
        LDA (:PTR),Y
        LDY :CNT
        CMP :IDVALS,Y
        BNE :NOTIT
        DEY
        BPL :CHECK
        ; The $C800 space the card's again: a $C3xx read gave it to the //e's 80 columns
        ; (INTC8ROM), $CFFF frees it, a read of the card's $Cn00 takes it
        LDA $CFFF
        LDY #0
        LDA (:PTR),Y
        CLC
        RTS
:NOTIT  DEX
        BNE :SLOT
        SEC
        RTS
; Where they are in $Cn00-$CnFF, and their values: Pascal 1.1 protocol, class $A ID 1, "VC"
:IDOFS  .DB $05,$07,$0B,$0C,$F0,$F1
:IDVALS .DB $38,$18,$01,$A1,$56,$43
;
; The sound card: from slot 7 down, a VIA at $Cn00 (its T1 counting: two reads differ), then "SC"
; at $C08E + slot * $10; X its slot * $10, C clear; C set without one
:FINDSND
        LDX #7
:FS1    TXA
        ORA #$C0
        STA :FSR+2
        LDY #4
        JSR :FSR
        STA :TMP
        JSR :FSR
        CMP :TMP
        BEQ :FS2
        STX :CNT
        TXA
        ASL
        ASL
        ASL
        ASL
        TAX
        LDA :S_ID0,X
        CMP #$53
        BNE :FS3
        LDA :S_ID1,X
        CMP #$43
        BNE :FS3
        CLC
        RTS
:FS3    LDX :CNT
:FS2    DEX
        BNE :FS1
        SEC
        RTS
:FSR    LDA $C400,Y
        RTS
;
; The palette from PALETTE's blocks: the first entry, the count, then their red, green, blue
:SETPAL LDA #<:PALETTE
        STA :PTR
        LDA #>:PALETTE
        STA :PTR+1
:PBLK   LDY #0
        LDA (:PTR),Y
        JSR :WPALIX
        INY
        LDA (:PTR),Y
        BEQ :PDONE
        STA :CNT
:PENT   INY
        LDA (:PTR),Y
        JSR :WPALDT
        INY
        LDA (:PTR),Y
        JSR :WPALDT
        INY
        LDA (:PTR),Y
        JSR :WPALDT
        DEC :CNT
        BNE :PENT
        INY
        TYA
        CLC
        ADC :PTR
        STA :PTR
        BCC :PBLK
        INC :PTR+1
        BRA :PBLK
:PDONE  RTS
;
; ---- The lists ----
; The sound card's first: the built-in waves to its RAM at $F0000 (the song's at 0, far below),
; SAMPLE 40-42 (32 frames each, looped), the mixer (the voices at 144: 8 of them don't clip)
:SINIT  .DB 1
        .DB $00, $00, $0F
        .DW :WAVES, 96
        .DB 2, 40, $00, $00, $0F, 32, 0, 0, 0, 0, 0, 32, 0, 0, 0
        .DB 2, 41, $20, $00, $0F, 32, 0, 0, 0, 0, 0, 32, 0, 0, 0
        .DB 2, 42, $40, $00, $0F, 32, 0, 0, 0, 0, 0, 32, 0, 0, 0
        .DB 6, 255, 255, 144, 0, 0, 0, 255, 255, 255
        .DB 0
; Its last: the voices stopped, the mixer as at power on
:SQUIT  .DB 5, $FF, $FF, $FF, $FF
        .DB 6, 255, 255, 255, 0, 0, 0, 255, 255, 255
        .DB 0
; The video card's last: the sprites hidden (the table cleared)
:QUITLIST
        .DB 9, 0, 64
        .DW :TABLE
        .DB 0
; The sound's line (its name patched), under the title
:ILIST  .DB 12
        .DW 72, 24, :ILINE
        .DB 22, $FF, 8, 167, 0, 0
        .DB 0
; The keys typed (OCT 0: C-1 to E-3, its whites 0-16; OCT 1: C-2 to B-3, 7-20), lit under them
:STRIP0 .DB 1
        .DW 13, 184, 293, 2
        .DB 160
        .DB 1
        .DW 13, 184, 237, 2
        .DB 166
        .DB 0
:STRIP1 .DB 1
        .DW 13, 184, 293, 2
        .DB 160
        .DB 1
        .DW 111, 184, 195, 2
        .DB 166
        .DB 0
; Texts
:TITLE  .STR "THE SAMPLED KEYBOARD"
:HINT   .STR "TAB OR A CLICK: ANOTHER SOUND  ESC: QUIT"
:HELP   .STR "Z-/ Q-P OR THE MOUSE  <- -> BEND  UP DOWN OCT"
:SMPTXT .STR "SAMPLE "
; The built-in sounds' names
:BNAMES .STR "ORGAN           "
        .STR "SAWTOOTH        "
        .STR "FLUTE           "
; The first: the display at 0, 0; the cycling stopped; the sprites hidden; the screen black; the
; pointer's image (VRAM 0, 200), the bars' gradient (a column at 300, 200); the texts; the
; keyboard's bed, the sound line's brackets; then the keys (KEYFILLS, its END the list's)
:SETUP  .DB 7
        .DW 0, 0
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
        .DB 9, 0, 64
        .DW :TABLE
        .DB 1
        .DW 0, 0, 320, 200
        .DB 0
        .DB 6
        .DW 0, 200, 8, 11, :PTRIMG, 8
        .DB 6
        .DW 300, 200, 1, 48, :VUCOL, 1
        .DB 12
        .DW 80, 6, :TITLE
        .DB 20, $FF, 8, 165, 0, 0
        .DB 12
        .DW 20, 36, :HINT
        .DB 40, $FF, 7, 162, 0, 0
        .DB 12
        .DW 3, 190, :HELP
        .DB 45, $FF, 7, 161, 0, 0
        .DB 1
        .DW 9, 108, 302, 80
        .DB 160
; The keys: a FILL each, colour 64 + its semitone (C-1 0 ... B-3 35); the white ones, then the
; black ones over them
:KEYFILLS
        .DB 1
        .DW 13, 110, 13, 72
        .DB 64
        .DB 1
        .DW 27, 110, 13, 72
        .DB 66
        .DB 1
        .DW 41, 110, 13, 72
        .DB 68
        .DB 1
        .DW 55, 110, 13, 72
        .DB 69
        .DB 1
        .DW 69, 110, 13, 72
        .DB 71
        .DB 1
        .DW 83, 110, 13, 72
        .DB 73
        .DB 1
        .DW 97, 110, 13, 72
        .DB 75
        .DB 1
        .DW 111, 110, 13, 72
        .DB 76
        .DB 1
        .DW 125, 110, 13, 72
        .DB 78
        .DB 1
        .DW 139, 110, 13, 72
        .DB 80
        .DB 1
        .DW 153, 110, 13, 72
        .DB 81
        .DB 1
        .DW 167, 110, 13, 72
        .DB 83
        .DB 1
        .DW 181, 110, 13, 72
        .DB 85
        .DB 1
        .DW 195, 110, 13, 72
        .DB 87
        .DB 1
        .DW 209, 110, 13, 72
        .DB 88
        .DB 1
        .DW 223, 110, 13, 72
        .DB 90
        .DB 1
        .DW 237, 110, 13, 72
        .DB 92
        .DB 1
        .DW 251, 110, 13, 72
        .DB 93
        .DB 1
        .DW 265, 110, 13, 72
        .DB 95
        .DB 1
        .DW 279, 110, 13, 72
        .DB 97
        .DB 1
        .DW 293, 110, 13, 72
        .DB 99
        .DB 1
        .DW 22, 110, 9, 44
        .DB 65
        .DB 1
        .DW 36, 110, 9, 44
        .DB 67
        .DB 1
        .DW 64, 110, 9, 44
        .DB 70
        .DB 1
        .DW 78, 110, 9, 44
        .DB 72
        .DB 1
        .DW 92, 110, 9, 44
        .DB 74
        .DB 1
        .DW 120, 110, 9, 44
        .DB 77
        .DB 1
        .DW 134, 110, 9, 44
        .DB 79
        .DB 1
        .DW 162, 110, 9, 44
        .DB 82
        .DB 1
        .DW 176, 110, 9, 44
        .DB 84
        .DB 1
        .DW 190, 110, 9, 44
        .DB 86
        .DB 1
        .DW 218, 110, 9, 44
        .DB 89
        .DB 1
        .DW 232, 110, 9, 44
        .DB 91
        .DB 1
        .DW 260, 110, 9, 44
        .DB 94
        .DB 1
        .DW 274, 110, 9, 44
        .DB 96
        .DB 1
        .DW 288, 110, 9, 44
        .DB 98
        .DB 0
; The white keys: their semitones; a black key to their right (1), to their left (1)
:WKEY
        .DB 0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21, 23, 24, 26, 28, 29, 31, 33, 35
:WBLKR
        .DB 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0
:WBLKL
        .DB 0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1
; A key: black (1) or white (0)
:KBLK
        .DB 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0
        .DB 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0
        .DB 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0
; The keys' Amiga periods (ProTracker's, finetune 0: C-1 856 ... B-3 113), low and high bytes
:PERL
        .DB 88, 40, 250, 208, 166, 128, 92, 58, 26, 252, 224, 197
        .DB 172, 148, 125, 104, 83, 64, 46, 29, 13, 254, 240, 226
        .DB 214, 202, 190, 180, 170, 160, 151, 143, 135, 127, 120, 113
:PERH
        .DB 3, 3, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1
        .DB 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
        .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
; The keys' pans: 8 + 7 a semitone, left to right
:KPAN
        .DB 8, 15, 22, 29, 36, 43, 50, 57, 64, 71, 78, 85
        .DB 92, 99, 106, 113, 120, 127, 134, 141, 148, 155, 162, 169
        .DB 176, 183, 190, 197, 204, 211, 218, 225, 232, 239, 246, 253
; The keys' names, 3 characters each
:NOTES
        .STR "C-1C#1D-1D#1E-1F-1F#1G-1G#1A-1A#1B-1"
        .STR "C-2C#2D-2D#2E-2F-2F#2G-2G#2A-2A#2B-2"
        .STR "C-3C#3D-3D#3E-3F-3F#3G-3G#3A-3A#3B-3"
; The bend's factors, 1/16 semitone a step, -32 (2 semitones down) to +32 (up): the period times
; 2^(-bend/192), in 1/32768ths; low bytes, then high
:BFL
        .DB 173, 40, 164, 33, 158, 27, 153, 23, 150, 21, 149, 21, 149
        .DB 23, 152, 26, 156, 31, 163, 39, 171, 47, 181, 58, 192, 71
        .DB 206, 85, 221, 101, 237, 119, 0, 138, 20, 159, 42, 182, 66
        .DB 206, 91, 232, 118, 4, 147, 34, 177, 65, 209, 97, 242, 132
        .DB 21, 168, 58, 205, 96, 244, 136, 29, 178, 71, 221, 115, 9
:BFH
        .DB 143, 143, 142, 142, 141, 141, 140, 140, 139, 139, 138, 138, 137
        .DB 137, 136, 136, 135, 135, 134, 134, 133, 133, 132, 132, 131, 131
        .DB 130, 130, 129, 129, 128, 128, 128, 127, 127, 126, 126, 125, 125
        .DB 124, 124, 123, 123, 123, 122, 122, 121, 121, 120, 120, 119, 119
        .DB 119, 118, 118, 117, 117, 116, 116, 116, 115, 115, 114, 114, 114
; The built-in sounds' waves: a cycle of 32 frames each, 8-bit signed, looped: an organ (the
; harmonics 1-4, 6, 8), a sawtooth (its first 12), a flute (a sine, a touch of 2 and 3)
:WAVES
        .DB 0, 81, 110, 101, 95, 90, 70, 48, 41, 41, 34, 34, 40, 28, 248, 232
        .DB 0, 24, 8, 228, 216, 222, 222, 215, 215, 208, 186, 166, 161, 155, 146, 175
        .DB 0, 110, 90, 79, 84, 66, 67, 59, 49, 49, 36, 33, 27, 17, 16, 5
        .DB 0, 251, 240, 239, 229, 223, 220, 207, 207, 197, 189, 190, 172, 177, 166, 146
        .DB 0, 30, 57, 80, 96, 106, 110, 110, 106, 99, 91, 81, 69, 55, 38, 20
        .DB 0, 236, 218, 201, 187, 175, 165, 157, 150, 146, 146, 150, 160, 176, 199, 226
; The keys' glow, 17 steps (the voice's volume / 4): white keys, then black ones, red green blue
:GLOWW
        .DB 232, 232, 222, 233, 226, 210, 235, 220, 198, 236, 215, 186
        .DB 238, 209, 174, 239, 203, 162, 241, 198, 150, 242, 192, 138
        .DB 244, 186, 126, 245, 180, 114, 246, 174, 102, 248, 169, 90
        .DB 249, 163, 78, 251, 157, 66, 252, 152, 54, 254, 146, 42
        .DB 255, 140, 30
:GLOWB
        .DB 26, 26, 32, 39, 31, 31, 53, 36, 30, 66, 42, 30
        .DB 80, 47, 29, 93, 52, 28, 106, 58, 28, 120, 63, 27
        .DB 133, 68, 26, 146, 73, 25, 160, 78, 24, 173, 84, 24
        .DB 186, 89, 23, 200, 94, 22, 213, 100, 22, 227, 105, 21
        .DB 240, 110, 20
; The bars' gradient: entries 112 (green, the bottom) to 127 (red, the top), 3 rows each, top
; to bottom
:VUCOL
        .DB 127, 127, 127, 126, 126, 126, 125, 125, 125, 124, 124, 124, 123, 123, 123, 122
        .DB 122, 122, 121, 121, 121, 120, 120, 120, 119, 119, 119, 118, 118, 118, 117, 117
        .DB 117, 116, 116, 116, 115, 115, 115, 114, 114, 114, 113, 113, 113, 112, 112, 112
; PALETTE: blocks of the first entry, the count, then their red, green, blue; a count of 0 ends it
:PALETTE
; 0: the background
        .DB 0, 1, 0, 0, 0
; 112-127: the bars
        .DB 112, 16
        .DB 40, 190, 60, 65, 193, 57, 91, 197, 55, 116, 200, 52
        .DB 141, 203, 49, 167, 207, 47, 192, 210, 44, 217, 213, 41
        .DB 231, 204, 40, 232, 182, 40, 233, 160, 40, 235, 138, 40
        .DB 236, 116, 40, 237, 94, 40, 239, 72, 40, 240, 50, 40
; 160 the keyboard's bed, 161 a text, 162 dim, 163-164 the pointer (white, black), 165 the title,
; 166 the keys typed, 167 the sound's name
        .DB 160, 8
        .DB 44, 44, 54, 236, 236, 236, 96, 96, 110, 255, 255, 255
        .DB 0, 0, 0, 255, 196, 60, 70, 190, 250, 120, 225, 255
        .DB 0, 0
; The pointer, 8x11: 164 its outline, 163 inside, 0 left out
:PTRIMG
        .DB 164, 0, 0, 0, 0, 0, 0, 0
        .DB 164, 164, 0, 0, 0, 0, 0, 0
        .DB 164, 163, 164, 0, 0, 0, 0, 0
        .DB 164, 163, 163, 164, 0, 0, 0, 0
        .DB 164, 163, 163, 163, 164, 0, 0, 0
        .DB 164, 163, 163, 163, 163, 164, 0, 0
        .DB 164, 163, 163, 163, 163, 163, 164, 0
        .DB 164, 163, 163, 163, 163, 163, 163, 164
        .DB 164, 163, 163, 164, 164, 164, 164, 164
        .DB 164, 163, 164, 0, 0, 0, 0, 0
        .DB 164, 164, 0, 0, 0, 0, 0, 0
; Each frame's: the pointer (sprite 0); a bar a voice, at x 32 + 32v: FILL black above it
; (from y 48), TILE the gradient's column below (rows 48-95: 48 is the tile's height, TILE's
; anchor); the voices' notes under them (TEXT, 3 characters)
:FRAMELIST
        .DB 9, 0, 1
        .DW :TABLE
:BARL
        .DB 1
        .DW 32, 48, 24, 48
        .DB 0
        .DB 2
        .DW 32, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 64, 48, 24, 48
        .DB 0
        .DB 2
        .DW 64, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 96, 48, 24, 48
        .DB 0
        .DB 2
        .DW 96, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 128, 48, 24, 48
        .DB 0
        .DB 2
        .DW 128, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 160, 48, 24, 48
        .DB 0
        .DB 2
        .DW 160, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 192, 48, 24, 48
        .DB 0
        .DB 2
        .DW 192, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 224, 48, 24, 48
        .DB 0
        .DB 2
        .DW 224, 96, 24, 0, 300, 200
        .DB 1, 48
        .DB 1
        .DW 256, 48, 24, 48
        .DB 0
        .DB 2
        .DW 256, 96, 24, 0, 300, 200
        .DB 1, 48
:TXL
        .DB 12
        .DW 32, 99, :NNAME+0
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 64, 99, :NNAME+3
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 96, 99, :NNAME+6
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 128, 99, :NNAME+9
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 160, 99, :NNAME+12
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 192, 99, :NNAME+15
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 224, 99, :NNAME+18
        .DB 3, $FF, 8, 162, 0, 0
        .DB 12
        .DW 256, 99, :NNAME+21
        .DB 3, $FF, 8, 162, 0, 0
        .DB 0
; A voice's place in BARL (25 bytes each) and in TXL (13 each); its name's in NNAME
:BOFS   .DB 0, 25, 50, 75, 100, 125, 150, 175
:TOFS   .DB 0, 13, 26, 39, 52, 65, 78, 91
:V3     .DB 0, 3, 6, 9, 12, 15, 18, 21
; The //e's keys ($20-$5F, upper case): their semitones above the octave's C ($FF: no note).
; Z S X D C V G B H N J M , L . ; / the lower octave, Q 2 W 3 E R 5 T 6 Y 7 U I 9 O 0 P the next
:KEYMAP
        .DB 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 12, 255, 14, 16
        .DB 27, 255, 13, 15, 255, 18, 20, 22, 255, 25, 255, 15, 255, 255, 255, 255
        .DB 255, 255, 7, 4, 3, 16, 255, 6, 8, 24, 10, 255, 13, 11, 9, 26
        .DB 28, 12, 17, 1, 19, 23, 5, 14, 2, 21, 0, 255, 255, 255, 255, 255
.

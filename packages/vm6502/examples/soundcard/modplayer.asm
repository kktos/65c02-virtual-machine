asm $2000
; MODPLAYER: a MOD player for the sound card (docs/apple2/SOUNDCARD.md), a library under ProDOS's BASIC.SYSTEM,
; in the //e's aux memory. The 6502 runs the song, the card plays its voices, as the Amiga's 68000 and its Paula
; did. ProTracker's 4-channel MODs (M.K.), 31 samples, read from a ProDOS disk into the card's RAM.
;
; Assemble at $2000 and BSAVE MODPLAYER using the reported length. The installer selects the layout
; for BASIC.SYSTEM or Applesoft2. PLAY.MOD sets HIMEM below the player.
; The installer copies the player to aux memory, disconnects ProDOS's /RAM and allocates its interrupt
; handler once. Installing again stops the song. BERR is 0 on success, $FA without aux memory,
; $FE without a sound card, or a ProDOS error.
;
; JSR BRIDGE / .DB command / .DW parameters (a byte count, then the bytes): C set, A the error.
;   $01 LOAD (pathname length, pathname, then optional main progress hook address), $02 START,
;   $03 STOP, $04 PAUSE, $05 RESUME, $06 SETPOS (position), $07 MUTE (channel mask),
;   $08 STATUS (40-byte reply), $09 XCALL (aux address), $0A STEP, $0B CATALOG (pathname,
;   auxiliary destination and maximum entries).
; From BASIC, POKE the parameters at BRIDGE+$20 and the command at BRIDGE+9, CALL BRIDGE+6,
; then PEEK BRIDGE+$10 for the error. The Applesoft2 BASIC entry also accepts $0C (call a two-byte main
; address with IRQs enabled) and $0D (wait for a key with IRQs enabled). Applesoft2 normally
; masks IRQs while interpreting BASIC. These calls and XCALL let the music advance in native code.
;
; The memory: BASIC.SYSTEM uses main $9000-$99FF, with the bridge at $9800. Applesoft2 uses
; main $8700-$91FF, with the bridge at $9000. The bridge is also copied to aux memory at the
; same address. The player runs at aux $0800-$1EFF in either layout.
;
; LOAD: the pathname made full (ProDOS's prefix, or the last device's volume, in front of a partial one:
; BASIC.SYSTEM leaves the prefix empty), the file read through the MLI, 512 bytes at a time, each part UPLOADed to
; the card's RAM after the one before (in the main memory, the bridge's way there and back); then, in the aux,
; the song's samples defined (SAMPLE).
; START: the Mockingboard's first VIA (on the card) interrupting at the song's tempo (T1, free-running: 50 Hz at
; 125 BPM). Each interrupt is a tick (ProDOS's handler the bridge's, the bridge going to the aux for it): on the
; first of a row (every SPEED ticks), the row's 4 notes read from the card's RAM through its DATA port (its ADDR
; saved and put back: a program reads the card's RAM, the song playing); then the effects; then one command list
; for the 4 voices (PLAY a note, else SET its period, volume, pan), run by GO. The periods go to the card as they
; are (Amiga periods: PLAY / SET's PERIOD): no division here.
;
; The effects: 0 arpeggio, 1 / 2 portamento, 3 tone portamento, 4 vibrato, 5 / 6 those with a volume slide, 8 pan
; (the card's: 0 left, $80 the centre, $FF right), 9 sample offset, A volume slide, B position jump, C volume,
; D pattern break, E1 / E2 fine portamento, E6 pattern loop, E9 retrigger, EA / EB fine volume slide, EC note cut,
; ED note delay, EE pattern delay, F speed / tempo. Not: 7 tremolo, E3 E4 E5 E7 EF. The song loops at its end.
; Its channels on the card's voices 0-3, panned as the Amiga's (left, right, right, left), not fully.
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
:C_UPLOAD EQU $01
:C_SAMPLE EQU $02
:C_PLAY EQU $03
:C_SET EQU $04
:C_STOP EQU $05
; ProDOS's MLI: its calls
:MLI EQU $BF00
:M_ALLOC EQU $40
:M_OPEN EQU $C8
:M_READ EQU $CA
:M_CLOSE EQU $CC
:M_GETEOF EQU $D1
:M_PREFIX EQU $C7
:M_ONLINE EQU $C5
; Its global page: the last device used, the devices (their count - 1, their list), slot 3 drive 2's driver
; (/RAM's), no device's, the machine
:DEVNUM EQU $BF30
:DEVCNT EQU $BF31
:DEVLST EQU $BF32
:NODEV EQU $BF10
:DEVADR32 EQU $BF26
:INTTABLE EQU $BF80
:MACHID EQU $BF98
; The errors: ProDOS's (past the file's end, a bad pathname, no volume); the library's
:E_EOF EQU $4C
:E_PATH EQU $40
:E_NOVOL EQU $45
:E_BADCMD EQU $01
:E_COUNT EQU $04
:E_NORUNTIME EQU $F7
:E_NOTMOD EQU $F8
:E_NOAUX EQU $FA
:E_POS EQU $FB
:E_NOLOAD EQU $FC
:E_TOOBIG EQU $FD
:E_NOCARD EQU $FE
; The //e's switches: INTCXROM read, off (the slots' ROMs, the VIA at $Cn00), on; RAMRD / RAMWRT main, aux; RAMRD
:RDCXROM EQU $C015
:SLOTCXROM EQU $C006
:INTCXROM EQU $C007
:RAMRDM EQU $C002
:RAMRDA EQU $C003
:RAMWRM EQU $C004
:RAMWRA EQU $C005
:RDRAMRD EQU $C013
:RDALTZP EQU $C016
:KBD EQU $C000
:KBDSTRB EQU $C010
:A2CODE EQU $8700
:A2DISPATCH EQU $BD00
:A2WORKSPACE EQU 1
:A2CALLMAIN EQU 3
:K_MAINCALL EQU $0C
:K_WAITKEY EQU $0D
; Where the parts go: the main stub's code, the bridge (main and aux), the aux code
:BRIDGE EQU $9800
:A2BRIDGE EQU $9000
:PAGEDELTA EQU $08
:MAINCODE EQU :BRIDGE-$400
:AUXCODE EQU $0800
; The main memory's: the MLI's buffer (1K, page aligned), the part read, the full pathname OPEN gets (64 at most;
; ON_LINE's 16 bytes too)
:IOBUF EQU :BRIDGE-$800
:RBUF EQU :BRIDGE-$200
:RLEN EQU $0200
:DIRPAGE EQU :BRIDGE-$300
:FULL EQU :DIRPAGE+$BC
; The bridge's parameters (both banks): their count, then them; LOAD's pathname after its count
:BERR EQU :BRIDGE+$10
:BASICCMD EQU :BRIDGE+9
:PBUF EQU :BRIDGE+$20
:PATH EQU :PBUF+1
:MPSIG EQU :BRIDGE+$12
:HANDLER EQU :BRIDGE+$14
; The installer's zero page (free under BASIC): the copy's source, destination, length
:SRC EQU $06
:DST EQU $08
:LEN EQU $EB
;
; The aux memory's variables
:ORDERS EQU $1C00
:NOTES EQU $1C80
:LIST EQU $1C90
; The samples (1-31): length, finetune, volume, loop start, loop length (lengths in words)
:SLENLO EQU $1CC0
:SLENHI EQU $1CE0
:SFINE EQU $1D00
:SVOL EQU $1D20
:SLSLO EQU $1D40
:SLSHI EQU $1D60
:SLLLO EQU $1D80
:SLLHI EQU $1DA0
; The channels (0-3), from $1DC0 to $1E03 (the others in STATUS)
:CHANNELS EQU $1DC0
:CPERLO EQU $1DC0
:CPERHI EQU $1DC4
:CPAN EQU $1DC8
:CFINE EQU $1DCC
:CNOTE EQU $1DD0
:CTRIG EQU $1DD4
:CTGTLO EQU $1DD8
:CTGTHI EQU $1DDC
:CPSPD EQU $1DE0
:CVIBPOS EQU $1DE4
:CVIBSPD EQU $1DE8
:CVIBDEP EQU $1DEC
:COFFS EQU $1DF0
:COFFNOW EQU $1DF4
:CDELAY EQU $1DF8
:CDLYLO EQU $1DFC
:CDLYHI EQU $1E00
; The song's, from $1E20
:TMP EQU $1E20
:T2 EQU $1E22
:PLO EQU $1E25
:PHI EQU $1E26
:EX EQU $1E27
:ARPM EQU $1E28
:SADR EQU $1E2A
:LATLO EQU $1E2D
:LATHI EQU $1E2E
:BREAKF EQU $1E2F
:BRKROW EQU $1E30
:JMPPOS EQU $1E31
:LOOPJMP EQU $1E32
:LOOPROW EQU $1E33
:LOOPCNT EQU $1E34
:PATDLY EQU $1E35
:INDELAY EQU $1E36
; INTCXROM as a call found it (bit 7: the //e's internal ROM in $C100-$CFFF); the handler's own temporary
:CXSAVE EQU $1E37
:ITMP EQU $1E38
; STATUS's 40 bytes, the variables themselves: the song's, then each channel's
:STAT EQU $1E40
:POS EQU $1E40
:ROW EQU $1E41
:TICK EQU $1E42
:SPEED EQU $1E43
:BPM EQU $1E44
:PATTERN EQU $1E45
:SONGLEN EQU $1E46
:NPAT EQU $1E47
:ROWSEQ EQU $1E48
:SFLAGS EQU $1E49
:MUTED EQU $1E4A
:SLOTX EQU $1E4B
:CSMP EQU $1E4C
:CVOL EQU $1E50
:COUTLO EQU $1E54
:COUTHI EQU $1E58
:CEFF EQU $1E5C
:CPAR EQU $1E60
:CHITS EQU $1E64
; CATALOG's: the most entries, their count, the block's entries left
:CMAX EQU $1E68
:CCNT EQU $1E69
:CI EQU $1E6A
; LOAD's: the file's signature (4)
:SIG EQU $1E6C
;
; ---- The installer, at $2000 (BRUN) ----
; BRUN enters on the main stack in both systems. Identify the Applesoft2 stub's three JMP
; entries, then check the BASIC Workspace service before touching the destination range.
:INSTALL CLD
 LDY #0
 LDA :A2DISPATCH
 CMP #$4C
 BNE :INLAYOUT
 LDA :A2DISPATCH+2
 CMP #>:A2DISPATCH
 BNE :INLAYOUT
 LDA :A2DISPATCH+3
 CMP #$4C
 BNE :INLAYOUT
 LDA :A2DISPATCH+6
 CMP #$4C
 BNE :INLAYOUT
 JSR :A2DISPATCH
 .DB :A2WORKSPACE
 BCS :INBOUNDS
 CPX #>(:A2BRIDGE+$200)
 BCC :INBOUNDS
 LDY #1
:INLAYOUT STY :A2MODE
 CPY :IMGMODE
 BEQ :INMEM
 ; Convert the page-aligned address operands in the installer and the images.
 ; BRUN reloads them, but the same image can also be called again directly.
 STY :IMGMODE
 LDA #$100-:PAGEDELTA
 CPY #1
 BEQ :INADJUST
 LDA #:PAGEDELTA
:INADJUST STA :RDELTA
 JSR :RELOCATE
 BRA :INMEM
:INBOUNDS LDA #:E_NORUNTIME
 SEC
 RTS
:INMEM LDA :MACHID
 AND #$30
 CMP #$30
 BEQ :IN1
 LDA #:E_NOAUX
 BRA :INERR
:IN1 JSR :ICXOFF
 JSR :IFIND
 PHP
 JSR :ICXBACK
 PLP
 BCC :IN2
 LDA #:E_NOCARD
:INERR STA :BERR
 RTS
; Reuse a registration only while ProDOS still points to this bridge. A warm boot can leave
; the bridge in memory while resetting the interrupt table.
:IN2 STX :ISLOT
 STZ :IINT
 LDX #0
:INIRQ LDA :INTTABLE,X
 CMP #3
 BNE :INNEXT
 LDA :INTTABLE+1,X
:RI02 CMP #>:BRIDGE
 BEQ :INREUSE
:INNEXT INX
 INX
 CPX #8
 BCC :INIRQ
 BRA :IN3
:INREUSE TXA
 LSR A
 INC A
 STA :IINT
:RI03 LDA :MPSIG
 CMP #$4D
 BNE :IN3
:RI04 LDA :MPSIG+1
 CMP #$50
 BNE :IN3
:RI05 JSR :DISPATCH
 .DB $03
 .DW :INOPARM
; The main stub, the bridge in both banks, the aux code
:IN3 LDA :A2MODE
 BEQ :INMAIN
 LDA #<:A2IMG
 STA :SRC
 LDA #>:A2IMG
 STA :SRC+1
 STZ :DST
 LDA #>:A2CODE
 STA :DST+1
 LDA #<(:A2END-:A2IMG)
 STA :LEN
 STZ :LEN+1
 CLC
 JSR :ICOPY
:INMAIN LDA #<:MAINIMG
 STA :SRC
 LDA #>:MAINIMG
 STA :SRC+1
 LDA #<:MAINCODE
 STA :DST
:RI06 LDA #>:MAINCODE
 STA :DST+1
 LDA #<(:MAINEND-:MAINIMG)
 STA :LEN
 LDA #>(:MAINEND-:MAINIMG)
 STA :LEN+1
 CLC
 JSR :ICOPY
 CLC
 JSR :IBRIDGE
 SEC
 JSR :IBRIDGE
 LDA :A2MODE
 BEQ :INAUX
 LDA #$4C
:RI07 STA :BRIDGE+6
 LDA #<:BASICCALL
:RI08 STA :BRIDGE+7
 LDA #>:BASICCALL
:RI09 STA :BRIDGE+8
:INAUX LDA #<:AUXIMG
 STA :SRC
 LDA #>:AUXIMG
 STA :SRC+1
 LDA #<:AUXCODE
 STA :DST
 LDA #>:AUXCODE
 STA :DST+1
 LDA #<(:AUXEND-:AUXIMG)
 STA :LEN
 LDA #>(:AUXEND-:AUXIMG)
 STA :LEN+1
 SEC
 JSR :ICOPY
; The interrupt handler: the bridge's, given to ProDOS once
 LDA :IINT
 BNE :IN4
 JSR :MLI
 .DB :M_ALLOC
 .DW :P_ALLOC
 BCC :IN3A
 JMP :INERR
:IN3A LDA :P_ALLOC+1
:IN4 STA :HANDLER
 JSR :INORAM
; The slot: the stub's, then the aux code's (INIT, through the bridge)
 LDA :ISLOT
:RI11 STA :MSLOT
 STA :IPARM+1
:RI12 JSR :DISPATCH
 .DB $80
 .DW :IPARM
 LDA #0
:RI13 STA :BERR
 RTS
; The bridge's image to BRIDGE, in the main memory (C clear) or the aux (C set)
:IBRIDGE LDA #<:BRIDGEIMG
 STA :SRC
 LDA #>:BRIDGEIMG
 STA :SRC+1
 LDA #<:BRIDGE
 STA :DST
:RI14 LDA #>:BRIDGE
 STA :DST+1
 LDA #<(:BRIDGEEND-:BRIDGEIMG)
 STA :LEN
 LDA #>(:BRIDGEEND-:BRIDGEIMG)
 STA :LEN+1
; LEN bytes from SRC to DST, in the main memory (C clear) or the aux (C set): RAMWRT aux, the reads the main's
:ICOPY BCC :CO1
 STA :RAMWRA
:CO1 LDA :LEN
 ORA :LEN+1
 BEQ :CO9
 LDA (:SRC)
 STA (:DST)
 INC :SRC
 BNE :CO2
 INC :SRC+1
:CO2 INC :DST
 BNE :CO3
 INC :DST+1
:CO3 LDA :LEN
 BNE :CO4
 DEC :LEN+1
:CO4 DEC :LEN
 BRA :CO1
:CO9 STA :RAMWRM
 RTS
; /RAM (slot 3 drive 2) disconnected: taken out of the devices' list, its driver no device's
:INORAM LDA :DEVADR32
 CMP :NODEV
 BNE :RM1
 LDA :DEVADR32+1
 CMP :NODEV+1
 BEQ :RM9
:RM1 LDX :DEVCNT
:RM2 LDA :DEVLST,X
 AND #$F0
 CMP #$B0
 BEQ :RM3
 DEX
 BPL :RM2
 RTS
:RM3 CPX :DEVCNT
 BCS :RM4
 LDA :DEVLST+1,X
 STA :DEVLST,X
 INX
 BRA :RM3
:RM4 DEC :DEVCNT
 LDA :NODEV
 STA :DEVADR32
 LDA :NODEV+1
 STA :DEVADR32+1
:RM9 RTS
; INTCXROM saved, then off; put back as it was
:ICXOFF LDA :RDCXROM
 STA :ICXSAVE
 STA :SLOTCXROM
 RTS
:ICXBACK BIT :ICXSAVE
 BPL :ICX1
 STA :INTCXROM
:ICX1 RTS
; The card: from slot 7 down, a VIA at $Cn00 (its T1 counting: two reads differ), then "SC" at $C08E + slot * $10;
; X its slot * $10, C clear
:IFIND LDX #7
:IF1 TXA
 ORA #$C0
 STA :IVIAR+2
 LDY #$04
 JSR :IVIAR
 STA :ITMP0
 JSR :IVIAR
 CMP :ITMP0
 BEQ :IF2
 STX :ITMP0
 TXA
 ASL A
 ASL A
 ASL A
 ASL A
 TAX
 LDA :ID0,X
 CMP #$53
 BNE :IF3
 LDA :ID1,X
 CMP #$43
 BNE :IF3
 CLC
 RTS
:IF3 LDX :ITMP0
:IF2 DEX
 BNE :IF1
 SEC
 RTS
:IVIAR LDA $C400,Y
 RTS
:A2MODE .DB 0
:IMGMODE .DB 0
:RDELTA .DB 0
:ISLOT .DB 0
:IINT .DB 0
:ITMP0 .DB 0
:ICXSAVE .DB 0
:P_ALLOC .DB 2,0
:RI15 .DW :BRIDGE+3
:IPARM .DB 1,0
:INOPARM .DB 0
;
; Each table entry points to the high byte of an address that follows the bridge.
; The table itself uses load addresses, so it remains valid after relocation.
:RELOCATE LDA #<:RELOCS
 STA :SRC
 LDA #>:RELOCS
 STA :SRC+1
:RELNEXT LDY #1
 LDA (:SRC),Y
 BEQ :RELDONE
 STA :DST+1
 LDA (:SRC)
 STA :DST
 LDA (:DST)
 CLC
 ADC :RDELTA
 STA (:DST)
 LDA :SRC
 CLC
 ADC #2
 STA :SRC
 BCC :RELNEXT
 INC :SRC+1
 BRA :RELNEXT
:RELDONE RTS
;
; ---- The main stub, at MAINCODE: LOAD's file part ----
:MAINIMG
 .PHASE :MAINCODE
; The file at PATH read into the card's RAM at 0: A 0, or the error; its progress hook (the bridge's MHOOK, MPROG)
:MLOAD JSR :MHOOK
:RM02 JSR :MOPEN
 BCC :ML5
 RTS
:ML5 JSR :MLI
 .DB :M_GETEOF
:RM03 .DW :P_EOF
 BCC :ML5A
:RM04 JMP :MLCL
; PATH (uppercase) opened, full (a trailing / left out: "/VOL/", ProDOS's prefix, the volume's directory), its
; reference number in GET_EOF's, READ's and CLOSE's parameters: C set, A the error
:MOPEN LDX :PATH
 BEQ :ML3
:ML2 LDA :PATH,X
 CMP #$61
 BCC :ML2A
 CMP #$7B
 BCS :ML2A
 AND #$DF
:ML2A STA :PATH,X
 DEX
 BNE :ML2
:ML3 JSR :FULLPATH
 BCS :MO9
:RM09 LDX :FULL
 CPX #2
 BCC :MO1
:RM10 LDA :FULL,X
 CMP #$2F
 BNE :MO1
:RM11 DEC :FULL
:MO1 JSR :MLI
 .DB :M_OPEN
:RM12 .DW :P_OPEN
 BCS :MO9
:RM13 LDA :P_OPEN+5
:RM14 STA :P_EOF+1
:RM15 STA :P_READ+1
:RM16 STA :P_CLOSE+1
:MO9 RTS
; Over 1M ($100000): too big for the card
:ML5A LDA :P_EOF+4
 CMP #$10
 BCC :ML6
 BNE :MLBIG
:RM18 LDA :P_EOF+2
:RM19 ORA :P_EOF+3
 BEQ :ML6
:MLBIG LDA #:E_TOOBIG
:RM20 JMP :MLCL
:ML6 STZ :CADR
:RM22 STZ :CADR+1
:RM23 STZ :CADR+2
; A part read, UPLOADed to the card's RAM at CADR; until the file's end
:ML7 JSR :MLI
 .DB :M_READ
:RM24 .DW :P_READ
 BCC :ML8
 CMP #:E_EOF
 BNE :MLCL
 LDA #0
 BRA :MLCL
:ML8 LDA #:C_UPLOAD
:RM25 STA :MLIST
:RM26 LDA :CADR
:RM27 STA :MLIST+1
:RM28 LDA :CADR+1
:RM29 STA :MLIST+2
:RM30 LDA :CADR+2
:RM31 STA :MLIST+3
 LDA #<:RBUF
:RM32 STA :MLIST+4
:RM33 LDA #>:RBUF
:RM34 STA :MLIST+5
:RM35 LDA :P_READ+6
:RM36 STA :MLIST+6
:RM37 LDA :P_READ+7
:RM38 STA :MLIST+7
:RM39 STZ :MLIST+8
:RM40 LDX :MSLOT
 LDA #<:MLIST
 STA :CMD_LO,X
:RM41 LDA #>:MLIST
 STA :CMD_HI,X
 STA :GO,X
 CLC
:RM42 LDA :CADR
:RM43 ADC :P_READ+6
:RM44 STA :CADR
:RM45 LDA :CADR+1
:RM46 ADC :P_READ+7
:RM47 STA :CADR+1
 BCC :ML9
:RM48 INC :CADR+2
:ML9 JSR :MPROG
 BRA :ML7
; The file closed, A the error (0: none)
:MLCL PHA
 JSR :MLI
 .DB :M_CLOSE
:RM50 .DW :P_CLOSE
 PLA
 RTS
;
; CATALOG's part (A: 0 PATH opened, 1 its next block read, 2 closed): A 0, or C set and the error. Opened or read,
; DIRPAGE through the end of RBUF copied to the aux memory, the same addresses: FULL (the directory's full pathname) and the block
:MDIR CMP #1
 BEQ :MD2
 BCS :MD4
:RM51 JSR :MOPEN
 BCS :MD9
 BRA :MD3
:MD2 JSR :MLI
 .DB :M_READ
:RM52 .DW :P_READ
 BCS :MD9
:MD3 STA :RAMWRA
 LDY #0
:MD5 LDA :DIRPAGE,Y
:RM54 STA :DIRPAGE,Y
:RM55 LDA :RBUF,Y
:RM56 STA :RBUF,Y
:RM57 LDA :RBUF+$100,Y
:RM58 STA :RBUF+$100,Y
 INY
 BNE :MD5
 STA :RAMWRM
 LDA #0
:MD9 RTS
:MD4 LDA #0
:RM59 JMP :MLCL
;
; FULL: PATH as a full pathname. A partial one gets ProDOS's prefix in front; none set (BASIC.SYSTEM leaves it
; empty), the volume of the last device used (DEVNUM, its ON_LINE name), as BASIC.SYSTEM does. C set: an error (A)
:FULLPATH LDA #0
:RM60 STA :FULL
:RM61 LDX :PATH
 BEQ :FP0
:RM62 LDA :PATH+1
 CMP #$2F
 BEQ :FP3
:FP0 JSR :MLI
 .DB :M_PREFIX
:RM63 .DW :P_PREFIX
 BCS :FP9
:RM64 LDA :FULL
 BNE :FP3
 LDA :DEVNUM
:RM65 STA :P_ONLINE+1
 JSR :MLI
 .DB :M_ONLINE
:RM66 .DW :P_ONLINE
 BCS :FP9
; Its first byte the unit and the name's length, the name after: "/NAME/"
:RM67 LDA :FULL+1
 AND #$0F
 BNE :FP1
 LDA #:E_NOVOL
 SEC
 RTS
:FP1 TAX
 LDA #$2F
:RM68 STA :FULL+1
:RM69 STA :FULL+2,X
 INX
 INX
:RM70 STX :FULL
; PATH after it, 64 at most
:FP3 LDX :FULL
 LDY #0
:FP4 CPY :PATH
 BCS :FP5
 INY
 INX
 CPX #65
 BCS :FP8
:RM73 LDA :PATH,Y
:RM74 STA :FULL,X
 BRA :FP4
:FP5 STX :FULL
 CLC
 RTS
:FP8 LDA #:E_PATH
 SEC
:FP9 RTS
; The MLI's parameters: OPEN (the reference number at +5), GET_EOF, READ (the count read at +6), CLOSE, the
; prefix, ON_LINE
:P_OPEN .DB 3
:RM76 .DW :FULL
:RM77 .DW :IOBUF
 .DB 0
:P_EOF .DB 2,0,0,0,0
:P_READ .DB 4,0
:RM78 .DW :RBUF
 .DW :RLEN
 .DW 0
:P_CLOSE .DB 1,0
:P_PREFIX .DB 1
:RM79 .DW :FULL
:P_ONLINE .DB 2,0
:RM80 .DW :FULL+1
; The card's slot * $10; the card's RAM where the next part read goes; the UPLOAD's list
:MSLOT .DB 0
:CADR .DB 0,0,0
:MLIST .DB 0,0,0,0,0,0,0,0,0
 .DEPHASE
:MAINEND
;
; ---- The bridge, at BRIDGE in both banks: the instructions that switch banks match ----
:BRIDGEIMG
 .PHASE :BRIDGE
; BRIDGE: DISPATCH; BRIDGE+3: ProDOS's interrupt handler
:DISPATCH JMP :DISP
:RB02 JMP :IRQT
; BRIDGE+6: BASIC's call block: the command at BRIDGE+9, its parameters at PBUF; the error at :BERR (BERR)
:RB03 JSR :DISPATCH
 .DB 0
:RB04 .DW :PBUF
:RB05 STA :BERR
 RTS
; BERR, the API's version, "MP", and ProDOS's number of the interrupt handler
 .DB 0,6
 .DB "MP"
 .DB 0
 .DB 0,0,0,0,0,0,0,0,0,0,0
; BRIDGE+$20: PBUF, the parameters (80 bytes): their count, then them
 .DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
 .DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
 .DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
 .DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
 .DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
; DISPATCH, run in the caller's bank (RAMRD and RAMWRT the same): the command and the parameters' address after
; the JSR (skipped on return), the parameters copied to PBUF in both banks, the command run in the aux, STATUS's
; copied back to the caller's, the caller's bank again. The stack (shared: ALTZP off) keeps what goes across
:DISP CLD
 TSX
 LDA $0101,X
:RB06 STA :RD+1
 CLC
 ADC #3
 STA $0101,X
 LDA $0102,X
:RB07 STA :RD+2
 ADC #0
 STA $0102,X
 LDY #3
:RB08 JSR :RD
:RB09 STA :PRD+2
 PHA
 DEY
:RB10 JSR :RD
:RB11 STA :PRD+1
 PHA
 DEY
:RB12 JSR :RD
 PHA
 LDY #0
:RB13 JSR :PRD
 CMP #80
 BCC :DI1
 LDA #79
:DI1 PHA
 TAY
 LDA :RDRAMRD
 PHA
; The stack: the caller's bank (bit 7: aux), the count, the command, the parameters' address
:DI2 JSR :PRD
 STA :RAMWRM
:RB15 STA :PBUF,Y
 STA :RAMWRA
:RB16 STA :PBUF,Y
 DEY
 BPL :DI2
; In the aux memory now (this page's other copy)
 STA :RAMRDA
 TSX
 LDA $0103,X
 JSR :AUXCODE
 PHP
 PHA
 TSX
 LDA $0105,X
 CMP #$08
 BNE :DI5
 LDA $0106,X
:RB17 STA :PWR+1
 LDA $0107,X
:RB18 STA :PWR+2
 LDY $0104,X
 LDA $0103,X
 BMI :DI3
 STA :RAMWRM
:DI3 LDA :PBUF,Y
:PWR STA $FFFF,Y
 DEY
 BPL :DI3
; The caller's bank
:DI5 LDA $0103,X
 BMI :DI6
 STA :RAMWRM
 STA :RAMRDM
:DI6 PLA
:RB20 STA :RA
 PLA
:RB21 STA :RP
 TSX
 TXA
 CLC
 ADC #5
 TAX
 TXS
:RB22 LDA :RP
 PHA
:RB23 LDA :RA
 PLP
 RTS
:RD LDA $FFFF,Y
 RTS
:PRD LDA $FFFF,Y
 RTS
:RA .DB 0
:RP .DB 0
; ProDOS's handler: the //e's ROM set the main memory (and puts back what it was); the tick in the aux
:IRQT STA :RAMRDA
 STA :RAMWRA
 JSR :AUXIRQ
 STA :RAMWRM
 STA :RAMRDM
 RTS
; LOAD's file part, from the aux code: the main memory's, then back
:MAINLOAD STA :RAMRDM
 STA :RAMWRM
:RB24 JSR :MLOAD
 STA :RAMWRA
 STA :RAMRDA
 RTS
; CATALOG's part (A, MDIR's), from the aux code: the main memory's, then back (A and C kept)
:MAINDIR STA :RAMRDM
 STA :RAMWRM
:RB25 JSR :MDIR
 STA :RAMWRA
 STA :RAMRDA
 RTS
; LOAD's progress hook (in the bridge: the main stub is full), from MLOAD: after the pathname (the count 3 more than
; its length), its address; none, its high byte 0
:MHOOK STZ :HOOK+1
:RB27 LDA :PATH
 CLC
 ADC #3
:RB28 CMP :PBUF
 BEQ :MH1
 BCS :MH9
:MH1 LDX :PATH
:RB30 LDA :PATH+1,X
:RB31 STA :HOOK
:RB32 LDA :PATH+2,X
:RB33 STA :HOOK+1
:MH9 RTS
; The hook (its high byte 0: none) called, A the part of the file in the card's RAM: 0-255, 255 all of it. In 256
; bytes, the part read L (CADR / 256), the file T (its EOF / 256, 4096 at most): L * 256 / T, a bit at a time
:MPROG LDA :HOOK+1
 BEQ :MP9
:RB35 LDA :CADR+1
:RB36 STA :PR
:RB37 CMP :P_EOF+3
:RB38 LDA :CADR+2
:RB39 STA :PR+1
:RB40 SBC :P_EOF+4
 BCS :MPALL
 LDX #8
:MP1 ASL :PR
:RB42 ROL :PR+1
:RB43 LDA :PR
 SEC
:RB44 SBC :P_EOF+3
 TAY
:RB45 LDA :PR+1
:RB46 SBC :P_EOF+4
 BCC :MP2
:RB47 STA :PR+1
:RB48 STY :PR
:MP2 ROL :PQ
 DEX
 BNE :MP1
:RB50 LDA :PQ
:RB51 JMP (:HOOK)
:MPALL LDA #255
:RB52 JMP (:HOOK)
:MP9 RTS
; The hook; the division's remainder, its quotient
:HOOK .DW 0
:PR .DW 0
:PQ .DB 0
 .DEPHASE
:BRIDGEEND
;
; ---- Applesoft2's BASIC entry, in main RAM below the player's ProDOS buffer ----
:A2IMG
 .PHASE :A2CODE
; BASIC's main-world call: the A2 service restores its aux stack and masks IRQs on return.
; The legacy caller already shares the main stack with ProDOS.
:BASICCALL BIT :RDALTZP
 BPL :MAINBASIC
 LDA #<:MAINBASIC
 LDX #>:MAINBASIC
 JSR :A2DISPATCH
 .DB :A2CALLMAIN
 BCC :BCDONE
 LDA #:E_NORUNTIME
:RC01 STA :BERR
:BCDONE RTS
:MAINBASIC LDA :BASICCMD
 CMP #:K_MAINCALL
 BEQ :BCCALL
 CMP #:K_WAITKEY
 BEQ :BCWAIT
 STA :BCCMD
:RC03 JSR :DISPATCH
:BCCMD .DB 0
:RC04 .DW :PBUF
:RC05 STA :BERR
 RTS
:BCCALL LDA :PBUF
 CMP #2
 BNE :BCBAD
 CLI
 JSR :BCJUMP
 BRA :BCOK
:BCJUMP JMP (:PBUF+1)
:BCWAIT CLI
:BCKEY LDA :KBD
 BPL :BCKEY
 BIT :KBDSTRB
:BCOK LDA #0
 BRA :BCRESULT
:BCBAD LDA #:E_COUNT
:BCRESULT STA :BERR
 RTS
 .DEPHASE
:A2END
;
; ---- The player, at $0800 in the aux memory ----
:AUXIMG
 .PHASE :AUXCODE
; $0800: a command (A), its parameters at PBUF; $0803: a tick
 JMP :CMD
:AUXIRQ JMP :IRQ
; A command: A 0 and C clear, or A the error and C set
:CMD CMP #$80
 BNE :K1
 JMP :INIT
:K1 TAX
 BEQ :KBAD
 CPX #12
 BCS :KBAD
 LDA :KCOUNT,X
 BMI :K2
:RA01 CMP :PBUF
 BEQ :K2
 LDA #:E_COUNT
 SEC
 RTS
:K2 LDA :KHI,X
 PHA
 LDA :KLO,X
 PHA
 RTS
:KBAD LDA #:E_BADCMD
 SEC
 RTS
:KOK LDA #0
 CLC
 RTS
; The commands' parameters' counts ($FF: any), their routines minus 1 (pushed, then RTS)
:KCOUNT .DB 0,$FF,0,0,0,0,1,1,40,2,0,$FF
:KLO .DB 0,<(:LOAD-1),<(:START-1),<(:STOP-1),<(:PAUSE-1),<(:RESUME-1),<(:SETPOS-1),<(:MUTE-1),<(:STATUS-1)
 .DB <(:XCALL-1),<(:STEP-1),<(:CATALOG-1)
:KHI .DB 0,>(:LOAD-1),>(:START-1),>(:STOP-1),>(:PAUSE-1),>(:RESUME-1),>(:SETPOS-1),>(:MUTE-1),>(:STATUS-1)
 .DB >(:XCALL-1),>(:STEP-1),>(:CATALOG-1)
;
; INIT ($80, the installer's): the card's slot * $10, the VIA's page ($Cn)
:INIT LDA :PBUF+1
 STA :SLOTX
 LSR A
 LSR A
 LSR A
 LSR A
 ORA #$C0
 STA :VIAW+2
 STA :VIAR+2
 STZ :SFLAGS
 STZ :MUTED
 JMP :KOK
;
; LOAD: the song at PATH in the card's RAM (a song playing stopped first)
:LOAD JSR :STOP
 LDA :SFLAGS
 AND #$FE
 STA :SFLAGS
:RA03 JSR :MAINLOAD
 CMP #0
 BEQ :LO1
 SEC
 RTS
:LO1 JSR :ISMOD
 BCC :LO2
 LDA #:E_NOTMOD
 RTS
:LO2 JSR :LOADMOD
 LDA :SFLAGS
 ORA #$01
 STA :SFLAGS
 JMP :KOK
;
; A 4-channel MOD in the card's RAM: its signature at 1080, M.K., M!K!, 4CHN or FLT4 (C clear)
:ISMOD LDX :SLOTX
 LDA #<1080
 STA :ADDR_LO,X
 LDA #>1080
 STA :ADDR_MID,X
 STZ :ADDR_HI,X
 LDY #0
:IM1 LDA :DATA,X
 STA :SIG,Y
 INY
 CPY #4
 BCC :IM1
 LDX #0
:IM2 LDY #0
:IM3 LDA :SIGS,X
 CMP :SIG,Y
 BNE :IM4
 INX
 INY
 CPY #4
 BCC :IM3
 CLC
 RTS
:IM4 TXA
 ORA #3
 TAX
 INX
 CPX #16
 BCC :IM2
 SEC
 RTS
:SIGS .DB "M.K.M!K!4CHNFLT4"
;
; START: the song from its start, on its interrupts (nothing if playing)
:START LDA :SFLAGS
 LSR A
 BCS :ST1
 LDA #:E_NOLOAD
 SEC
 RTS
:ST1 LDA :SFLAGS
 BMI :ST9
 JSR :RESETSONG
 PHP
 SEI
 JSR :CXOFF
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
 LDA :SFLAGS
 ORA #$80
 AND #$9F
 STA :SFLAGS
 PLP
; The interrupts on (at BASIC's prompt the //e's left them off)
 CLI
:ST9 JMP :KOK
;
; STOP: the VIA's interrupt off, the 4 voices stopped (nothing if stopped)
:STOP LDA :SFLAGS
 BPL :SP1
 PHP
 SEI
 JSR :CXOFF
 LDA #$40
 LDY #$0E
 JSR :VIAW
 LDY #$04
 JSR :VIAR
 JSR :CXBACK
 JSR :STOPALL
 LDA :SFLAGS
 AND #$1F
 STA :SFLAGS
 PLP
:SP1 JMP :KOK
; The 4 voices stopped; STOPV, those of A (bits 0-3)
:STOPALL LDA #$0F
:STOPV STA :LIST+1
 LDA #:C_STOP
 STA :LIST
 STZ :LIST+2
 STZ :LIST+3
 STZ :LIST+4
 STZ :LIST+5
 JMP :RUNLIST
;
; PAUSE: the VIA's interrupt off, the voices stopped, the song where it was
:PAUSE LDA :SFLAGS
 BPL :PA9
 AND #$40
 BNE :PA9
 PHP
 SEI
 JSR :CXOFF
 LDA #$40
 LDY #$0E
 JSR :VIAW
 JSR :CXBACK
 JSR :STOPALL
 LDA :SFLAGS
 ORA #$40
 STA :SFLAGS
 PLP
:PA9 JMP :KOK
;
; RESUME: the VIA's interrupt on again (after a step, from the next row)
:RESUME LDA :SFLAGS
 AND #$40
 BEQ :RE9
 PHP
 SEI
 LDA :TICK
 CMP :SPEED
 BCC :RE1
 STZ :TICK
 JSR :NEXTROW
:RE1 JSR :CXOFF
 LDA #$C0
 LDY #$0E
 JSR :VIAW
 JSR :CXBACK
 LDA :SFLAGS
 AND #$9F
 STA :SFLAGS
 PLP
 CLI
:RE9 JMP :KOK
;
; STEP: paused (if playing), the next row played, its ticks, then paused again (PLAYTICK): the voices stopped, TICK
; left at SPEED, the row the one played. Paused in a row (TICK not 0), the next one; at TICK 0 (a SETPOS), that one
:STEP LDA :SFLAGS
 BPL :SQ9
 JSR :PAUSE
 PHP
 SEI
 LDA :TICK
 BEQ :SQ1
 STZ :TICK
 JSR :NEXTROW
:SQ1 JSR :CXOFF
 LDA #$C0
 LDY #$0E
 JSR :VIAW
 JSR :CXBACK
 LDA :SFLAGS
 ORA #$20
 STA :SFLAGS
 PLP
 CLI
:SQ9 JMP :KOK
;
; SETPOS: the next row the first of the position's pattern (as B)
:SETPOS LDA :SFLAGS
 LSR A
 BCS :PS1
 LDA #:E_NOLOAD
 SEC
 RTS
:PS1 LDA :PBUF+1
 CMP :SONGLEN
 BCC :PS2
 LDA #:E_POS
 SEC
 RTS
:PS2 PHP
 SEI
 STA :POS
 STZ :ROW
 STZ :TICK
 STZ :BREAKF
 STZ :PATDLY
 STZ :INDELAY
 STZ :LOOPCNT
 STZ :LOOPJMP
 LDA #$FF
 STA :JMPPOS
 INC :ROWSEQ
 JSR :SETPAT
 PLP
 JMP :KOK
;
; MUTE: the channels muted (bits 0-3); the voices newly muted stopped
:MUTE PHP
 SEI
 LDA :MUTED
 EOR #$FF
:RA05 AND :PBUF+1
 AND #$0F
 PHA
:RA06 LDA :PBUF+1
 AND #$0F
 STA :MUTED
 PLA
 BEQ :MU1
 JSR :STOPV
:MU1 PLP
 JMP :KOK
;
; STATUS: its 40 bytes to PBUF, between two ticks
:STATUS PHP
 SEI
 LDX #39
:SA1 LDA :STAT,X
:RA07 STA :PBUF+1,X
 DEX
 BPL :SA1
 PLP
 JMP :KOK
;
; XCALL: the aux code at the address, its RTS back to DISPATCH
:XCALL JMP (:PBUF+1)
;
; CATALOG: the directory at PATH (none: the current one, LOAD's: ProDOS's prefix, or the last device's volume)
; listed in the aux memory at the address after the pathname (then the most entries): the directory's full
; pathname (65 bytes: its length, then it), the entries' count, then each entry, 20 bytes: its storage type and
; name's length, its name (15), its file type, its EOF (3, low byte first). Read a block at a time (MDIR, in the
; main memory, copies each to the aux's RBUF)
:CATALOG LDX :PATH
 TXA
 CLC
 ADC #4
:RA10 CMP :PBUF
 BEQ :CA1
 LDA #:E_COUNT
 SEC
 RTS
:CA1 LDA :PATH+1,X
 STA :CAW+1
:RA12 LDA :PATH+2,X
 STA :CAW+2
:RA13 LDA :PATH+3,X
 STA :CMAX
 STZ :CCNT
 LDA #0
:RA14 JSR :MAINDIR
 BCC :CA2
 RTS
; The full pathname, then the count's place (written at the end)
:CA2 LDY #0
:CA2A LDA :FULL,Y
 JSR :CAPUT
 INY
 CPY #65
 BCC :CA2A
 LDA :CAW+1
 STA :CAC+1
 LDA :CAW+2
 STA :CAC+2
 JSR :CAPUT
; A block: its 13 entries at 4 + 39 * n; deleted ones (storage type 0) and the headers ($E, $F) left out
:CA3 LDA #1
:RA16 JSR :MAINDIR
 BCC :CA4
 CMP #:E_EOF
 BNE :CA8
 LDA #0
 BRA :CA8
:CA4 LDA #<(:RBUF+4)
 STA :CAR+1
:RA17 LDA #>(:RBUF+4)
 STA :CAR+2
 LDA #13
 STA :CI
:CA5 LDY #0
 JSR :CAR
 CMP #$10
 BCC :CA7
 CMP #$E0
 BCS :CA7
 LDA :CCNT
 CMP :CMAX
 BCS :CA7
:CA6 JSR :CAR
 JSR :CAPUT
 INY
 CPY #16
 BCC :CA6
 JSR :CAR
 JSR :CAPUT
 LDY #$15
:CA6A JSR :CAR
 JSR :CAPUT
 INY
 CPY #$18
 BCC :CA6A
 INC :CCNT
:CA7 CLC
 LDA :CAR+1
 ADC #39
 STA :CAR+1
 BCC :CA7A
 INC :CAR+2
:CA7A DEC :CI
 BNE :CA5
 BRA :CA3
; The count; the directory closed; A the error (0: none)
:CA8 PHA
 LDA :CCNT
:CAC STA $FFFF
 LDA #2
:RA18 JSR :MAINDIR
 PLA
 BNE :CA9
 JMP :KOK
:CA9 SEC
 RTS
; The block's byte Y (of the entry CAR points to); A to the list, moved on (Y kept)
:CAR LDA $FFFF,Y
 RTS
:CAPUT
:CAW STA $FFFF
 INC :CAW+1
 BNE :CP1
 INC :CAW+2
:CP1 RTS
;
; The pattern playing: the orders' at POS
:SETPAT LDY :POS
 LDA :ORDERS,Y
 STA :PATTERN
 RTS
;
; The interrupt handler, from the bridge: T1's, a tick, C clear; another's, C set (not ours). The //e's ROM turned
; INTCXROM on before ProDOS's dispatch: off for the VIA, then back as it was. The card's ADDR kept
:IRQ CLD
 LDA :RDCXROM
 PHA
 STA :SLOTCXROM
 LDY #$0E
 JSR :VIAR
 STA :ITMP
 LDY #$0D
 JSR :VIAR
 AND :ITMP
 AND #$40
 BEQ :IR1
 LDY #$04
 JSR :VIAR
 LDX :SLOTX
 LDA :ADDR_LO,X
 PHA
 LDA :ADDR_MID,X
 PHA
 LDA :ADDR_HI,X
 PHA
 JSR :PLAYTICK
 LDX :SLOTX
 PLA
 STA :ADDR_HI,X
 PLA
 STA :ADDR_MID,X
 PLA
 STA :ADDR_LO,X
 PLA
 JSR :CXSET
 CLC
 RTS
:IR1 PLA
 JSR :CXSET
 SEC
 RTS
; INTCXROM back on if A's bit 7 says it was
:CXSET ASL A
 BCC :CXS1
 STA :INTCXROM
:CXS1 RTS
;
; INTCXROM saved, then off; put back as it was. Called from the console (G), it is on: the //e's keyboard loop
; runs in its internal ROM, which hides the slots' ROMs, the VIA
:CXOFF LDA :RDCXROM
 STA :CXSAVE
 STA :SLOTCXROM
 RTS
:CXBACK BIT :CXSAVE
 BPL :CX1
 STA :INTCXROM
:CX1 RTS
;
; A VIA register (Y) written / read: the high byte of their address patched by FIND ($Cn)
:VIAW STA $C400,Y
 RTS
:VIAR LDA $C400,Y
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
; The song from its start: the channels' and the song's variables cleared (not the channels' HITS)
:RESETSONG LDX #0
 LDA #0
:RS1 STA :CHANNELS,X
 INX
 CPX #$44
 BCC :RS1
 LDX #$17
:RS5 STA :CSMP,X
 DEX
 BPL :RS5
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
:RS3 JMP :SETPAT
:PANS .DB $40,$C0,$C0,$40
;
; The tempo: BPM (A, 32-255) to the VIA's T1 latch (from its next period)
:SETBPM STA :BPM
 SEC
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
 LDA :SFLAGS
 AND #$20
 BNE :PT4
 LDA #0
 STA :TICK
 JSR :NEXTROW
:PT3 RTS
; A step's row done: the VIA's interrupt off, the voices stopped, paused (TICK at SPEED: the row still this one)
:PT4 LDA #$40
 LDY #$0E
 JSR :VIAW
 JSR :STOPALL
 LDA :SFLAGS
 AND #$DF
 STA :SFLAGS
 RTS
;
; The next row: a pattern delay's repeat, a break / jump / loop, or the next one (the next position after 64);
; ROWSEQ counting the rows, PATTERN the position's
:NEXTROW LDA :PATDLY
 BEQ :NX1
 DEC :PATDLY
 LDA #1
 STA :INDELAY
 RTS
:NX1 INC :ROWSEQ
 LDA #0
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
:NX9 JMP :SETPAT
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
; The voices: a channel with a sample and a period, PLAY if it starts a note (from its offset, HITS counting
; them), else SET; a muted channel's nothing
:SEND LDY #0
 LDX #0
:SE1 LDA :CSMP,X
 BEQ :SE5
 LDA :COUTLO,X
 ORA :COUTHI,X
 BEQ :SE5
 LDA :CTRIG,X
 BEQ :SE2
 INC :CHITS,X
:SE2 LDA :BITS,X
 AND :MUTED
 BEQ :SE2A
 STZ :CTRIG,X
 BRA :SE5
:SE2A LDA :CTRIG,X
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
:BITS .DB 1,2,4,8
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
 .DEPHASE
:AUXEND
;
; Load address minus execution address for each copied image.
:MAINLOADOFF EQU :MAINIMG-:MAINCODE
:BRIDGELOADOFF EQU :BRIDGEIMG-:BRIDGE
:A2LOADOFF EQU :A2IMG-:A2CODE
:AUXLOADOFF EQU :AUXIMG-:AUXCODE
; High-byte fixups, grouped by the image holding the operand.
:RELOCS
; Install
 .DW :INERR+2,:RI02+1,:RI03+2
 .DW :RI04+2,:RI05+2,:RI06+1
 .DW :RI07+2,:RI08+2,:RI09+2
 .DW :IN4+2,:RI11+2,:RI12+2
 .DW :RI13+2,:RI14+1,:RI15+1
; Main
 .DW :MAINLOADOFF+:MLOAD+2,:MAINLOADOFF+:RM02+2,:MAINLOADOFF+:RM03+1
 .DW :MAINLOADOFF+:RM04+2,:MAINLOADOFF+:MOPEN+2,:MAINLOADOFF+:ML2+2
 .DW :MAINLOADOFF+:ML2A+2,:MAINLOADOFF+:ML3+2,:MAINLOADOFF+:RM09+2
 .DW :MAINLOADOFF+:RM10+2,:MAINLOADOFF+:RM11+2,:MAINLOADOFF+:RM12+1
 .DW :MAINLOADOFF+:RM13+2,:MAINLOADOFF+:RM14+2,:MAINLOADOFF+:RM15+2
 .DW :MAINLOADOFF+:RM16+2,:MAINLOADOFF+:ML5A+2,:MAINLOADOFF+:RM18+2
 .DW :MAINLOADOFF+:RM19+2,:MAINLOADOFF+:RM20+2,:MAINLOADOFF+:ML6+2
 .DW :MAINLOADOFF+:RM22+2,:MAINLOADOFF+:RM23+2,:MAINLOADOFF+:RM24+1
 .DW :MAINLOADOFF+:RM25+2,:MAINLOADOFF+:RM26+2,:MAINLOADOFF+:RM27+2
 .DW :MAINLOADOFF+:RM28+2,:MAINLOADOFF+:RM29+2,:MAINLOADOFF+:RM30+2
 .DW :MAINLOADOFF+:RM31+2,:MAINLOADOFF+:RM32+2,:MAINLOADOFF+:RM33+1
 .DW :MAINLOADOFF+:RM34+2,:MAINLOADOFF+:RM35+2,:MAINLOADOFF+:RM36+2
 .DW :MAINLOADOFF+:RM37+2,:MAINLOADOFF+:RM38+2,:MAINLOADOFF+:RM39+2
 .DW :MAINLOADOFF+:RM40+2,:MAINLOADOFF+:RM41+1,:MAINLOADOFF+:RM42+2
 .DW :MAINLOADOFF+:RM43+2,:MAINLOADOFF+:RM44+2,:MAINLOADOFF+:RM45+2
 .DW :MAINLOADOFF+:RM46+2,:MAINLOADOFF+:RM47+2,:MAINLOADOFF+:RM48+2
 .DW :MAINLOADOFF+:ML9+2,:MAINLOADOFF+:RM50+1,:MAINLOADOFF+:RM51+2
 .DW :MAINLOADOFF+:RM52+1,:MAINLOADOFF+:MD5+2,:MAINLOADOFF+:RM54+2
 .DW :MAINLOADOFF+:RM55+2,:MAINLOADOFF+:RM56+2,:MAINLOADOFF+:RM57+2
 .DW :MAINLOADOFF+:RM58+2,:MAINLOADOFF+:RM59+2,:MAINLOADOFF+:RM60+2
 .DW :MAINLOADOFF+:RM61+2,:MAINLOADOFF+:RM62+2,:MAINLOADOFF+:RM63+1
 .DW :MAINLOADOFF+:RM64+2,:MAINLOADOFF+:RM65+2,:MAINLOADOFF+:RM66+1
 .DW :MAINLOADOFF+:RM67+2,:MAINLOADOFF+:RM68+2,:MAINLOADOFF+:RM69+2
 .DW :MAINLOADOFF+:RM70+2,:MAINLOADOFF+:FP3+2,:MAINLOADOFF+:FP4+2
 .DW :MAINLOADOFF+:RM73+2,:MAINLOADOFF+:RM74+2,:MAINLOADOFF+:FP5+2
 .DW :MAINLOADOFF+:RM76+1,:MAINLOADOFF+:RM77+1,:MAINLOADOFF+:RM78+1
 .DW :MAINLOADOFF+:RM79+1,:MAINLOADOFF+:RM80+1
; Bridge
 .DW :BRIDGELOADOFF+:DISPATCH+2,:BRIDGELOADOFF+:RB02+2,:BRIDGELOADOFF+:RB03+2
 .DW :BRIDGELOADOFF+:RB04+1,:BRIDGELOADOFF+:RB05+2,:BRIDGELOADOFF+:RB06+2
 .DW :BRIDGELOADOFF+:RB07+2,:BRIDGELOADOFF+:RB08+2,:BRIDGELOADOFF+:RB09+2
 .DW :BRIDGELOADOFF+:RB10+2,:BRIDGELOADOFF+:RB11+2,:BRIDGELOADOFF+:RB12+2
 .DW :BRIDGELOADOFF+:RB13+2,:BRIDGELOADOFF+:DI2+2,:BRIDGELOADOFF+:RB15+2
 .DW :BRIDGELOADOFF+:RB16+2,:BRIDGELOADOFF+:RB17+2,:BRIDGELOADOFF+:RB18+2
 .DW :BRIDGELOADOFF+:DI3+2,:BRIDGELOADOFF+:RB20+2,:BRIDGELOADOFF+:RB21+2
 .DW :BRIDGELOADOFF+:RB22+2,:BRIDGELOADOFF+:RB23+2,:BRIDGELOADOFF+:RB24+2
 .DW :BRIDGELOADOFF+:RB25+2,:BRIDGELOADOFF+:MHOOK+2,:BRIDGELOADOFF+:RB27+2
 .DW :BRIDGELOADOFF+:RB28+2,:BRIDGELOADOFF+:MH1+2,:BRIDGELOADOFF+:RB30+2
 .DW :BRIDGELOADOFF+:RB31+2,:BRIDGELOADOFF+:RB32+2,:BRIDGELOADOFF+:RB33+2
 .DW :BRIDGELOADOFF+:MPROG+2,:BRIDGELOADOFF+:RB35+2,:BRIDGELOADOFF+:RB36+2
 .DW :BRIDGELOADOFF+:RB37+2,:BRIDGELOADOFF+:RB38+2,:BRIDGELOADOFF+:RB39+2
 .DW :BRIDGELOADOFF+:RB40+2,:BRIDGELOADOFF+:MP1+2,:BRIDGELOADOFF+:RB42+2
 .DW :BRIDGELOADOFF+:RB43+2,:BRIDGELOADOFF+:RB44+2,:BRIDGELOADOFF+:RB45+2
 .DW :BRIDGELOADOFF+:RB46+2,:BRIDGELOADOFF+:RB47+2,:BRIDGELOADOFF+:RB48+2
 .DW :BRIDGELOADOFF+:MP2+2,:BRIDGELOADOFF+:RB50+2,:BRIDGELOADOFF+:RB51+2
 .DW :BRIDGELOADOFF+:RB52+2
; Basic
 .DW :A2LOADOFF+:RC01+2,:A2LOADOFF+:MAINBASIC+2,:A2LOADOFF+:RC03+2
 .DW :A2LOADOFF+:RC04+1,:A2LOADOFF+:RC05+2,:A2LOADOFF+:BCCALL+2
 .DW :A2LOADOFF+:BCJUMP+2,:A2LOADOFF+:BCRESULT+2
; Aux
 .DW :AUXLOADOFF+:RA01+2,:AUXLOADOFF+:INIT+2,:AUXLOADOFF+:RA03+2
 .DW :AUXLOADOFF+:PS1+2,:AUXLOADOFF+:RA05+2,:AUXLOADOFF+:RA06+2
 .DW :AUXLOADOFF+:RA07+2,:AUXLOADOFF+:XCALL+2,:AUXLOADOFF+:CATALOG+2
 .DW :AUXLOADOFF+:RA10+2,:AUXLOADOFF+:CA1+2,:AUXLOADOFF+:RA12+2
 .DW :AUXLOADOFF+:RA13+2,:AUXLOADOFF+:RA14+2,:AUXLOADOFF+:CA2A+2
 .DW :AUXLOADOFF+:RA16+2,:AUXLOADOFF+:RA17+1,:AUXLOADOFF+:RA18+2
 .DW 0
.

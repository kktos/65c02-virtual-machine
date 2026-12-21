# The sound card

A //e slot card (`slots/soundcard/`, `soundcard` in the slots' list): a Mockingboard, and beside it a sample player
with its own RAM, its voices for a MOD player the 6502 runs (`examples/soundcard/modplayer.asm`). The video card's way:
what exists keeps working, the new runs on a coprocessor the 6502 gives commands to. Notes from the design
discussion of 2026-12-04.

## Why it needs help

The Mockingboard's AYs make square waves; samples go through a channel's 4-bit volume, the 6502 writing each one
from a timer interrupt. At 8 kHz, about 120 cycles a sample for the interrupt, the voices' pitch, their mix and the
VIA's write: one or two voices at most, at 4 bits, and the 6502 does nothing else. A MOD is 4 voices (or 8) of 8-bit
samples, resampled and mixed. The IIgs's Ensoniq (the DOC, an ES5503) did it in hardware: 32 oscillators, 64K of
its own RAM. So the 6502 issues commands and the card plays, as the IIgs's 65816 did with its DOC, and the Amiga's
68000 with its Paula.

The DOC's own limits, not kept: its 64K, a zero byte stopping an oscillator (the samples' zeros remapped to 1),
waves of a power-of-two size on a matching boundary (a MOD's loops don't fit: a pair of oscillators, swapped on
their interrupts). Here: 1M of sample RAM, any byte, any loop.

## As a real card

The ES5503 isn't made anymore, nor any sample-playing chip for a 6502 bus; those that are (the VS1053, the SAM2695)
are General MIDI synths or decoders, their own sounds, not the program's. So, as the recent Apple II cards do, a
microcontroller is the card, all of it:

- **An RP2350**: its PIO follows the bus (74LVC transceivers between its 3.3 V and the //e's 5 V), one core serves
  it (the VIAs, the registers, the DMA), the other plays (the AYs emulated, the voices).
- **8M of QSPI PSRAM** for the samples (the RP2350 maps it).
- **An I²S DAC** (a PCM5102): 16 bits, stereo, 48 kHz.

The emulator's card is then the firmware's reference: its AYs and VIAs are already `slots/mockingboard/`'s.

## The plan, step by step

1. **The Mockingboard, the card's registers** (done, version 1): the Mockingboard's code reused; the ID, the sample RAM (ADDR/DATA),
   the command lists (CMD/GO), UPLOAD.
2. **Stereo** (done): the audio path stereo (`speaker.ts`'s sources render a left and a right channel, the
   worker sends both, `audioSink.class.ts` plays 2 channels); the speaker in the middle, the AYs left and right as
   on the Mockingboard (the Mockingboard card's too, not only this one's).
3. **Voices** (done, version 2): SAMPLE, PLAY, SET, STOP; ENDED and its IRQ.
4. **The MOD player** (done, version 3, [The MOD player](#the-mod-player)): on the 6502, not in the card. PLAY's
   offset (a MOD's 9xx); `examples/soundcard/modplayer.asm`, a library under BASIC.SYSTEM reading the song from a ProDOS
   disk; its menu, `examples/soundcard/play.mod.bas`.
5. **The mixer** (done, version 4): MIXER.
6. **Its panel** (done, [Its panel](#its-panel)): its voices, its samples, its sample RAM.
7. **The library in the aux memory** (done, [Its API](#its-api)): a stub in the main memory, one entry point,
   STATUS, PAUSE, RESUME, STEP, SETPOS, MUTE, XCALL: for [the tracker](TRACKER.md).

## The Mockingboard

As `slots/mockingboard/` (`mockingboard.card.ts`): $Cn00-$CnFF, A7 the VIA ($Cn00 the first, $Cn80 the second),
A3-A0 its register; port A the AY's data bus, port B its control lines; the timers' IRQs. The programs written for a
Mockingboard find it and play on it, unchanged. The AYs go left (the first) and right (the second), as on the
Mockingboard C.

## Identification

The Mockingboard has no ROM: its VIAs take the whole $Cn00-$CnFF, so no signature there (as the video card's
`"VC"` at $CnF0). The card's own is in its registers, at `$C080 + slot * $10`, which the Mockingboard doesn't
decode.

| Offset | Value   | What                                                                                                 |
| ------ | ------- | ---------------------------------------------------------------------------------------------------- |
| $D     | $04     | The version (1: the Mockingboard, the sample RAM, UPLOAD; 2: the voices; 3: PLAY's offset; 4: MIXER) |
| $E-$F  | $53 $43 | `"SC"`: this sound card                                                                              |

A program finds a Mockingboard as it does now (its VIA's timer counting down, at $Cn04), then reads $C08E/$C08F
of that slot: `"SC"`, this card. Not every slot: another card's $C0nX can have side effects (a Disk II's motor and
latches).

## Registers

`$C080 + slot * $10 + offset`. RESET puts them and the mixer back to their power-on values, stops the voices, keeps
the sample RAM and the samples' definitions (SAMPLE).

| Offset | Name    | Read / write                                                                                                       |
| ------ | ------- | ------------------------------------------------------------------------------------------------------------------ |
| $0     | ENDED   | Read: the lowest voice whose sample ended (0-31), and its bit cleared; $FF none. All read: the IRQ's bit 0 cleared |
| $1-$3  | ADDR    | The sample RAM's address, 20 bits (low, middle, high's bits 0-3); read back where the next goes                    |
| $4     | DATA    | The sample RAM's byte at the address, then the address + 1 (wraps at 1M)                                           |
| $5-$7  |         | Reserved                                                                                                           |
| $8     | IRQ     | Read: bit 7 IRQ pending, bit 6 enabled, bit 0 ENDED. Written: bit 7 clears, bit 6 enables                          |
| $9     |         | Reserved                                                                                                           |
| $A-$B  | CMD     | The command list's address in the //e's memory; after an error, the bad command's                                  |
| $C     | GO      | Written: runs the list at CMD. Read: STATUS, bit 7 BUSY (never), bit 6 ERROR, bits 0-3 why, as the video card's    |
| $D     | VERSION | Read: $04                                                                                                          |
| $E-$F  | ID      | Read: `"SC"`                                                                                                       |

The IRQ is the card's own, ORed with its VIAs' on the //e's IRQ line: a program on the Mockingboard's timers sees
nothing new while the card's IRQ is off (at power on).

## Command lists

As the video card's ([Command lists](VIDEOCARD.md#command-lists)): GO runs the list at CMD to END, read by DMA as
the 6502 sees the memory, the 6502 halted a cycle per byte read; the commands run at once. An unknown opcode or a bad
parameter stops the list, sets ERROR, leaves CMD at the bad command. Numbers are low byte first; a sample RAM
address is 3 bytes (20 bits).

| Opcode | Command | Parameters                                                                                            | Bytes |
| ------ | ------- | ----------------------------------------------------------------------------------------------------- | ----- |
| $00    | END     |                                                                                                       | 1     |
| $01    | UPLOAD  | the sample RAM's address (3), the //e's address, the length                                           | 8     |
| $02    | SAMPLE  | a byte, the sample (0-255); its address (3), length (3), loop start (3), loop length (3), format      | 15    |
| $03    | PLAY    | a byte each: voice (0-31), sample; the rate, volume (0-64), pan, flags; the offset (3)                | 11    |
| $04    | SET     | a byte each: voice, which (bits: 0 rate, 1 volume, 2 pan, 3 the rate a period); the rate, volume, pan | 7     |
| $05    | STOP    | the voices, 32 bits (bit n: voice n)                                                                  | 5     |
| $06    | MIXER   | a byte each: master, the AYs', the voices' levels (0-255); the AYs' pans, 6 bytes                     | 10    |

### Errors

STATUS' bits 0-3 after a list stopped, as the video card's ([STATUS](VIDEOCARD.md#status)): the bad command's own
code, its opcode at CMD telling which; $E and $F the list's.

| Command | Code | The error                                                     |
| ------- | ---- | ------------------------------------------------------------- |
| any     | $F   | an unknown opcode                                             |
| any     | $E   | no END in 64K bytes; CMD at the list's start                  |
| SAMPLE  | $1   | the format's bits other than 0-1 and 7 set, or bits 0-1 3     |
|         | $2   | the loop past the sample's end (loop start + length > length) |
| PLAY    | $1   | the voice 32 or more                                          |
|         | $2   | the volume over 64                                            |
|         | $3   | the flags' bits other than 0 (PERIOD) set                     |
|         | $4   | the rate (or the period) 0                                    |
| SET     | $1   | the voice 32 or more                                          |
|         | $2   | with VOLUME, the volume over 64                               |
|         | $3   | which's bits other than 0-3 set                               |
|         | $4   | with RATE, the rate (or the period) 0                         |

Never an error: UPLOAD, STOP, MIXER, PLAY of a sample not defined (length 0: it ends at once), SET of a voice
stopped (its fields kept for nothing: PLAY sets them all).

### UPLOAD ($01)

Bytes from the //e's memory to the sample RAM: its address, theirs, the length (1-65535; 0: 65536). A MOD bigger
than the //e's free memory is read from disk a part at a time, each UPLOADed after the one before. 64K halts the
6502 64K cycles (1/16 s). ADDR/DATA does it a byte at a time.

### SAMPLE ($02)

A sample, numbered (0-255) so PLAY needs a byte, not 3 addresses: where it is, its length, its loop (start, length;
0: no loop), in the sample's frames (a 16-bit one's, 2 bytes). The format: bits 0-1, 0 8-bit signed (a MOD's), 1
8-bit unsigned (the Apple II's digitizers'), 2 16-bit signed; bit 7, the loop back and forth (ping-pong) instead of
from its start. A voice takes a copy of its sample's definition at PLAY: redefined, the sample's voices playing go on
as they were.

### PLAY ($03)

A voice plays a sample from its offset (a frame: 0 its start; a MOD's 9xx, xx * 256; past its end, the voice ends
at once): its rate, in Hz (1-65535), or with flags' bit 0 (PERIOD) an Amiga period
(the rate 3,546,895 / period, PAL), what a MOD's notes are; the volume 0-64 (a MOD's); the pan, 0 left, 128 the
centre, 255 right (a balance: the centre at full on both sides). Resampled with a linear interpolation, at the
card's 48 kHz (the emulator's: at its output's rate). A voice at full volume is as loud as the //e's speaker: 32 of
them can clip, MIXER lowers them. A sample without a loop ends: the voice stops, its bit set in ENDED, the IRQ's bit 0.
The voices move on with the sound off too (unheard): a program waiting for ENDED doesn't hang.

### SET ($04)

A playing voice's rate, volume or pan, which's bits telling which change (bit 0 the rate, 1 the volume, 2 the pan),
without restarting it: slides, vibrato. With bit 3 (PERIOD), the rate an Amiga period, as PLAY's.

### STOP ($05)

The voices of its 32 bits stopped at once (bit n: voice n): not ended, nothing in ENDED.

### MIXER ($06)

The card's output: the master level, the AYs' and the voices' (their balance), each 0-255, 255 full (the power on's):
the AYs at master × AYs / 255², the voices at master × voices / 255². Then each AY channel's pan (A, B, C of the
first, then the second's), as a voice's (0 left, 128 the centre at full on both sides, 255 right), the Mockingboard
C's at power on: 0, 0, 0, 255, 255, 255. The //e's speaker isn't the card's: its level stays. Set at once, kept
until the next MIXER or RESET.

```asm
; 8 voices playing: each at a quarter, the AYs at full, each AY's channel B in the middle
mixer   .db $06, 255, 255, 64      ; MIXER: master, AYs, voices
        .db 0, 128, 0              ; the first AY's A, B, C
        .db 255, 128, 255          ; the second's
        .db 0                      ; END
```

## The MOD player

On the 6502 (`examples/soundcard/modplayer.asm`), not in the card: the Amiga's way, its 68000 running the song, its Paula
playing the samples. The card stays a sound chip; the program has the song in hand (its own sync points, effects,
formats; sound effects on the voices after the song's).

- **A library for BASIC.SYSTEM and Applesoft2, in the aux memory**: MODPLAYER, a BIN at $2000 (assembled from the
  listing and BSAVEd using the length the assembler reports), its installer and
  the images of its three parts. `HIMEM: 35840` ($8C00) first, no file open (BASIC.SYSTEM's 1K general buffer at
  HIMEM, $8C00-$8FFF), then `BRUN MODPLAYER`. Its menu, `examples/soundcard/play.mod.bas` (PLAYMOD): the directory,
  a file asked for, played until a key. A game can use it the same way, with its own menu.
- **Installing**: a 128K //e (MACHID; $FA otherwise), the card found (a VIA at $Cn00, then `"SC"` in that slot's
  I/O; $FE otherwise); the main stub to $9000-$99FF (below BASIC.SYSTEM's $9A00), its code to aux $0800-$1EFF, the
  bridge to $9800-$99FF in both banks; ProDOS's /RAM disconnected (it is the aux memory: ProDOS Technical Note #8,
  its unit, slot 3 drive 2, taken out of DEVLST, its driver NODEV); the bridge's interrupt handler given to ProDOS
  (ALLOC_INTERRUPT), once, kept. BERR ($9810, 38928): 0, or why not. BRUN again: the song stopped, the code copied
  again, the handler kept. Not GETBUFR: with a block reserved, BASIC.SYSTEM opens no file (CAT, BLOAD: NO
  BUFFERS AVAILABLE).
- **LOAD**: in the main memory (the MLI's): the pathname made full (a partial one after ProDOS's prefix, which
  BASIC.SYSTEM leaves empty: then the volume of the last device used, DEVNUM's ON_LINE name, as BASIC.SYSTEM does);
  the file read through the MLI (OPEN, GET_EOF, READ 512 bytes at a time, CLOSE), each part UPLOADed to the card's
  RAM after the one before: the MOD as is, at 0. Then, in the aux, its headers and orders read back through
  ADDR/DATA, its 31 samples defined (SAMPLE 1-31: after the patterns, 1084 + patterns * 1024). Put on the disk from
  the computer by the disk editor's Add files.
- **Its ticks**: START, the Mockingboard's first VIA (the card's) interrupting at the tempo, T1 free-running
  (125 BPM: 50 Hz; F with 32 or more, the latch from a table), and the 6502's interrupts on (CLI: BASIC.SYSTEM's
  prompt leaves them off). ProDOS calls the bridge's handler; the bridge goes to the aux for the tick. A tick: a
  row's notes on its first (every SPEED ticks, read through ADDR/DATA; the card's ADDR saved first, put back
  after), then the effects, then one command list for the 4 voices (PLAY a note, from its offset; else SET its
  period, volume, pan), run by GO. The Amiga's periods go to the card as they are (PERIOD): no division on the 6502. The handler claims the VIA's T1 only when its interrupt is on (IER and IFR): another card's, C set.
- **INTCXROM**: the //e's ROM turns it on before $3FE (its IRQ entry, $C3FA: ProDOS's dispatch then the handler),
  and the console's G starts a program with it on (the //e's keyboard loop runs in its internal ROM): the slots'
  ROMs, the VIA, hidden. The installer, START, STOP, PAUSE, RESUME and the handler turn it off ($C006) for the VIA,
  then back as they found it.
- **Its effects**: 0 arpeggio, 1 / 2 portamento, 3 tone portamento, 4 vibrato, 5 / 6, 8 pan (the card's), 9 sample
  offset, A volume slide, B position jump, C volume, D pattern break, E1 / E2, E6 pattern loop, E9 retrigger,
  EA / EB, EC note cut, ED note delay, EE pattern delay, F speed / tempo; the finetunes (their periods computed:
  within one of ProTracker's tables). Not: 7 tremolo, E3 E4 E5 E7 EF. 4 channels (M.K.), on voices 0-3, panned
  left, right, right, left (at $40 / $C0: not fully). The song loops at its end.
- **Its cost**: 11.7% of the 6502 at 1 MHz on a busy song (a note every row on the 4 channels, an effect each), its
  longest tick 4,707 cycles (a quarter of one at 125 BPM). Measured in the emulator (version 1, in the main memory),
  its handler on $3FE then: ProDOS's dispatch adds a little, the bridge a few dozen cycles more.

```asm
; slot 4: the 6502's list at a tick, a note on voice 0, voice 1 sliding
list    .db $03, 0, 1        ; PLAY voice 0, sample 1
        .dw 428              ; period 428 (C-2)
        .db 64, $40, 1       ; volume, pan, PERIOD
        .db 0, 0, 0          ; offset 0
        .db $04, 1, $0f      ; SET voice 1: rate (a period), volume, pan
        .dw 320
        .db 48, $c0
        .db 0                ; END
```

### Playing MODs under Applesoft2

1. Install `ASOFT2.SYSTEM`, `BIN/BASIC`, and `BIN/BASIC.LC` from the same build with `CallMain` support.
2. Assemble `examples/soundcard/modplayer.asm` and `examples/soundcard/tracker.asm`. Install them at the volume
   root as `MODPLAYER` and `TRACKER`, both ProDOS BIN files at `$2000`. Use the same binaries with BASIC.SYSTEM.
   MODPLAYER detects Applesoft2 at launch and TRACKER uses the installed player's bridge.
3. Compile `examples/soundcard/play.mod.bas` with `bas2tok --fast` and install the fast form as `PLAY.MOD.FAST`
   at the volume root. Enter `BASIC` from the shell and run `RUN /VOLUME/PLAY.MOD.FAST`, or choose `PLAY.MOD` in DEMO.

Under Applesoft2, the player uses main `$8700-$91FF` and places the bridge in both banks at `$9000`. Set BASIC's HIMEM
to `$8400` before installing it and leave BASIC's workspace at `$9200` or higher. The launcher sets HIMEM and
the installer checks the workspace address. For the intro, use the same `MODPLAYER` and the updated
`INTRO.FX` and `INTRO.FAST`.

From Applesoft2 BASIC, write the command at `$9009` and its parameters at `$9020`, then call `$9006` and read
the error at `$9010`. Playback advances while the player has control with ProDOS interrupts available.
Use the tracker (`$09`, XCALL), `$0C` to call a main-memory routine with interrupts enabled, or `$0D` to wait
for a key. The interpreter masks IRQs while it runs BASIC statements.

### Its memory

| Where       | What                                                                                      |
| ----------- | ----------------------------------------------------------------------------------------- |
| main $9000  | the MLI's 1K buffer (LOAD's file)                                                         |
| main $9400  | the MLI's part (LOAD's, CATALOG's): its code, the MLI's parameters, FULL ($95BC)          |
| main $9600  | the part read, 512 bytes                                                                  |
| $9800-$99FF | the bridge, the same bytes in both banks: DISPATCH, BASIC's call block, PBUF, the handler |
| aux $0800   | the player's code and tables                                                              |
| aux $1C00   | its variables (STATUS's 40 bytes at $1E40)                                                |

The aux memory's $0000-$07FF is left alone (the 80-column text page, PAGE2 with 80STORE), and $2000-$BFFF but the
bridge is free (the tracker's at $4000), $9500-$97FF but while CATALOG runs (its copies of FULL and the block).

### Its API

The native interface for the BASIC.SYSTEM layout uses one entry point in main or aux memory. For Applesoft2,
the native entry is `$9000` and uses the same inline arguments with main zero page and stack selected.

```asm
        JSR $9800        ; DISPATCH
        .DB $06          ; the command: SETPOS
        .DW parms        ; its parameters, in the caller's bank
        BCS error        ; carry set: A the error; clear: A 0
        ...
parms   .DB 1            ; the count: the parameters' bytes after it (checked: $04 otherwise)
        .DB 3            ; the position
```

- **The bridge** runs in the caller's bank (RAMRD and RAMWRT the same, ALTZP off): the bytes after the JSR read
  (and skipped on return), the parameters (the count and its bytes, 79 at most) copied to PBUF ($9820) in both
  banks (RAMRD the caller's, RAMWRT main then aux, a byte at a time), the command run in the aux (RAMRD / RAMWRT
  aux), STATUS's PBUF copied back to the caller's parameters, the caller's bank again. What goes across the switch
  is on the stack (the main one: ALTZP off).
- **The ticks**: the enhanced //e's IRQ entry ($C3FA, $C400) saves the memory's switches (RAMRD, RAMWRT, ALTZP,
  the language card, PAGE2) and sets the main memory before ProDOS's dispatch, then puts them back: a tick
  interrupting a program in the aux (the tracker), or the bridge itself, finds the main memory; the handler
  ($9803) switches to the aux for the tick and back.

| Cmd | Name    | Count | Parameters                                                                                                              |
| --- | ------- | ----- | ----------------------------------------------------------------------------------------------------------------------- |
| $01 | LOAD    | any   | the pathname: its length, then its characters (64 at most); then, optional, a progress hook's address                   |
| $02 | START   | 0     | the song from its start (nothing if playing)                                                                            |
| $03 | STOP    | 0     | the VIA's interrupt off, the voices stopped                                                                             |
| $04 | PAUSE   | 0     | the ticks off, the voices stopped, the song where it was                                                                |
| $05 | RESUME  | 0     | the ticks again; the voices from their next notes (after a STEP, the next row's)                                        |
| $06 | SETPOS  | 1     | the position (0 - SONGLEN-1): the next row its pattern's first, as B                                                    |
| $07 | MUTE    | 1     | the channels muted (bits 0-3): their voices stopped, their effects still computed                                       |
| $08 | STATUS  | 40    | filled: the 40 bytes below, taken between two ticks                                                                     |
| $09 | XCALL   | 2     | an address in the aux: JSR there (RAMRD / RAMWRT aux), its RTS back to the caller                                       |
| $0A | STEP    | 0     | paused, the next row's ticks, paused again: voices stopped, TICK at SPEED                                               |
| $0B | CATALOG | 4+    | a directory listed in the aux memory: a pathname (none: LOAD's current directory), the list's address, the most entries |

CATALOG's list, at its address in the aux memory: the directory's full pathname (65 bytes: its length, then it, no
/ at its end), the entries' count, then each entry, 20 bytes: its storage type and name's length (ProDOS's byte),
its name (15), its file type, its EOF (3, low byte first). The deleted entries and the headers left out, the others
as ProDOS keeps them. Its main part (MDIR) opens the directory, reads a block at a time (its 512 bytes, with FULL,
copied to the aux's $9500-$97FF), closes it; the aux code picks the entries.

LOAD's progress hook (version 5): its address after the pathname (the count the pathname's length + 3), in the main
memory; JSR'd after each 512 bytes UPLOADed, in the main memory, A the part of the file loaded (0-255: the bytes
loaded / 256 * 256 / the file's / 256, 255 all of it), X and Y free; it returns by RTS and calls neither the MLI nor
the library. The loading screen of the [intro](DEMOS.md#the-intro) draws its bar with it. Its code (MHOOK, MPROG)
in the bridge: the main stub is full.

LOAD refuses a file that isn't a 4-channel MOD: M.K., M!K!, 4CHN or FLT4 at 1080 ($F8, nothing loaded).

The errors: a ProDOS one (LOAD's: $46 file not found...), $01 an unknown command, $04 the count, $F8 not a MOD, $FB SETPOS past
the song's end, $FC no song loaded, $FD the file over the card's 1M; the installer's, $FA no aux memory, $FE no
sound card.

**From BASIC**: the bridge's call block, at $9806 (38918): `JSR DISPATCH`, the command at $9809 (38921), PBUF's
address, then the error to BERR ($9810, 38928), `RTS`. The parameters POKEd at PBUF ($9820, 38944: the count, then
them), the command POKEd, `CALL 38918`, `PEEK(38928)`. LOAD: `POKE 38944, LEN(F$) + 1: POKE 38945, LEN(F$)`, the
characters after (its progress hook: `POKE 38944, LEN(F$) + 3`, the address's two bytes after the characters); STATUS: `POKE 38944, 40`, then its bytes from 38945.

| Address | What                                            |
| ------- | ----------------------------------------------- |
| $9800   | DISPATCH                                        |
| $9803   | the interrupt handler (ProDOS's)                |
| $9806   | BASIC's call block; its command at $9809        |
| $9810   | BERR: the installer's or the call block's error |
| $9811   | the API's version: 5 (LOAD's progress hook)     |
| $9812   | `"MP"`: installed                               |
| $9814   | ProDOS's number of the interrupt handler        |
| $9820   | PBUF: the parameters (80 bytes)                 |

STATUS's 40 bytes:

| Offset | What                                                                                |
| ------ | ----------------------------------------------------------------------------------- |
| +0     | POS: the position in the orders                                                     |
| +1     | ROW (0-63): the row playing, or the next one at TICK 0                              |
| +2     | TICK: the ticks done in the row (0: the next row's coming)                          |
| +3     | SPEED: ticks a row                                                                  |
| +4     | BPM                                                                                 |
| +5     | the pattern (the orders' at POS)                                                    |
| +6     | SONGLEN                                                                             |
| +7     | the patterns' count                                                                 |
| +8     | ROWSEQ: one more each row (a jump, a SETPOS too), wrapping                          |
| +9     | flags: bit 7 playing, bit 6 paused, bit 5 a STEP's row playing, bit 0 a song loaded |
| +10    | MUTE's channels                                                                     |
| +11    | the card's slot * $10                                                               |
| +12    | 4 bytes, a channel each: its sample (1-31, 0 none)                                  |
| +16    | its volume (0-64), as heard (after the slides)                                      |
| +20    | its period's low bytes, as heard (after the arpeggio, the vibrato)                  |
| +24    | its period's high bytes                                                             |
| +28    | its effect (0-F)                                                                    |
| +32    | its parameter                                                                       |
| +36    | HITS: one more each note started on the channel (muted too)                         |

The handler saves the card's ADDR and restores it after its tick: a client reads the song in the card's RAM (its
patterns, its samples) through ADDR / DATA, the song playing. A client running its own lists on the card (sound
effects) writes CMD and GO between SEI and CLI.

## Its panel

From the expansion slots' popover (see ../DEVICES.md, Panels): `soundcard.panel.vue`, from `SoundCard.info()`
(`sound.card.info.ts`), asked 4 times a second.

- Its state: the version, the sample RAM used (its bytes not 0) and ADDR, the samples defined, the voices playing
  (muted, ENDED's bits not read), the mixer (the levels, the AYs' channels' pans: L, C, R, or L64...), the IRQ, the
  last list (OK or its error, CMD).
- **Voices**: those given a sample (or all 32): its number at PLAY (`Voice.sampleIndex`), the rate, the volume, the
  pan, where it is in its sample (its loop in green). Mute (M) and solo (S): the debugger's, not the card's
  (`Voices.muted`, neither RESET nor a save state touch it), a muted voice moving on unheard as with the sound off;
  the panel's `mute` action (the voices' mask). Stop all: STOP's (`stop`, a mask), nothing in ENDED.
- **Samples**: each defined, its address, length, loop, format, the voices playing it; its waveform's outline
  (`OUTLINE_POINTS` slices, a min and a max each), its loop shaded, the voices' positions in cyan.
- **Sample RAM**: the 1M by blocks of 256 bytes (`RAM_BLOCK`; 1M a refresh is too much to send), 16 rows of 64K:
  grey, the bytes not 0 of no sample (a MOD's header and patterns); a sample's in its own colour; brighter the more
  bytes not 0; ADDR in white. Under the pointer: the block's addresses, its bytes not 0, its samples.

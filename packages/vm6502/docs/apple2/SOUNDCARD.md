# The sound card

A //e slot card (`slots/soundcard/`, `soundcard` in the slots' list): a Mockingboard, and beside it a sample player
with its own RAM, its voices for a MOD player the 6502 runs (`examples/soundcard-mod.asm`). The video card's way:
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
   offset (a MOD's 9xx); `examples/soundcard-mod.asm`, a library under BASIC.SYSTEM reading the song from a ProDOS
   disk; its menu, `examples/soundcard-modplay.bas`.
5. **The mixer** (done, version 4): MIXER.
6. **Its panel** (done, [Its panel](#its-panel)): its voices, its samples, its sample RAM.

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

On the 6502 (`examples/soundcard-mod.asm`), not in the card: the Amiga's way, its 68000 running the song, its Paula
playing the samples. The card stays a sound chip; the program has the song in hand (its own sync points, effects,
formats; sound effects on the voices after the song's).

- **A library under BASIC.SYSTEM**: MODPLAYER, a BIN at $7800 (assembled from the listing, then BSAVEd on the
  ProDOS disk: `BSAVE MODPLAYER,A$7800,L4507` from BASIC.SYSTEM, or the console's `BSAVE MODPLAYER $7800:$899A`),
  its variables and buffers up to $99FF (BASIC.SYSTEM's code from $9A00). Its entry points: LOAD ($7800), START
  ($7803), STOP ($7806); ERR ($7809) says why one failed (a ProDOS error, $FE no sound card, $FD over 1M, $FC no
  song loaded); PATH ($7810) the pathname LOAD reads. Its menu, `examples/soundcard-modplay.bas` (PLAYMOD): the
  directory, a file asked for, played until a key. A game can use it the same way, with its own menu.
- **Its place**: `HIMEM: 29696` ($7400) first, no file open. BASIC.SYSTEM keeps its 1K general buffer at HIMEM
  ($7400-$77FF; a file opened, its buffer there, the general one moved below): the player starts above it. Not
  GETBUFR: with a block reserved, BASIC.SYSTEM opens no file (CAT, BLOAD: NO BUFFERS AVAILABLE).
- **LOAD**: the card found (a VIA at $Cn00, then `"SC"` in that slot's I/O); the pathname made full (a partial one
  after ProDOS's prefix, which BASIC.SYSTEM leaves empty: then the volume of the last device used, DEVNUM's ON_LINE
  name, as BASIC.SYSTEM does); the file read through ProDOS's MLI (OPEN, GET_EOF, READ 1.5K at a time, CLOSE), each
  part UPLOADed to the card's RAM after the one before: the MOD as is, at 0. Then its headers and orders read back
  through ADDR/DATA, its 31 samples defined (SAMPLE 1-31: after the patterns, 1084 + patterns * 1024). Put on the
  disk from the computer by the disk editor's Add files.
- **Its ticks**: START gives ProDOS its interrupt handler (ALLOC_INTERRUPT; STOP, DEALLOC_INTERRUPT), the
  Mockingboard's first VIA (the card's) interrupting at the tempo, T1 free-running (125 BPM: 50 Hz; F with 32 or
  more, the latch from a table). A tick: a row's notes on its first (every SPEED ticks, read through ADDR/DATA),
  then the effects, then one command list for the 4 voices (PLAY a note, from its offset; else SET its period,
  volume, pan), run by GO. The Amiga's periods go to the card as they are (PERIOD): no division on the 6502.
- **INTCXROM**: the //e's ROM turns it on before $3FE (its IRQ entry, $C3FA: ProDOS's dispatch then the handler),
  and the console's G starts a program with it on (the //e's keyboard loop runs in its internal ROM): the slots'
  ROMs, the VIA, hidden. LOAD, START, STOP and the handler turn it off ($C006) for the VIA, then back as they found
  it.
- **Its effects**: 0 arpeggio, 1 / 2 portamento, 3 tone portamento, 4 vibrato, 5 / 6, 8 pan (the card's), 9 sample
  offset, A volume slide, B position jump, C volume, D pattern break, E1 / E2, E6 pattern loop, E9 retrigger,
  EA / EB, EC note cut, ED note delay, EE pattern delay, F speed / tempo; the finetunes (their periods computed:
  within one of ProTracker's tables). Not: 7 tremolo, E3 E4 E5 E7 EF. 4 channels (M.K.), on voices 0-3, panned
  left, right, right, left (at $40 / $C0: not fully). The song loops at its end.
- **Its cost**: 11.7% of the 6502 at 1 MHz on a busy song (a note every row on the 4 channels, an effect each), its
  longest tick 4,707 cycles (a quarter of one at 125 BPM). Measured in the emulator, its handler on $3FE then:
  ProDOS's dispatch adds a little.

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

# The sound card

A //e slot card (`slots/soundcard/`, `soundcard` in the slots' list): a Mockingboard, and beside it a sample player with its own RAM and a
MOD player. The video card's way: what exists keeps working, the new runs on a coprocessor the 6502 gives commands
to. Notes from the design discussion of 2026-12-04.

## Why it needs help

The Mockingboard's AYs make square waves; samples go through a channel's 4-bit volume, the 6502 writing each one
from a timer interrupt. At 8 kHz, about 120 cycles a sample for the interrupt, the voices' pitch, their mix and the
VIA's write: one or two voices at most, at 4 bits, and the 6502 does nothing else. A MOD is 4 voices (or 8) of 8-bit
samples, resampled and mixed. The IIgs's Ensoniq (the DOC, an ES5503) did it in hardware: 32 oscillators, 64K of
its own RAM. So the 6502 issues commands and the card plays, as the IIgs's 65816 did with its DOC.

The DOC's own limits, not kept: its 64K, a zero byte stopping an oscillator (the samples' zeros remapped to 1),
waves of a power-of-two size on a matching boundary (a MOD's loops don't fit: a pair of oscillators, swapped on
their interrupts). Here: 1M of sample RAM, any byte, any loop.

## As a real card

The ES5503 isn't made anymore, nor any sample-playing chip for a 6502 bus; those that are (the VS1053, the SAM2695)
are General MIDI synths or decoders, their own sounds, not the program's. So, as the recent Apple II cards do, a
microcontroller is the card, all of it:

- **An RP2350**: its PIO follows the bus (74LVC transceivers between its 3.3 V and the //e's 5 V), one core serves
  it (the VIAs, the registers, the DMA), the other plays (the AYs emulated, the voices, the MOD).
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
4. **The MOD player**: MOD, MODCTRL; POS, ROW, SYNC read back.
5. **The mixer**: MIXER.
6. **An example, its panel**: `examples/soundcard-mod.asm`, the card's panel (its voices, the MOD's position).

## The Mockingboard

As `slots/mockingboard/` (`mockingboard.card.ts`): $Cn00-$CnFF, A7 the VIA ($Cn00 the first, $Cn80 the second),
A3-A0 its register; port A the AY's data bus, port B its control lines; the timers' IRQs. The programs written for a
Mockingboard find it and play on it, unchanged. The AYs go left (the first) and right (the second), as on the
Mockingboard C.

## Identification

The Mockingboard has no ROM: its VIAs take the whole $Cn00-$CnFF, so no signature there (as the video card's
`"VC"` at $CnF0). The card's own is in its registers, at `$C080 + slot * $10`, which the Mockingboard doesn't
decode.

| Offset | Value   | What                                                                     |
| ------ | ------- | ------------------------------------------------------------------------ |
| $D     | $02     | The version (1: the Mockingboard, the sample RAM, UPLOAD; 2: the voices) |
| $E-$F  | $53 $43 | `"SC"`: this sound card                                                  |

A program finds a Mockingboard as it does now (its VIA's timer counting down, at $Cn04), then reads $C08E/$C08F
of that slot: `"SC"`, this card. Not every slot: another card's $C0nX can have side effects (a Disk II's motor and
latches).

## Registers

`$C080 + slot * $10 + offset`. RESET puts them back to their power-on values, stops the voices and the MOD, keeps
the sample RAM and the samples' definitions (SAMPLE).

| Offset | Name    | Read / write                                                                                                               |
| ------ | ------- | -------------------------------------------------------------------------------------------------------------------------- |
| $0     | ENDED   | Read: the lowest voice whose sample ended (0-31), and its bit cleared; $FF none. All read: the IRQ's bit 0 cleared         |
| $1-$3  | ADDR    | The sample RAM's address, 20 bits (low, middle, high's bits 0-3); read back where the next goes                            |
| $4     | DATA    | The sample RAM's byte at the address, then the address + 1 (wraps at 1M)                                                   |
| $5     | SYNC    | Read: the last 8xx effect's value the MOD played (the demos' sync)                                                         |
| $6     | POS     | Read: the MOD's position in its order list                                                                                 |
| $7     | ROW     | Read: the MOD's row in its pattern (0-63)                                                                                  |
| $8     | IRQ     | Read: bit 7 IRQ pending, bit 6 enabled, bit 2 SYNC, bit 1 the MOD's end, bit 0 ENDED. Written: bit 7 clears, bit 6 enables |
| $9     |         | Reserved                                                                                                                   |
| $A-$B  | CMD     | The command list's address in the //e's memory; after an error, the bad command's                                          |
| $C     | GO      | Written: runs the list at CMD. Read: STATUS, bit 7 BUSY (never), bit 6 ERROR, bits 0-3 why, as the video card's            |
| $D     | VERSION | Read: $01                                                                                                                  |
| $E-$F  | ID      | Read: `"SC"`                                                                                                               |

The IRQ is the card's own, ORed with its VIAs' on the //e's IRQ line: a program on the Mockingboard's timers sees
nothing new while the card's IRQ is off (at power on).

## Command lists

As the video card's ([Command lists](VIDEOCARD.md#command-lists)): GO runs the list at CMD to END, read by DMA as
the 6502 sees the memory, the 6502 halted a cycle per byte read; the commands run at once. An unknown opcode or a bad
parameter stops the list, sets ERROR, leaves CMD at the bad command. Numbers are low byte first; a sample RAM
address is 3 bytes (20 bits).

| Opcode | Command | Parameters                                                                                               | Bytes |
| ------ | ------- | -------------------------------------------------------------------------------------------------------- | ----- |
| $00    | END     |                                                                                                          | 1     |
| $01    | UPLOAD  | the sample RAM's address (3), the //e's address, the length                                              | 8     |
| $02    | SAMPLE  | a byte, the sample (0-255); its address (3), length (3), loop start (3), loop length (3), format         | 15    |
| $03    | PLAY    | a byte each: voice (0-31), sample; the rate, volume (0-64), pan, flags                                   | 8     |
| $04    | SET     | a byte each: voice, which (bits: 0 rate, 1 volume, 2 pan, 3 the rate a period); the rate, volume, pan    | 7     |
| $05    | STOP    | the voices, 32 bits (bit n: voice n)                                                                     | 5     |
| $06    | MOD     | the MOD's sample RAM address (3); a byte each: the first voice, the start position, flags                | 7     |
| $07    | MODCTRL | what (0 stop, 1 pause, 2 resume, 3 volume, 4 mute); its value, 4 bytes (a byte in the first, or 32 bits) | 6     |
| $08    | MIXER   | a byte each: master, the AYs', the voices' levels (0-255); the AYs' pans, 6 bytes                        | 10    |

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

Never an error: UPLOAD, STOP, PLAY of a sample not defined (length 0: it ends at once), SET of a voice stopped (its
fields kept for nothing: PLAY sets them all).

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

A voice plays a sample from its start: its rate, in Hz (1-65535), or with flags' bit 0 (PERIOD) an Amiga period
(the rate 3,546,895 / period, PAL), what a MOD's notes are; the volume 0-64 (a MOD's); the pan, 0 left, 128 the
centre, 255 right (a balance: the centre at full on both sides). Resampled with a linear interpolation, at the
card's 48 kHz (the emulator's: at its output's rate). A voice at full volume is as loud as the //e's speaker: 32 of
them can clip, MIXER to come. A sample without a loop ends: the voice stops, its bit set in ENDED, the IRQ's bit 0.
The voices move on with the sound off too (unheard): a program waiting for ENDED doesn't hang.

### SET ($04)

A playing voice's rate, volume or pan, which's bits telling which change (bit 0 the rate, 1 the volume, 2 the pan),
without restarting it: slides, vibrato. With bit 3 (PERIOD), the rate an Amiga period, as PLAY's.

### STOP ($05)

The voices of its 32 bits stopped at once (bit n: voice n): not ended, nothing in ENDED.

### MOD ($06)

Plays a MOD from the sample RAM, the file as is (UPLOADed): ProTracker's 4 voices (`M.K.`, `M!K!`), 6 and 8
(`6CHN`, `8CHN`), their 31 samples and effects (0-F, the E ones, F speed and tempo). On its voices from the first
(4 of them: 0-3), the others the program's (a game's sound effects over its music). From the start position; flags'
bit 0, loop at the end (else stop, the IRQ's bit 1). Effect 8, unused by ProTracker, is the demos': its value in
SYNC, the IRQ's bit 2. The card makes its samples' SAMPLE entries itself, from 224 up (224-254).

```asm
; slot 4: the MOD at $000000 in the sample RAM, looping
list    .db 6               ; MOD
        .db 0, 0, 0         ; its address
        .db 0               ; on voices 0-3
        .db 0               ; from position 0
        .db 1               ; loop
        .db 0               ; END
```

### MODCTRL ($07)

The MOD playing: stop, pause, resume; its volume (0-64, over its own); mute, the voices' bits (32 bits: bit n, voice
n muted, its effects still run).

### MIXER ($08)

The output: the master level, the AYs' and the voices' (their balance); each AY channel's pan (A, B, C of the
first, then the second's), the Mockingboard C's at power on (left, left, left, right, right, right).

# The video card

A //e slot card with its own output (`slots/videocard/`): the //e's modes (its text in an 8x8 font, the ROM's or one of
the program's) and its own
320x200x8, a byte per pixel through a 256-colour palette. Notes from the design discussion of 2026-11-30.

## Why it needs help

A //e frame is about 17,030 cycles; the 320x200x8 screen is 64,000 bytes. The 6502 through a data port with an
auto-incrementing address: 4 cycles a pixel unrolled (`STA port`), about 15 frames (0.25 s) to clear the screen; a
real loop (`LDA (src),Y / STA port / INY / BNE`), about 14 cycles a pixel, close to a second. So the 6502 issues
commands and the card draws, as on the MSX2's V9938.

## The plan, step by step

1. **Access** (done): 128K of VRAM, a 17-bit address (256K, 18 bits, since step 7), a data port moving by a signed
   step, the palette's ports.
2. **Fill** (done): command lists read by DMA; FILL (a colour), TILE (a VRAM tile repeated, anchored to the VRAM's
   0, 0: seamless neighbours), PAT8 (an 8x8 1bpp pattern, foreground and background colours).
3. **Copy** (done): COPY, a VRAM rect to another, a transparent colour, raster ops (copy, XOR, OR, AND): scrolling,
   sprites from off screen, an XOR cursor.
4. **Colour expansion** (done): EXPAND, 1bpp from the //e's memory, 8bpp in VRAM (foreground / background, or a
   transparent background): 8 pixels per byte; text. UPLOAD, bytes from the //e's memory: sprites, tiles.
5. **Display** (done): its own frame, a VBL flag and interrupt; DISPLAY, the display start (hardware scrolling, page
   flipping); CYCLE, the palette's ranges cycling on their own.
6. **Sprites**: hardware ones, 64 (32 at first), over the bitmap.
    - 6a (done): their table, SPRITES (from the //e's memory, at the next VBL), position, image, key colour, order.
    - 6b (done): flips, behind the bitmap.
    - 6c (done): collisions, read back through the registers, their interrupt.
7. **Font** (done): FONT, the //e's text in a font of the program's, in VRAM; the VRAM grown to 256K for it.
8. **Console** ([The console](#the-console)): the //e's text in colours, a colour per cell.
    - 8a (done): COLOURS, a colour plane in VRAM, the text drawn through it; FILL and COPY colour it already.
    - 8b (done): the console, PR#n: the colour codes taken, the rest printed by the //e's firmware; the card
      colouring what is written to the text page (COLOURS' TRACK), 40 and 80 columns.
    - 8c (done): the console's input ([The cursor](#the-cursor)): PR#n hooks KSW too, as PR#3 does. In 40 columns
      the cursor drawn by the card, blinking at the frame's pace (the //e's blink counts the 6502's cycles, too fast
      at 4 MHz); in 80, the //e's own KEYIN (its solid cursor, ESC editing).
9. **VRAM management** (done, [The VRAM's layout](#the-vrams-layout)): the VRAM's regions laid out by the card, not
   each program. Fonts first: a font anywhere is no use, and the card can't tell a font from other bytes once FONT
   points elsewhere. 8 fonts, each a number, at addresses fixed in the card's code: 8 rows each at the VRAM's end,
   from row 811 down (font 0 at 811, font 1 at 803... font 7 at 755). FONT takes a font's number, not an address;
   LOAD_ROM loads it there. The console's colour plane just above them (rows 731-754). Everything below, from row
   200, is the program's: sprites, tiles, images.
10. **Text** (done): TEXT, a string from the //e's memory drawn in one of the card's fonts, the ROM's or a RAM one:
    the programs no longer carry glyphs of their own, nor build an EXPAND a character.
11. **The cursor's shape** (done, [CURSOR](#cursor-0d)): the console's 40-column cursor, any glyph, over the
    character or in its place, blinking at its own pace or steady, or hidden; the console's Ctrl-C for BASIC.
12. **The line input** ([The line input](#the-line-input)): the card's firmware, its $C800-$CFFF ROM, editing the
    line GETLN reads.
    - 12a (done): 40 columns: insert mode (Open-Apple-E, the underscore cursor), DELETE (left) and Ctrl-D (under
      the cursor), ← and Return anywhere in the line.
    - 12b: 80 columns (the 80-column firmware's KEYIN for now), more of a modern editor's keys.

Commands are issued as a list in the //e's memory the card reads by DMA (16 I/O bytes are too few for their
parameters): the ProDOS MLI / SmartPort parameter block's shape, the DMA of the C64's REU, the command lists of the
Atari's ANTIC or the Amiga's Copper. On the //e, the slots' DMA line (the Z-80 SoftCard's) makes it plausible. The
STATUS register has a BUSY bit from the start, though the card works at once for now.

## Identification

Its ROM, $Cn00-$CnFF (`video.card.rom.ts`), tells what it is, and holds the console's hook
([The console](#the-console)).

| Address     | Value   | What                                                                                    |
| ----------- | ------- | --------------------------------------------------------------------------------------- |
| $Cn05       | $38     | The Pascal 1.1 firmware protocol's signature (Apple II Technical Note Misc #8)          |
| $Cn07       | $18     |                                                                                         |
| $Cn0B       | $01     | The protocol's generic signature                                                        |
| $Cn0C       | $A1     | The device signature: class $A (special purpose), ID 1                                  |
| $Cn0D-$Cn10 |         | The init, read, write and status entry points (low bytes): IORESULT 3 in X, illegal I/O |
| $CnF0-$CnF1 | $56 $43 | "VC": this card, not another of class $A                                                |
| $CnF2       | $08     | The version: 8, the commands $01-$0D, the fonts numbered (FONT, TEXT), the console      |

Not class $8, the 80-column cards: software looking for one would print through it. $Cn00, where PR#n and IN#n
send COUT and RDKEY: IN#n points KSW at $Cn05, the console's input ([The cursor](#the-cursor)); PR#n hooks the
console, its output and its input ([The console](#the-console)). The versions: 1, the commands $01-$09, 128K of VRAM; 2, FONT ($0A), 256K; 3, COLOURS
($0B); 4, COLOURS' TRACK and the console; 5, the fonts numbered (FONT takes a number, not an address), TEXT ($0C),
the console's plane at row 731; 6, the console's input (PR#n hooks KSW too, the card's cursor); 7, the cursor's shape (CURSOR, $0D; Ctrl-C); 8,
the line input's firmware ($C800-$CFFF: insert mode, INSERT at $CnFD). The card's panel
shows it.

A program finds the card's slot rather than assuming one. The slots' ROMs show with INTCXROM off: findCard turns it
off for its scan and puts it back as it was. It can be on: the //e's 80-column firmware runs in the internal ROM, its
keyboard loop too, where the debugger's G interrupts it at the BASIC prompt.

```asm
; Finds the video card: X its slot (1-7), carry clear; carry set without one.
; ($06) left at its ROM ($Cn00), $08 used; INTCXROM as it was.
findCard:
        lda $C015           ; RDCXROM: bit 7 set, the internal ROM showing
        pha
        sta $C006           ; the slots' ROMs
        jsr scan
        pla
        bpl done
        sta $C007           ; the internal ROM back
done:
        rts
scan:
        ldx #7              ; from slot 7 down
nextSlot:
        txa
        ora #$C0
        sta $07             ; ($06): $Cn00
        lda #0
        sta $06
        ldy #5              ; its 6 bytes, the last first
check:
        sty $08
        lda idOffsets,y
        tay
        lda ($06),y
        ldy $08
        cmp idValues,y
        bne notIt
        dey
        bpl check
        clc                 ; found
        rts
notIt:
        dex
        bne nextSlot
        sec                 ; none
        rts
idOffsets:
        .db $05, $07, $0B, $0C, $F0, $F1
idValues:
        .db $38, $18, $01, $A1, $56, $43
```

Then its version, `LDY #$F2 / LDA ($06),Y` (INTCXROM off), and its registers, `slot * $10` in X (`TXA / ASL / ASL / ASL / ASL /
TAX`): `STA $C080+offset,X`. The examples below assume slot 1.

## Registers

`$C080 + slot * $10 + offset` (`video.card.regs.ts`). RESET puts them back to their power-on values, keeps the VRAM
and the palette.

| Offset | Name       | Read / write                                                                                                          |
| ------ | ---------- | --------------------------------------------------------------------------------------------------------------------- |
| $0     | MODE       | 0 the //e's modes, 1 320x200x8; another value is ignored                                                              |
| $1-$3  | ADDR       | The VRAM address, 18 bits (low, middle, high's bits 0-1); read back where the next goes                               |
| $4-$5  | STEP       | Added to the address after each DATA access: signed 16 bits, 1 at power on                                            |
| $6     | DATA       | The VRAM byte at the address, then the address moves by the step (wraps at 256K)                                      |
| $7     | VBL        | Read: bit 7 IRQ pending, bit 6 IRQ enabled, bit 0 in the VBL. Written: bit 7 clears the pending IRQ, bit 6 enables it |
| $8     | PAL_INDEX  | The palette entry PAL_DATA is at; setting it starts at its red                                                        |
| $9     | PAL_DATA   | Red, green, blue in turn, then the next entry                                                                         |
| $A-$B  | CMD        | The command list's address in the //e's memory; after an error, the bad command's                                     |
| $C     | GO         | Written: runs the list at CMD. Read: STATUS, bit 7 BUSY (never yet), bit 6 ERROR, bits 0-3 why ([STATUS](#status))    |
| $D     | COLL_INDEX | The sprites' collision masks' byte COLL_DATA reads (0-15)                                                             |
| $E     | COLL_DATA  | Read: the masks' byte at COLL_INDEX, then cleared, COLL_INDEX moving on (wraps at 16)                                 |
| $F     | COLL       | Read: bit 7 IRQ pending, bit 6 IRQ enabled. Written: bit 7 clears the pending IRQ, bit 6 enables it                   |

### The //e's mode switches

The address bus reaches every slot: the card decodes the //e's mode switches as well as its own registers, as the
Video-7 and Le Chat Mauve RGB cards do. TEXTOFF, TEXTON, LORES, HIRES ($C050, $C051, $C056, $C057), read or
written, put MODE back to 0, the //e's modes: a program leaving 320x200x8 for BASIC (the Monitor's TEXT and INIT hit
$C051) gets its screen back without knowing the card. MIXED ($C052/$C053) and PAGE2 ($C054/$C055) leave it alone:
with 80STORE on, PAGE2 switches main / aux memory, which a 320x200x8 program may well use. A program setting the
//e's switches behind its bitmap writes MODE again after them.

The bitmap is VRAM $00000-$0F9FF, row after row (320 bytes); the rest is off screen. A column: STEP = 320; up:
STEP = -320 ($FEC0).

```asm
; slot 1: a vertical line at x=160, colour 15
        LDA #1       ; 320x200x8
        STA $C090
        LDA #160     ; address 160
        STA $C091
        STZ $C092
        STZ $C093
        LDA #<320    ; step 320: down a row
        STA $C094
        LDA #>320
        STA $C095
        LDX #200
        LDA #15
loop    STA $C096
        DEX
        BNE loop
```

### STATUS

GO read is STATUS: bit 7 BUSY, never set yet (the card runs a list at once); bit 6 ERROR, set by the last list run
when it stopped on a bad command, its bits 0-3 then saying why (`VideoCardError`), CMD at the bad command. The codes
are each command's own, from $1: the opcode at CMD tells what they mean. $E and $F are the list's own, whatever the
command. A list that runs to END clears them all, and so does RESET. The commands before the bad one have run.

| Command | Code | The error                                                           |
| ------- | ---- | ------------------------------------------------------------------- |
| any     | $F   | an unknown opcode (above $0C)                                       |
| any     | $E   | no END in 64K bytes; CMD at the list's start, where it came back to |
| TILE    | $1   | the tile's w or h 0                                                 |
|         | $2   | the tile off the surface (x + w > 320, y + h > 819)                 |
| COPY    | $1   | the op's bits other than 0-1 and 7 set                              |
| EXPAND  | $1   | the flags' bits other than 7 (TRANSPARENT) set                      |
| DISPLAY | $1   | the row 819 or more                                                 |
|         | $2   | the column 320 or more                                              |
| CYCLE   | $1   | the range 4 or more                                                 |
|         | $2   | the first entry not below the last                                  |
|         | $3   | the flags' bits other than 0 (BACKWARD) set                         |
| SPRITES | $1   | first + count over 64                                               |
|         | $2   | an entry's unknown flags                                            |
|         | $3   | a shown entry's image empty (w or h 0)                              |
|         | $4   | a shown entry's image off the surface                               |
| FONT    | $1   | the flags' bits other than 7 (LOAD_ROM) set; LOAD_ROM with $FF      |
|         | $2   | the font neither 0-7 nor $FF (the ROM's)                            |
| COLOURS | $1   | the flags' bits other than 0 (ON) and 1 (TRACK) set                 |
|         | $2   | with ON, the plane past the VRAM's end (address + 7520 > 256K)      |
| TEXT    | $1   | the flags' bits other than 0, 1 and 7 set; ALT without RAW          |
|         | $2   | the font neither 0-7 nor $FF (the ROM's)                            |
|         | $3   | the advance 0                                                       |

A bad sprite entry sets none of them. Never an error: FILL, PAT8, UPLOAD (no parameter can be wrong), a rect off the
surface or empty (clipped to nothing), a hidden sprite's fields (not checked).

```asm
; slot 1: after GO
        BIT $C09C        ; STATUS: V = bit 6, ERROR
        BVC ok
        LDA $C09C
        AND #$0F         ; the code, the bad command's own
        STA code
        LDA $C09A        ; CMD: the bad command
        STA ptr          ; ptr: a zero page pointer
        LDA $C09B
        STA ptr+1
        LDA (ptr)        ; its opcode
```

## Command lists

Writing GO runs the list at CMD: commands one after the other until END. The card reads it by DMA, as the 6502 sees
the memory (RAMRD, 80STORE…), and halts the 6502 a cycle per byte read; the commands themselves run at once. CMD
stays, so the same list can run again. An unknown opcode or a bad parameter stops the list, sets ERROR and leaves CMD
at the bad command; a list that runs to END clears ERROR ([STATUS](#status), `video.card.commands.ts`).

The VRAM is a 320-wide surface of 819 rows (and 64 bytes): the bitmap is its first 200, the rest off screen. Coordinates and sizes
are 16 bits, low byte first. A rect is clipped to the surface (not wrapped).

| Opcode | Command | Parameters                                                                               | Bytes |
| ------ | ------- | ---------------------------------------------------------------------------------------- | ----- |
| $00    | END     |                                                                                          | 1     |
| $01    | FILL    | x, y, w, h, colour                                                                       | 10    |
| $02    | TILE    | x, y, w, h, the tile's x, y (in VRAM), w, h (a byte each, 1-255)                         | 15    |
| $03    | PAT8    | x, y, w, h, the pattern's 8 rows (bit 7 the left pixel), foreground, background colours  | 19    |
| $04    | COPY    | x, y, w, h, the source's x, y, the op, the transparent colour                            | 15    |
| $05    | EXPAND  | x, y, w, h, the //e's address, pitch, foreground, background colours, flags              | 16    |
| $06    | UPLOAD  | x, y, w, h, the //e's address, pitch                                                     | 13    |
| $07    | DISPLAY | the display start's row (0-818), column (0-319)                                          | 5     |
| $08    | CYCLE   | a byte each: the range (0-3), its first and last entries, frames a step (0: stop), flags | 6     |
| $09    | SPRITES | a byte each: the first sprite (0-31), the count; the table's address in the //e's memory | 5     |
| $0A    | FONT    | a byte each: flags, the font (0-7, $FF the ROM's)                                        | 3     |
| $0B    | COLOURS | flags; the colour plane's VRAM address, 3 bytes (18 bits, low first)                     | 5     |
| $0C    | TEXT    | x, y, the string's address; a byte each: length, font, advance, fg, bg colours, flags    | 13    |

A list is run this way; the examples below are lists only.

```asm
; slot 1: run the list at `list`
        LDA #<list
        STA $C09A        ; CMD
        LDA #>list
        STA $C09B
        STA $C09C        ; GO
        LDA $C09C        ; STATUS: 0, done
```

### FILL ($01)

A rect in a colour: x, y, w, h, the colour.

```asm
list    .db 1              ; FILL: the screen in grey
        .dw 0, 0, 320, 200 ; x, y, w, h: the whole screen
        .db 20
        .db 0              ; END
```

### TILE ($02)

A VRAM tile repeated over a rect: x, y, w, h, then the tile's x, y in VRAM, its w, h (a byte each, 1-255). Each of
the rect's pixels (x, y) gets the tile's (x mod w, y mod h): the tile is anchored to the VRAM's 0, 0, so fills side
by side join up seamlessly. The tile is read first, so it may overlap the rect. A tile of size 0 or off the surface
is an ERROR. A solid colour is also a 1x1 tile.

```asm
list    .db 2              ; TILE: the screen tiled with a 16x16 tile
        .dw 0, 0, 320, 200 ; x, y, w, h: the whole screen
        .dw 0, 200         ; the tile at VRAM (0, 200), off screen
        .db 16, 16
        .db 0              ; END
```

### PAT8 ($03)

An 8x8 1bpp pattern over a rect: x, y, w, h, the pattern's 8 rows (bit 7 the left pixel), the foreground colour
where a bit is set, the background where not. Anchored to the VRAM's 0, 0 like TILE: a pixel (x, y) is the bit
x mod 8 of the row y mod 8.

```asm
list    .db 3               ; PAT8: a brick wall
        .dw 16, 16, 136, 80 ; x, y, w, h
        .db %11111111       ; the pattern: row 0, a bit a pixel
        .db %10000000
        .db %10000000
        .db %10000000
        .db %11111111
        .db %00001000
        .db %00001000
        .db %00001000       ; row 7
        .db 15, 37          ; white on blue
        .db 0               ; END
```

### COPY ($04)

A VRAM rect to another: x, y, w, h, the source's x, y, the op, the transparent colour. The rect is clipped by its
source too. The source is read first, so they may overlap: a scroll.

The op (`VideoCardRop`): bits 0-1 what a source pixel does to the destination's, 0 COPY, 1 XOR, 2 OR, 3 AND; bit 7
TRANSPARENT, the source's pixels of the transparent colour left out (a sprite's background); the other bits must be
zero. The ops work on the colours' indexes, not their RGB: XOR twice gives the picture back (a cursor, a rubber
band), but what it shows in between depends on the palette.

```asm
list    .db 4               ; COPY: the screen up 8 rows
        .dw 0, 0, 320, 192  ; x, y, w, h: the destination, all but the last 8 rows
        .dw 0, 8            ; the source's x, y: 8 rows down
        .db 0, 0            ; COPY; the transparent colour, unused
        .db 4               ; COPY: a 16x16 sprite from off screen, in the middle
        .dw 152, 92, 16, 16 ; x, y, w, h: centred on the screen
        .dw 0, 200          ; the source's x, y: off screen
        .db $80, 0          ; COPY + TRANSPARENT: its colour 0 left out
        .db 0               ; END
```

### EXPAND ($05)

1bpp pixels from the //e's memory to a rect: x, y, w, h, their address, the pitch, the foreground and background
colours, the flags. They are read by DMA, like the list: a row every `pitch` bytes (from a row's first byte to the
next's), (w + 7) / 8 bytes a row, addresses wrapping at $FFFF, a cycle taken from the 6502 per byte; only the bytes
of the clipped rect are read. Bit 7 is the left pixel: the foreground where set, the background where not. The flags:
bit 7 TRANSPARENT, the background left out (text over a picture); the other bits must be 0.

A line of text is one EXPAND: its glyphs' rows side by side, the pitch the line's length.

```asm
list    .db 5              ; EXPAND: "HI" in white over the picture, two 8x8 glyphs side by side
        .dw 152, 96, 16, 8 ; x, y, w, h: centred on the screen
        .dw glyphs         ; the //e's address
        .dw 2              ; pitch: a row every 2 bytes
        .db 15, 0          ; white; the background, unused
        .db $80            ; TRANSPARENT: the background left out
        .db 0              ; END
glyphs  .db %01100110, %00111100 ; H, I: row 0, a bit a pixel
        .db %01100110, %00011000
        .db %01100110, %00011000
        .db %01111110, %00011000
        .db %01100110, %00011000
        .db %01100110, %00011000
        .db %01100110, %00111100
        .db %00000000, %00000000 ; row 7
```

### UPLOAD ($06)

Bytes from the //e's memory to a rect, a byte a pixel: x, y, w, h, their address, the pitch. Read as EXPAND's are:
a row every `pitch` bytes, w bytes a row. A sprite's image or a tile goes off screen with it, then on screen with
COPY or TILE, or is shown as a hardware sprite.

```asm
list    .db 6              ; UPLOAD: the 2nd 16x16 frame of a 64x16 sheet, off screen
        .dw 0, 200, 16, 16 ; x, y, w, h: off screen, below the bitmap
        .dw sheet+16       ; its first pixel
        .dw 64             ; pitch: the sheet's width
        .db 0              ; END
```

### DISPLAY ($07)

The display start: its row (0-818), its column (0-319); out of range, an ERROR. It takes effect at the next VBL:
hardware scrolling, page flipping (see [The display](#the-display)).

The //e's text, the card drawing it (40 and 80 columns), scrolls by it too: its lines from the row's, wrapping at
the text's own height (its rows * 8: 192, the 4 lines above and below not moving), each line from the column's,
wrapping at 320 (a column two of the 640's pixels: a 40-column dot, two 80-column ones). The text page's cells stay
where they are in the //e's memory; only the picture moves (`examples/videocard/scroll-text.asm`: the text page
moved by the arrows, polling the VBL, no IRQ).

The wrap is what scrolls a window with new content, as a terminal does, at no cost: the VRAM a ring, the screen 200
rows of it, a new line drawn just below the screen (off it), then the display start moved down until it shows; the
rows that left at the top reused, much later, for the lines arriving. A line of 9 rows never straddles the ring's
seam (819 = 9 * 91): one rect. `examples/videocard/scroll-log.asm`: a log, its lines arriving at random, scrolled
in with an ease-out (the distance / 8 + 1 rows a frame).

Horizontally there is no such room: the rows are the screen's 320, so the column leaving at one edge is the one
coming in at the other, and the screen is drawn from the VRAM at any time, not at the VBL. A sprite masking a few
columns at an edge makes the room, as the NES's left 8: the VRAM's columns under it are redrawn there, ahead of the
scroll. `examples/videocard/platformer.asm`: a level 8 screens wide, the VRAM a ring of its columns (world x at
x mod 320), a 16-wide black sprite at the screen's left, the columns passing under it redrawn with the world's 320
further on (going right) or their own (going left), a TILE a run of the same tile down a column (TILE's anchor
makes a slice of a tile column right at any x); the enemies SCROLLS sprites, at their world x mod 320.

The //e's text has no rows off screen: its 192 lines are all shown, so scrolled by a few dots, its top row shows at
both ends, its last lines at the top, its first ones at the bottom. A new line written there would show at the top
too. The way out is soft characters: while it scrolls, that row gets glyphs of its own in a RAM font, one a
column, their first lines the new line's characters', the others the old one's; each frame, a line more turns new.
`examples/videocard/scroll-log-text.asm` (40 or 80 columns): the glyphs made by the card, a COPY a column (a glyph
is an 8x1 rect of the font's 8 rows), the 6502 patching their widths. Two fonts, the one not shown written, then
DISPLAY and FONT sent in one list: a glyph changes at once and a display start only at the VBL, so a font written
while shown would be one frame ahead of its display start. Both taken at the same VBL, they change together.

```asm
list    .db 7            ; DISPLAY: the second screen, at row 200
        .dw 200, 0       ; row, column
        .db 0            ; END
```

### CYCLE ($08)

A range of the palette cycling, a byte each: the range (0-3), its first and last entries (first below last), the
frames a step (0: stopped), the flags, bit 0 BACKWARD (the colours moving down), the other bits 0. It takes effect at
the next VBL, then steps on its own (see [The display](#the-display)).

```asm
list    .db 8            ; CYCLE: water, entries 32-47 moving up every 4 frames
        .db 0            ; range 0
        .db 32, 47       ; first, last
        .db 4            ; frames a step
        .db 0            ; flags: up
        .db 0            ; END
```

### SPRITES ($09)

Sprites from a table in the //e's memory: the first sprite (0-63) and the count, a byte each (first + count at most
64), then the table's address. The entries are read by DMA and all checked first: a bad one is an ERROR and none is
set. They are shown from the next VBL; the entries and their use: [Sprites](#sprites).

```asm
list    .db 9            ; SPRITES: hide them all
        .db 0, 64        ; from sprite 0, 64 of them
        .dw zeros        ; 768 bytes of 0: hidden
        .db 0            ; END
```

### FONT ($0A)

The //e's text's font (40 and 80 columns, the card drawing them): flags, then the font, a byte each. Taken at the next
VBL, as DISPLAY. The font: 0-7 one of the card's RAM fonts ([The VRAM's layout](#the-vrams-layout)), $FF the ROM's;
the ROM's font stays, a RAM font is one in the VRAM, its glyphs read at each frame: a glyph changed (DATA, UPLOAD,
COPY…) shows at once.

| Bit | Flag     | What                                                                                      |
| --- | -------- | ----------------------------------------------------------------------------------------- |
| 7   | LOAD_ROM | first, the ROM's glyphs written in the RAM font, at once, laid out as one: a font to edit |

A font is 320 glyphs of 8 bytes (2560), a byte a row from the top, bit 7 the leftmost dot (`video.card.font.ts`). They
are numbered as the //e's video hardware sees the screen's codes:

- 0-255: the primary charset's codes as they are: $00-$3F inverse, $80-$FF normal. $40-$7F are the flashing ones:
  their glyph, then, every 16 frames, its dots inverted (all 8 columns): the card flashes them, the font holds them
  normal (LOAD_ROM: the normal @A-Z, symbols).
- 256-319: the alt charset's $40-$7F (ALTCHARSET on): mouse text, inverse lowercase; not flashing. Its other codes are
  the primary's glyphs.

The //e's 7 dots a glyph are 8 here: the 8th column is the font's own (the ROM's repeats the 7th where a line goes on,
and lights it in the inverse glyphs, so their background joins the next cell's). 2560 bytes are 8 rows of the
surface: font n at row 811 - 8n, its address `(811 - 8n) * 320` (font 0 $3F5C0, font 1 $3EBC0... font 7 $3AFC0).

```asm
list    .db 10             ; FONT: the ROM's glyphs loaded in font 0, shown
        .db $80, 0         ; LOAD_ROM; font 0
        .db 0              ; END
```

The program then changes glyphs: `$3F5C0 + glyph * 8` for font 0, through ADDR / DATA, or UPLOAD (a 320-wide rect of
8 rows, the whole font from the //e's memory). RESET puts the ROM's back; the VRAM keeps the font. A whole font of
the program's (`examples/videocard/font.asm`): FONT with LOAD_ROM (the mouse text kept), then its glyphs written over
the codes that show them, inverted for the inverse ones ($00-$3F, the alt's $60-$7F), as they are for the flashing
and the normal ones; a key, FONT 0 or $FF. `examples/videocard/font-pixelon.asm`: the same program, another font
(Pixelon, a 5x7 pixel font). `examples/videocard/fonts.asm`: both, and the debug bar's, in fonts 0-2, a key switching
between them and the ROM's. Errors: FLAGS, an unknown flag, or LOAD_ROM with $FF; FONT, a number neither 0-7 nor $FF.

```asm
; slot 1: glyph $C1 (A) of font 0 as a smiley, 8 bytes at $3F5C0 + $C1 * 8 = $3FBC8
        LDA #$C8
        STA $C091        ; ADDR
        LDA #$FB
        STA $C092
        LDA #$03
        STA $C093
        LDX #0
loop    LDA smiley,X
        STA $C096        ; DATA, then the next byte
        INX
        CPX #8
        BNE loop
        ...
smiley  .db $3C, $42, $A5, $81, $A5, $99, $42, $3C
```

### COLOURS ($0B)

The //e's text's colours (40 and 80 columns, the card drawing them): flags, then a VRAM address, 3 bytes (18 bits,
low first). Taken at the next VBL, as FONT. Flags 0: the //e's colours, one for the whole text (the address then
unused); bit 0 ON: a colour plane at the address, a foreground and a background a cell, read at each frame: a colour
changed shows at once.

The plane is 24 rows of the 320-wide surface from the address (7520 bytes: 23 rows and 160 bytes): a text row's
foregrounds at x 0-79, its backgrounds at x 80-159, a palette index each (40 columns: the first 40 of each). The
cell (row, col)'s foreground is at `address + row * 320 + col`, its background 80 further. The 4 lines above and
below the text rows stay in the //e's background. Rows 731-754 ($391C0), just above the fonts', keep it out of the
bitmap's way: the console's ([The VRAM's layout](#the-vrams-layout)).

The plane being a rect of the surface, the commands work on it: FILL colours a block of text (a window, a status
line), COPY moves colours as the text moves, TILE paints stripes. The inverse glyphs swap a cell's colours as they
swap the //e's; a RAM font's flashing, the same. RESET puts the //e's colours back; the VRAM keeps the plane.

Bit 1 TRACK, with ON: the card watches the text page and colours what is written there, the console's way
([The console](#the-console)); at once, not at the VBL (the plane set, not yet shown, coloured already). Without
TRACK, the plane changes only as the program changes it: a status line FILLed, then printed into, keeps its colours.
PR#n sets it; a program colouring its text itself leaves it clear.

```asm
list    .db 1                  ; FILL: every foreground white
        .dw 0, 731, 80, 24     ; x, y, w, h: the foregrounds
        .db 15
        .db 1                  ; FILL: every background black
        .dw 80, 731, 80, 24    ; the backgrounds
        .db 0
        .db 1                  ; FILL: row 0, a status line, yellow on dark blue
        .dw 0, 731, 80, 1
        .db 13
        .db 1
        .dw 80, 731, 80, 1
        .db 2
        .db 11                 ; COLOURS: the plane at row 731, shown
        .db $01                ; ON
        .db $C0, $91, $03      ; $391C0: 731 * 320
        .db 0                  ; END
```

### TEXT ($0C)

A string from the //e's memory in one of the card's fonts: x, y, the string's address (16 bits each), then a byte
each: its length, the font, the advance, the foreground and background colours, the flags. EXPAND, the glyphs the
card's own: the program keeps no font, builds no bitmap, and the card reads the string's bytes only (by DMA, a
cycle a character, against EXPAND's 8 for an 8x8 glyph).

- **The length**: 1-255 characters; 0, up to a 0 byte (255 at most).
- **The font**: 0-7 a RAM font ([The VRAM's layout](#the-vrams-layout)), its glyphs read from the VRAM as they are
  then; $FF the ROM's. Not the one FONT shows: any of them, in the //e's modes or in 320x200x8.
- **The advance**: a character's cell, in dots (1-255), 8 high. 8, the glyphs side by side; 7, the //e's spacing
  (the 8th column left out); 6, a narrow font's; past 8, the background colour after the glyph.
- **The characters**: ASCII, bit 7 ignored (`.STR` and the //e's high-bit strings alike), each its normal glyph
  (the font's $80-$FF). RAW, screen codes, a glyph each as the font numbers them (inverse $00-$3F; the flashing
  codes drawn normal, not flashing).

| Bit | Flag        | What                                                                                    |
| --- | ----------- | --------------------------------------------------------------------------------------- |
| 0   | RAW         | the characters are screen codes, not ASCII                                              |
| 1   | ALT         | with RAW: the alt charset's, $40-$7F its glyphs 256-319 (mouse text, inverse lowercase) |
| 7   | TRANSPARENT | the background left out (text over a picture)                                           |

Clipped like a rect: nothing drawn, nor read, from a row off the surface; the characters past its right edge not
read (with length 0, the string read up to its 0 or the edge). Errors: FLAGS, an unknown flag or ALT without RAW;
FONT, a number neither 0-7 nor $FF; ADVANCE, 0.

```asm
list    .db 12                 ; TEXT: a score, yellow on black, in the ROM's font
        .dw 8, 2, score        ; x, y, the string
        .db 0, $FF, 8          ; up to its 0, the ROM's font, 8 dots a character
        .db 13, 0, 0           ; yellow on black, opaque
        .db 12                 ; TEXT: mouse text, the //e's spacing, over the picture
        .dw 8, 12, icons
        .db 3, $FF, 7          ; 3 characters, the ROM's font, 7 dots
        .db 15, 0, $83         ; white; RAW | ALT | TRANSPARENT
        .db 0                  ; END
score   .str "SCORE 001200"
        .db 0
icons   .db $40, $41, $42      ; the alt charset's: closed and open apples, a pointer
```

In `examples/videocard/`, `expand.asm`, `collisions.asm`, `scroll-log.asm` and `invaders.asm` print strings with TEXT.

### CURSOR ($0D)

The console's 40-column cursor ([The cursor](#the-cursor)), at once: its glyph, the flags, the frames, a byte each.

- **The glyph**: a screen code, through the font shown (a RAM font's glyph, any shape). $FF, the //e's
  checkerboard, at power on; $DF, an underscore.
- **The frames**: the glyph shown that many frames, then not as many (1-255; 16 at power on, the //e's flashing
  characters' pace). With STEADY or HIDDEN, 0 keeps them.

| Bit | Flag    | What                                                         |
| --- | ------- | ------------------------------------------------------------ |
| 0   | OVERLAY | the glyph XORed over the character; without it, in its place |
| 1   | STEADY  | not blinking                                                 |
| 2   | HIDDEN  | not shown: the character only                                |

Errors: FLAGS, an unknown flag; FRAMES, 0 while blinking. RESET puts back the checkerboard, in the character's place,
16 frames; a save state keeps them. That is replace mode's cursor: in insert mode ([The line input](#the-line-input))
the underscore is XORed over the character, blinking (or steady, or hidden) as the flags say.

```asm
list    .db 13, $DF, 1, 8      ; CURSOR: an underscore under the character, 8 frames on, 8 off
        .db 0                  ; END
```

## The VRAM's layout

The card's own regions, at the VRAM's end, fixed: a program finds them where they are, the rest is its own.

| Rows    | Address | What                                                    |
| ------- | ------- | ------------------------------------------------------- |
| 0-199   | $00000  | the bitmap (the display start at 0, 0)                  |
| 200-730 | $0FA00  | the program's: images, tiles, sprites, a second screen  |
| 731-754 | $391C0  | the console's colour plane (PR#n, without one set)      |
| 755-818 | $3AFC0  | the fonts, 7 down to 0, 8 rows each: font n at 811 - 8n |

Only a convention: a region the program doesn't use is its own (a font not used, its 8 rows), and the commands go
anywhere. The ring of `examples/videocard/scroll-log.asm` is the whole VRAM, the fonts' rows too: it draws in the
ROM's font.

## The display

The card has its own frame, timed like the //e's: 262 lines of 65 cycles (17,030 cycles, 60 Hz), the bitmap's 200
lines first, then the vertical blank (VBL), lines 200-261 (`video.card.display.ts`). Its cycles are the bus clock's,
the //e's own 1.02 MHz, not the CPU's: at 20 MHz, or at Max, the VBL still comes 60 times a second, as with a
ZipChip or a TransWarp, so a program waiting for it animates at the same pace whatever the CPU's speed (`BUS_MHZ` in
`apple.bus.ts`; at Max, from the CPU's speed measured). The //e's own VBL ($C019) is timed the same way, its frame
not tied to the card's. The emulator draws a whole frame at once, so nothing tears; the VBL is for the program's
timing. At each VBL's start:

- the display start set by DISPLAY takes effect: the picture's first row (0-818) and first column (0-319), the rows
  wrapping at the VRAM's 819th, each row's columns at its 320th. Changing it is hardware scrolling, both ways, at no
  cost; a second screen at row 200 is page flipping (a ring of 819 rows, the screen 200 of them).
  In the //e's text, its lines from the row's, wrapping at the text's height (192), its columns from the column's
  ([DISPLAY](#display-07)).
- the font set by FONT takes effect.
- the palette's cycling ranges (4) step: a range moves its colours up (each entry gets the one before's, the first
  the last's) or down (CYCLE's flags, bit 0 BACKWARD) every `frames` frames, on its own; 0 stops it.
- the VBL's IRQ is set pending; the card asserts its IRQ line while it is enabled too. The handler clears it (VBL
  written with bit 7 set). Without the IMU's handler for the slot, it goes through $FFFE as any card's: the ROM,
  then $3FE.

RESET disables the interrupt, puts the display start back at 0, 0 and stops the cycling; the frame goes on.

```asm
; slot 1: scroll a row down at each VBL, from the IRQ handler ($3FE)
irq     LDA #$C0       ; clear the pending IRQ, keep it enabled
        STA $C097
        INC row        ; the next row, wrapping at 200
        LDA row
        CMP #200
        BCC ok
        LDA #0
        STA row
ok      STA list+1     ; DISPLAY's row, low byte
        LDA #<list
        STA $C09A
        LDA #>list
        STA $C09B
        STA $C09C      ; GO
        LDA $45        ; the //e's ROM saved A there
        RTI
list    .db 7          ; DISPLAY
        .dw 0, 0       ; row, column
        .db 0          ; END
```

## Sprites

64 hardware sprites (`video.card.sprites.ts`), drawn over the 320x200x8 bitmap as it is shown: nothing is written to
the VRAM, so moving one is changing its position, the bitmap under it untouched. A sprite is a VRAM rect, its image
(off screen, UPLOADed there, usually), shown at a position on the screen, its pixels of its key colour left out.
Precedents: the NES's OAM and its DMA ($4014: a page of the 6502's memory to the PPU), the C64's VIC-II, the MSX's
TMS9918.

SPRITES sets `count` of them from `first` (first + count at most 64), their entries read by DMA from the //e's
memory, a cycle taken from the 6502 per byte: a program keeps its table in its own memory and runs the same 6-byte
list at each VBL (64 sprites: 768 bytes, about 4.5% of a frame). They are shown from the next VBL, like DISPLAY: a frame
never shows a half-updated table. An entry, 12 bytes:

| Offset | Size | Field                                                                                       |
| ------ | ---- | ------------------------------------------------------------------------------------------- |
| 0      | 2    | x on the screen, signed: off its edges, it is clipped (SCROLLS: in VRAM)                    |
| 2      | 2    | y on the screen, signed (SCROLLS: in VRAM)                                                  |
| 4      | 2    | the image's x in VRAM (0-319)                                                               |
| 6      | 2    | the image's y in VRAM (0-818)                                                               |
| 8      | 1    | the width (1-255)                                                                           |
| 9      | 1    | the height (1-255)                                                                          |
| 10     | 1    | the key colour: the image's pixels of it left out                                           |
| 11     | 1    | flags: bit 7 VISIBLE, bit 6 BEHIND, bit 5 SCROLLS, bit 1 FLIP_V, bit 0 FLIP_H; the others 0 |

Their position is the screen's, whatever the display start: a scrolling background, the sprites staying put. With
SCROLLS, it is the VRAM's, as the bitmap's pixels are: the sprite scrolls with the bitmap, shown at its position less
the display start, wrapping where the bitmap does (at column 320, at the VRAM's last row; across a seam, it shows on
both sides). A level's blocks, coins, enemies standing still: set once, they follow DISPLAY with no work from the
6502, and their collisions are where they show. FLIP_H
mirrors the image, FLIP_V turns it upside down (both: a half turn): one image for a character facing either way.

An animation is a sheet of frames in VRAM, UPLOADed once: the program changes the entry's image (its x, y in VRAM) as
it changes its position, and SPRITES sends both at the VBL (`examples/videocard/walk.asm`: a character walking, an
8-pose cycle, the next pose every 3 VBLs, FLIP_H for the other way, BEHIND a tree and a rock). A frame bigger than
255x255, or parts animated apart (a character's arm), takes several sprites moved together.

The screen is drawn in layers: the sprites BEHIND the bitmap, the bitmap's pixels not of colour 0 (its background),
the sprites in front. A sprite behind shows only where the bitmap is colour 0: a character walking behind a tree, a
window's frame. In each layer, a lower id is on top; a sprite in front is always over one behind, whatever their ids
(not the NES's quirk, where a sprite behind with a lower id hides the ones in front under it).

They show in 320x200x8 only. A shown sprite's image must lie on the VRAM's surface (not wrapped) and not be empty; a
hidden one's fields are not checked, so a table of zeros hides them all. A bad entry is an ERROR, and SPRITES then
sets none: the entries are all read and checked first. RESET hides them all.

```asm
; slot 1: sprite 0, a 16x16 image at VRAM (0, 200), at x, y; called at each VBL (the IRQ handler)
        LDA x           ; the table's x and y, set by the game
        STA table
        LDA y
        STA table+2
        LDA #<list
        STA $C09A
        LDA #>list
        STA $C09B
        STA $C09C       ; GO
        ...
list    .db 9           ; SPRITES
        .db 0, 1        ; sprite 0, one
        .dw table
        .db 0           ; END
table   .dw 0, 0        ; x, y
        .dw 0, 200      ; the image at VRAM (0, 200)
        .db 16, 16      ; 16x16
        .db 0           ; colour 0 left out
        .db $80         ; VISIBLE
```

### How many to move

The card draws 64 at no cost to the 6502, with no limit per line (the NES: 8 a line, the Mega Drive: 20). The 6502
is the limit: a frame is about 17,030 cycles at 1.02 MHz, and moving a sprite is computing its entry (its x and y,
16 bits each, its image for an animation, its hits) before the table is sent. About 32 sprites moving on their own
at each frame is what a game can afford, its logic, sound and input left room; more is likely to drop frames.

Sprites that don't move cost nothing after their first SPRITES: a list may send a part of the table only (`first`,
`count`), so keep the ones moving at each frame together (0-31, say) and send them alone; the others, sent once,
stay as they are; with SCROLLS, they stay put in the level as it scrolls. Things moving as one (a formation, a row of enemies) can also be one wider sprite (up to 255x255)
rather than several, or be drawn in the bitmap: what the arcades did with a screen full of them.

### Collisions

At each VBL's start, the card finds the collisions of the frame just shown (the table, the display start and the VRAM
it was shown with), as the C64's VIC-II does: two masks, a bit per sprite (bit n, sprite n), 64 bits each.

- sprite with sprite (COLL_DATA's bytes 0-3 for sprites 0-31, low byte first; 8-11 for 32-63): its pixels over
  another sprite's;
- sprite with the bitmap (bytes 4-7 for sprites 0-31; 12-15 for 32-63): its pixels over the bitmap's not of colour 0,
  the sprite in front or behind.

Sprites 0-31's bytes are where they were with 32 sprites: a program using only those reads 0-7 as before. A
sprite's byte: `(id / 32) * 8 + (bitmap ? 4 : 0) + (id / 8) % 4`, its bit `id % 8`.

Only the pixels shown count: the visible sprites', on the screen, not of their key colour. A mask says which sprites
hit something, not which pair: two sprites' bounding boxes then tell. The masks add up from frame to frame until read:
reading a byte (COLL_DATA, at COLL_INDEX, which then moves on) clears it, so a collision is never missed between two
reads. In the //e's modes, no sprite is shown: none is found.

COLL ($F) is the collisions' interrupt, as VBL is the VBL's: pending at a VBL after a frame with a collision (enabled
or not), on the card's IRQ line while enabled too (shared with the VBL's: the handler reads both); written, bit 7
clears it, bit 6 enables it. RESET clears the masks, disables the interrupt.

```asm
; slot 1: did the player (sprite 0) hit anything?
        STZ $C09D       ; COLL_INDEX: byte 0, sprites 0-7 with a sprite
        LDA $C09E       ; COLL_DATA, cleared
        AND #$01        ; sprite 0
        BNE hit
        LDA #4          ; byte 4: sprites 0-7 with the bitmap
        STA $C09D
        LDA $C09E
        AND #$01
        BNE wall
```

## The console

The //e's text in colours, for software that prints (BASIC, the Monitor, any program through COUT), with the //e's
own firmware still printing it (`video.card.console.ts`). Notes from the design discussion of 2026-12-02.

### PR#n

The 80-column firmware's way: PR#3 points CSW at $C300; the first character goes there, which initialises, points
CSW at $C307, then prints it. The card's ROM does the same: PR#n points CSW at $Cn00, which initialises the console
(a write to $CnF8, the card's), points CSW at $Cn07 and KSW at $Cn05 (the input too, as PR#3 does), and goes on at
$Cn07. DOS 3.3 and BASIC.SYSTEM keep $Cn00 in their own vector and copy CSW and KSW back after each call: it
initialises once, $Cn07 and $Cn05 after (BASIC.SYSTEM's VECTOUT and VECTIN checked). IN#n (KSW at $Cn00 itself)
points KSW at $Cn05 and goes on there; any other call is PR#n's. KSW is taken from a ROM routine only (KEYIN,
$C305, $Cn05: $C000 and up), never from a hook in RAM: Applesoft's own PR# (a lowercase `pr#1`, which DOS 3.3
doesn't recognise) calls $Cn00 with DOS's hooks in CSW and KSW, DOS not wrapping the call; DOS's input hook
overwritten, DOS would be gone (`?SYNTAX ERROR` on the next CATALOG), as a lowercase `pr#3` does on a real //e.

The initialisation: without a plane, one at row 731 ($391C0), filled with the //e's text colours (TBCOLOR's, as the
monitor shows them), the pen too: the screen looks the same until a colour code. A plane already set (COLOURS) is
kept, and the pen. TRACK set either way: the card watches the text page.

$Cn07 is the output entry, the Pascal signature's CLC, as $C307 is the 80-column firmware's:

```asm
$Cn07   CLC              ; output ($Cn05 SEC: input, see The cursor)
$Cn08   JMP output
output  BCS input
        STA $CnF9        ; CHAR: the card sees the character
        BIT $CnFA        ; TAKEN: bit 7, a colour code the card took
        BMI done
        PHA
        LDA $4FB         ; MODE: the 80-column firmware active?
        AND #$D6         ;   (bits $D6 clear, as the //e's ROM tests it)
        BNE cout1
        PLA
        JMP $C307        ; the 80-column firmware prints it
cout1   PLA
        JMP COUT1        ; the 40-column screen prints it
done    RTS
input   JMP $Cn70        ; the input (The cursor)
```

The card's side is served at once, as its command lists are: its controller holding the 6502, the DMA's story. Its 16
I/O bytes are all used: the ROM's space is decoded on writes (`writeRom`, as the Mockingboard has its 6522s there);
TAKEN is read there too.

### The console at power on

Without PR#n: two hooks the //e's init script sets (`scripts/init.ts`), for now, in place of a card setting. The
card's slot (`SLOT("videocard")`) is in the hooks' command (`&init::vc_setvid 1`). The slots change at a power on, which
runs the init again: the hooks set again with the slot. The block is last in the init: without the card, it
removes the hooks an earlier load set and returns, its routines (`vc_*`) not defined.

- `SETVID` ($FE93, `LDA #$00` then OUTPORT at $FE95): the hook (`init::vc_setvid`) loads the card's slot in A and goes on
  at $FE95, a PR#n. The reset calls it, DOS 3.3 too at its boot (and keeps CSW and KSW as its own I/O, $AA53): a
  cold boot, Ctrl-Reset, DOS 3.3's prompt, all on the card. A typed PR#0 enters OUTPORT, after the hook: it still
  disconnects the card.
- BASIC.SYSTEM doesn't call SETVID: it sets CSW from its PR#0 vector, $BE10 in its global page, $FDF0 on its disk.
  The hook on its reads (`init::vc_basic_sys`) points it at $Cn00 while it holds $FDF0, nothing else: under DOS 3.3,
  $BE10 is RWTS's code. The cost: under BASIC.SYSTEM, PR#0 no longer leaves the card.

A hook turned off (`OFF pc $FE93`) stays off at the next loads, its slot kept up to date (`HOOK()` 2: set again,
then off). `BC $FE93` (or `BCR $BE10`) and the next load set it back. Without the card, the init removes whatever
hooks are at $FE93 and $BE10. The init prints the console's state, the SETVID hook's: `Video card console ON, slot 1`
(or OFF). The breakpoints are the app's, not the machine's: the hooks are there on another machine
too, where their routines don't exist.

### Why the //e's firmware prints

Not the card owning the output, as a Videx card does: the //e's own routines do much of the printing outside COUT.
Applesoft's HOME, the Monitor's SCROLL, CLREOL, CLREOP, and KEYIN go straight to the internal firmware (GOTOCX,
$C100), which picks its 40- or 80-column code from MODE, not from CSW. A console of the card's own would leave them
clearing half an 80-column screen, or, with MODE faked, the plane out of step. So the //e's firmware prints, all of
it: 40 and 80 columns, its control codes, HOME, ESC editing, its 80-column cursor. The card only
takes its colour codes, and watches the text page to keep the plane in step.

### The colour codes

| Code   | Then                     | What                                             |
| ------ | ------------------------ | ------------------------------------------------ |
| Ctrl-F | a hex digit              | the foreground: palette entry 0-F                |
| Ctrl-B | a hex digit              | the background: palette entry 0-F                |
| Ctrl-C | a hex digit, a character | the cursor: its flags (CURSOR's, 0-7), its glyph |

Taken by the card, never reaching the firmware. Its control codes, from its ROM ($CBB4, a handler a code from
Ctrl-E; below, none): Ctrl-B and Ctrl-C mean nothing to it, nor to COUT1 and DOS (Ctrl-D). Ctrl-F is the 80-column
firmware's cursor off (Ctrl-E on): the console takes it, a program printing it for that loses it. A digit, not a byte: Applesoft's PRINT sets bit 7 of every
character, a byte would carry 7 bits only. Upper or lower case. Not a digit after the code: the code dropped, the
character printed. Ctrl-C's character is the glyph, whatever it is: Applesoft's PRINT gives the normal ones
($A0-$FF), `PRINT CHR$(3)"1_"` an underscore under the character; CURSOR any screen code. 16 pens, the palette's first 16 entries (the IIgs colours at power on, the program's after
PAL_DATA); the plane takes any of 256 through FILL.

```basic
PR#1
PRINT CHR$(6)"C"CHR$(2)"6"" LIGHT GREEN ON MEDIUM BLUE "CHR$(6)"F"CHR$(2)"0"
```

`examples/videocard/colours-40.bas` and `examples/videocard/colours-80.bas` (dropped on the emulator, typed at the
prompt, then run): the 16 pens, a pen a character, a background a cell, inverse, then the screen scrolled, the colours
with it; in 80 columns, the 256 pairs of a foreground and a background. Each finds the card's slot ("VC" and its
version at $CnF0), then PR#n (80 columns: PR#3 first), through `CHR$(4)` under ProDOS.

### The cursor

The enhanced //e's 40-column KEYIN ($C25C in its internal ROM) blinks the cursor by counting: the checkerboard ($FF)
and the character under it swapped each time RNDH's bit 6 changes, 16384 rounds of a 15-cycle loop, about 0.25 s at
1 MHz. At 4 MHz, 60 ms: it hardly blinks. The card draws it instead, at the frame's pace. $Cn05 (SEC, then on to
$Cn70), RDKEY's KSW, A the character under the cursor (RDKEY made its cell flash):

```asm
$Cn70   BIT RD80VID      ; 80 columns: the //e's KEYIN (the 80-column firmware's solid cursor, ESC editing)
        BMI keyin
        PHA
        LDA #$Cn
        STA MSLOT        ; $07F8: an interrupt's handler gives the $C800 space back
        PLA
        BIT $CFFF        ; any other card's $C800 ROM released; this page's next fetch selects the card's
        JMP $C800        ; the firmware (The line input)
keyin   JMP KEYIN
```

The firmware puts the character back in its cell first (read, then written: the console keeps the cell's colours),
then waits for the key as KEYIN does, RNDL / RNDH counting (Applesoft's RND, games' seeds), the cursor the card's:

```asm
        LDY CH
        LDA (BASL),Y     ; the character under the cursor
        STA $CnFB        ; CURSOR_ON: the card's cursor at BASL + CH (the card reads them)
wait    INC RNDL
        BNE key
        INC RNDH
key     LDA KBD
        BPL wait
        STA $CnFC        ; CURSOR_OFF
        BIT KBDSTRB      ; the key, its strobe cleared
        LDY CH
        RTS
```

CURSOR_ON's value is the character under the cursor. Its read of the cell (`LDA (BASL),Y`) is forgotten by the text watcher ([The text
page watched](#the-text-page-watched)): the next character printed takes the pen's colours, not the cursor cell's. The card's output draws the cell with it, the cursor's glyph
in its place or XORed over it, in the cell's colours, through the font shown: at power on the checkerboard 16
frames, the character 16 ([CURSOR](#cursor-0d) and Ctrl-C change them; insert mode, the underscore over it). Moved
(a key typed), the cursor is shown at once, its blink from there. The motherboard's output shows no cursor: the
cell is put back before the wait. The cursor's address, its character, its shape, the insert mode in the console's
state: RESET clears them (replace mode), a save state keeps them.

### The line input

The //e's GETLN ($FD6A) reads a line a key at a time through RDKEY, storing each in its buffer ($200, X its index),
echoing it: ← moves back (the next key typed over), → takes the character under the cursor from the screen (the
escape editing's copy), Return ends the line where the cursor is. The card's firmware (`video.card.firmware.ts`, a
65C02 listing assembled by the mini-assembler for the card's slot) edits the line from below, in 40 columns: GETLN
unchanged, each key it asks for given in a way that gets the line right.

- **Is it GETLN reading?** RDCHAR's return address ($FD37) then GETLN's ($FD77) on the stack, an input hook's frame
  above them (DOS 3.3's, BASIC.SYSTEM's): the key's line editing. Any other read (GET, a program's RDKEY, the
  escape editing's keys): the key as it is, Open-Apple-E too.
- **The line's end**: GETLN only knows the cursor (X). The firmware keeps the end, the characters past X in the
  buffer as on screen. X at 0 elsewhere than where the line started: a new line.
- **Open-Apple-E** (the host's left Alt, a Mac's left Option, with E): insert / replace mode (AppleWorks' key), replace
  at power on. INSERT ($CnFD, the card's), read:
  bit 7 the mode; written: set from bit 7. The card shows it in the cursor: the checkerboard in replace mode, the
  underscore over the character in insert mode.
- **A character in insert mode**, inside the line: the rest moved right in the buffer, given to GETLN (which stores
  it and prints it over the cursor), the rest printed again after it at the next read. The buffer full ($F7
  characters): typed over.
- **DELETE** ($FF at $C000, the //e's DELETE key, top right: the host's Backspace), in insert mode: the character
  left of the cursor taken out: ← given to GETLN, then at the next read the character there taken out. At the
  line's start, nothing. In replace mode, a ←.
- **Ctrl-D** (the host's Delete, fn-Delete on a Mac; the //e has no such key), in insert mode: the character under
  the cursor taken out, the rest moved left in the buffer and on screen. In replace mode, nothing.
- **←** at the line's start: nothing (GETLN would start a new line, its prompt again). Elsewhere GETLN's, the
  character it overwrites with ← in its buffer put back at the next read.
- **Return** inside the line: → given until its end (GETLN takes the characters from the screen), then Return: the
  whole line, not its start.
- **Esc** (the escape editing moves the cursor anywhere), **Ctrl-X** (the line cancelled): the line's end forgotten.

The rest printed through $Cn07 (the card's output, then COUT1 or the 80-column firmware's $C307, not CSW: DOS's hook
left out), ← to come back (the //e's ← goes up a row from the left edge: a line on two rows, three...), from a
routine in the $Cn page that releases $CFFF after ($C307 selects the 80-column firmware's $C800 ROM). The firmware's
state in the slot's screen holes ($0478 + n, $04F8 + n... $0778 + n). A program can still turn insert mode on or
off (`POKE 49661,128` in slot 1).

### The text page watched

With TRACK, the card watches page 1 of the text page ($400-$7FF) as the CPU accesses it: the bus reaches every slot,
as the //e's mode switches do (`ISlotCard.textAccess`), main or aux memory as the //e's switches give it (80 columns:
aux the even columns). The screen holes are not cells. A write to a cell colours it:

- the character just read from another cell (the firmware's scrolls, `LDA (src),Y / STA (dst),Y`): that cell's
  colours, moved with it;
- to the cell just read (the cursor's blink, an ESC-edited character picked and printed back): its colours kept;
- any other: the pen's. A character printed, a line cleared (the pen's background), a program's own POKE.

So a scroll moves the colours with the text, HOME and the clears fill with the pen's background, the cursor leaves
the colours alone. A program copying the screen moves the colours along. The cell under the cursor takes the pen's
colours when ESC moves the cursor off it (the firmware writes the character back unread). Page 2 is not watched.

The console's state: the pen, a code waiting for its digit, TRACK; RESET clears them (the //e's colours, nothing
watched), a save state keeps them.

## Pictures: img2vc

`pnpm img2vc <picture> [options]` (`scripts/img2vc.mjs`, the work in `src/lib/image-convert.lib.ts`): a modern
picture to the card's bytes, a byte a pixel through one palette. A PNG, or another format macOS's sips converts.
`pnpm img2vc --help` lists its options.

- **Sprites from a sheet**: the blobs on its background (the transparent pixels, or the border's most common colour)
  found, in reading order (`--list` numbers them, `--only` picks); or `--rect`s given. Each resampled to `--size`
  (16x16), fitted keeping its aspect, centred on the key colour. Pixel art by majority: a cell takes the colour most
  of its pixels have, the art's edges sharp, a JPEG's noise voted out. Sheets drawn at a different scale for each
  sprite (vector art) come out right: no pixel grid is assumed.
- **A screen, a photo** (`--whole --size 320x200 --average --dither --colours 255 --format bin`): a cell's mean,
  Floyd-Steinberg; every pixel coloured (`--opaque`, the default with `--whole`). 64,000 bytes: more than the //e's
  free memory at once, UPLOADed in strips.
- **The palette**: the colours used, the close ones merged, cut down to `--colours` (median cut, by variance), the
  most used first. The key's entry gets the background's colour.
- **Its output**: a listing for the mini-assembler and tsAsm, its palette table (`.DB entry, red, green, blue`) and
  its images. `ascii`: a `.STR` a row, a letter a colour (its code the palette entry), `.` the key, as
  `examples/videocard/invaders.asm`'s images; `hex`: `.DB` rows, the entries from `--first`; `bin`: the bytes, the
  palette's listing beside them. The UPLOADs that put the images off screen, side by side, in comments. `--org`: a
  listing to drop on the emulator (`asm` first, `.` last). `--preview`: the result as a PNG.

```sh
pnpm img2vc sheet.jpg --list
pnpm img2vc sheet.jpg --only 16,22,29 --label aliens --org '$6000' --out aliens.asm --preview aliens.png
```

## Its panel

From the expansion slots' popover (see ../DEVICES.md, Panels): `videocard.panel.vue`, from `VideoCard.info()`. The
card has no allocator: what it shows of its VRAM is what the card knows lives there.

- The VRAM (320 wide, 819 rows), through the palette or as used (its bytes not 0, the background colour), a strip
  marking its rows not all 0.
- The bitmap shown (cyan): 200 rows from the display start, wrapping (DISPLAY).
- The sprites' images (amber; dashed grey: a hidden sprite whose image is still set).
- The font shown: Font, the ROM's or a RAM font's number and address.
- The RAM fonts defined (`VideoCardInfo.fonts`, `definedFonts`: a font's 2560 bytes not all 0; the card can't tell
  a font from other bytes there): Fonts, a button each after the ROM's, the one shown outlined in violet; their
  bytes outlined in the VRAM, dashed when not shown. A click picks the font the Glyphs tab shows (beside the VRAM's):
  its 320 glyphs, 40 a row (the primary charset's 256, then the alt's $40-$7F), a glyph's number and code on hover.
  A double-click shows that font, as FONT would but at once (the panel's `font` action: a number, $FF the ROM's).
- The colour plane shown (pink): its foregrounds' and backgrounds' blocks, 80x24 side by side (a row's 160 bytes over
  two of the surface's, its rows' runs); its address beside the font's, the console's pen, and whether the text page
  is watched (tracking). Under the pointer, the cell a byte colours: `colours row 3 · col 12 fg`.
- Under the pointer: x, y, the VRAM address and its byte, the regions there.

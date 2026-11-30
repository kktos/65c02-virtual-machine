# The video card

A //e slot card with its own output (`slots/videocard/`): the //e's modes (its text in an 8x8 font) and its own
320x200x8, a byte per pixel through a 256-colour palette. Notes from the design discussion of 2026-11-30.

## Why it needs help

A //e frame is about 17,030 cycles; the 320x200x8 screen is 64,000 bytes. The 6502 through a data port with an
auto-incrementing address: 4 cycles a pixel unrolled (`STA port`), about 15 frames (0.25 s) to clear the screen; a
real loop (`LDA (src),Y / STA port / INY / BNE`), about 14 cycles a pixel, close to a second. So the 6502 issues
commands and the card draws, as on the MSX2's V9938.

## The plan, step by step

1. **Access** (done): 128K of VRAM, a 17-bit address, a data port moving by a signed step, the palette's ports.
2. **Fill** (done): command lists read by DMA; FILL (a colour), TILE (a VRAM tile repeated, anchored to the VRAM's
   0, 0: seamless neighbours), PAT8 (an 8x8 1bpp pattern, foreground and background colours).
3. **Copy** (done): COPY, a VRAM rect to another, a transparent colour, raster ops (copy, XOR, OR, AND): scrolling,
   sprites from off screen, an XOR cursor.
4. **Colour expansion** (done): EXPAND, 1bpp from the //e's memory, 8bpp in VRAM (foreground / background, or a
   transparent background): 8 pixels per byte; text. UPLOAD, bytes from the //e's memory: sprites, tiles.
5. **Display** (done): its own frame, a VBL flag and interrupt; DISPLAY, the display start (hardware scrolling, page
   flipping); CYCLE, the palette's ranges cycling on their own.
6. **Sprites**: hardware ones, 32, over the bitmap.
    - 6a (done): their table, SPRITES (from the //e's memory, at the next VBL), position, image, key colour, order.
    - 6b (done): flips, behind the bitmap.
    - 6c (done): collisions, read back through the registers, their interrupt.

Commands are issued as a list in the //e's memory the card reads by DMA (16 I/O bytes are too few for their
parameters): the ProDOS MLI / SmartPort parameter block's shape, the DMA of the C64's REU, the command lists of the
Atari's ANTIC or the Amiga's Copper. On the //e, the slots' DMA line (the Z-80 SoftCard's) makes it plausible. The
STATUS register has a BUSY bit from the start, though the card works at once for now.

## Registers

`$C080 + slot * $10 + offset` (`video.card.regs.ts`). RESET puts them back to their power-on values, keeps the VRAM
and the palette.

| Offset | Name       | Read / write                                                                                                          |
| ------ | ---------- | --------------------------------------------------------------------------------------------------------------------- |
| $0     | MODE       | 0 the //e's modes, 1 320x200x8; another value is ignored                                                              |
| $1-$3  | ADDR       | The VRAM address, 17 bits (low, middle, high's bit 0); read back where the next goes                                  |
| $4-$5  | STEP       | Added to the address after each DATA access: signed 16 bits, 1 at power on                                            |
| $6     | DATA       | The VRAM byte at the address, then the address moves by the step (wraps at 128K)                                      |
| $7     | VBL        | Read: bit 7 IRQ pending, bit 6 IRQ enabled, bit 0 in the VBL. Written: bit 7 clears the pending IRQ, bit 6 enables it |
| $8     | PAL_INDEX  | The palette entry PAL_DATA is at; setting it starts at its red                                                        |
| $9     | PAL_DATA   | Red, green, blue in turn, then the next entry                                                                         |
| $A-$B  | CMD        | The command list's address in the //e's memory                                                                        |
| $C     | GO         | Written: runs the list at CMD. Read: STATUS, bit 7 BUSY (never yet), bit 6 ERROR                                      |
| $D     | COLL_INDEX | The sprites' collision masks' byte COLL_DATA reads (0-7)                                                              |
| $E     | COLL_DATA  | Read: the masks' byte at COLL_INDEX, then cleared, COLL_INDEX moving on (wraps at 8)                                  |
| $F     | COLL       | Read: bit 7 IRQ pending, bit 6 IRQ enabled. Written: bit 7 clears the pending IRQ, bit 6 enables it                   |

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

## Command lists

Writing GO runs the list at CMD: commands one after the other until END. The card reads it by DMA, as the 6502 sees
the memory (RAMRD, 80STORE…), and halts the 6502 a cycle per byte read; the commands themselves run at once. CMD
stays, so the same list can run again. An unknown opcode or a bad parameter stops the list and sets ERROR; a list
that runs to END clears it (`video.card.commands.ts`).

The VRAM is a 320-wide surface of 409 rows: the bitmap is its first 200, the rest off screen. Coordinates and sizes
are 16 bits, low byte first. A rect is clipped to the surface (not wrapped); a pattern is anchored to its 0, 0, so
fills side by side join up.

| Opcode | Command | Parameters                                                                                      | Bytes |
| ------ | ------- | ----------------------------------------------------------------------------------------------- | ----- |
| $00    | END     |                                                                                                 | 1     |
| $01    | FILL    | x, y, w, h, colour                                                                              | 10    |
| $02    | TILE    | x, y, w, h, the tile's x, y (in VRAM), w, h (a byte each, 1-255): the tile's (x mod w, y mod h) | 15    |
| $03    | PAT8    | x, y, w, h, the pattern's 8 rows (bit 7 the left pixel), foreground, background colours         | 19    |
| $04    | COPY    | x, y, w, h, the source's x, y, the op, the transparent colour                                   | 15    |
| $05    | EXPAND  | x, y, w, h, the //e's address, pitch, foreground, background colours, flags                     | 16    |
| $06    | UPLOAD  | x, y, w, h, the //e's address, pitch                                                            | 13    |
| $07    | DISPLAY | the display start's row (0-408), column (0-319)                                                 | 5     |
| $08    | CYCLE   | a byte each: the range (0-3), its first and last entries, frames a step (0: stop), flags        | 6     |
| $09    | SPRITES | a byte each: the first sprite (0-31), the count; the table's address in the //e's memory        | 5     |

A solid colour is also a 1x1 TILE. A TILE's source may overlap its rect: the tile is read first.

COPY's op (`VideoCardRop`): bits 0-1 what a source pixel does to the destination's, 0 COPY, 1 XOR, 2 OR, 3 AND;
bit 7 TRANSPARENT, the source's pixels of the transparent colour left out (a sprite's background); the other bits
must be 0. The rect is clipped by its source too. The source is read first, so they may overlap: a scroll up by 8
rows is a COPY of (0, 0, 320, 192) from (0, 8). The ops work on the colours' indexes, not their RGB: XOR twice gives
the picture back (a cursor, a rubber band), but what it shows in between depends on the palette.

EXPAND and UPLOAD read their pixels from the //e's memory by DMA, like the list: a row every `pitch` bytes (from a
row's first byte to the next's), addresses wrapping at $FFFF, a cycle taken from the 6502 per byte. Only the bytes of
the clipped rect are read. EXPAND: 1bpp, bit 7 the left pixel, the foreground where set, the background where not;
its flags, bit 7 TRANSPARENT, the background left out (text over a picture), the other bits 0. A line of text is
one EXPAND: its glyphs' rows side by side, pitch the line's length. UPLOAD: a byte a pixel; a sprite goes off
screen with it, then on screen with COPY.

DISPLAY and CYCLE act on the display (next section), SPRITES on the sprites (the one after): they take effect at
the next VBL.

```asm
; slot 1: the screen in grey, then a brick wall
        LDA #<list
        STA $C09A
        LDA #>list
        STA $C09B
        STA $C09C        ; GO
        LDA $C09C        ; STATUS: 0, done
        ...
list    .db 1            ; FILL
        .dw 0, 0, 320, 200
        .db 20
        .db 3            ; PAT8
        .dw 16, 16, 136, 80
        .db $FF, $80, $80, $80, $FF, $08, $08, $08
        .db 15, 37       ; white on blue
        .db 0            ; END
```

## The display

The card has its own frame, timed in the 6502's cycles like the //e's: 262 lines of 65 cycles (17,030 cycles, 60 Hz
at 1 MHz), the bitmap's 200 lines first, then the vertical blank (VBL), lines 200-261 (`video.card.display.ts`). The
//e's own VBL ($C019) is not tied to it. The emulator draws a whole frame at once, so nothing tears; the VBL is for
the program's timing. At each VBL's start:

- the display start set by DISPLAY takes effect: the picture's first row (0-408) and first column (0-319), the rows
  wrapping at the VRAM's 409th, each row's columns at its 320th. Changing it is hardware scrolling, both ways, at no
  cost; a second screen at row 200 is page flipping (a ring of 409 rows, the screen 200 of them).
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

32 hardware sprites (`video.card.sprites.ts`), drawn over the 320x200x8 bitmap as it is shown: nothing is written to
the VRAM, so moving one is changing its position, the bitmap under it untouched. A sprite is a VRAM rect, its image
(off screen, UPLOADed there, usually), shown at a position on the screen, its pixels of its key colour left out.
Precedents: the NES's OAM and its DMA ($4014: a page of the 6502's memory to the PPU), the C64's VIC-II, the MSX's
TMS9918.

SPRITES sets `count` of them from `first` (first + count at most 32), their entries read by DMA from the //e's
memory, a cycle taken from the 6502 per byte: a program keeps its table in its own memory and runs the same 6-byte
list at each VBL (32 sprites: 384 bytes, about 2% of a frame). They are shown from the next VBL, like DISPLAY: a frame
never shows a half-updated table. An entry, 12 bytes:

| Offset | Size | Field                                                                        |
| ------ | ---- | ---------------------------------------------------------------------------- |
| 0      | 2    | x on the screen, signed: off its edges, it is clipped                        |
| 2      | 2    | y on the screen, signed                                                      |
| 4      | 2    | the image's x in VRAM (0-319)                                                |
| 6      | 2    | the image's y in VRAM (0-408)                                                |
| 8      | 1    | the width (1-255)                                                            |
| 9      | 1    | the height (1-255)                                                           |
| 10     | 1    | the key colour: the image's pixels of it left out                            |
| 11     | 1    | flags: bit 7 VISIBLE, bit 6 BEHIND, bit 1 FLIP_V, bit 0 FLIP_H; the others 0 |

Their position is the screen's, whatever the display start: a scrolling background, the sprites staying put. FLIP_H
mirrors the image, FLIP_V turns it upside down (both: a half turn): one image for a character facing either way.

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

### Collisions

At each VBL's start, the card finds the collisions of the frame just shown (the table, the display start and the VRAM
it was shown with), as the C64's VIC-II does: two masks, a bit per sprite (bit n, sprite n), 32 bits each.

- sprite with sprite (COLL_DATA's bytes 0-3, low byte first): its pixels over another sprite's;
- sprite with the bitmap (bytes 4-7): its pixels over the bitmap's not of colour 0, the sprite in front or behind.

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

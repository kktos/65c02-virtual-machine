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
2. **Fill**: a source tile repeated over a destination rect, the tile anchored to the screen (seamless neighbours):
   a solid colour is a 1x1 tile, a pattern an 8x8 one. A 1bpp pattern too (8 bytes, foreground and background
   colours).
3. **Copy**: a VRAM rect to another, a transparent colour, raster ops (copy, XOR, OR, AND): scrolling, sprites from
   off screen, an XOR cursor.
4. **Colour expansion**: 1bpp from the 6502, 8bpp in VRAM (foreground / background): 8 pixels per byte sent; text.
5. **Display**: a display start (hardware scrolling, page flipping), a VBL status bit or IRQ, palette cycling.
6. **Sprites**: hardware ones.

To decide along the way: how commands are issued (16 I/O bytes are tight: registers, or a parameter block in the
//e's memory the card reads by DMA, which also gives fast uploads), and a BUSY bit from the start even if the card
works instantly.

## Registers

`$C080 + slot * $10 + offset` (`video.card.regs.ts`). RESET puts them back to their power-on values, keeps the VRAM
and the palette.

| Offset | Name      | Read / write                                                                         |
| ------ | --------- | ------------------------------------------------------------------------------------ |
| $0     | MODE      | 0 the //e's modes, 1 320x200x8; another value is ignored                             |
| $1-$3  | ADDR      | The VRAM address, 17 bits (low, middle, high's bit 0); read back where the next goes |
| $4-$5  | STEP      | Added to the address after each DATA access: signed 16 bits, 1 at power on           |
| $6     | DATA      | The VRAM byte at the address, then the address moves by the step (wraps at 128K)     |
| $8     | PAL_INDEX | The palette entry PAL_DATA is at; setting it starts at its red                       |
| $9     | PAL_DATA  | Red, green, blue in turn, then the next entry                                        |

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

# The Apple //e's video card

Not real hardware: this emulator's own //e slot card (`src/machines/apple2/slots/videocard/`, the spec in
`docs/apple2/VIDEOCARD.md`), an MSX2 / V9938-style coprocessor. "VC" at $CnF0, found by scanning the slots' ROMs.

- **Modes**: the //e's own (its text redrawn by the card: a RAM font, a colour per cell, the PR#n console) or
  320x200x8 through a 256-colour palette. 256K of VRAM: a 320-wide surface of 819 rows, the bitmap its first 200,
  the rest off screen (images, tiles, font, colour plane).
- **Registers** at `$C080 + slot * $10`: MODE, ADDR/STEP/DATA (a VRAM port), VBL (flag + IRQ), the palette's port,
  CMD/GO (a command list), the collision masks.
- **Command lists** in the //e's memory, read by DMA on GO: FILL, TILE, PAT8, COPY (raster ops, transparent colour),
  EXPAND (1bpp), UPLOAD (8bpp from the //e's memory), DISPLAY (hardware scroll / page flip), CYCLE (palette
  cycling), SPRITES (64 hardware sprites, 12-byte entries, flips, behind the bitmap, scrolling with it,
  collision masks), FONT (8 numbered RAM fonts at the VRAM's end, or the ROM's), COLOURS, TEXT (a string in
  one of the card's fonts), CURSOR (the console's 40-column cursor: glyph, overlay, blink).
- **Firmware**: its $C800-$CFFF ROM (`video.card.firmware.ts`, a 65C02 listing assembled at load): the console's
  40-column line input, under the //e's GETLN (insert mode on Open-Apple-E, DELETE / Backspace left, Ctrl-D /
  Delete under the cursor, Return anywhere).
- **Pictures**: `pnpm img2vc <picture>` (`scripts/img2vc.mjs`): a sprite sheet, a screen, a photo to the card's
  bytes and palette, as a listing or raw bytes.
- **Examples and demos**: `examples/CLAUDE.md`.

# vm6502

6502/65C02 emulator (Apple //e, PET…) in a Vue app, with a debugger console and an MCP server (`src/lib/mcp`).

## Tools

[`docs/TOOLS.md`](docs/TOOLS.md): the scripts (`pnpm img2vc`, `bench:cpu`...), the reusable libraries, the console,
the MCP server. Look there before writing a one-off script; add a tool there when you make one.

## Before a commit

- `pnpm oxfmt` and `pnpm oxlint` in this package
- Tests: `npx vitest run <path>`; changes go in `docs/CHANGELOG.md` (and `docs/MCP_CHANGELOG.md` for MCP tools)

## The Apple //e's video card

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
- **Examples**: `examples/videocard-*.asm` (sprites: `walk`, `collisions`, `invaders`; scrolling: `scroll-text`,
  `scroll-log`, `scroll-log-text`, `platformer`, horizontal; fonts: `font`, `font-pixelon`, `fonts`, four of
  them switched); a program's frame waits for the VBL flag, updates its sprite table, runs one list.
- **Demos**: `docs/apple2/DEMOS.md`, ideas for examples showing both cards; the first, `examples/demo-intro.asm`
  (a demoscene intro: CYCLE, a sprite sine scroller, stars, a MOD and its bars) and its launcher `demo-intro.bas`;
  `examples/demo-cycling.asm`, a scene by palette cycling alone; the menu `demo.bas`, drawn by MENU.FX's &
  (`examples/demo-menu.asm`).

## The Apple //e's sound card

Not real hardware either (`src/machines/apple2/slots/soundcard/`, the spec in `docs/apple2/SOUNDCARD.md`): a
Mockingboard (its VIAs and AYs at `$Cn00`/`$Cn80`, `MockingboardCard` inside) and, at `$C080 + slot * $10`, its
own registers: `"SC"` at `$E-$F`, 1M of sample RAM (ADDR/DATA), command lists (CMD/GO, UPLOAD by DMA), its IRQ;
32 voices (SAMPLE, PLAY, SET, STOP, ENDED); MIXER, the levels and each AY channel's pan (`MockingboardCard.pans`).
Its AYs left and right (the audio is stereo). The MOD player runs on the
6502 (the Amiga's way): `examples/soundcard-mod.asm`, a library under BASIC.SYSTEM in the aux memory (MODPLAYER,
BRUN at $2000: a stub at main $9000-$99FF, its code at aux $0800, one entry point `JSR $9800` in both banks,
STATUS for a viewer) reading the song from a ProDOS disk through the MLI; its menu `examples/soundcard-modplay.bas`;
its viewer, TRACKER (`examples/videocard-tracker.asm`, `docs/apple2/TRACKER.md`): aux $4000, run by XCALL, the
patterns scrolling on the video card's 320x200x8 (a VRAM ring of rows, one COPY a frame); its browser (the
library's CATALOG) opens a song from the disk. Its panel (`soundcard.panel.vue`): voices (mute, solo),
samples' waveforms, the sample RAM's map.

## The mini-assembler

The console's `ASM <address>` (`src/commands/asm.cmd.ts`, `src/lib/mini-assembler/`, expressions in
`src/lib/expressionParser/`). A listing (`examples/*.asm`) is console input: `asm $6000`, the lines, then `.` alone
to end it. Dropped on the app or pasted in the console, it assembles in two passes and writes the bytes.

- **Labels**: `:NAME` is local (not saved as a symbol), `NAME:` global (saved). A global label starts a new scope
  for the locals (a global EQU doesn't): `:LOOP` under `A:` and under `B:` are two labels, a local defined later in
  its scope found. A label without either (`START LDA #1`) is read as a mnemonic: an error. Case doesn't matter.
- **EQU**: `:NAME EQU $C087` (or `.EQU`). A name defined twice (a label, an EQU, in its scope): an error.
- **Comments**: `;` to the end of the line, on a line of its own or after an instruction (not inside a string).
- **Its report**: each range written (a `.ORG` starts another) and its byte count: `Assembled $6000-$60F2 (243 bytes)`.
- **Directives**: `.ORG`, `.DB`/`.BYTE`, `.DW`/`.WORD`, `.STR "text"` (strings also in `.DB`); `.PHASE addr` /
  `.DEPHASE`: the code between labelled for `addr`, written where it is (an image an installer copies, the aux).
- **Errors** say their line (the listing's, ASM its line 1) and its text.
- **Numbers**: `$FF`, `255`, `%01111100` or `0b01111100` (`%` after a value is the modulo).
- **Byte operators**, prefix, as in tsAsm/ca65 — use them, not `&$FF` or `/256`:
    - `<X` low byte (bits 0-7), `>X` high byte (8-15), `^X` bank byte (16-23, 24-bit addresses)
    - `LDA #<:TABLE` / `LDA #>:TABLE`, `.DB <$3F5C0, >$3F5C0, ^$3F5C0`
    - They bind first: `>:T+1` is `(>:T)+1`; write `>(:T+1)` for the high byte of `:T+1`.
- **Size forcing**: `LDA.B` (zero page) / `LDA.W` (absolute). Otherwise a value ≤ $FF is zero page, a forward
  reference absolute (in both passes, whatever its value: the labels after it don't move).
- Run it: `6000G` in the console, `CALL 24576` from BASIC.

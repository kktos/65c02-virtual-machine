# The Apple //e

The rest of the //e's map is in the package's `CLAUDE.md` (Where things live).

## Its own cards

Not real hardware: the emulator's own slot cards (in `slots/`). Their details are in a `CLAUDE.md` in each card's
folder, loaded when working there; the examples and demos in `examples/CLAUDE.md`.

- **Video card** (`src/machines/apple2/slots/videocard/`, spec `docs/apple2/VIDEOCARD.md`): an MSX2 / V9938-style
  coprocessor, 320x200x8, 256K VRAM, command lists by DMA, 64 sprites, RAM fonts, the 40-column console's firmware.
- **Sound card** (`src/machines/apple2/slots/soundcard/`, spec `docs/apple2/SOUNDCARD.md`): a Mockingboard plus
  1M of sample RAM and 32 voices; a MOD player on the 6502 (`examples/soundcard/modplayer.asm`) and its viewer TRACKER.

## Applesoft programs: tokenize, don't type

To get a `.bas` into the //e (or onto a disk), tokenize it on the host with `pnpm bas2tok <file.bas>` (available in
`vm6502` and `applesoft2`) rather than dropping it with `open_file` (typed at the prompt: slow, needs
the machine at its prompt and running).

- Into memory: `load_binary` the `NAME#fc0801` file at $0801, then write the pointers it prints (TXTTAB $67,
  VARTAB $69, ARYTAB $6B, STREND $6D, PRGEND $AF, little-endian words). `RUN`, `LIST`, `SAVE` then work.
- Onto a disk: `send_file` the `NAME#fc0801` file with `to` the path on the disk (`/VOL/DIR/NAME`, `replace: true` to
  overwrite). The writer is the disk format's (ProDOS today), the file saved to the library, the drive's disk
  updated at once. The disk in the drive may be the user's: use a copy or ask before writing to it.
- Programs above LOMEM or with a different TXTTAB: `--address`, the lines' links depend on it.
- The tokenizer lives in `packages/applesoft2/tools/applesoft-tokenizer.ts`. It shares the `TOKENS` table in
  `packages/applesoft2/tools/applesoft.utils.ts` with the lister.

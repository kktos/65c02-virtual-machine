# The Apple //e

The rest of the //e's map is in the package's `CLAUDE.md` (Where things live).

## Its own cards

Not real hardware: the emulator's own slot cards (in `slots/`). Their details are in a `CLAUDE.md` in each card's
folder, loaded when working there; the examples and demos in `examples/CLAUDE.md`.

- **Video card** (`src/machines/apple2/slots/videocard/`, spec `docs/apple2/VIDEOCARD.md`): an MSX2 / V9938-style
  coprocessor, 320x200x8, 256K VRAM, command lists by DMA, 64 sprites, RAM fonts, the 40-column console's firmware.
- **Sound card** (`src/machines/apple2/slots/soundcard/`, spec `docs/apple2/SOUNDCARD.md`): a Mockingboard plus
  1M of sample RAM and 32 voices; a MOD player on the 6502 (`examples/soundcard-mod.asm`) and its viewer TRACKER.

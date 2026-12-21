# Examples

Listings (`*.asm`, the mini-assembler's syntax in `../CLAUDE.md`) and BASIC programs (`*.bas`), dropped on the app
or sent by the MCP's `open_file`.

## Video card

- **Examples**: `examples/videocard/*.asm` (sprites: `walk`, `collisions`, `invaders`; scrolling: `scroll-text`,
  `scroll-log`, `scroll-log-text`, `platformer`, horizontal; fonts: `font`, `font-pixelon`, `fonts`, four of
  them switched); a program's frame waits for the VBL flag, updates its sprite table, runs one list.
- **Demos**: `docs/apple2/DEMOS.md`, ideas for examples showing both cards; the first, `examples/demo-intro.asm`
  (a demoscene intro: CYCLE, a sprite sine scroller, stars, a MOD and its bars) and its launcher `demo-intro.bas`;
  `examples/demo-cycling.asm`, a scene by palette cycling alone; `examples/demo-keys.asm` (KEYS.FX), a sampled
  instrument's keyboard (both cards, the mouse) and its launcher `demo-keys.bas`; `examples/demo-breakout.asm`
  (BREAKOUT), a breakout in stereo (the collision masks, PAT8, panned sounds); `examples/demo-paint.asm`
  (PAINT), a paint program (the mouse, FILL, PAT8, COPY XOR rubber bands, a sprite cursor); the menu `demo.bas`, drawn by
  MENU.FX's & (`examples/demo-menu.asm`).

## Sound card

- **MOD player**: `soundcard/modplayer.asm` (MODPLAYER, aux memory, `JSR $9800`), its menu `soundcard/play.mod.bas`, its
  viewer `soundcard/tracker.asm` (TRACKER, `docs/apple2/TRACKER.md`). Details: `src/machines/apple2/slots/soundcard/CLAUDE.md`.

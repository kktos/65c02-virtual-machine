# Demos

Ideas for examples showing the //e's video card (`docs/apple2/VIDEOCARD.md`) and sound card
(`docs/apple2/SOUNDCARD.md`) at their best, for the demo disk's menu (`examples/demo.bas`). Notes from the
discussion of 2026-12-08.

## What the examples show already

- Video card: sprites and their collisions (`walk`, `collisions`, `invaders`), hardware scrolling (`platformer`,
  `scroll-log`, `scroll-log-text`, `scroll-text`), fonts (`font`, `font-pixelon`, `fonts`), EXPAND (`expand`), the
  console's colours (`colours-40.bas`, `colours-80.bas`).
- Sound card: the MOD player (`soundcard-mod.asm`), its menu (`soundcard-modplay.bas`), its viewer (`tracker`).

Not shown yet: CYCLE, PAT8, COPY's raster ops (XOR); on the sound card, all but the MOD player: PLAY, SET, the pan,
the ping-pong loops, MIXER, the ENDED IRQ, the AYs and the voices together.

## The ideas

### Both cards

1. **A demoscene intro**: a logo shining by CYCLE, a starfield of sprites, a sine scroller (a sprite a letter, up to
   64, the table computed at each VBL), a MOD playing through MODPLAYER, the logo flashing on the beat (its STATUS).
   The most for the least 6502. The first one built: [The intro](#the-intro).
2. **A breakout in stereo**: the hardware collision masks for the hits, each sound panned to the ball's x, its
   pitch by the brick's row (SET), the bricks textured by PAT8. The invaders' companion.

### The video card

3. **A scene by palette cycling alone**: a waterfall, lava, a fire, 3-4 CYCLE ranges; the 6502 does nothing once it
   is set up. Built: [The cycling scene](#the-cycling-scene).
4. **A small paint program**: PAT8's fill patterns, a rubber band (a rectangle, a line) by COPY XOR (drawn twice,
   gone), FILL.
5. **A slideshow**: img2vc's pictures, their transitions by COPY (wipes), DISPLAY (a slide), the palette (a fade),
   a MOD under it.

### The sound card

6. **A sampled instrument's keyboard**: the //e's keys play a sample at their notes' rates (8 voices and more), the
   arrows bend it (SET), the pan by the key's place; on screen a keyboard lit by FILL, a level a voice.
7. **A drum machine**: 16 steps x 8 tracks, an XOR cursor, one-shot samples, the tempo by the ENDED IRQ or the
   IMU's timer.
8. **The AYs and the voices together**: a Mockingboard tune, sampled drums on the card's voices, MIXER's balance
   moved by keys live.

The order: 1 (the showpiece), 3 (quick, very visual), 6 (sound played), 2 (a game, both cards).

## The intro

`examples/demo-intro.asm` (BSAVEd as INTRO.FX, $4000-$4FBF) and its launcher `examples/demo-intro.bas` (INTRO), in
the disk's EXAMPLES folder; the first of `demo.bas`' menu (DEMO at the volume's root). INTRO, from any prefix:
HIMEM: 35840, BLOAD EXAMPLES/INTRO.FX, the loading screen at once (`CALL 16387`; no video card, LDOK 0 at $7B16:
no intro, back to DEMO), BRUN MODPLAYER (the volume's root), LOAD SONGS/AXEL.F.MOD with INTRO.FX's progress hook ($4006),
START, the intro (`CALL 16384`), STOP at its return, RUN DEMO. Without MODPLAYER ("MP" at $9812) or the song, the
intro runs silent.

INTRO.FX's entry points, a JMP each: $4000 the intro, $4003 the loading screen, $4006 LOAD's progress hook.

```
 y 3-4     ════════════ rainbow ════════════     range 2 (96-127), right
 y 12-54   V M 6 5 0 2   5x5 dots, a shadow      range 0 (16-47), the glint down and right
 y 62-69   VIDEO CARD + SOUND CARD               TEXT, the ROM's font
 y 76-77   ════════════ rainbow ════════════     range 2, left
 y 84-91          AXEL F                         the song's title: TEXT, centred, in 165
 y 95-127        ▌  ▌  ▌  ▌                      a bar a channel: TILE of a 1x32 gradient
 y 132-188  H E L L O   F R O M ...              22 sprites on a sine, range 1 (64-79)
 y 194-195 ════════════ rainbow ════════════     range 2, right
           . .  .   stars behind it all          32 sprites, BEHIND, 3 speeds
```

- **Set up once**: the glyphs ($20-$5F of `videocard-font.asm`'s Return of the Boss) doubled by the 6502 into a
  16x16 sheet in its memory, EXPANDed a row at a time to VRAM (0-255, 200-263), each row in the gradient's entry
  (64 + row mod 16): the gradient is in the sheet, the cycling moves it. The logo: the same glyphs, a 4x4 FILL a
  dot, their colour 16 + (column + row) mod 32. The rainbows: 80 FILLs of 4x2 a line.
- **A frame** (VBL polled): STATUS from MODPLAYER (its bridge, `JSR $9800`); the scroller's 22 entries (x, y on
  SINY, the letter's image in the sheet); the stars moved; the bars (a list of 4 FILLs and 4 TILEs patched); the
  table sent (SPRITES, 54 entries). Nothing else is redrawn: the palette's 3 ranges step on their own.
- **The loading screen**, the first thing INTRO does (the old trick: something on screen while the player installs,
  the song loads and the intro builds): 320x200x8, the bar alone, centred, empty at first: a frame of 64 dim cells
  (3x10 every 4 dots, x 32-287, y 95); MODPLAYER calls the hook after each 512 bytes, A the part loaded (0-255):
  the cells up to (A + 1) / 4 lit, cell c in 96 + c / 2, the rainbows' range, cycled while the 6502 is in the MLI:
  the bar shimmers. At 1 MHz (AXEL.F.MOD): the empty bar 0.75 s (MODPLAYER's install, the file opened), the load
  3.3 s, then 0.2 s of black (the intro's set up: its logo's FILLs) before its first frame.
- **The song's title**: the MOD's first 20 bytes, read from the sound card's RAM at 0 (its slot from STATUS, the
  interrupts off: the player's tick moves ADDR), up to a 0, upper case, the other characters spaces, the trailing
  ones left out; a TEXT centred under the subtitle. No music, or a title of spaces: nothing.
- **The music**: a channel's HITS moved, its bar up to the note's volume, falling 2 a frame; ROWSEQ moved on a row
  multiple of 4, the background (entry 0) flashes dark blue, fading in 8 frames.
- **The cost**: at 1 MHz it keeps 60 frames a second, the MOD's ticks included.
- `nG` from the console: FINDCARD's scan reads $C3xx, which gives the $C800 space to the //e's 80 columns
  (INTC8ROM); a G may have stopped the //e in the video card's firmware ($C800-$CFFF, its line input), so
  FINDCARD touches $CFFF, then the card's $Cn00, before returning (the other examples' too, since).

Ideas for later: a second part (the scroller's text with pauses, a zoom of the logo by its sprites); a choice of
songs.

## The cycling scene

`examples/demo-cycling.asm` (BSAVEd as CYCLING, $4000-$47A1), in the disk's EXAMPLES folder; the second of
`demo.bas`' menu. A night: drawn once (about half a second, the screen shown when done), then the 6502 waits for a
key. The card steps 4 ranges at each VBL:

| Range | Entries | Frames a step | What                                                                         |
| ----- | ------- | ------------- | ---------------------------------------------------------------------------- |
| 0     | 16-31   | 1             | the waterfall: a column a gradient, its own offset, half of them stretched   |
| 1     | 32-47   | 6             | the lake: dashes of 4 dots, a row's index going right, the next's left       |
| 2     | 128-143 | 4             | the lava: two streams, row dy in 128 + dy mod 16; the crater; its glow below |
| 3     | 192-207 | 5             | the stars: star n in 192 + n mod 16, one flash in the range: they twinkle    |

- **Moving down**: CYCLE up gives entry e + 1 the colour e had, so a pixel's index growing with y makes it flow
  down (the waterfall, the lava); a column at y / 2 flows twice as fast.
- **Drawn by**: FILLs (the sky's 13 bands, the moon's 25 rows, the hills and the volcano as trapezoids a row a
  FILL, the lava's streams), PAT8 (the cliffs' rock), the VRAM port (the waterfall a column at STEP 320, the lake
  and the foam rows at STEP 1, the stars a dot each). The entries 0-15, the console's pens, left alone.
- A key: the cycling stopped, the //e's modes back.

Ideas for later: a fire in the foreground (a fifth effect needs a range shared, or a second scene); the sky's
stars moving across (a range wider than 16).

## The menu's &

`demo.bas` draws through MENU.FX (`examples/demo-menu.asm`, BLOADed at $2800-$2A67, the & vector at $3F5; the
program's LOMEM at $2C00, its text below $2800):

- `& row, col, colour, width, string [, colour, width, string]...`: strings written straight into the text page,
  each padded to its width, the colour fg + 16 * bg (the title and the keys' bars).
- `&M sel, old`: the menu itself, read from the program's arrays where Applesoft keeps them (F$ the files, T$ the
  titles, L$ the descriptions; ARYTAB to STREND, a string array's name its letter and $80, its elements' 3-byte
  descriptors, the first subscript the fastest): row old as not chosen, row sel as chosen (old 0: all of them),
  sel's description, the cursor on row sel. A move is that one statement.

The card, watching the text page, colours each cell written with the pen, which MENU.FX sets through the card's
CHAR port; nothing goes through COUT, so nothing scrolls (row 23's 40th cell is written like any other). Without
the card's colours, a background is inverse.

A move of the selection at 1.02 MHz, from the key to the cursor back (instructions, the trace's count):

| Menu                               | Instructions | Time    |
| ---------------------------------- | ------------ | ------- |
| before the colours (PRINT)         | 93,000       | 0.27 s  |
| the colours by PRINT (Ctrl-F / B)  | 134,000      | 0.4 s   |
| MENU.FX's &, a segment's arguments | 59,000       | 0.17 s  |
| MENU.FX's &M, the arrays read      | 18,800       | 0.055 s |

Printing wasn't the cost: about 90 instructions a character (BASIC.SYSTEM's hook, the card, the //e's COUT1),
a fifth of the total. Applesoft is: each variable looked up by scanning them all in the order made, each number
in the program parsed from its digits each time (some 600 instructions an argument). What's left is mostly the
keys' IFs (lines 210-260).

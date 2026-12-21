# Demos

Ideas for examples showing the //e's video card (`docs/apple2/VIDEOCARD.md`) and sound card
(`docs/apple2/SOUNDCARD.md`) at their best, for the demo disk's menu (`examples/demo.bas`). Notes from the
discussion of 2026-12-08.

## What the examples show already

- Video card: sprites and their collisions (`walk`, `collisions`, `invaders`), hardware scrolling (`platformer`,
  `scroll-log`, `scroll-log-text`, `scroll-text`), fonts (`font`, `font-pixelon`, `fonts`), EXPAND (`expand`), the
  console's colours (`colours-40.bas`, `colours-80.bas`).
- Sound card: the MOD player (`examples/soundcard/modplayer.asm`), its menu (`examples/soundcard/play.mod.bas`), its viewer (`tracker`);
  PLAY, SET (the volume, the rate), the pan, MIXER, ENDED read: the keyboard (`demo-keys.asm`).
- Both: PAT8, the collision masks, PLAY's offset, samples built by the 6502: the breakout (`demo-breakout.asm`).

Not shown yet: COPY's raster ops (XOR); on the sound card, the ping-pong loops, the ENDED IRQ, the AYs and the
voices together.

## The ideas

### Both cards

1. **A demoscene intro**: a logo shining by CYCLE, a starfield of sprites, a sine scroller (a sprite a letter, up to
   64, the table computed at each VBL), a MOD playing through MODPLAYER, the logo flashing on the beat (its STATUS).
   The most for the least 6502. The first one built: [The intro](#the-intro).
2. **A breakout in stereo**: the hardware collision masks for the hits, each sound panned to the ball's x, its
   pitch by the brick's row (SET), the bricks textured by PAT8. The invaders' companion. Built:
   [The breakout](#the-breakout).

### The video card

3. **A scene by palette cycling alone**: a waterfall, lava, a fire, 3-4 CYCLE ranges; the 6502 does nothing once it
   is set up. Built: [The cycling scene](#the-cycling-scene).
4. **A small paint program**: PAT8's fill patterns, a rubber band (a rectangle, a line) by COPY XOR (drawn twice,
   gone), FILL. Built: [The paint program](#the-paint-program).
5. **A slideshow**: img2vc's pictures, their transitions by COPY (wipes), DISPLAY (a slide), the palette (a fade),
   a MOD under it.

### The sound card

6. **A sampled instrument's keyboard**: the //e's keys play a sample at their notes' rates (8 voices and more), the
   arrows bend it (SET), the pan by the key's place; on screen a keyboard lit by FILL, a level a voice. The mouse
   plays it too. Built: [The keyboard](#the-keyboard).
7. **A drum machine**: 16 steps x 8 tracks, an XOR cursor, one-shot samples, the tempo by the ENDED IRQ or the
   IMU's timer.
8. **The AYs and the voices together**: a Mockingboard tune, sampled drums on the card's voices, MIXER's balance
   moved by keys live.

The order: 1 (the showpiece), 3 (quick, very visual), 6 (sound played), 2 (a game, both cards).

## The intro

`examples/demo-intro.asm` (BSAVEd as INTRO.FX at $4000) and its launcher `examples/demo-intro.bas` (INTRO), in
the disk's EXAMPLES folder; the first of `demo.bas`' menu (DEMO at the volume's root). INTRO, from any prefix:
HIMEM: 35840, BLOAD EXAMPLES/INTRO.FX, the loading screen at once (`CALL 16387`; no video card, LDOK 0 at $7B16:
no intro, back to DEMO), BRUN MODPLAYER (the volume's root), LOAD SONGS/AXEL.F.MOD with INTRO.FX's progress hook ($4006),
START, the intro (`CALL 16384`), STOP at its return, RUN DEMO. Without MODPLAYER ("MP" at $9812) or the song, the
intro runs silent.

For Applesoft2, compile `demo-intro.bas` with `bas2tok --fast` and install the fast form as `EXAMPLES/INTRO.FAST`.
Install the fast menu as `DEMO` at the volume root so Esc from the intro returns to it. Install `MODPLAYER`
at the volume root for music. The intro uses the silent path when the player or song is unavailable. See the
[Applesoft2 player setup](SOUNDCARD.md#playing-mods-under-applesoft2).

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

- **Set up once**: the glyphs ($20-$5F of `examples/videocard/font.asm`'s Return of the Boss) doubled by the 6502 into a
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

## The keyboard

`examples/demo-keys.asm` (BSAVEd as KEYS.FX, $4000-$51AB) and its launcher `examples/demo-keys.bas` (KEYS), in the
disk's EXAMPLES folder; the third of `demo.bas`' menu. KEYS: HIMEM: 35840, BRUN MODPLAYER, LOAD SONGS/AXEL.F.MOD
(its samples defined on the card, SAMPLE 1-31; the song not played), BLOAD KEYS.FX, `CALL 16384`, RUN DEMO at its
return. Without MODPLAYER or the song, the built-in sounds alone (`4000G` from the console too).

```
 y 6       THE SAMPLED KEYBOARD                  TEXT, 165
 y 24      <   HALLBRA            >              the sound: a click on its left half the previous, right the next
 y 36      TAB OR A CLICK: ...                   TEXT, advance 7
 y 48-95   ▌  ▌  ▌  ▌  ▌  ▌  ▌  ▌                a bar a voice: FILL + TILE of a 1x48 gradient (112-127)
 y 99      C-2 C#2 --- ...                       the voices' notes, bright while sounding
 y 110-181 ┃█┃█┃┃█┃█┃█┃ x 3                      36 keys, C-1 to B-3: a FILL each, in entry 64 + its semitone
 y 184     ══════════════                        the keys the //e's keyboard plays (Up / Down: an octave)
 y 190     Z-/ Q-P OR THE MOUSE ...              TEXT, advance 7
           ↖                                     the pointer, sprite 0 (8x11)
```

- **The keys**: Z S X D C V G B H N J M , L . ; / from the octave's C (Z), Q 2 W 3 E R 5 T 6 Y 7 U I 9 O 0 P the next
  (a tracker's layout); OCT 0 puts Z on C-1, 1 on C-2. A note: the next of the 8 voices (in turn, a note there cut),
  PLAY at its key's Amiga period (ProTracker's, finetune 0: PERIOD, so a MOD's sample is at its own pitch on C-2;
  a built-in wave's 32 frames make C-2 259 Hz), volume 64, its pan 8 + 7 a semitone, left to right.
- **Held, let go**: the //e has no key up, only AKD ($C010's bit 7, a key down) and the latch's last key. A note is
  held while AKD is set; AKD clear, or another note, and it fades: SET its volume, 4 down a frame (16 frames). The
  key repeating (the same key, its note held) plays nothing new. A sample without a loop ends on its own: ENDED,
  read at each frame's start (before the frame's PLAYs: a voice taken again isn't the one that ended), turns its
  voice off. Space: every held note fades.
- **The bend**: AKD set and the latch's last key <- (or ->), the bend moves a 16th of a semitone a frame, to 2
  semitones; let go, back to 0 by 2 a frame. Changed, each voice sounding gets SET its rate (a period: SET's bits 0
  and 3), its period times 2^(-bend/192), a table of 65 factors in 1/32768ths and a 16x16 multiply (about 700
  cycles a voice). A new note starts bent.
- **The sounds**: MODPLAYER there ("MP" at $9812) and a song loaded (STATUS' flags bit 0): the MOD's header, its
  samples' part (bytes 20-949), read from the card's RAM through ADDR / DATA; each sample not empty a sound, its
  name after its last `:` or `/` (an Amiga's path: `HD:Audio/instr/hallbra`), upper case, 16 characters, a name
  once (AXEL.F.MOD's 15 samples give 11). Then 3 built in, uploaded to the card's RAM at $F0000 (far above the
  song) and SAMPLE 40-42, a cycle of 32 frames looped: an organ, a sawtooth (its first 12 harmonics), a flute.
  MIXER: the voices at 144 (8 at full volume don't clip); back to 255 at the end, the voices stopped.
- **The mouse**: an AppleMouse found by its ROM's ID bytes ($Cn05 $38, $Cn07 $18, $Cn0B $01, $Cn0C $20), its
  firmware called as Apple's notes say (X $Cn, Y $n0, the entry points' low bytes at $Cn12-$Cn19): INITMOUSE,
  CLAMPMOUSE to 0-319 and 0-199 (in the toolbar's hover mode, the host's pointer is the machine's: the clamping
  window is the picture), SETMOUSE 1 (on, no interrupts), READMOUSE a frame, its screen holes read. The button
  down on a key: its note, louder lower down on it (28 at the top to 63 at the bottom); moved to another key, a
  new note, the last one fading (a glissando); off the keys, let go; up, let go. A press on the sound's line: the
  previous or the next. No mouse: no pointer, the keys only.
- **The glow**: a key is a palette entry, so lighting it is 3 bytes to PAL_DATA, nothing drawn. At each frame each
  key's level, its loudest voice's volume / 4 (0-16), its entry written when the level changed: white (or black)
  to orange, in 17 steps; a note fading fades its key.
- **A frame** (VBL polled): ENDED, the keys, the bend, the mouse, the voices (fades, bends); one list to the sound
  card (PLAYs and SETs, built in the frame), the keys' entries, the bars patched (up at once, down 2 rows a frame),
  one list to the video card (the pointer's SPRITES, 8 bars' FILL + TILE, 8 TEXTs of the notes).

Ideas for later: more than one key held (the //e can't tell: the IIgs's ADB or a MIDI card could); the mouse's y on
a key as the bend instead of the volume; a sustain pedal (Open Apple).

## The breakout

`examples/demo-breakout.asm` (BSAVEd as BREAKOUT, $4000-$4DD3), in the disk's EXAMPLES folder; the fourth of
`demo.bas`' menu (FONT out of it: FONTS shows its font). Self-contained: no MODPLAYER, its two samples built by the
6502 at its start; without the sound card, silent; without a mouse, the keys only.

```
 y 8       SCORE 000000   BALLS 3   HI 000000     TEXT, the ROM's font
 y 24-191  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓      the walls: PAT8, x 24-31 and 288-295, y 24-31
 y 40-103  ▤▤▤▤▤▤▤▤▤▤▤▤▤▤▤▤ x 8 rows              16x8 bricks (15x7 drawn), PAT8: a pattern, 2 colours a row
 y 150       SPACE OR A CLICK SERVES             TEXT, 26 characters (blanks to clear it)
           ●                                     the ball, sprite 0 (6x6)
 y 184         ▬▬▬▬                              the paddle, sprite 1 (32x6)
 y 192     <- -> OR THE MOUSE  SPACE: SERVE ...  TEXT, advance 7
```

- **The field**: 256 wide at x 32, so a ball's x is a byte, and its pan as it is (0 at the left wall, 250 at the
  right). The bricks at x and y multiples of 16 and 8: a brick's column is x / 16, its row (y - 40) / 8, and PAT8's
  anchor (the VRAM's 0, 0) puts each its pattern's rows 0-6, the same on every brick of a row. A brick hit: a FILL
  of colour 0, added to the frame's list.
- **The hits**: the walls by the ball's position (it never touches them); a brick and the paddle by the card's
  masks, read at each VBL: the ball with the bitmap (byte 4, bit 0), with a sprite (byte 0, bit 0). The masks say
  when, the ball's corners say which bricks (any alive under them, 1 to 4). The bounce off the bricks' union: from
  above or below if the ball's x the frame before overlapped the union's, from a side if not, away from its middle
  (the sign set, not flipped: a second hit on the same side doesn't turn it back). The paddle: 5 zones, dx -3, -2,
  its own way at 1, +2, +3.
- **The lag**: the table sent at a frame shows from the next VBL, its collisions found at the one after, so the
  masks read are those of the ball sent two frames before. The ball keeps its history (H0 the last frame's, H1 the
  one before, the velocity too): a hit puts it back at H1 (at most 6 dots, unseen), bounces it, and the next
  frame's masks (the ball sent in between, past the hit) are ignored. Without it the ball goes 2 frames into a
  brick and takes the one behind.
- **The sounds** (voices 0-5 in turn, 6 the walls, 7 the lost ball): a brick, a decaying square (2048 frames, a
  32-frame cycle at 127 down to 0) at its row's note, a pentatonic scale from C6 (the top row) to G4 (PLAY's rate:
  32 x the note); the paddle, C4; a wall, a tick, the same sample from frame 1536 (PLAY's offset: its quiet end),
  panned to the wall's side. Each panned to the ball's x. The ball lost: a square cycle looped (32 frames), from
  660 Hz, its rate less a 16th and its volume less 2 a frame (SET, 40 frames), then STOP. The wall cleared: C5, E5,
  G5 left, centre, right. The samples at the sound card's $F0000 and $F0800, SAMPLE 50-51; MIXER's voices at 200.
- **The speed**: dy 2, then 3 after 12 bricks or one of the 4 top rows (roughly the arcade's rule); dx up to 3.
- **The game**: 3 balls; 7, 5, 3, 1 points a brick from the top rows down (BCD); the high score kept while it
  runs; the wall cleared, a new one, the ball served again. Space or a click (its press, not held) serves, and plays
  again after GAME OVER.
- **The mouse**: clamped to x 48-272, the paddle's middle under the pointer (in the toolbar's hover mode, the
  host's); it moves the paddle when it moves, so the arrows work too with a mouse in.
- **A frame** (VBL polled): the masks; the keys, the mouse; the ball (served, playing, lost); its history; the
  table; one list to the sound card (the frame's PLAYs, the lost ball's SET); one to the video card (SPRITES, the
  HUD's 3 TEXTs, the message's, the bricks' FILLs).

Ideas for later: the paddle's English (its speed into dx); bricks of 2 hits (a colour changed, PAL_DATA); a
second wall's layout; a sound when the speed goes up.

## The paint program

`examples/demo-paint.asm` (BSAVEd as PAINT, $4000-$4AD5), in the disk's EXAMPLES folder; in `demo.bas`' menu after
INVADERS. The mouse and the video card are both needed (a beep without); the palette is kept at its start and put
back at the quit.

- **The screen**: the canvas, 320x176; under it the toolbar (y 176-199): the 16 colours (11x9 from x 4), the 8
  patterns (13x9 from x 200), the 4 tools (46x10 cells from x 4), the pen, the paper and the pattern as they will
  draw. A click picks (a colour the pen's, a pattern, a tool); keys 1-4 the tool, B the paper = the pen, C clears
  to the paper, Esc quits (none of them in a drag).
- **DRAW and ERASE**: 3x3 in the pen's colour, 8x8 in the paper's. At each frame two FILLs from the last position
  to the new one, a horizontal at the old y and a vertical at the new x: a fast mouse leaves no gap.
- **BOX and PAT8**: the rect from the press to the pointer. The band is COPY with the XOR op from lines of colour 15
  in the VRAM (a horizontal one at row 200, a vertical one at rows 202-377), four edges that never overlap (they
  would cancel). A move: the old band XORed away and the new one on, in the same list; the release: the band XORed
  away, the shape drawn for good (the outline by FILLs, the rect by PAT8, the pen on the paper).
- **The palette**: 0-15 in pairs, a colour and 15 minus it, so the band (XOR 15) shows on any; 16 the toolbar,
  17-18 a tool's cell (chosen), 19 the cursor's key colour.
- **The cursor**: sprite 0, 8x8, its image uploaded at VRAM (0, 380).
- **A frame**: the list is made in a buffer (BUF) by the code, one GO: the keys, the mouse, the pen or band, the
  toolbar when it changed, SPRITES.

## The menu's &

`demo.bas` draws through MENU.FX (`examples/demo-menu.asm`, BLOADed at $2400-$2A36, the & vector at $3F5; the
program's LOMEM at $2C00, its text below $2400):

- `& row, col, colour, width, string [, colour, width, string]...`: strings written straight into the text page,
  each padded to its width, the colour fg + 16 * bg (the title and the keys' bars).
- `&M sel, old`: the menu itself, read from the program's arrays where Applesoft keeps them (F$ the files, T$ the
  titles, L$ the descriptions; ARYTAB to STREND, a string array's name its letter and $80, its elements' 3-byte
  descriptors, the first subscript the fastest): row old as not chosen, row sel as chosen (old 0: all of them),
  sel's description, the cursor on sel's row. A move is that one statement. The list is a window of 17 rows
  (screen rows 1-17) on the entries: a selection outside it moves it (sel the first or last row shown) and draws all
  its rows; MouseText arrows ($4B above, $4A below: the alternate charset, on by `&M`, off by `demo.bas`) in column 39 of its first and
  last rows tell of entries above and below. 17 entries fit it
  now; more scroll it. The cursor is a steady MouseText open apple ($41, in the cell's place), set by `&M` through
  the card's console port (a PRINT would set its bit 7).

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

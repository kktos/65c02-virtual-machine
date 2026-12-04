# The tracker

A MOD's viewer on the video card's 320x200x8 (`docs/apple2/VIDEOCARD.md`), following the sound card's MOD player
(MODPLAYER, `docs/apple2/SOUNDCARD.md`) as it plays: its patterns scrolling, its channels' samples and levels.
A viewer first; editing later. Notes from the design discussion of 2026-12-04.

## Two programs, in the aux memory

- **MODPLAYER, the library** (`examples/soundcard-mod.asm`): plays the song, says where it is (STATUS); PAUSE,
  RESUME, SETPOS, MUTE for the viewer's keys. Its code and its variables in the aux memory, a stub of 2K at the top
  of the main memory, one entry point ([Its API](SOUNDCARD.md#its-api)). It knows nothing of the tracker: a game, a
  demo or the BASIC menu use it the same way.
- **TRACKER, the viewer** (`examples/videocard-tracker.asm`): all of it in the aux memory, at aux $4000-$7FFF,
  run by the library's XCALL. Back to BASIC on ESC, the song still playing. It reads the song from the sound card's
  RAM (its patterns, its samples' names and shapes) and the player's state from STATUS; it writes only the video
  card and calls the library.

The menu (`examples/soundcard-modplay.bas`): `HIMEM: 35840` ($8C00: BASIC.SYSTEM's 1K buffer at $8C00-$8FFF, the
library's stub above it, $9000-$99FF), BRUN MODPLAYER (installed: its stub in the main memory, the rest in the
aux), BRUN TRACKER (at $2000: its installer copies it to the aux, as the library's does; $2000 free again), then
LOAD, START, XCALL $4000 (TRACKER), STOP. The main memory is BASIC's: $0800-$8BFF.

The aux memory's map: $0800-$1EFF the player, $4000-$7FFF the tracker (its code, its lists, the samples' names),
$9800-$99FF the library's bridge; $0000-$07FF left alone (the 80-column text page, PAGE2 with 80STORE), $2000-$3FFF
too (PAGE2 with HIRES), the rest free for later (a pattern's cache, the editor). ProDOS's /RAM is the aux memory:
the library's installer disconnects it (ProDOS Technical Note #8).

## The screen

320x200x8, the text in Pixelon (`examples/videocard-font-pixelon.asm`'s 5x7 glyphs, put in RAM font 0), 6 dots a
character: 53 columns. A row of the pattern is 47 characters (282 dots, from x 19): its number, then 4 channels of
` C-2 0E C20` (the note, the sample, the effect and its parameter; `---`, `--`, `000` empty).

```
 y 0-9     SPACE DEBRIS                 POS 03/1A PAT 07 SPD 6 125      the title, the song's state
 y 12-19   1 0E BASS    2 03 SNARE   3 11 PAD     4 --                  each channel: its sample, its name
 y 21-36   ╱╲╱╲_╱╲╱╲    ╲╱‾╲_____    ∿∿∿∿∿∿∿∿∿    ________              its sample's shape, 64x16
 y 38-41   ███████░░    █████░░░░    ███░░░░░░                          its level
 y 47-198  2B  C-2 0E 000  --- -- 000  E-3 11 A02  --- -- 000           the pattern: 19 rows
           ...
          ▓30▓ G-2 0E C20  D-3 03 000  --- -- 000  --- -- F06 ▓         the row playing, the 10th, highlighted
           ...
```

A channel's column at x 37 + 66 * channel (its 11 characters). The row's number brighter every 4 rows; the notes
in white, the samples and effects in a softer colour.

## The VRAM

| Rows    | What                                                                                     |
| ------- | ---------------------------------------------------------------------------------------- |
| 0-199   | the screen                                                                               |
| 200-455 | the rows' ring: 32 slots of 8 rows, a pattern's row each, drawn at the screen's x (19)   |
| 456-567 | the samples' shapes: 31 of 64x16, 5 a band of 16 rows (sample n at x 64 * ((n-1) mod 5)) |
| 755-818 | the fonts (the card's): Pixelon in font 0                                                |

The ring's background is colour 0, the transparent one: its text is COPYed over the screen's own background and
the highlight bar.

## A frame

The program waits for the VBL flag, calls STATUS (its 40 bytes copied at once: POS, ROW, TICK, SPEED, ROWSEQ taken
together, not across a tick), then runs one list:

1. FILL the pattern's window (its background), FILL the highlight bar (y 119-126).
2. COPY the window (282x152, at 19, 47) from the ring, TRANSPARENT colour 0, its top at
   `slot(row - 9) * 8 + TICK * 8 / SPEED`: the rows scroll smoothly between two, the playing one moving through the
   bar. Across the ring's end (row 455), two COPYs.
3. Each channel: COPY its sample's shape (64x16), FILL its level's bar (64x4, the background) and its level.
4. TEXT the title's numbers (POS, PAT, SPD, BPM).

About 15 commands; the card runs them at once, the 6502 only builds the list.

## A row

STATUS's ROWSEQ counts the rows: one more since the last frame, and POS / ROW what the tracker expected
(the next row, or the next pattern's first), the rows went on as drawn: one row drawn, the one entering at the
bottom (`row + 10`), in its slot. Its 16 bytes read from the sound card's RAM (`1084 + pattern * 1024 + row * 16`,
through ADDR / DATA: the player saves and restores ADDR around its ticks), each channel's period to a note's name
(the nearest of ProTracker's 36, finetune 0), its sample and effect in hex; then 9 TEXTs (the number, each
channel's note, then its sample and effect) in the slot. Past the pattern's end, the next position's pattern
(ORDERS[POS + 1], the first at SONGLEN).

Otherwise (a jump: B, D, E6, SETPOS; or more than a row missed), the 20 rows from `row - 9` drawn again, about 20 ms
once; the rows before the pattern's first empty.

## The samples

At start, from the sound card's RAM: the title (its 20 bytes at 0), the 31 samples' names (22 bytes each at
20 + 30 * (n - 1)), lengths (the 2 bytes after the name, in words, high byte first), the patterns' count (the
highest in the orders + 1, from 952). A sample's address follows: 1084 + patterns * 1024, the lengths before it.
Its shape: 64 of its bytes, evenly spaced, each a column of the 64x16 from the middle (8) to its value
(signed, / 16), through ADDR / DATA / STEP (320, down a column).

A channel's level: STATUS's HITS changed, the bar its volume (VOL, 0-64: the 64 dots); then, each frame,
1 less, down to its volume.

## Keys

| Key   | What                                           |
| ----- | ---------------------------------------------- |
| ESC   | back to BASIC (MODE 0), the song still playing |
| space | PAUSE / RESUME                                 |
| 1-4   | a channel muted or not (MUTE)                  |
| ← / → | the previous / next position (SETPOS)          |

## Later

Editing (a cursor in the pattern, notes typed, written back to the card's RAM); the song's orders; 8-channel MODs.

# The tracker

A MOD's viewer on the video card's 320x200x8 (`docs/apple2/VIDEOCARD.md`), following the sound card's MOD player
(MODPLAYER, `docs/apple2/SOUNDCARD.md`) as it plays: its patterns scrolling, its channels' samples and levels.
A viewer first; editing later. Notes from the design discussion of 2026-12-04; done the same day
(`examples/soundcard/tracker.asm`).

## Two programs, in the aux memory

- **MODPLAYER, the library** (`examples/soundcard/modplayer.asm`): plays the song, says where it is (STATUS); PAUSE,
  RESUME, STEP, SETPOS, MUTE for the viewer's keys ([Its API](SOUNDCARD.md#its-api)). It knows nothing of the tracker: a
  game, a demo or the BASIC menu use it the same way.
- **TRACKER, the viewer** (`examples/soundcard/tracker.asm`): a BIN at $2000, BRUN once (its installer copies it
  to aux $4000-$53FF, then $2000 is free again), run by the library's XCALL $4000. No song loaded, its
  [browser](#the-browser) first. Back on ESC (A 0, C clear), the song still playing (if one is); $F9 no video card, $F7 no player.
  It reads the song from the sound card's RAM (its header, patterns, samples), the player's state from STATUS; it
  writes only the video card and calls the library (LOAD, START and CATALOG for the browser).

The menu (`examples/soundcard/play.mod.bas`): `HIMEM: 35840`, BRUN MODPLAYER, BRUN TRACKER, XCALL $4000 (TRACKER: its
browser, a song, until ESC), STOP. Without a video card, XCALL's $F9: the text menu (CAT, a name typed, LOAD, START,
a key stops the song).

Under Applesoft2, `PLAY.MOD.FAST` uses the same `TRACKER` binary. See the
[Applesoft2 player setup](SOUNDCARD.md#playing-mods-under-applesoft2).

The aux memory's map: $0800-$1EFF the player, $4000-$53FF the tracker (its code, its lists, Pixelon's glyphs),
$5800-$6241 the browser's directory (CATALOG's list), $6300-$64FF its rows' texts, $7000-$75BF the variables
(STATUS's buffer, the song's orders, the samples' lengths and names, the texts), $7600-$76E0 the browser's (the
directory's pathname, the selection, a command's parameters), $9500-$97FF CATALOG's copies, $9800-$99FF the
library's bridge; $0000-$07FF left alone (the 80-column text page, PAGE2 with 80STORE), $2000-$3FFF too (PAGE2
with HIRES). It uses the zero page's $06-$07 (BASIC's free bytes; the main one, ALTZP off).

## The screen

320x200x8, the text in Pixelon (`examples/videocard/font-pixelon.asm`'s 5x7 glyphs, written to the card's font 7,
glyphs $A0-$FF: TEXT's ASCII), 6 dots a character. A pattern's row is 38 characters: its number, then 4 channels of
`C-2 0E C20` (the note, the sample, the effect and its parameter; `---`, `--` empty), 276 dots from x 22.

```
 y 1-8     Axel F                POS 03/53 PAT 07 SPD 06 BPM 125    the title (15), the state (7 dots a character)
 y 12-19   04 synbras   0C hihat2    02 digdug    08 dxtom          each channel: its sample, its name's first 7
 y 21-36   ╱╲╱╲_╱╲╱╲    ╲╱‾╲_____    ∿∿∿∿∿∿∿∿∿    ________          its sample's shape, 64x16
 y 38-41   ███████░░    █████░░░░    ███░░░░░░                      its level
 y 47-198  2B  C-2 0E 000  --- -- 000  E-3 11 A02  --- -- 000       the pattern: 19 rows
           ...
          ▓30▓ G-2 0E C20  D-3 03 000  --- -- 000  --- -- F06 ▓     the bar, y 119-126
           ...
```

A channel's column at x 40 + 66 * channel. The row numbers brighter every 4 rows; the notes white, the samples and
effects a softer blue. A muted channel's header dim, its level 0. The colours: the palette's entries 32-45 (the
//e's text keeps the first 16's). Pixelon's M and W are 7 dots wide: the state's line has 7 dots a character.

## The VRAM

| Rows    | What                                                                                   |
| ------- | -------------------------------------------------------------------------------------- |
| 0-199   | the screen                                                                             |
| 200-455 | the rows' ring: 32 lines of 8 rows, a song's row each, drawn at the screen's x (22)    |
| 456-567 | the samples' shapes: 32 of 64x16 (0 none), 5 a band of 16 rows (n at x 64 * (n mod 5)) |
| 755-762 | the card's font 7: Pixelon                                                             |

The ring's background is colour 0, the transparent one: its text is COPYed over the window's background and the
bar.

## A frame

The program waits for the VBL's start (out of it, then in), calls STATUS (40 bytes, taken between two ticks), then
runs one list (256 bytes):

1. FILL the pattern's window, FILL the bar.
2. COPY the window (276x152, at 22, 47) from the ring, TRANSPARENT colour 0, its top at
   `(line - 9) * 8` in the ring (its 256 rows: 8-bit arithmetic wraps it): the playing row in the bar for all its
   ticks, the pattern moving a row at a time (a row is played or it isn't). Across the ring's end, two COPYs
   (the second's height 0 otherwise).
3. Each channel: COPY its sample's shape, TEXT its header, FILL its level's background and its level.
4. TEXT the state.

The card runs it at once; the 6502 patches its numbers.

## A row

STATUS's ROWSEQ counts the rows. One more since the last frame, and POS / ROW the next of the middle's (the next
position's row 0 past 63): the rows went on as drawn, the middle line one more (`line`, a counter, its slot in the
ring its low 5 bits), the line entering at the bottom (`line + 10`) drawn. Its 16 bytes read from the sound card's
RAM (`1084 + pattern * 1024 + row * 16`, through ADDR / DATA: the player's handler saves and restores ADDR around
its ticks), each period a note's name (the first of finetune 0's 36 not above it), the sample and effect in hex; a
list: the line cleared (colour 0), its 9 TEXTs. Past the pattern's end, the next position's pattern (the first at
SONGLEN).

Otherwise (a jump: B, D, E6, SETPOS; rows missed), the 21 lines from `line - 10` drawn again (the top one half
shown); before the pattern's row 0, empty.

## The samples

At start, from the sound card's RAM at 0, in one pass (its ADDR moving on by itself): the title (20), the 31
samples' names (22) and lengths (words, high byte first), the song's orders (at 952). A name that's a path
(`HD:Audio/instr/synbras`, `st-01:kick`) keeps what's after its last `/`, `:` or `\` (one followed by a character,
before the first space: "Greets: ..." stays). A sample's start: 1084 +
patterns * 1024, the lengths before it (\* 2). Its shape: 64 of its bytes, evenly spaced (the length / 32), each a
column from the middle (row 8) to its value (signed, / 8, -8 to 7), through ADDR / DATA (STEP 320: down a column).

A channel's level: its HITS changed (a note started), its volume (0-64 dots); then, each frame, a dot less.

## Keys

| Key    | What                                           |
| ------ | ---------------------------------------------- |
| ESC    | back to BASIC (MODE 0), the song still playing |
| space  | PAUSE / RESUME                                 |
| return | STEP: paused, the next row played, then paused |
| 1-4    | a channel muted or not (MUTE)                  |
| ← / →  | the previous / next position (SETPOS)          |
| L      | the browser: another song (ESC: this one)      |

## The browser

A directory's entries, fullscreen: the current one at first (ProDOS's prefix, or the last device's volume: the
library's LOAD's), then the last one shown. Each entry a row, 16 shown: its name (15), its type (`DIR`, `BIN`,
`TXT`, `BAS`, `SYS`, else `$xx`), a file's size in K (its EOF, rounded up); the directories gold. At the top the
directory's full pathname and the selected entry / the count (hex), at the bottom the keys or the error (`NOT A MOD
(M.K.)`, `FILE NOT FOUND`, `TOO BIG FOR THE SOUND CARD (1M)`, else `ERROR $xx`), until the next key.

The list from the library's CATALOG ([Its API](SOUNDCARD.md#its-api)): 128 entries at most, as ProDOS keeps them
(not sorted). Redrawn whole on each key (one list, at the VBL: the background, the texts TRANSPARENT over the bar).

| Key        | What                                                                                      |
| ---------- | ----------------------------------------------------------------------------------------- |
| ↑ / ↓      | the previous / next entry, the rows following it                                          |
| return     | a directory listed; a file LOADed and STARTed (LOADING... first), then the pattern's view |
| ← / delete | the parent directory (none above the volume's)                                            |
| ESC        | back: to the song playing, or (none) to BASIC                                             |

A file not a MOD (no M.K., M!K!, 4CHN or FLT4 at 1080) refused by LOAD ($F8): the song playing stopped, none loaded
then.

## Later

Editing (a cursor in the pattern, notes typed, written back to the card's RAM); the song's orders; 8-channel MODs;
the samples' shapes scaled to their own peaks. The browser: the volumes (ON_LINE) above a volume's directory, the
entries sorted, a directory's entry selected when going back up to it.

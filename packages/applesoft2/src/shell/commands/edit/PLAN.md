# EDIT: a full-screen editor for the loaded program

`EDIT` opens the program that `LOAD` or `RUN` left in memory (`session::LOADED`, at `session::LOADAT`) in an 80-column
full-screen editor. It decompiles the fast form to text, lets you change the text, and on save compiles the text back
into the fast form at the same address. It is stage 5 of [APPLESOFT2.md](../../../../docs/APPLESOFT2.md#stages).

## What it means for the program

The fast form is the only copy in memory, and it is lossy ([APPLESOFT2.md, Tokens](../../../../docs/APPLESOFT2.md#tokens)).
The editor shows what `LIST` shows:

- a `REM` keeps its text (phase 0, done);
- a variable keeps two characters (`COUNT` lists as `CO`): long names come later, in the compiler and the format;
- a number keeps its value, not its spelling (`0012` lists as `12`, `1E3` as `1000`).

So EDIT → save rewrites the program with these losses made permanent, and the line the user typed is stored as its
`LIST` form. That is acceptable for editing what is loaded, once `REM` survives. No warning on entry.

### Prerequisite: `REM` in the fast form (done)

The host compiler used to drop a `REM` and its text, with the `:` before it, and keep a bare `REM` token after `THEN`.
An editor built on that would delete every comment on the first save. The fix, done before EDIT:

- **Format**: the `REM` token, then its text as typed up to the line's `$00`, kept wherever it is (statement start,
  after `:`, after `THEN`), with the `:` before it. The text is ASCII (bit 7 clear) and holds no `$00`. At a line's
  start, a `$00` comes before the `REM`: the runtime's empty line, which `STMT` leaves at once. The fast-format
  version goes from 7 to 8 (`fast-format.json`): older files are recompiled from source, as for 5 and 6.
- **Runtime**: nothing to add. `S_REM` already jumps to `EOL`, which follows the next-line link: the text is never
  scanned. After `:` or `THEN`, a `REM` reaches `S_REM` through the dispatch; at a line's start, the `$00` before it
  ends the line in `STMT`, with no dispatch and no cost on the other lines.
- **Lister**: the text is below $80, so its bytes print as plain characters, as they are; a line's leading `$00` is
  skipped.
- **Host compiler**: keep the token and the text; its tests and the corpus' expected fast forms updated.
- **Docs**: `APPLESOFT2.md` (Tokens, A line) and the lister's header comment.

This is its own change (a PR of its own), done before phase 3, and best before phase 2 so the editor's view of a
program shows the comments.

Save compiles **the whole program**, never one line: slots are ranked by use count over the program, the DATA table
and every `GOTO` target hold absolute addresses, and `DEFINT` acts in source order. A line-by-line patch would have to
redo all of that anyway.

## The pieces

```text
 main RAM                          aux RAM ($0800-$BBFF)                    aux LC bank 2
 ---------------------------       --------------------------------------   ----------------
 BIN/EDIT (relocatable CMD)        EDIT.AUX image: editor + compiler          lister
   checks, loads EDIT.AUX  ──────▶   editor                         ◀───────  LISTSTART, raw mode
   (stub's crossing main ⇄ aux)      gap buffer (the text)
   fast form at LOADAT  ◀──────────  compile: text ─▶ fast form ─▶ copy
```

1. **`BIN/EDIT`** (main, relocatable, small): the shell command. It checks the preconditions, loads `BIN/EDIT.AUX`
   into aux RAM, captures the listing, saves the zero page it borrows, and enters the aux code through the stub's
   crossing. On return it restores the zero page and the screen state.
2. **`BIN/EDIT.AUX`** (aux RAM, fixed address): the editor and the future compiler. Loaded each time,
   like `BIN/BASIC` (the cost is a few blocks; nothing stays resident).
3. **The lister** (aux LC bank 2, already there): reused for decompiling, with a small "raw" mode. One formatter for
   `LIST` and EDIT, so what EDIT shows is exactly what `LIST` shows.

Nothing goes in the main or aux language cards beyond the lister's raw mode (a few bytes).

## Memory

### Aux RAM

| Address range   | Size | Contents                                                                     |
| --------------- | ---: | ---------------------------------------------------------------------------- |
| `$0400-$07FF`   |   1K | 80-column text page, even columns (untouched: 80STORE keeps it the screen's)  |
| `$0800-$27FF`   |   8K | `EDIT.AUX` code and data: editor, compiler, keyword table                    |
| `$2800-$8FFF`   |  26K | Gap buffer: the program as text                                              |
| `$9000-$BBFF`   |  11K | Compiler scratch: line index, name table                                     |
| `$BC00-$BEFF`   | 768 | The stub's pages, copied there by ASOFT2.SYSTEM: the main/aux crossing        |

Sizes are a first cut, to fix with a measure: the corpus' largest program as text, and the compiler once written.
The boundaries are `.equ`s in one place (`edit.segments.asm`), and the gap buffer takes whatever the code leaves.

The new fast form is written to `LOADAT` only by the compiler's second pass, which cannot fail: an error leaves the
loaded program untouched (Compile, below).

**Prerequisite: `/RAM` (done).** ProDOS's `/RAM` driver keeps its volume in aux `$0800-$BFFF` (and the aux card, which
the runtime already uses). `ASOFT2.SYSTEM` disconnects `/RAM` at startup (ProDOS 8 Technical Note #10,
`DISCONNECTRAM` in `src/system/relocator.asm`) so nothing else writes there.

### Main RAM

`BIN/EDIT` is a relocatable command: the shell places it. It needs:

- the trampoline (below), in the stub, at the same address in main and aux;
- a save area for the zero page bytes the editor uses (main ZP: ProDOS and the monitor stay valid; `ALTZP` would give
  the runtime's zero page and the aux card, which the editor must not touch).

### The trampoline

Decided: a reserved range at the **same address** in main and in aux, not the firmware's `XFER` (`$C314`): `XFER`
costs a `$03ED`/`$03EE` setup and the firmware's own switching on every crossing. The trick is that after
`sta RAMRDON` the next opcode is fetched from aux, at the next address. With `ALTZP` off both sides share the main
stack, so a `jsr` from main can come back by an `rts` executed in main after the return crossing.

```text
          main bytes                       aux bytes (the same: the stub's copy)
AUXENTER: php, sei
          sta RAMWRTON
          sta AUXVEC / stx AUXVEC+1   (to aux)
          sta RAMRDON          ─────▶     jmp (AUXVEC)
AUXLEAVE:                                 sta RAMWRTOFF
                               ◀─────     sta RAMRDOFF
          plp, rts
```

Where: **in the stub** (decided). A command is loaded anywhere in main RAM, so it can't own a fixed address there (an
earlier `CROSSING_PAGE` at `$A800` was dropped for that). The stub's entries `AuxEnter`/`AuxLeave`
(`src/includes/stub.entrypoints.asm`, `AUXENTERADDR`/`AUXLEAVEADDR` in `src/shell/includes/stub.calls.asm`) jump to the
trampoline, in the stub's helpers page. ASOFT2.SYSTEM's relocator copies the stub's three pages to aux RAM too, so the
stub owns `$BC00-$BEFF` (`STUB_FIRST_PAGE`) in both; the compiler's scratch area ends under it (phase 3). `BIN/EDIT`
does `jsr AUXENTERADDR` with the editor's address in A/X; the editor ends with `jmp AUXLEAVEADDR`, and the `rts` returns
into `BIN/EDIT`. A direct entry, not a dispatched service: the dispatcher's lookup would cost every crossing, and the
lister's sink (phase 2) crosses once per byte. Calls from aux to main (the lister's sink, later the MLI for load and
save) get another pair of entries built the same way.

### Running in aux

- **Banks**: `RAMRD` and `RAMWRT` on while the editor runs; `ALTZP` off (main zero page and stack); 80STORE on, so
  `PAGE2` selects which half of the text page `$0400-$07FF` is written whatever `RAMRD`/`RAMWRT` say.
- **Writing main**: the compiler's pass 2 reads aux and writes main (`RAMWRT` off around each byte), from code in aux.
- **Interrupts**: masked (`SEI`) while in aux. The keyboard is polled. (verify) whether ProDOS's IRQ handler copes
  with `RAMRD`/`RAMWRT` on; until then, no IRQ may reach it.
- **Leaving**: the trampoline back to main, `RAMRD`/`RAMWRT` off, `CLI`, `RTS` with the status.

## Preconditions (BIN/EDIT)

| Check                                   | Error                                      |
| --------------------------------------- | ------------------------------------------ |
| The 80-column display is on (`RD80VID`) | `80 COLUMNS ONLY` (suggest `COLS 80`)      |
| A running BASIC program invokes EDIT    | `RUN EDIT FROM THE BASIC PROMPT`           |
| `EDIT.AUX` loads                        | the shell's file error                     |

**Where EDIT runs from.** From the `]` prompt, use `EDIT` or `SHELL EDIT` to open a loaded program. From the
`>` prompt, or from BASIC before a program is loaded, EDIT opens an empty buffer. An executing BASIC program
already owns the runtime's aux stack, so it cannot invoke the lister through EDIT.

## Decompile: fast form → text

Before entering the aux editor, `BIN/EDIT` calls BASIC's `ListForEdit` service with a character sink. The service
temporarily sets `CSW` to the sink and enters the runtime with `session::DIRECT = MODE_EDIT`. The lister walks the
full range in raw mode:

- Lines start with their number and end with a CR. Screen wrapping and indentation are disabled.
- REM text keeps its original bytes, including spaces and tabs. The lister skips the additional space used by LIST.
- The raw output calls the sink via `CSW`. The sink strips bit 7 and writes to the start of the aux buffer using
  `RAMWRT`. If it runs out of room, the lister stops after the current line and EDIT reports `PROGRAM TOO BIG TO EDIT`.

On entry, the aux editor moves the listing to the end of the gap buffer and puts the cursor at the first character.

## The editor

### Screen

- Row 0 shows `EDIT`, `POS <col> <line>`, `*` when modified, and free bytes in the buffer, all in inverse.
- Rows 1-22: the text. A line longer than 80 columns scrolls horizontally on the cursor's row only (an Applesoft line
  takes up to 239 tokenized bytes and its listing can be longer).
- Row 23: messages (errors, prompts). Cleared on the next key.
- The editor writes the text page directly (even columns aux, odd main, through `PAGE2`). For a one-line scroll,
  it shifts the existing screen rows and draws the newly visible row. Larger jumps, structural edits, and scrolling
  away from a horizontally shifted row rebuild the window.
- Cursor: the character under it shown inverse. A move without scrolling restores the old cell and inverts the
  new one directly. Mouse text characters are not used.

### Text model

- A **gap buffer** in aux: the text before the cursor at the start, the text after it at the end, the gap between.
  Insert and delete at the cursor are O(1); moving the cursor moves bytes across the gap.
- Lines end in `CR` (`$0D`). Characters are stored without bit 7.
- The view keeps the offset of its first line and the cursor's line number, so drawing never scans from the start.
- Line numbers are **text**: the user edits them like the rest. The compiler checks them (below). A renumber command
  is later work.

### Keys (first cut)

| Key                     | Action                                     |
| ----------------------- | ------------------------------------------ |
| ← → ↑ ↓                 | Move                                       |
| Open-Apple ← / →        | Start / end of line                        |
| Open-Apple ↑ / ↓        | Page up / down                             |
| Open-Apple `<` / `>`    | Start / end of the program                 |
| Return                  | Split the line                             |
| Delete                  | Delete left (joins lines at column 0)      |
| Ctrl-D                  | Delete right                               |
| Ctrl-Y                  | Delete the line                            |
| Open-Apple `S`          | Save: compile into memory                  |
| Esc                     | Quit (asks `QUIT WITHOUT SAVING? (Y/N)` when modified since the last save) |

Open-Apple is `$C061` bit 7. Insert mode only. Find, cut/paste and undo are later work.

## Compile: text → fast form

The on-machine compiler, the counterpart of [applesoft-tokenizer.ts](../../../../tools/applesoft-tokenizer.ts) and
[applesoft-compiler.ts](../../../../tools/applesoft-compiler.ts). It must produce **the same bytes** as
`bas2tok --fast` for the same source: that is its test oracle. It is a module of `EDIT.AUX` (`aux/compiler/`, its own
namespace), in the same image as the editor: no second file to load and check.

### One line at a time, in the host's two stages

For each line, as the host does for the whole program:

1. **Tokenize** the line's text into a line buffer (256 bytes): the ROM tokenizer's rules (spaces dropped outside
   strings, the first keyword in ROM token order that matches, spaces inside a keyword allowed (`GO TO`), `AT`/`ATN`/
   `ATO`, `?` for `PRINT`, `$` hex vs a string name, `REM` and `DATA` text kept as typed). The keyword table is in the
   ROM's matching order but gives **fast** token numbers (the tape's `SHLOAD` slot is `SHELL`), generated at build time
   from `keywords.json` and `fast-keywords.json` (`src/lib/fast-form/`, shared with the runtime and the lister with
   `tokens.asm` and `fast-markers.asm`): the host's `translate` disappears. Over 239 bytes is an error.
2. **Scan** the line buffer to fast items: the counterpart of `scanLine` (numbers, hex, strings, `REM`, `DATA` records,
   `&`, `DEFINT`, names, line targets, `THEN n`, `ON..GOTO` lists, `SHELL`).

The quirks stay in the tokenizer, which is tested line by line against `tokenizeApplesoft`; the scanner is tested
against `compileApplesoft`.

### Two passes over the text, no item stream

0. **Prepare**: the gap moved to the text's end, so the text is contiguous from `BUF_START`, with a CR written in the
   gap after a last row that has none (`TEXTEND`); put back after, where it was, or at the error.
1. **Index**: one entry per line (number, offset), sorted by number (an insertion sort: the text is mostly in order).
   The last line of a duplicate number wins; a number alone deletes the line (the ROM's line entry). A line that does
   not start with a number 0-63999 is `?SYNTAX ERROR`; empty lines are skipped. **`REM` continuation**: a row after a
   `REM` line that starts with a space or a tab and not with a digit continues the `REM`'s text, a CR before it (the
   host tokenizer's rule): a `REM` may hold CRs. The text stays as typed; only the compiled program is in order.
2. **Pass 1** (may fail) walks the index in order: tokenize and scan each line, count the names (name table: class,
   two characters, uses, first appearance), the line's size, the DATA items; check the reals for overflow. **Every
   error is raised here**: the message on row 23, the cursor where the compiler stopped (the row, or the line's text
   after its number). A `REM`'s continuation rows are not copied to the line buffer: the scanner reads them in the
   text, so a `REM` is as long as its rows make it.
3. **Rank**: slots by decreasing use, ties in order of first appearance, per class. 256 names in a class is an error
   (the host takes 256, but the header's count of a class is a byte).
4. **Lay out**: line addresses from `LOADAT`, the DATA table, the header. The program must end below the variable
   banks' base (`$8000`, or what `LOMEM:` allows): else `?OUT OF MEMORY`.
5. **Pass 2** (cannot fail): the same tokenize and scan code in emit mode, writing **straight to `LOADAT` in main RAM**
   (`RAMWRT` off around each byte written): header, declaration table, DATA table (filled as the lines go), lines with
   their slots and resolved targets (an unknown line gives `$0000`, as the host does). No copy of the fast form in aux.
6. **Commit**: `BIN/EDIT` tells BASIC through `Service::ProgramChanged` (`session::READY` to 0: variables reset,
   `CONT` refused). The program is `LOADED`.

**Where a save goes**: before entering the editor, `BIN/EDIT` asks BASIC (`Service::ProgramChanged`, `Where`): the
loaded program's address, or `$0801` with none, and the banks' default base (`$8000`). The limit is that base, or
`BIN/EDIT`'s own page when the shell put it lower (after variables moved down by `LOMEM:`). It writes them in the
compiler's `BASE` and `LIMIT` in aux RAM, and turns the save on (`CANSAVE`). Without BASIC at its prompt (the `>`
prompt, a named file) the save says `OPEN FROM BASIC TO SAVE`. The editor returns whether it saved; after any save,
even one followed by discarded edits, `BIN/EDIT` commits (`Commit`, the address).

Since only pass 1 can fail, an error leaves the loaded program untouched. `BIN/EDIT` is safe from pass 2: from BASIC
it is loaded above the variables, which start at `$8000` or above.

### Numbers

- Integers 0-65535 and hex: the markers `$EC`-`$EF`, no float code.
- Reals in the text: as `packApplesoftFloat` (`MUL10` and `ADDACC` per digit, `MUL10`/`DIV10` for the exponent,
  `MOVMF`). In `DATA`: as `readDataFloat` (the 8-bit signed scale, the unrounded value and `FACEXT`). Neither is
  `FIN`, so no copy of `FIN`.
- **The float core is shared by source, not by calls**: `src/lib/float/` holds `defs.asm`, `core.asm` (the moves through
  `ADDACC`: normalize, round, `FADD`, `FMULT`, `FDIV`, `MUL10`, `DIV10`, `FLOAT`, `FCOMP`, `INT`...) and `constants.asm`
  (`HALF`, `ONE`, `TEN`), above both users. BASIC's runtime includes them around `FIN` (byte-exact with before);
  `EDIT.AUX` in its namespace `float` (`aux/compiler/real.asm`, about 1.5K with `READREAL`). The errors go through two
  hooks, `FLOAT_OVERFLOW` and `FLOAT_DIVZERO`: the runtime's are `E_OVER` and `E_DIV`; EDIT's restores the stack
  `READREAL` saved and returns with C set (a text's real: `CompileError::Overflow`; DATA's: an `Overflow` record).
  Both use the ROM's zero page (`FAC`, `ARG`, `INDEX`...): the runtime's with `ALTZP` on, EDIT's in main's, which
  nobody else uses while EDIT runs. (Calling the runtime is not possible: it runs with `ALTZP` on in aux LC bank 1, its
  addresses are not an interface, and it may not be installed.)

### Memory

The scratch area (`AUX_SCRATCH`, `$9000-$BBFF`) holds the line buffer (a page), the line index (6 bytes a line,
1024 lines, `$9100-$A8FF`) and the name table (6 bytes a name, up to the stub's pages: 810 names); over them an error.
The compiler's code goes with the editor's: `EDIT.AUX` is 9.4K with 3d (`$0800-$2DBC`), the gap buffer from the next
page. The boundaries move freely (the corpus' largest text is 1.5K).

Speed: the keywords are in buckets by first character (each lookup tries only those), a GOTO's line is a binary search
of the index; the names are a linear search, and the ranking a selection per slot (quadratic in the names of a class):
enough for the corpus, a hash if large programs need it.

## Phases

0. _Done_: **`REM` kept in the fast form** (above): host compiler, lister, format version 8, docs. Independent of EDIT.
1. _Done_: **A text editor that works on its own.** No program involved: EDIT opens an empty buffer.
   1. Infrastructure: `/RAM` disconnect (if missing), `BIN/EDIT` + `EDIT.AUX` build (`edit.yaml`, two outputs as
      `basic.yaml` does), the aux loader, the trampoline, the 80-column check. EDIT enters aux, clears the screen,
      waits for Esc, returns. Test: the headless //e, memory and banks unchanged after a round trip.
   2. The gap buffer, the screen (status bar, direct text-page drawing, horizontal scroll), the keys above, quit.
      Test: typed keys against expected buffers and screens (`screen_text`).
   No preconditions on BASIC yet: it runs from `>` and from `]`.
2. _Done_: **Feed it text: the loaded program, through the lister.** EDIT fills its gap buffer with the raw listing
   before displaying it. Without a loaded program it opens an empty buffer. Quitting discards edits until phase 3.
3. **The tokenizer/compiler and save** (into memory at `LOADAT`; a disk save comes later), in steps of a PR each:
   1. _Done_: **3a** the line tokenizer and its keyword table, tested line by line against `tokenizeApplesoft`;
   2. _Done_: **3b** index and sort (with `REM` continuation), pass 1, rank, layout, pass 2, all but the reals. `COMPILE` (`aux/compiler/passes.asm`) is tested against
      `compileApplesoft` (`tests/editCompiler.test.ts`). A continuation row is checked against the line it follows
      only when that line is kept (the host also rejects it after a line typed again later);
   3. _Done_: **3c** the shared float core (`src/lib/float/`), the reals in the text and in `DATA`, tested against
      `compileApplesoft` (with the overflows, the 8-bit scale of `DATA` and a zero's sign). Six of the seven example
      programs (`vm6502/examples`) compile as the host does; `demo.bas` stopped at a `REM` of 479 characters with its
      continuation rows, lifted in 3d;
   4. _Done_: **3d** Open-Apple `S` (`aux/save.asm`), the errors on row 23, `Service::ProgramChanged`, a `REM`'s
      continuation rows read in the text. Tests (`tests/applesoft2System.test.ts`, EDIT): for each of the seven example
      programs, the editor's text (the `LIST` form) saved gives the bytes the host compiles from it, and opens again as
      the same text; a program saved unchanged runs as before; the errors, the cursor and the program left untouched.
4. **Later**: a disk `SAVE` (BASIC has none yet), editing a source file (text, or the standard `BAS` `$FC` form) for a
   lossless round trip, long variable names, a renumber command, find, cut/paste, loading a program from `>` (the
   lister callable without BASIC's workspace, or EDIT loading the file itself).

## Decisions

- `BIN/EDIT` finds `EDIT.AUX` through a new shell service, `ShellService::BinDir` (the `binDir` macro): commands reach
  the shell only through its interface (`src/shell/commands/CLAUDE.md`).
- `EDIT.AUX` is checked by its size against the image `BIN/EDIT` was built with: `EDIT.AUX DOES NOT MATCH EDIT`.
- Phase 1: Esc on a changed text asks `QUIT WITHOUT SAVING? (Y/N)`; Open-Apple `S` comes with the compiler (phase 3).

- The trampoline: in the stub, at the same address on both sides (not `XFER`); the relocator copies the stub's pages to
  aux RAM. No page of main RAM of its own: a command is relocatable, nothing of it has a fixed address in main.
- Save sorts the lines by number; the last of a duplicate number wins; the text stays as typed.
- Reals: the float core shared by source with the runtime (an include both builds assemble), not a copy of `FIN`.
- The compiler: a module of `EDIT.AUX`; per line, tokenize then scan (the host's two stages); pass 1 raises every
  error, pass 2 writes straight to `LOADAT`.
- Commit: a new BASIC service, `Service::ProgramChanged`, with `Y` = `Where` (where a save goes, before the editor) or
  `Commit` (after it). Save writes main RAM only for now, from the BASIC prompt only.
- A `REM` keeps CRs: an indented row with no number after a `REM` line continues it.
- `REM` and its text are kept in the fast form (phase 0); long variable names come later; no warning on entry.
- Loading a program from the `>` prompt: later.

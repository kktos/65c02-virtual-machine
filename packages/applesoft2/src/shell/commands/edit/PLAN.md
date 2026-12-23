# EDIT: a full-screen editor for the loaded program

`EDIT` opens the program that `LOAD` or `RUN` left in memory (`session::LOADED`, at `session::LOADAT`) in an 80-column
full-screen editor. It decompiles the fast form to text, lets you change the text, and on save compiles the text back
into the fast form at the same address. It is stage 5 of [APPLESOFT2.md](../../../../docs/APPLESOFT2.md#stages).
Phase 4 ([below](#phase-4-files-in-and-out)) widens it to documents: text files in and out, and the program compiled
to an AS2 file, with or without BASIC.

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
4. **Files in and out** ([Phase 4](#phase-4-files-in-and-out), below): text files opened and saved, the program
   compiled to an AS2 file, with or without BASIC, in steps 4a-4c.
5. **Later**: the standard `BAS` (`$FC`) form in, AS2 in without BASIC's runtime, long variable names, a renumber
   command, find, cut/paste, and [streams](#later-streams-basics-program-read-as-a-file): BASIC's program read as
   a file by any command.

## Phase 4: files in and out

Through phase 3, EDIT is a front end for BASIC: its only real input is BASIC's program (a named AS2 file needs the
runtime's lister) and its only output is BASIC's memory. Phase 4 makes it an editor of **documents**: a text comes
from somewhere, is saved somewhere, and can be compiled to somewhere else.

### The text is the source, the AS2 file is built from it

The fast form loses what the text says beyond its meaning (What it means for the program, above): long names, the
spelling of numbers, the spaces. A text file loses nothing. So the **text file is the program's source**, and the AS2
file is what EDIT compiles from it, as `bas2tok --fast` does on the host: the same bytes for the same text (the
compiler's oracle does not change). The round trip AS2 → text → AS2 stays, as an **import**: for a program that only
exists in its fast form, the first save writes its text, and from then on the text is what gets edited.

EDIT also becomes an editor for any text: EXEC scripts, notes, sources. Nothing in the editor is Applesoft-specific
but the compile key.

### Sources and targets

A **source** fills the gap buffer once, before the editor starts. A **target** receives the text or the compiled
program, as many times as the user saves.

| Source                                | How                                                                   | Needs              |
| ------------------------------------- | --------------------------------------------------------------------- | ------------------ |
| Nothing (`EDIT` at `>`, or no program) | an empty buffer                                                       | -                  |
| BASIC's program (`EDIT` at `]`)        | `Service::ListForEdit` (phase 2, unchanged)                           | BASIC at `]`       |
| A text file, `TXT` (`$04`)             | `READ` a page at a time, each byte through the sink (Text in, below)  | -                  |
| A new file (the path does not exist)   | an empty buffer, the path kept as the text's name                     | -                  |
| An AS2 file, `AS2` (`$F1`)             | `KernelService::LoadProgram`, then the runtime's lister (unchanged)   | the runtime, at `>` |

| Target                    | Key            | How                                                                      | Needs            |
| ------------------------- | -------------- | ------------------------------------------------------------------------ | ---------------- |
| The text file             | Open-Apple `S` | the text written as is, through a temporary file (Writing a file, below)  | -                |
| The text, a new name      | Open-Apple `A` | the same, after a path prompt                                            | -                |
| BASIC's program           | Open-Apple `C` | phase 3's compile at `LOADAT`, then `Service::ProgramChanged`, `Commit`  | BASIC at `]`     |
| The AS2 file              | Open-Apple `C` | compiled in main RAM (Compiling to a file, below), then written          | -                |

Open-Apple `C` does both of its targets that the document has: at `]`, the program in memory and its file, so that
`RUN` after Esc runs what was saved. **Breaking**: phase 3's Open-Apple `S` (compile into memory) becomes Open-Apple
`C`; `S` now always means the text. The EDIT tests of `applesoft2System.test.ts` change with it.

Any other file type is refused before the editor starts: `NOT A TEXT OR AS2 FILE`.

### The document: what BIN/EDIT knows

`BIN/EDIT` keeps the document's three targets, set from the command line and changed by Save As:

- `TEXTPATH`: the text file's path, or empty (no text file yet);
- `PROGPATH`: the AS2 file's path, or empty;
- `MEMORY`: on when BASIC is at `]` (today's `CANSAVE` condition, `SAVETARGET`): Open-Apple `C` writes BASIC's program.

| Command                          | Source        | `TEXTPATH`        | `PROGPATH`  | `MEMORY`   |
| -------------------------------- | ------------- | ----------------- | ----------- | ---------- |
| `EDIT` at `]`                    | BASIC's       | -                 | -           | on         |
| `EDIT` at `>`                    | empty         | -                 | -           | off        |
| `EDIT FOO.BAS` (a `TXT`)         | the file      | `FOO.BAS`         | `FOO`       | at `]`: on |
| `EDIT FOO.BAS` (absent)          | empty         | `FOO.BAS`         | `FOO`       | at `]`: on |
| `EDIT NOTES` (a `TXT`, or absent) | the file     | `NOTES`           | -           | at `]`: on |
| `EDIT FOO` (an `AS2`, at `>`)    | the lister    | `FOO.BAS`         | `FOO`       | off        |

**The names** follow one convention, `NAME.BAS` for the text and `NAME` for its program, both in the same directory:

- `PROGPATH` from a text: the text's path without a final `.BAS`; with no `.BAS`, none (Open-Apple `C` then asks).
- `TEXTPATH` from an AS2: the program's path with `.BAS` added, when its last name stays within 15 characters
  (ProDOS's limit); else none (Open-Apple `S` then asks).

`.BAS` is a name only: the file is a ProDOS `TXT`, not the `BAS` (`$FC`) type.

**Where a text file can be opened**: anywhere, `>` or `]`: it goes straight to aux RAM and touches neither BASIC's
program nor its workspace. An AS2 file still needs the `>` prompt and the installed runtime (`EXIT BASIC BEFORE
EDITING A FILE`, `RUN BASIC ONCE BEFORE EDITING A FILE`, now said of an AS2 file only): `LoadProgram` loads it in
BASIC's program area, and the lister needs the aux stack.

**The status bar** shows the document's name after `EDIT`: the last name of `TEXTPATH`, else of `PROGPATH`, else
`MEMORY` when the text is BASIC's program, else `NEW`. `BIN/EDIT` writes it in `editor::DOCNAME` (16 bytes, in aux)
before the first entry and after each Save As.

### Text in

A text file goes through the same sink as the listing (`LISTSINK`), a byte at a time: the same overflow check
(`PROGRAM TOO BIG TO EDIT` becomes `FILE TOO BIG TO EDIT` for a file), the same preview while it loads, and the same
hand-over to the editor (`REWINDLISTING` takes the buffer's end as its `GAPLO`). The reading is a loop of "read a
chunk, each byte to the sink", kept apart from the ProDOS calls that fill the chunk, so that streams (Later, below)
replace those calls and nothing else. Before reading:

- `GET_FILE_INFO`: its type (`TXT` or `AS2`, else the error above); `FILE NOT FOUND` (`$46`) makes a new document,
  any other error is the shell's.
- `OPEN`, `GET_EOF`: a file larger than the buffer (`BUF_END-BUF_START`) is refused before anything is read.
- `READ` a page into `CMD_SCRATCH`, then each byte to the sink, then `CLOSE`.

The bytes are made into the editor's text on the way, in `BIN/EDIT` before the sink:

| Byte in the file                   | In the buffer                                                                  |
| ---------------------------------- | ------------------------------------------------------------------------------ |
| bit 7 set (DOS 3.3, some editors)  | cleared                                                                        |
| `CR`                               | `CR`                                                                           |
| `LF` after a `CR`                  | dropped (a `CR LF` file from a host)                                           |
| `LF` alone                         | `CR` (a Unix file)                                                             |
| `$00`                              | dropped (the compiler's `REM` text holds no `$00`)                              |
| another control character (`TAB`)  | kept as it is                                                                  |

The last is for `REM` text, which keeps tabs (phase 0). The screen shows a control character as its letter in
inverse (`TAB` as an inverse `I`), one column; the editor never types one (unchanged), so it can only be deleted.

### The editor asks, BIN/EDIT does the I/O

ProDOS runs in main RAM with the ROM's banking; it cannot be called with `RAMRD` and `RAMWRT` on. Rather than a
second crossing for calls from aux to main (planned in The trampoline, above), the editor **leaves with a request**
and `BIN/EDIT` **enters it again** once the request is done. The editor's state is in aux RAM and in the zero page
`$E0-$FF`, which nothing touches in between: ProDOS uses `$3A-$4F`, and `BIN/EDIT` restores the caller's zero page
(`ZPSAVE`) only when the editor quits.

```text
 BIN/EDIT (main)                                   EDIT.AUX (aux)
 ---------------                                   --------------
 fill the buffer
 jsr AUXENTERADDR  (EDITOR)          ───────▶      starts, edits...
                                                   Open-Apple S: the text contiguous, a request
                                     ◀───────      jmp AUXLEAVEADDR, A = EditRequest::WriteText
 write the file
 RESULT := the outcome (RAMWRT on)
 jsr AUXENTERADDR  (RESUME)          ───────▶      the gap back, the message, edits...
                                     ◀───────      Esc: A = EditRequest::Quit
 restore the zero page and display
 commit to BASIC if a compile saved
```

- **Entries**: `editor::EDITOR` (first entry: resets the view, as today) and `editor::RESUME` (keeps the buffer, the
  cursor and the view; puts the gap back where the request found it, shows `RESULT`'s message, redraws everything).
- **Requests** (`EditRequest`, in `edit.defs.asm`, the shared definitions), the code in A on leaving:

  | Request         | Meaning                                              | Data                                          |
  | --------------- | ---------------------------------------------------- | --------------------------------------------- |
  | `Quit`          | Esc: the editor is done                              | A's bit 7 kept: whether a compile went to memory |
  | `WriteText`     | write the text to `REQPATH`                          | the text from `BUF_START` to `TEXTEND`        |
  | `WriteProgram`  | write the compiled program to `REQPATH`              | `compiler::BASE` to `compiler::ENDAT`, in main |
  | `CheckPath`     | Save As: is `REQPATH` a path, does it exist, its type | -                                            |

- **Data to main**: the editor writes the request's path into `BIN/EDIT`'s `REQPATH` in main RAM, a byte at a time
  with `RAMWRT` off (`PUTMAIN`'s way). `BIN/EDIT` gives the address before the first entry, in `editor::REQPATHAT`,
  as it gives `compiler::BASE` today: `BIN/EDIT` is relocatable, the editor cannot know it.
- **Data to aux**: `BIN/EDIT` writes `editor::RESULT` (the outcome: `Done`, `Exists`, `WrongType`, or a ProDOS
  error), and `DOCNAME` when it changed, with `RAMWRT` on, before `RESUME`.
- **The text to main**: `BIN/EDIT` reads aux RAM through the firmware's `AUXMOVE` (`$C311`, carry clear: aux to
  main, `A1`/`A2`/`A4` at `$3C-$43`), a page at a time into `CMD_SCRATCH`, then `WRITE`s it. A main routine cannot
  turn `RAMRD` on itself (its next opcode would be fetched from aux): `AUXMOVE` is the ROM's way around it.
- **The text contiguous**: before `WriteText`, the editor moves the gap to the text's end and writes a `CR` after a
  last row that has none (`GAPTOEND`, `ENDTEXT`: save.asm's), and keeps the cursor's offset (`CURSORAT`) for `RESUME`.
  A file always ends with a `CR`, which `EXEC` needs.

### Writing a file

The same steps for the text and the program, in `BIN/EDIT`, so that a failure never loses the old file:

1. `GET_FILE_INFO` on the target. A file of another type is refused (`WrongType`: `NOT A TEXT FILE`, `NOT AN AS2
   PROGRAM`): `Open-Apple S` never writes text over a program. A locked file (no destroy or write access) is
   `FILE LOCKED` before anything is written.
2. `CREATE` the temporary file `EDITSAVE.TMP` in the target's directory (the path up to its last `/`, or the prefix),
   of the target's type and aux type (`TXT`: `$0000`; `AS2`: the program's address). One left by an earlier failure is
   destroyed first.
3. `OPEN`, `WRITE` (the text by `AUXMOVE` pages; the program straight from main RAM, in one call), `CLOSE`.
4. `DESTROY` the target if it exists, `RENAME` the temporary file to it.

A failure in 2-3 destroys the temporary file and leaves the target as it was. A failure in 4 (rare: the access was
checked in 1) leaves the text in `EDITSAVE.TMP` and says so. The ProDOS errors become messages on row 23:

| Error             | Message              |
| ----------------- | -------------------- |
| `$2B`             | `WRITE PROTECTED`    |
| `$40`             | `BAD PATH`           |
| `$44`, `$45`      | `PATH NOT FOUND`     |
| `$48`             | `DISK FULL`          |
| `$49`             | `DIRECTORY FULL`     |
| `$4E`             | `FILE LOCKED`        |
| `$27`, `$28`      | `I/O ERROR`          |
| another           | `PRODOS ERROR $xx`   |

### Saving the text: Open-Apple S and A

- **Open-Apple `S`**: with a `TEXTPATH`, writes the text there. Without one (`EDIT` on BASIC's program, an AS2 whose
  name would exceed 15 characters, `NEW`), it works as Open-Apple `A`.
- **Open-Apple `A`** (Save As): asks `SAVE AS: ` on row 23, filled with `TEXTPATH` (or the AS2's name with `.BAS`, or
  nothing). Then `CheckPath`; when the path exists and is not the current `TEXTPATH`, `REPLACE NAME? (Y/N)`; then
  `WriteText`. On success `TEXTPATH` is the new path and `PROGPATH` is derived from it again (The names, above).
- **The prompt** (row 23, in the editor): printable characters (upper-cased), Delete, Return to accept, Esc to
  cancel, up to `prodos::PATHMAX` characters, scrolled horizontally when longer than the row. `BIN/EDIT` checks the
  path with the shell's `ReadPath` (`PathMode::Single | PathMode::Upper`), so the rules are the shell's.
- **`MODIFIED`** (the `*` and Esc's question) is cleared by a text written to `TEXTPATH`. A document without a text
  file (BASIC's program, never saved as text) clears it with a compile to memory, as in phase 3.

### Compiling: Open-Apple C

1. **To memory**, when `MEMORY` is on: phase 3's save as it is (`BASE`/`LIMIT` from `ProgramChange::Where`), so
   `BIN/EDIT` commits after `Quit`.
2. **To the AS2 file**, when there is a `PROGPATH` (none and no `MEMORY`: asks `COMPILE TO: `, filled with nothing):
   `WriteProgram` with the bytes compiled.

Both write the same bytes, so **one compile** serves both: at `]` the program compiled into memory at `LOADAT` is the
one written to the file, from `compiler::BASE` to `compiler::ENDAT` (`ENDAT` from `PLACELINES`, exported), its aux
type `BASE`. At `>` there is no program in memory: the compiler writes at `$0801` (`sys::PROGSTART`), or at the
address of the AS2 file EDIT opened (`LoadProgram`'s), with `LIMIT` the smaller of `$8000` and `BIN/EDIT`'s page.
That area is free at `>`: the AS2 file opened there was already listed into aux. (verify) that nothing of an exited
BASIC lives in `$0801-$7FFF`.

So the fast form is always built and written at the address it runs at; it holds absolute addresses (the line
links, the targets, the DATA table), so a program compiled elsewhere and moved would not run.

When the file's write fails after a compile to memory, the program in memory is saved anyway: `COMPILED, NOT
WRITTEN: ` and the error.

### Memory and size

- **`EDIT.AUX`** grows by the prompt, `RESUME`, the requests and the messages: about 0.5K, taken from the gap buffer.
  The messages outgrow `TEXTS`' page (`MESSAGE` is a byte offset, asserted): `MESSAGE` becomes an index in a table of
  addresses.
- **`BIN/EDIT`** grows by text in, the writes, the names and the errors: about 0.8K, relocatable, in main RAM.
- **`prodos.asm`** gains `GET_EOF` and its parameters (`EofParams`), and `WriteParams` (`ReadParams`' layout).

### Steps

Each its own PR, with its tests in `tests/applesoft2System.test.ts` on the headless //e and a ProDOS image holding a
text file (`CR` ends, then `CR LF`, `LF`, bit 7 set), an AS2 program and a locked file.

1. **4a: text in.** `EDIT PATH` opens a `TXT` (or a new name) at `>` and at `]`; the byte rules of Text in; `FILE TOO
   BIG TO EDIT`; the document's name in the status bar; control characters shown in inverse. No new save: Open-Apple
   `S` still compiles to memory where it can. Tests: the buffer and the screen for each kind of file; the big file
   refused before reading; BASIC's program and workspace unchanged after opening a text at `]`.
2. **4b: the requests and the text out.** `EditRequest`, `RESUME`, `REQPATH`, `RESULT`; `AUXMOVE`; Writing a file;
   Open-Apple `S` and `A`, the prompt, `REPLACE? (Y/N)`; `MODIFIED`'s rule; the error messages; the compile key moves
   to Open-Apple `C`. Tests: a text saved and reopened is the same bytes; a save on a write-protected or full disk
   leaves the old file; text refused over an AS2 file; the temporary file gone after each case; the cursor and view
   unchanged after a save.
3. **4c: the program out.** Open-Apple `C`: memory and file, the address at `>`, `COMPILE TO: `, `ENDAT` exported,
   `COMPILED, NOT WRITTEN`. Tests: for each example program, its text saved as `NAME.BAS` and compiled to `NAME`:
   `NAME` is byte for byte `bas2tok --fast`'s, loads and runs from `]`; the same from `>` with no BASIC program; the
   aux type is the address.

### Later: streams, BASIC's program read as a file

Not part of phase 4: it is worth its code once a second command needs it (`TYPE @PROGRAM` to show BASIC's program
from the shell, `COPY @PROGRAM FOO.BAS` to save it as text with no editor, an `EXEC` from a stream). EDIT alone has
its sink already.

**The idea**: BASIC's program becomes something a command reads like a file, with `OPEN`/`READ`/`CLOSE` calls, the
listing produced as it is read. Then EDIT's source at `]` is one more stream, and its text input one loop over
`StreamRead` whatever the source.

**Not through ProDOS**, in either of its two ways:

- patching the MLI's entry (`$BF00`) to answer a reserved name: every ProDOS call pays for the test, anything else
  that patches the entry or calls the MLI from an interrupt breaks, and ProDOS's behavior must be imitated (its
  errors, `GET_EOF`, `SET_MARK`);
- a block device holding a volume `/BASIC`: ProDOS reads it by blocks, so the directory and index blocks must be
  made up, and block N produced on demand: the whole listing made first, or listed again from the start for each
  block.

**A kernel service instead**: `KernelService::StreamOpen`, `StreamRead`, `StreamClose` (`kernel.intf.asm`).

- **Names**: one that starts with `@` goes to the component that registered it (`@PROGRAM`: BASIC, registered with
  its other services); any other name goes to ProDOS (`OPEN`/`READ`/`CLOSE`, the stream's buffer the caller's).
  `StreamOpen` takes the name (length-prefixed, in main RAM) and returns a stream number; `StreamRead` the stream,
  a main RAM buffer and a count, and returns the count read (0 at the end) or an error, as `READ` does.
- **The lister as a coroutine**: it pushes characters through its sink (`CSW`); a stream pulls them. Because the
  lister runs on the aux stack and zero page (`ALTZP` on), apart from its caller's main stack, the two can take
  turns: `StreamRead` enters the lister (or resumes it) until it has given the count asked, then its sink saves the
  aux stack pointer and returns to the caller; the next `StreamRead` puts it back and returns into the sink. At the
  end, the lister returns normally and the stream reports its end.
- **The cost**: while `@PROGRAM` is open, BASIC's runtime is in the middle of a listing. No other BASIC service may
  run until `StreamClose` (which drops the lister's state: its aux stack pointer back to its entry value), and only
  one such stream is open at a time. `StreamOpen` refuses it while a program runs (`ListForEdit`'s rule, from the
  prompt only).
- **Read only**: writing text to `@PROGRAM` would need the compiler, which is in `EDIT.AUX`, not in BASIC. EDIT keeps
  writing BASIC's program itself (`Service::ProgramChanged`).
- **Then EDIT**: `FILLBUFFER`'s two paths (`ListForEdit`, `LISTNAMED`) and the text input become `StreamOpen` on
  `@PROGRAM` or on the path, and one read loop; `Service::ListForEdit` goes once nothing else calls it.

### Open questions

- **`EDIT FOO` when `FOO.BAS` exists**: open the source instead of decompiling (lossless, and the usual intent), with
  `FOO.BAS: THE SOURCE` on row 23? Then the AS2 is only decompiled when it has no source; a source older than its
  program (edited elsewhere) would hide the change. ProDOS has dates when there is a clock; comparing them is a
  possibility.
- **Compile to the file from `]` when BASIC's program is not the document** (a text opened at `]`): Open-Apple `C`
  replaces BASIC's program. That is the edit-compile-`RUN` workflow, but a program loaded before is lost without a
  question. Ask once per session when BASIC had a program?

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
- Loading a program from the `>` prompt: done (`EDIT PATH` on an AS2 file, through `LoadProgram` and the runtime's
  lister).
- Phase 4: the text file is the program's source, the AS2 file is built from it. `NAME.BAS` (a `TXT`) and `NAME` (an
  `AS2`) in the same directory.
- Phase 4: the editor leaves with a request and `BIN/EDIT` enters it again at `RESUME`, instead of a crossing from aux
  to main; `BIN/EDIT` reads aux RAM through `AUXMOVE`.
- Phase 4: a file is written to `EDITSAVE.TMP` then renamed over the target: a failed save keeps the old file.
- Phase 4: the AS2 file is compiled at the address it runs at, by the same compile as the memory's at `]`, at `$0801`
  (or the opened file's address) at `>`: no offset between where pass 2 writes and the program's addresses.
- Phase 4: Open-Apple `S` saves the text, Open-Apple `C` compiles (phase 3's `S`).

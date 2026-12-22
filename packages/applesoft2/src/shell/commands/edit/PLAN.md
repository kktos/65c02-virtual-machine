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
 BIN/EDIT (relocatable CMD)        EDIT.AUX image: editor + compiler          lister (exists)
   checks, loads EDIT.AUX  ──────▶   decompile: drives the lister  ◀───────  LISTSTART, raw mode
   (stub's crossing main ⇄ aux)      gap buffer (the text)
   fast form at LOADAT  ◀──────────  compile: text ─▶ fast form ─▶ copy
```

1. **`BIN/EDIT`** (main, relocatable, small): the shell command. It checks the preconditions, loads `BIN/EDIT.AUX`
   into aux RAM, saves the zero page it borrows, and enters the aux code through the stub's crossing. On return it restores
   them and the screen state.
2. **`BIN/EDIT.AUX`** (aux RAM, fixed address): the editor, the decompiler driver and the compiler. Loaded each time,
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
| `$9000-$BBFF`   |  11K | Compiler scratch: line index, name table, item stream, the new fast form     |
| `$BC00-$BEFF`   | 768 | The stub's pages, copied there by ASOFT2.SYSTEM: the main/aux crossing        |

Sizes are a first cut, to fix with a measure: the corpus' largest program as text, and the compiler once written.
The boundaries are `.equ`s in one place (`edit.segments.asm`), and the gap buffer takes whatever the code leaves.

The new fast form is built in aux first and copied to `LOADAT` only when the compile succeeds: an error leaves the
loaded program untouched.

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
- **Copying to main**: the final copy reads aux and writes main (`RAMRD` on, `RAMWRT` off), from code in aux.
- **Interrupts**: masked (`SEI`) while in aux. The keyboard is polled. (verify) whether ProDOS's IRQ handler copes
  with `RAMRD`/`RAMWRT` on; until then, no IRQ may reach it.
- **Leaving**: the trampoline back to main, `RAMRD`/`RAMWRT` off, `CLI`, `RTS` with the status.

## Preconditions (BIN/EDIT)

| Check                                   | Error                                      |
| --------------------------------------- | ------------------------------------------ |
| A program is loaded (`session::LOADED`) | `NO PROGRAM` (BASIC's existing message)    |
| The 80-column display is on (`RD80VID`) | `80 COLUMNS ONLY` (suggest `COLS 80`)      |
| `BASIC` is active (see below)           | `RUN FROM BASIC` (or `BASIC` first)        |
| `EDIT.AUX` loads                        | the shell's file error                     |

**Where EDIT runs from.** The lister runs through the runtime's entry with the aux zero page (`HDR`, `LSTART`, `LEND`)
and BASIC's workspace, which BASIC registers on entry and drops on exit. From the `]` prompt (`EDIT` forwarded to the
shell, or `SHELL EDIT`) all of that is valid. From the `>` prompt after `EXIT`, the workspace pages may have been
reused. From phase 2, loading the program runs from `]` only; open question 1.

## Decompile: fast form → text

`EDIT.AUX` fills the gap buffer one line at a time, through the runtime's `LIST` entry (`MODE_LIST`, range from the
first to the last line):

- a new lister mode, **raw** (a flag the lister reads; `session::DIRECT` = `MODE_EDIT`, or a bit in `LEND`'s high
  byte):
  - no wrap at `LIST_WRAP`, no indent;
  - no leading space: the line starts with its number;
  - no space after `REM`: `LIST` prints one, as the ROM, before the text that already starts with the typed one, so
    each save would add a space;
  - a `CR` after each line, not before;
- the output goes through `COUT` as today; `CSW` points to a sink in `BIN/EDIT` (main) that appends the byte to the
  gap buffer (`sta RAMWRTON` / `sta (ptr)` / `sta RAMWRTOFF`), strips bit 7, and checks the buffer's end (a full
  buffer stops the listing and EDIT reports `PROGRAM TOO BIG TO EDIT`).

The decompile happens in `BIN/EDIT` (main), before entering the aux code, so the lister is called the usual way.

## The editor

### Screen

- Row 0: status bar, inverse: `EDIT`, line:column, `*` when modified, free bytes in the buffer.
- Rows 1-22: the text. A line longer than 80 columns scrolls horizontally on the cursor's row only (an Applesoft line
  reaches 239 characters).
- Row 23: messages (errors, prompts). Cleared on the next key.
- Drawn by writing the text page directly (even columns aux, odd main, through `PAGE2`), not through `COUT`: a full
  redraw is about 1,900 bytes, fast enough to redraw the window on every scroll. A row-address table (24 entries)
  replaces `BASCALC`.
- Cursor: the character under it shown inverse (redrawn on move). Mouse text characters are not used.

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
| Esc                     | Quit (asks `SAVE? Y/N/ESC` when modified)  |

Open-Apple is `$C061` bit 7. Insert mode only. Find, cut/paste and undo are later work.

## Compile: text → fast form

The on-machine compiler, the counterpart of [applesoft-compiler.ts](../../../../tools/applesoft-compiler.ts) and
[applesoft-tokenizer.ts](../../../../tools/applesoft-tokenizer.ts). It must produce **the same bytes** as
`bas2tok --fast` for the same source: that is its test oracle.

It reads the text and writes ROM tokens nowhere: it goes from text straight to fast items, line by line, in passes.

0. **Index and sort** the lines: one entry per line (number, offset in the gap buffer), sorted by number, a line of
   the same number twice keeps the last one (the ROM's line entry: typing a line replaces it). The text's order does
   not matter: typing `15 ...` at the end inserts it between 10 and 20. A line number that is not 0-63999 or a line
   that does not start with one is `?SYNTAX ERROR`, the cursor sent to it. Empty lines are skipped.
   The next-line links alone would chain the lines in order whatever their byte order, but the passes below must walk
   the lines **in program order** anyway: `DEFINT` acts from its line onward, slot ties go by first appearance, and the
   DATA table follows `READ`'s order. So every pass walks the sorted index, the bytes come out in order, and the result
   matches `bas2tok --fast` byte for byte. The text itself stays as typed (decided): only the compiled program is in
   order.
1. **Scan** each line (pass 1, writes the item stream in the scratch area):
   - keywords: the ROM tokenizer's rules (spaces dropped outside strings, the longest keyword in table order, `AT`/`ATN`,
     `?` for `PRINT`), giving fast keyword numbers from the same table as the lister's
     (`runtime/core/fast-keywords.json`, generated into an `.asm` table at build time);
   - numbers: decimal and hex to the markers `$EC`-`$F0`. Reals go through **a copy of `FIN`** in `EDIT.AUX`
     (decided: no bank switching per number). The runtime's `FIN` (`runtime/float/float.asm`) already is the ROM's
     algorithm; the copy needs its own character fetch in place of `sys::CHRGET` (main zero page has no `CHRGET`) and
     the float zero page (FAC `$9D`, ARG `$A5`, FACEXT `$AC`) saved with the rest. Better than a copy: make `FIN` and
     what it calls an include both builds assemble, so one source stays (to see once the dependencies are listed);
   - strings to `$F1`, `DATA` records, `REM` and its text (the phase 0 format), `DEFINT` ranges;
   - names: two significant characters and the class; a lookup in the name table, use count + 1;
   - line targets (`GOTO`, `GOSUB`, `THEN n`, `ON..GOTO`, `ONERR GOTO`, `RUN n`) as a number to resolve.
2. **Rank**: slots by decreasing use, ties in order of first appearance, per class (a sort of at most 256 per class).
   More than 256 names in a class is an error.
3. **Lay out**: line sizes → line addresses from `LOADAT`, the DATA table's size, the header's fields. The whole program
   must end below the variable banks' default base (`$8000`, or what `LOMEM:` allows): else `?OUT OF MEMORY`.
4. **Emit** into the scratch area: header, declaration table, DATA table, lines with variable slots and resolved
   targets (an unknown line gives `$0000`, as the host compiler does).
5. **Commit**: copy to `LOADAT`, set `session::READY` to 0 (variables reset, `CONT` refused). The program is `LOADED`.

Errors stop at the first one: the message on row 23, the cursor on the line (and column when known). Nothing in main
memory changes.

## Phases

0. _Done_: **`REM` kept in the fast form** (above): host compiler, lister, format version 8, docs. Independent of EDIT.
1. _Done_: **A text editor that works on its own.** No program involved: EDIT opens an empty buffer.
   1. Infrastructure: `/RAM` disconnect (if missing), `BIN/EDIT` + `EDIT.AUX` build (`edit.yaml`, two outputs as
      `basic.yaml` does), the aux loader, the trampoline, the 80-column check. EDIT enters aux, clears the screen,
      waits for Esc, returns. Test: the headless //e, memory and banks unchanged after a round trip.
   2. The gap buffer, the screen (status bar, direct text-page drawing, horizontal scroll), the keys above, quit.
      Test: typed keys against expected buffers and screens (`screen_text`).
   No preconditions on BASIC yet: it runs from `>` and from `]`.
2. **Feed it text: the loaded program, through the lister.** The lister's raw mode, the `CSW` sink, the gap buffer
   filled before the editor starts; the `NO PROGRAM` and "from BASIC" checks. Without a loaded program, EDIT keeps
   opening an empty buffer. Save is not there yet: quitting discards. Test: the gap buffer equals `LIST`'s text (the
   host lister in `applesoft.utils.ts` / the inspector) for the corpus.
3. **The tokenizer/compiler and save.** The compiler, its errors, the commit to `LOADAT`, Open-Apple `S`. Test: for
   every corpus program, decompile → compile on the machine gives the same bytes as `bas2tok --fast` on the `LIST`
   text of the program (byte-exact, `cmp`). Then RUN after save gives the same screen as before.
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
- Reals: a copy of `FIN` in `EDIT.AUX`.
- `REM` and its text are kept in the fast form (phase 0); long variable names come later; no warning on entry.
- Loading a program from the `>` prompt: later.

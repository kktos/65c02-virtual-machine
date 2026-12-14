# Applesoft2

A new Applesoft BASIC runtime for the //e, in 65C02 code, replacing the ROM's interpreter: a compiler turns the
standard tokenized program into a "fast form" (numbers in binary, variables in fixed slots, `GOTO` targets resolved),
a runtime executes it. Draft of 2026-12-10: the plan and the formats, to be argued and amended before any code.

Items marked **(verify)** are from memory: check them in the real binaries (ROM, DOS 3.3, BASIC.SYSTEM; see the
`apple2-rev-eng` skill) before relying on them.

## Goals and non-goals

- **Source compatibility**: any Applesoft source, tokenized by the standard tokenizer, runs unchanged and gives the
  same output, the same errors (message, `ERRNUM`, `ERRLIN`), the same numbers to the last digit.
- **Speed**: no number parsing at run time, no line search, no variable-table search.
- **DOS coexists**: DOS 3.3 and ProDOS BASIC.SYSTEM keep working (`LOAD`, `SAVE`, `RUN`, `CHAIN`, `PRINT CHR$(4)`).
- Non-goals (for now): our own editor (later: until then the ROM's line entry or a host tool makes the standard
  form), a different file format on disk, bit-compatibility of the in-memory program and variable tables.

### Compatibility levels

| Level | What                                                                                                                                                                                                                                              | Applesoft2     |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------- |
| 1     | Source: the language, the tokenizer's quirks, the number formats, the error messages                                                                                                                                                              | Always         |
| 2     | What programs commonly read or call: `ERRNUM` $DE, `ERRLIN` $DA/$DB, `CURLIN` $75/$76, `ONERR` flag $D8, `FAC` for `USR`, the `&` vector $3F5, `CALL` into popular ROM routines (clear hires...), `TXTTAB`/`VARTAB`/... for DOS **(verify each)** | Yes, by design |
| 3     | `PEEK` of the tokenized program's bytes or of the variable table's layout (renumberers, cross-referencers, variable dumpers)                                                                                                                      | No             |

## The pipeline

```text
 source.bas --tokenizer--> standard tokenized program   (TXTTAB..PRGEND, what DOS loads, saves, what LIST shows)
                                   |
                              compiler (RUN)
                                   v
                              fast form  +  variable banks   (from VARTAB up: ours alone)
                                   |
                              runtime (executes)
```

- The **standard form stays the master**: DOS loads and saves it, `LIST` shows it. The fast form is rebuilt from it
  at each `RUN` (and when DOS loads a program), and is never saved.
- The compiler exists twice: in TS on the host (`bas2tok --fast`: first, for tests and the reference output) and in
  65C02 on the machine (needed as soon as DOS loads a standard program).
- Our own editor, later, replaces the ROM's line entry: it can then keep the fast form up to date line by line.

## Memory

### Where the runtime lives

A language card maps all of $D000-$FFFF, the monitor included. So: the **monitor ROM is copied into the card's RAM**
($F800-$FFFF, as the 16K RAM cards always did), the runtime takes the rest of the card in place of the Applesoft ROM.

| Area               | Content                                                                        |
| ------------------ | ------------------------------------------------------------------------------ |
| $F800-$FFFF        | Monitor, copied from ROM (vectors included)                                    |
| $E000-$F7FF        | Runtime, 6K                                                                    |
| $D000-$DFFF bank 1 | Runtime, 4K                                                                    |
| $D000-$DFFF bank 2 | The compiler, 4K, switched in only while compiling (it calls into $E000+ only) |

**Budget risk**: 14K for runtime and compiler (the ROM's Applesoft is 10K, with no compiler). If it does not fit:
the compiler goes to the aux card (the //e's 64K), or the less used statements (`DRAW`, `XDRAW`, `SHLOAD`, the lo-res
ones) move to a bank that is switched in on use. **To measure with the first assembled code.**

### The program's memory

The standard map is kept so that DOS finds what it expects:

```text
 TXTTAB  ->  standard tokenized program        (DOS reads and writes it)
 PRGEND  ->  end of it
 VARTAB  ->  fast form                         (ours)
             variable banks: REAL, INT, STR    (fixed slots)
 ARYTAB  ->  arrays (descriptors, then data)
 STREND  ->  free
 FRETOP  ->  strings, downwards                 (from HIMEM)
 HIMEM
```

After a DOS `LOAD` the pointers say "program only"; the runtime sees it and recompiles at the next `RUN`. What lies
from VARTAB up is ours to lay out (DOS only cares about TXTTAB..PRGEND). Main RAM only in this version; the fast form
and the variables in the aux RAM (more room) is a later step.

Zero page: the Level 2 locations keep their meaning; the rest of the ROM's is ours (to map).

## The fast form

Built from the standard form's token stream, so the tokenizer's quirks (spaces dropped, keywords found inside names,
`?` for `PRINT`) live in one place: the tokenizer. **The compiler never re-reads source text.**

### Program header

| Offset | Size |                                                               |
| ------ | ---- | ------------------------------------------------------------- |
| 0      | 2    | Magic/version                                                 |
| 2      | 2    | Address of the first line                                     |
| 4      | 2    | Address of the DATA table (see DATA)                          |
| 6      | 2    | Address of the variable declaration table                     |
| 8      | 6    | Counts: REAL, INT, STR slots, arrays by type (REAL, INT, STR) |
| 14     | 1    | Count of FN slots                                             |
| 15     | 2    | Address of the fast form's end (LOMEM: stays out of it)       |

### The variable declaration table (the "stub")

Not code: **data**. Everything the program names, fixed at compile time. Applesoft has no `EVAL` or indirect name, so
every variable is known. The table also is what `RUN` and `CLEAR` reset from.

- One entry per name: class (REAL, INT, STR, array of each), the 2 significant characters, the slot.
- Names: only the first 2 characters count (`AB` = `ABC`); `A`, `A%`, `A$` and the array `A(` are 4 things.
- Slots are assigned by decreasing use count, so the hot ones come first (they make no speed difference, but the
  indexes of the first 256 fit one byte).
- Storage: REAL 5 bytes (the ROM's float), INT 2 bytes (signed, -32767..32767), STR 3 bytes (length, address).
  Initial value: 0 or the empty string.
- Arrays: a descriptor per name (dimension count, sizes, address of the data), made at run time by `DIM`; used
  without `DIM`, the array is dimensioned 10 (11 elements) as the ROM does. `?REDIM'D ARRAY`, `?BAD SUBSCRIPT` stay
  run time errors.
- `DEF FN`: a function name (2 significant characters, like a variable's) gets an **FN slot**: body address (2
  bytes) and parameter slot (1, a REAL). The slot starts undefined ($0000). The `DEF FN` statement **fills it when
  it runs**, as the ROM does: a call before it is `?UNDEF'D FUNCTION`, a second `DEF` of the same name replaces the
  first, `DEF` typed at the prompt is `?ILLEGAL DIRECT`. A call saves the parameter's slot, sets it, evaluates the
  body (the other variables it names are the program's), restores it.

### DEFINT

`DEFINT A-C,X` (the tokenizer reads it as `DEF` `INT`): from there on in the source (not in the order it runs), a name
without a suffix whose first letter is in the ranges is an integer variable, as if it were written `A%`: one slot,
`A` and `A%` are the same variable, arrays too (`DIM K(3)` is `K%(3)`). The compiler does it: the statement stays in
the fast form (`LIST` shows it) and the runtime skips it. A `DEF FN` parameter stays real (the body names it, the
runtime wants a real). `LIST` shows the variables with their suffix (`A%`): it names a slot by its class.

Later: the ROM's Applesoft has no `DEFINT` (`?SYNTAX ERROR`), so a program that must run on both needs a fallback,
as a C preprocessor reads its directives: a `REM` that Applesoft2's compiler reads as a directive (`REM DEFINT A-Z`),
and the ROM ignores. To do, with `DIM I AS INTEGER` (a declaration by name) if wanted.

**To resolve later: a real `DEFINT` token.** The compatibility rule is one way: every Applesoft program runs on
Applesoft2, not the reverse. So Applesoft2 may add tokens; one for `DEFINT` breaks nothing (in the ROM `DEF` must be
followed by `FN`, so `DEF INT` is already a syntax error). What stops it:

- A line typed at the prompt is tokenized by the ROM's `PARSE`, whose keyword table is fixed: `DEFINT` can only come
  out as `DEF` `INT`. The [host tokenizer](../tools/applesoft-tokenizer.ts) serves `bas2tok` and the tests.
- No free byte for a standard-form token: `$80`-`$EA` are the ROM's keywords, `$EB`-`$F6` the fast form's markers
  (`M_K8`... `M_FN`); `$F7` and up are unused.

Options: (1, recommended) a fast-form marker (say `$F7`) made by the compiler from the `DEF` `INT` pair: `LIST`
(made from the fast form) shows `DEFINT`, the runtime gets its own `S_DEFINT` and `S_DEF` loses its `TOK_INT` case, the
standard form stays `DEF INT`; (2) our own tokenizer replacing `PARSE`, with an extended keyword table: large, and the
ROM's `LIST` of such a program breaks; (3) as it is.

### A line

| Size |                                                     |
| ---- | --------------------------------------------------- |
| 2    | Address of the next line (absolute; 0 for the last) |
| 2    | Line number                                         |
| n    | Statements, separated by `:` ($3A), ended by $00    |

The next-line address is **the** way to the next line: no scan for the $00, which can appear inside a number's bytes.
So the false `IF` is "go to the next line" with no search. A `REM` line keeps its header (it may be a target) and no
statement.

### Tokens

The standard tokens $80-$EA are kept as they are (operators and functions included): the runtime dispatches on them
with one table. $EB-$FF, free in the standard form, are the markers:

| Token           | Followed by      | Meaning                                                                   |
| --------------- | ---------------- | ------------------------------------------------------------------------- |
| $EB             | 1 byte           | Integer constant 0-255                                                    |
| $EC             | 2 bytes (lo, hi) | Integer constant 256-65535                                                |
| $ED             | 5 bytes          | Real constant, the ROM's float                                            |
| $EE / $EF / $F0 | 1 byte           | Simple REAL / INT / STR variable, by slot                                 |
| $F1 / $F2 / $F3 | 1 byte           | Array (REAL / INT / STR) by slot; `(` and the subscripts follow as tokens |
| $F4             | class, 2 bytes   | A variable or array whose slot is above 255                               |
| $F5             | length, bytes    | String literal, with its length (the quotes dropped)                      |
| $F6             | 1 byte           | `FN` name (after `FN` or `DEF FN`): the FN slot                           |

A negative number is the unary minus token and the constant (no folding: results stay the ROM's). Numbers keep
no source text: `LIST` is made back from the fast form (the lister: keywords from the ROM's table, variables from the declaration
table, numbers from the constants; a `REM`'s text, a name's characters past the second and a number's spelling are lost).

### Tuning the `LIST` output (planned)

Today the lister copies the ROM's `LIST` spacing (a keyword printed whole as `WORD`, a space in front of the
assignment's `=`...). The lister knows the program's structure, so its output can be tidier than the ROM's. To do:

- **After a `:`, always a space**: `G = 0: FOR I = 1 TO 1000: G = G + 1: NEXT I` (the ROM prints `:G`).
- **A function's `(` is attached**: `LOG(I)`, `COS(I)`, `SQR(I)`, `LEN(A$)`, `TAB(3)`, `SPC(2)` (the ROM prints `LOG (I)`,
  because the keyword's trailing space is part of the token's text).
- **No space between the target variable and the `=`**: `G= 0` (not `G = 0`) for an assignment (`LET`, a `FOR` variable,
  `DEF FN`); a comparison (`IF G = 0`) keeps its spaces.

The wrap at column 33 (indent 5) stays the ROM's: the tests compare the output with it, so the tidied spacing needs its own
expected output (a test of the lister's own, no longer `same(...)` against the ROM).

### Line numbers: `GOTO`, `GOSUB`, `THEN n`, `ON..GOTO/GOSUB`, `ONERR GOTO`, `RUN n`

The token is followed by **address (2) + line number (2)**: the address to jump to, the number for the
errors (`?UNDEF'D STATEMENT IN`, `ONERR` with `ERRLIN`, `RESUME`). `ON x GOTO a,b,c`: the commas stay, each target
is 4 bytes. `THEN n` is compiled as `THEN GOTO` + the 4 bytes (an address's first byte could be any token). A line that does not exist keeps address $0000: `?UNDEF'D STATEMENT` is raised **when the statement
runs**, not when compiling (it is what the ROM does).

### DATA

Stays text, length-prefixed: `READ` parses the items at run time (unquoted strings, the `?SYNTAX ERROR IN n` on a bad
number are the ROM's behaviours). The DATA table lists the address of each `DATA` in program order: `READ`'s pointer is
(entry, offset); `RESTORE` (no argument in Applesoft) sets it back to the first entry.

## The runtime

- **Statement loop**: fetch a token, jump through a 107-entry table (page-aligned, two byte tables lo/hi). `:` and line ends
  fall out of the loop. `CURLIN` ($75/$76) is set at each line, as programs read it.
- **Expressions**: the ROM's algorithm (precedence by operator priority, floats in FAC/ARG, temporaries on a stack),
  fed by the markers above: a constant or variable is _loaded_, not parsed or searched.
- **Floating point**: the ROM's 5-byte format and **its algorithms** (the rounding byte, the truncations), ported
  from `native/applesoft.traps.ts`, which is already checked against the ROM. `PRINT 1/3`, `2^.5`, `STR$`, `VAL`
  give the same digits.
- **Control stack**: `FOR` and `GOSUB` frames on a separate software stack (not page 1, which the ROM overloads and
  DOS shares). Its depth is at least the ROM's, never less: a program that ran on the ROM runs here; the
  `?OUT OF MEMORY` of an infinite recursion comes later, not sooner.
- **Strings**: our own heap from HIMEM down; the garbage collector is ours (`FRE(0)` collects and returns the free
  bytes). No program can see the difference except by the speed.
- **Errors**: the ROM's messages and codes, `ONERR GOTO`, `RESUME`, `ERRNUM`/`ERRLIN`, `Ctrl-C` break (`BREAK IN n`),
  `CONT`.
- **`CALL`, `USR`, `&`**: `USR(x)` passes x in FAC ($9D, the ROM's layout) and takes the result from it. `&` jumps to
  $3F5 with the text pointer at the `&`'s argument: **(verify)** what machine code expects there (CHRGET at $B1,
  TXTPTR $B8, the ROM's FRMNUM, CHKCOM, GETADR entries): a shim table at those addresses.

## ASOFT2.SYSTEM (ProDOS only, no BASIC.SYSTEM)

Decision: for now Applesoft2 targets **ProDOS alone**. No BASIC.SYSTEM, no DOS 3.3: the section "DOS and BASIC.SYSTEM"
below is parked (it matters again if we ever sit under BASIC.SYSTEM). What we ship is one ProDOS system program,
`ASOFT2.SYSTEM` (file type `$FF`), assembled and linked with tsAsm from the package root (`asoft2.yaml`, its sources in
`system/`), which ProDOS starts like any `.SYSTEM` file: loaded at `$2000`, run with the MLI at `$BF00` ready.

What it holds and does:

- **The image**: the loader (this file's code, at `$2000`), then the payloads it installs: the runtime (the `RUNTIME`
  segment), the stub (the `STUB` segment), the command line and the lister, later the on-machine compiler and editor. One file, the
  payloads as segments linked in it (tsAsm segments, a linker script if the origins and the file layout differ).
- **Start**: checks the machine (an enhanced //e or //c with 128K), installs the stub and the payloads (below), sets the
  ProDOS pieces it relies on (the `$BF00` global page: `MACHID`, `BITMAP`, the interrupt and quit vectors), then asks
  for a program (a prompt, or a path from the system's argument) and runs it: `RUN` = the host or on-machine
  compiler into the fast form, then `JSR STUB`.
- **Files**: the statements that touch files (`LOAD`, `SAVE`, `RUN "file"`, `CHAIN`, `STORE`, `RECALL`, `OPEN`/`READ`/
  `WRITE`/`CLOSE`, `CATALOG`, `PREFIX`, `DELETE`...) are ours, through the MLI (`$BF00`: `OPEN`, `READ`, `WRITE`,
  `CLOSE`, `GET_FILE_INFO`, `SET_PREFIX`...), with the ProDOS buffers (1K each, on a page boundary) taken from a pool
  we own. `PRINT CHR$(4);"..."` is the BASIC.SYSTEM command channel: not supported at first (an error), or a small
  parser of the commands above later. A saved program is the standard tokenized form (`BAS`, `$FC`, load address
  `$0801`) so that it stays readable by the ROM's Applesoft, LIST included; the fast form is rebuilt at `RUN`.
- **Quit**: `QUIT` / the end of the session calls the MLI `QUIT`, so ProDOS goes back to its selector.

Open points, to settle before the first line (all marked **(verify)** until read in the ProDOS sources/manual):

1. **Where the runtime lives**. Step 11.6 put it in the main language card, bank 1 (`$D000-$F7FF`) with the monitor
   copied under it. ProDOS 8 itself keeps its kernel and MLI in the main card on a 64K+ machine (bank 1 at `$D000`
   region, the quit code in bank 2): the runtime there would evict the MLI, and with it every file statement. So,
   in order of preference: (a) the **aux language card** (`ALTZP`; the "rehost in aux memory" route): the runtime and its
   monitor copy there, the MLI untouched in the main card; (b) the main card only for a program that does no file
   access (not a product). (a) means the zero page and the stack are the aux ones while the runtime runs, so every
   MLI call and every monitor/CSW call that reaches ProDOS's hooks goes through the stub (ALTZP off, call, ALTZP on): the
   stub's job grows from "map the ROM" to "map main", and the thunks become `ALTZP`+ROM+card switches. To measure
   first: the cycles of that switch on `PRINT`, which is hot.
2. **Where the stub goes**: `STUB` (`core/romthunks.asm`) is `$BE00` for now; under ProDOS that is BASIC.SYSTEM's
   area, free here as we do not load it, but ProDOS's own buffers and `$BF00` must not be touched: pick it from the
   ProDOS memory map (`BITMAP` marks what is taken), allocated by the loader, not fixed.
3. **`$0300-$03FF` vectors**: ProDOS sets `$3D0` (warm start) and `$3F0-$3FF` (BRK, RESET, `&` at `$3F5`, the
   interrupt vector): the `&` shim must live with them.
4. **Interrupts**: ProDOS's interrupt dispatcher is in the main card; with the card (or `ALTZP`) switched, an IRQ
   during the runtime must find a handler: the loader installs a ProDOS interrupt handler (`ALLOC_INTERRUPT`) that
   is in main RAM and restores our state, or the runtime runs with interrupts masked outside the stub.
5. **The file's origin**: a `.SYSTEM` file runs at `$2000`, and the loader moves the payloads out (the runtime into the
   card, the stub up): the image is bigger than `$2000-$9600`? (it is ~11K + the loader: it fits below `$9600`).

**Step 1, done** (`system/asoft2.system.asm`, `asoft2.yaml`; tests `applesoft2System.test.ts`): ProDOS uses the whole
main card (both banks of `$D000`, `$E000-$FFFF`: kernel, drivers, interrupt handlers), so point 1 is settled as (a):

- The runtime and the monitor's copy go to the **aux language card** (bank 1). The stub moved to `STUB = $BD00` (one
  page of code, a page of variables after it at `$BE00`): the loader checks both pages free in the BITMAP, marks them,
  copies the stub. (Point 2: still a fixed address, now checked.)
- The stub switches `ALTZP` on entry (the aux zero page, stack and card), `SEI`, and back on exit (`PLP`). The monitor's
  zero page `$20-$39` (window, cursor, CSW, KSW) is copied in and out; the rest of the aux zero page is the runtime's
  and lasts between calls (CONT). Programs' `PEEK`/`POKE` of the zero page and the stack see the aux ones.
- The loader gives the aux zero page what no ProDOS start leaves there: the ROM's CHRGET (`$B1-$C8`), the seed
  (`$C9-$CD`), TXTTAB. A machine without the aux 64K or the enhanced ROM is refused.
- Not yet: running a program (prompt, `RUN`), the MLI through the stub (an MLI call with `ALTZP` on reaches the aux
  card: every file statement goes through a stub entry), interrupts (masked while the runtime runs), `$3F5` `&`.

From the workspace root, `pnpm --filter applesoft2 build` writes `packages/applesoft2/build/ASOFT2.SYSTEM`. Following
tsAsm's `examples/asoft2`, `asoft2.asm`
defines the segments (`LOADER`, `CLI`, `LISTER`, `STUB`, `RUNTIME`, each assembled at its run address, in a namespace) and
includes the parts; `asoft2.linker.asm` writes the file and each image's address in the loader's table (`t_*`);
the test puts it on a ProDOS disk (`send_file`, type
`$FF`, `NAME#ff2000`) and boots it in the emulator (the `vm6502` MCP tools), then runs the corpus through it. The
headless tests of the runtime keep their own loader (`installRuntime`) until the system program replaces it.

**Step 2, done** (`cli/cli.asm`; tests in `applesoft2System.test.ts`): the command line. The loader copies it
to `$A900` (the system file's `$2000` is hi-res page 1, which `HGR` wipes) and jumps to it. A `]` prompt (the monitor's
`GETLN`, the line upper-cased) with `RUN "path"`, `CATALOG`/`CAT [path]`, `PREFIX [path]`, `HELP`, `QUIT`, through the MLI,
ProDOS' 1K buffer at `$B800`; the command line, the lister, the buffers and the stub are packed one under the other up to `$BDFF`, programs get the memory below `$A900`.

- `RUN` loads a **fast-form file** (what `pnpm bas2tok --fast` writes: ProDOS type `$06`, aux type = the address the
  program was compiled for) at that address, checks the magic (`$A2 $01`), and calls the stub. A program lives in
  `$0801-$7FFF` (the banks are at `$8000`); a file that does not end before `$8000` is `PROGRAM TOO BIG`. Back at the
  prompt the text mode is restored.
- Also `LOAD "path"` (a fast-form file into memory), `RUN` alone (the loaded program), `LIST [range]` (the loaded program, listed
  back from the fast form by the runtime's own `LIST`: see `lister/lister.asm`) and `PR# slot`.
- `BLOAD "path"[,A addr]` reads a binary file (ProDOS type `$06`) at its aux type address, or at `addr` (`$hex` or decimal, `A=` too),
  anywhere in `$0300` up to the command line (`$A900`); `BRUN` does the same then `JSR`s to it.
- **Commands from a program**, the DOS way: `PRINT CHR$(4);"BLOAD X,A$6000"`. While a program runs, `CSW` points at the command line's
  `HOOK`: output goes through to the real one, except a CTRL-D and what follows up to the CR, which is a command. It runs in
  the main world (`CALLMAIN`: the stub's way out and in again: main zero page, stack and ROM, the monitor's zero page copied both
  ways), so the MLI works; the command's own output goes through the hook. Only `BLOAD`, `BRUN`, `RUN`, `CATALOG`/`CAT`, `PREFIX` and `PR#`
  (the hook keeps up with the new output) are taken; `LOAD`, `LIST`, `HELP`, `QUIT` say `NOT FROM A PROGRAM`.
  `RUN X` from a program is a chain: it loads `X` and flags `CHAIN`; the hook then drops the runtime's stack to `SP0` (an error's way out)
  and the command line's RUN loop starts `X` (variables are cleared, as a RUN does). The runtimes never nest. If `X` cannot be loaded the
  message is printed and the program goes on.
- Not yet: typing a program (lines, `LIST`, `NEW`) and `RUN` of it: both wait for the on-machine compiler. The file
  statements (`LOAD`, `SAVE`, `OPEN`...) through the stub: the runtime still has no MLI.

## DOS and BASIC.SYSTEM

The //e of this emulator has **no Disk II card** and boots from SmartPort only: the DOS that runs here is ProDOS
with BASIC.SYSTEM; a DOS 3.3 program reaches it by the rehost route (disk side), not by a DOS 3.3 in the
runtime's way. So BASIC.SYSTEM is the one to verify first; the DOS 3.3 hooks below matter only for a real
machine, later.

- **Output** goes through the CSW vector ($36/$37) and input through KSW ($38/$39) as always: `PR#`, `IN#` and the
  `CHR$(4)` DOS commands in a `PRINT` work because DOS hooks CSW. We never write to the screen directly from the
  language statements (`HTAB`, `VTAB`, `HOME`, `INVERSE` use the monitor's routines and zero-page state).
- **`LOAD`, `SAVE`, `RUN "file"`, `CHAIN`, `STORE`, `RECALL`, `-`file**: DOS does the file work and leaves the program
  at TXTTAB..PRGEND, then re-enters Applesoft. **(verify)** from the DOS 3.3 and BASIC.SYSTEM sources which ROM entry
  points they call and which flags they test ($D6 "running" flag, the warm start $3D0, `DOSWRM`): we provide those,
  and the runtime treats "DOS returned" as "the standard program may have changed": recompile before the next `RUN`.

## Tests

The ROM's Applesoft stays in the emulator **as the oracle only** (the machine can run either, by a switch).

- A corpus (`examples/*.bas`, classic benchmarks, a hand-written suite of quirks: the tokenizer's, the number
  printing, `ONERR`, string heaviness, `DEF FN`, nested `FOR`, `ON..GOTO`) runs on both; compared: the text
  screen, the errors (`ERRNUM`, `ERRLIN`), the DOS output, the values printed.
- The host compiler in TS gets its own unit tests (tokens in, bytes out); the runtime is tested by the corpus.
- Speed: the [vm6502 profiler](../../vm6502/docs/PROFILER.md) on the same programs, ROM vs Applesoft2.

## Benchmarks

ROM Applesoft (under BASIC.SYSTEM, `RUN NAME`) against the fast form (`RUN "NAME.FAST"` from `ASOFT2.SYSTEM`) on the same
listing, measured in the emulator (2026-12-11, runtime of stage 4 step 2). Programs in `samples/`.
Cycles are the emulator's counter between two points, `elapsed_cycles` of two `run_until`s; the time is at 1.02 MHz.

- **Method.** Boot the disk (`tokenize` with `pnpm bas2tok --fast`, `send_file` the `NAME#fc0801` and the `NAME.fast#06ADDR`).
  ROM: from the first `NEWSTT` (`$D7D2`, TXTPTR `$0800`) to the next `GETLN` (`$FD6A`). Fast: from the stub's entry (`$BD00`)
  to the instruction after the command line's `JSR STUB` (`$A1FD`, in `build/asoft2.lst`). Per section: `bench2.bas` has a
  `CALL 768` (an `RTS` poked there) between the sections and a breakpoint at `$0300` times each. The two programs must
  run on both: ROM Applesoft has no integer `FOR` variable (`FOR I% =` is `?SYNTAX ERROR`), so the samples use real ones.
- **`rttest.bas`** (the runtime's smoke test, 48 lines, mostly `PRINT`): ROM 1,205,168 cycles (1.18 s), fast 786,469
  (0.77 s), **1.53x**. The screen output (`COUT`, scrolling) is shared and most of it.
- **`bench.bas`** (computing, little printing): ROM 113.8M cycles (111 s), fast 98.7M (97 s), **1.15x**. Per section
  (`bench2.bas`):

| Section                                | ROM (cycles) | Fast (cycles) | Speedup |
| -------------------------------------- | -----------: | ------------: | ------: |
| sieve of 300 (an array, `FOR` loops)   |    5,279,517 |     3,710,013 |   1.42x |
| 1000 x `S = S + I*2/3 - SQR(I)`        |   58,833,704 |    57,509,314 |   1.02x |
| 3000 x `T = T + (I AND 7)*3 - 1`       |   28,878,733 |    18,336,563 |   1.57x |
| 40 x `A$ = A$ + "AB"`                  |      217,966 |       142,779 |   1.53x |
| 200 x `X = X + SIN(I)*COS(I) + LOG(I)` |   16,036,188 |    15,746,914 |   1.02x |
| `GOSUB` and 1000 x `G = G + 1`         |    4,566,563 |     3,225,509 |   1.42x |

**Integer against real** (`bench3.bas`, the fast form only: ROM Applesoft has no integer `FOR` variable). The `GOSUB` and
1000 x `G = G + 1` section three ways:

| Variant                    | Fast (cycles) | vs real |
| -------------------------- | ------------: | ------: |
| `FOR I` and `G` real       |     3,225,509 |   1.00x |
| `FOR I` real, `G%` integer |     2,256,966 |   1.43x |
| `FOR I%` and `G%` integer  |     1,663,692 |   1.94x |

An integer accumulator saves 30% and an integer loop variable another 26%: no float accumulator, no 5-byte packing and
no float add/compare for the `NEXT` test.

What it says: the fast form removes the interpreter's cost (statement dispatch, variable lookup, `FOR`/`NEXT`, `GOSUB`,
the string heap, `AND`), 1.4x to 1.6x. It cannot remove the floating-point cost, which is the ROM's own code in both
(`float/`: step 4 of the stages ported it instruction by instruction, so that the digits are the same). `SQR` and the
trigonometric section are 75% of each total, and the `SQR` loop alone is 58% of the fast total.

**Faster `SQR`** (not done). The ROM computes `SQR(x)` as `x ^ 0.5`, that is `EXP(0.5 * LOG(x))` (`FPWRT`): a `LOG` and an
`EXP`, two long polynomials, most of the ~57K cycles of an iteration of the loop above (the other operations of the
line are a few thousand). A dedicated square root:

- Start from the exponent halved (`x = m * 2^e`, the first guess `2^(e/2)`), then Newton-Raphson, `g = (g + x/g) / 2`.
  Each step is one division and one addition on the float accumulator; about 4 steps for the 32 bits of the mantissa.
  Estimate: 10-12K cycles, so a `SQR` 4-5x faster, and the loop about 3.5x (to be measured: the estimate is not a result).
- Or the integer square root of the 32-bit mantissa by shift-and-subtract (no float operation, exact to the last bit),
  then the rounding. Cheaper still, and correctly rounded.
- **The catch**: the corpus compares the digits with the ROM's (`applesoft2Float.test.ts`, zero page included), and the
  ROM's `SQR` is not correctly rounded (it carries the error of its `LOG`/`EXP`): a better `SQR` can differ in the last
  place, which the test would flag. Either `SQR` is exempt from the digit comparison (a tolerance of one unit in the
  last place, for it only), or the speed is given up. The user-visible difference: a program printing `SQR(2)` to nine
  digits, `1.41421356` in both, is the same; the ones that print `SQR(x)^2 = x` may change in the ninth digit. The
  same reasoning would apply to `LOG`, `EXP`, `SIN`, `COS` (the ROM's polynomials are the cost there, nothing simpler
  is exact), so only `SQR` has an easy win.
- `x ^ 0.5` written out in a program still goes through `FPWRT`; only the `SQR` token would be faster.

## Stages

1. This spec, amended.
2. The host compiler (`bas2tok --fast`) and its tests.
3. The runtime, in tsAsm (sources in the package root, split by topic), loaded into a language card of the emulator
   and running host-compiled programs, tested on
   the headless //e (`applesoft2Runtime.test.ts`). In steps, each tested before the next:
    1. _Done_: the statement loop, `END`, `GOTO`, `PRINT` of string literals.
    2. _Done_: the variable banks (INT, STR), `LET`, one-operand expressions (integer and string constants,
       variables), `PRINT` of integers and strings, the `?TYPE MISMATCH` and `?ILLEGAL QUANTITY` errors.
    3. _Done_: integer expressions: unary minus, `+ - * /`, `AND OR NOT`, comparisons, priorities and parentheses (an
       operator-priority evaluator on a software stack: `?FORMULA TOO COMPLEX`), `IF..THEN/GOTO`,
       `FOR`/`NEXT` on integer variables (`NEXT I,J`), `GOSUB`/`RETURN` and `FOR`/`NEXT` on one control stack (23 `FOR`
       frames of 11 bytes), `ON..GOTO/GOSUB`. Signed integers in `PRINT`.
    4. _Done_: the float library (`float/float.asm`), ported from `native/applesoft.traps.ts` (instruction by instruction, the
       ROM's zero page: FAC `$9D`, ARG `$A5`, FACEXT `$AC`): the moves (`MOVFM`, `MOVMF`, `MOVFA`, `MOVAF`, `CONUPK`,
       `ROUND`), `FADD`/`FSUB`/`FMULT`/`FDIV` (and their T entries), `MUL10`, `DIV10`, `FLOAT`, `GIVAYF` (16 bits),
       `QINT`, `INT`, `SGN`, `FCOMP`, `NEGOP`, then `FIN` (text to float, read through the ROM's CHRGET at `$B1`) and
       `FOUT` (float to text at `$0100`), both from the ROM's code. Checked against the ROM on the same inputs
       (`applesoft2Float.test.ts`: the zero page, A and the text compared after each routine, every pair of 33 values).
       Hooked to the statements in step 5. The runtime is now 5.4K (4.3K before step 5): the test programs sit at `$A000`.
    5. _Done_: reals in the language. The REAL bank, constants (`$ED`) and variables (`$EE`) in expressions, `LET` of a
       real (an integer variable takes the floor of a real, as the ROM's: `?ILLEGAL QUANTITY` beyond 16 bits), mixed
       integer/real arithmetic (two integers stay integers; a result that does not fit, a division with a remainder or
       a real on either side go to the floats, the ROM's `FADDT`..`FDIVT`), comparisons, `AND`/`OR`/`NOT` and `IF` on
       reals, `FOR`/`NEXT` on a real variable (a 17-byte frame; `FOR I%` stays accepted, the ROM says `?SYNTAX`),
       `PRINT` of any number (`FOUT`), `,` (the tab zones), `TAB(` and `SPC(`, and the functions `SGN`, `INT`, `ABS`
       (a function's argument is an `EVAL` nested in the expression stack: `BASE`). The expression stack's entries are
       8 bytes (31 deep). Tested against the ROM's Applesoft on the same programs (`runRom`, with a random
       expressions test); A constant above 32767 is a real.
    6. _Done_: `^` and the other numeric functions: `SQR`, `RND`, `LOG`, `EXP`, `COS`, `SIN`, `TAN`, `ATN`
       (`float/mathfn.asm`: the ROM's `FPWRT`, the polynomial evaluation and its constants, disassembled from the ROM,
       so the same digits; `applesoft2Float.test.ts` compares each with the ROM's, zero page included). A unary minus
       has `^`'s priority (`-2^2` is 4). RND's seed ($C9) is the ROM's, set at START when empty. A real constant in
       the fast form is already rounded, where the ROM's FIN leaves extra bits in FACEXT: the digits of a function of
       such a constant can differ in the last place when the result is a cancellation (`COS(1.5707963)`). The runtime
       is 6.3K.
    7. _Done_: strings and their heap: `+` and the comparisons, `LEN`, `LEFT$`..`MID$`, `STR$`, `VAL`, `CHR$`, `ASC`,
       `FRE`, `?STRING TOO LONG`. Blocks (owner, length, bytes, length) from HIMEM down; a variable owns its block, a
       temporary is adopted by `LET`, assigning an owned string copies, literals are shared. The collector is one pass
       from the top (live: a valid owner or a value in flight), sliding the blocks up; the owners' descriptors and the
       values in flight (V, ESTK) are fixed as it goes. Tested against the ROM, with loops that fill the heap. Known:
       `IF "A" THEN` is `?TYPE MISMATCH` (the ROM accepts it). The runtime is 7.8K; the heap's top (`HIMEM`) and `SBUF`
       (VAL's text, the collector's roots) are fixed addresses until step 11.
    8. _Done_: arrays and `DEF FN`, and `LIST` too. A cell per array (2 bytes, 0 until dimensioned) in a bank after the
       strings', the block at the end of the banks, below the heap: dimensions, then the elements, the first subscript
       varying fastest, zeroed. `DIM`, any element in an expression or as a `LET` target, the auto-dimension of 10,
       `?BAD SUBSCRIPT` (also a wrong count), `?REDIM'D ARRAY`, a negative subscript `?ILLEGAL QUANTITY`; `?OUT OF
       MEMORY` after one collection. A string element is a descriptor that owns its heap block. `DEF FN` stores the body's
       address and the parameter's slot in an FN slot; a call saves the parameter's value, evaluates the body in place,
       restores it (`?UNDEF'D FUNCTION`). `LIST [n][-|,][m]` printed the standard program at TXTTAB (it now lists the fast form: the lister, `lister/lister.asm`): the ROM's
       spacing (" WORD " for every keyword), the wrap at column 33 indented by 5, the program goes on. Tested against the
       ROM. Known: `DEF FN A$`/`A%` give `?SYNTAX ERROR`. The runtime is 9.8K (the tests put it at `$4000`).
    9. _Done_: `DATA`/`READ`/`RESTORE`, `INPUT`, `GET`. `READ` walks the header's DATA table (a statement's items are
       parsed at run time, as the ROM: numbers by `FIN`, quoted or plain strings, an empty item, `?OUT OF DATA`);
       `INPUT` and `GET` use the monitor's `GETLN`/`RDKEY` (the `?`/`??` prompts, `?REENTER`, `?EXTRA IGNORED`), their
       strings copied into the heap. Tested against the ROM (keys typed through the keyboard device). Known: `GET` of a
       letter into a number is `?SYNTAX ERROR`; The runtime is 10.6K.
    10. _Done_: the text and lo-res statements through the monitor (`HOME`, `TEXT`, `GR`, `NORMAL`, `INVERSE`, `FLASH`,
        `COLOR=`, `PLOT`, `HLIN`, `VLIN`, `HTAB`, `VTAB`), the hi-res ones through the ROM's graphics routines (`HGR`, `HGR2`,
        `HCOLOR=`, `HPLOT` and `HPLOT TO`, `DRAW`, `XDRAW`, `ROT=`, `SCALE=`), `POKE`/`CALL`/`WAIT`/`&`/`PR#`/`IN#`/`POP`,
        `PEEK`/`USR`/`PDL`/`POS`/`SCRN(`: the ROM's ranges and errors, tested against it (the hi-res by hashing the
        screen memory). The ROM's graphics state is its zero page (`$E0-$EA`, `$F9`): the runtime's own bytes there
        moved out (TYPE, V0-V2, PTR, DST, DCLS to `$CE-$D6`, INTB to `$6F`, SP0 to `$71`; see `core/defs.asm`), so a
        program's `POKE 232,0` (the shape table) is the ROM's. The runtime is 11.4K. Left: `SHLOAD` (tape),
        `SPEED=` (the delay is in the ROM's `PRINT`), `TRACE`/`NOTRACE`, `HIMEM:`/`LOMEM:`/`CLEAR` (the heap's top is
        fixed until step 11), `STOP`/`CONT`/`NEW`/`RUN`/`LOAD`/`SAVE`. The tests put the runtime on hi-res page 2: no
        `HGR2` there.
    11. The runtime made complete, in sub-steps, each tested before the next:
        1. _Done_: the error core. Errors say ` IN <line>` (a bad `READ` item, the `DATA`'s line) and set the ROM's
           codes (`ERRNUM` `$DE`, `ERRLIN` `$DA/$DB`, by the message's order: `CODES`). `ONERR GOTO` (`$D8` = `$80`;
           skips the rest of its line, as the ROM), `RESUME` (the failed statement again), `STOP` (`BREAK IN n`, not
           trapped by `ONERR`), `CONT` (the entry `CONTINUE`, once per `STOP`; `?CAN'T CONTINUE ERROR`). Tested against
           the ROM.
        2. `Ctrl-C`: polled in the statement loop (the keyboard strobe, `$C000`/`$C010`), `BREAK IN n`, trapped by
           `ONERR` with `ERRNUM` 255, `CONT` after it. A cheap test per statement: measure its cost.
        3. The ROM's errors not raised yet: `?NEXT WITHOUT FOR` in every case (a `NEXT` of another variable, inside a
           `GOSUB`), `?RETURN WITHOUT GOSUB`, `?OUT OF MEMORY` (control stack full, banks against the heap),
           `?SYNTAX ERROR` of a statement written wrong, `?UNDEF'D STATEMENT` for `RUN n`; the known differences of
           steps 7-9 (`IF "A" THEN`, `GET` into a number, `DEF FN A$`). One test per message, against the ROM.
        4. _Done_: `HIMEM:`, `LOMEM:`, `CLEAR` (each clears the variables, as the ROM's; the defaults come back at each `RUN`). Left:
           `SPEED=`, `TRACE`/`NOTRACE`, `NEW`, `RUN`, `LOAD`/`SAVE`
           hooks (the (verify) items stay for stage 4), `SHLOAD` (an error: no tape).
        5. The memory layout: the variable banks after the fast form (not at `$8000`), `HIMEM` and `SBUF` no longer
           fixed addresses (the header gives them), the tests' placements (`$4000`, hi-res page 2) no longer needed.
        6. _Done_: the runtime in the language card (bank 1, assembled at `$D000`, START first; the monitor copied under
           it at `$F800`) and the **ROM thunks**. The stub (`stub/stub.asm`, the STUB segment of `asoft2.asm`; main
           RAM at `$BE00`, visible whichever of the ROM and card is mapped): `LCENTER` (`JSR $BE00`, A/X = the fast program:
           `bit $C08B` twice, `JSR START`, `bit $C082`, RTS: the caller finds its ROM back), `ROMGET`/`ROMGETOD` (A = the
           ROM's byte at `(SA),y` / `(OD),y`), and one thunk per ROM routine: `bit $C082` / `JSR rom` / `jmp LCBACK` (the card
           back), 9 bytes, A, X, Y and the carry go through (a function number in X would have cost the register
           arguments the graphics need). Addresses in `core/romthunks.asm`, asserted by the stub. The ROM raises its own
           errors by jumping to its handler, which never returns to us: only what cannot raise one is called bare (the
           hi-res graphics `HGR HGR2 HPOSN HPLOT0 HGLIN DRAW XDRAW`, `FOUT`, `COS SIN TAN ATN RND`); `LOG` (> 0), `SQR`
           (>= 0), `EXP` (< 127 ln 2 = 88.0297, `LN127`) are checked first, `^` stays ours (its guards are LOG's and
           EXP's). The error messages (`ERRNUM` is now the code the ROM's table gives, `$D260 + code`) and the keywords
           `LIST` prints (`$D0D0`) are read from the ROM (`ROMGET`): no copy in the runtime. Saved: 1.6K (11,881 to 10,240
           bytes: **the card's 10K, to the byte**: any addition needs another saving first; `.assert` in `runtime.asm`).
           Known: `EXP` of an argument within an ulp of 88.0297 may differ from the ROM's. The tests install the card
           as it will be (`installRuntime`) and run the ROM's side with the ROM mapped.
        7. The corpus (`examples/*.bas`, the classic benchmarks, the quirks suite) run on both, screens and errors
           compared; the profiler's ROM against Applesoft2 numbers.
        8. The memory budget measured (the open question): the runtime's size, the room left for a program, the
           decision on 14K. First measure (step 11.1, 11,881 bytes) was over the 10K the card gives the runtime (`$D000` bank 1 + `$E000-$F7FF`;
           the monitor takes the rest): 11.6 brought it to 10,240, full. Bank 2 of `$D000` (4K, switched) is the room for
           what grows; the compiler goes to the aux card's language card (`ALTZP`).
4. `ASOFT2.SYSTEM` (ProDOS only, no BASIC.SYSTEM: the section above), the on-machine compiler, the file statements
   through the MLI. The DOS 3.3 and BASIC.SYSTEM (verify) items are parked.
5. The editor.

## Open questions

- Does the runtime and compiler fit 14K? (measure at stage 3)
- Where exactly DOS 3.3 and BASIC.SYSTEM hook into the ROM's Applesoft (the (verify) items), and whether our
  shims are enough or a small piece of the ROM's own code has to be kept.
- A variable above 255 per class: kept (the $F4 escape) or an error `?OUT OF MEMORY`? (Real programs rarely
  have 256 reals.)
- Aux RAM for the fast form and the variables, to leave the main RAM to the program: when.

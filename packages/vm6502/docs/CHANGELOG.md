# CHANGELOG

What's been done (from TODO.md and the `VirtualMachine` code review). Still open: `TODO.md`. The MCP server's: `MCP_CHANGELOG.md`.

### 2026-12-23

- **ADDED** Memory viewer: a scope chip in the toolbar says which memory the viewer shows at its address (`Main · ROM`,
  `Aux · LC 2`, `Slot ROM`...); its menu offers only the choices that matter there (a machine option declares them with
  `forAddress`, `lib/memory-scope.lib.ts`, `MemoryScopeChip.vue`). They are no longer in the viewer's settings.
- **CHANGED** The //e's memory views are linear banks: `bank` (Auto, the bank the CPU maps there now; Main = 0; Aux = 1, the RamWorks bank BR selects) for
  RAM and the language card alike, then `lcView` (ROM, LC 1, LC 2) whatever the bank. `bank` replaces `ramView` /
  `lcAux` (still understood by the bus).
- **CHANGED** The //e's `BR` (BANKSEL, $C073) counts the RamWorks card's banks from 0, like the card: 0 is the bank aux
  is at reset (linear bank 1). `$N:` addresses stay linear (`FIRST_AUX_BANK`).
- **ADDED** Disk editor: a Text viewer, one of the editor's own (`"text"`, `DiskTextView.vue`, `lib/disk/text.utils.ts`):
  the bytes as numbered lines (CR, LF or CR LF), in the disk's charset (Apple ASCII, high bit or not; PETSCII),
  nulls left out, tabs expanded, other controls a dim dot. A ProDOS TXT (and a DOS 3.3 T) file opens in it on the
  //e, a SEQ file on the PET.
- **CHANGED** Disk editor viewers: a machine's own live with it. The //e's BASIC listing and HGR picture moved to
  `src/machines/apple2/diskviewers/*.viewer.vue`, declared in its config (`disk.viewers`: `{ id, label, title, path,
  span?, fileOnly? }`) and loaded when first shown; the editor keeps its own, named by id (`"hex"`, `"disasm"`).
- **CHANGED** Which viewers a file opens with is the machine's call, no longer its disk format's: a format gives the
  file's type (`DiskFile.type`: code, load address, length) and the config's `disk.fileViewers` rules (`types`,
  `addresses`, `length`, then `viewers`, best first; the first that matches) pick them. The //e's in
  `machines/apple2/conf/disk.conf.ts` (ProDOS types, `PRODOS_FILE_TYPE`), the PET's in its config (CBM's, `cbmTypeCode`).
- **ADDED** Routine editor: zoom out / zoom in buttons in the title bar change the editor's font size (8-24 px),
  remembered.
- **ADDED** Routine namespaces: `routine gfx::clear`, run with `do gfx::clear` (or `&gfx::clear`), like the labels'
  `ns::name`. A routine without one is global. A bare `name` is the global one, else the first namespace of
  `SCOPEPATH` that has it. `list routines` shows the full names; the editor groups them under collapsible
  namespace headers.
- **FIXED** Routine editor highlighting: `then`, `while`, `break`, `return`, `xref`, `region`... are keywords; the
  list now comes from the console's command table.
- **ADDED** Floating windows: a minimize button, left of the close button, shrinks the window to its title bar at its
  narrowest (its own header buttons hidden); the button again, or a double-click on the bar, restores it. Remembered
  with the window's state; a window docked to the right / bottom edge stays docked. Minimized over another window,
  the bar moves to the nearest spot hiding none (the least, if none is free). Off with `minimizable: false`.
- **CHANGED** Scrollbars: thin and in the theme's grays everywhere, on a dark track (no more white ones, as in the
  disk editor).

### 2026-12-22

- **FIXED** //e keyboard: Tab reaches the machine ($09; the browser no longer moves the focus). An AZERTY's ù, £, µ,
  °, ¨ and its dead ^ and `keys give the French //e's codes (ISO 646-FR: ù |, £ #, ° [, ¨ ~, µ and` `), instead of nothing.
- **CHANGED** `examples/demo-french-keyboard.asm`: a control code lights Control, its letter and its own key
  (Return: Ctrl, M and RETURN), a shifted character both Shift keys with its own (Q: Shift and Q), and a key with two legends shows the typed one in yellow (+ or =). The Apple keys drawn with the MouseText apples.

### 2026-12-21

- **ADDED** Memory map: a click on a region sets the memory view to its address, Ctrl/Cmd + click the disassembly view; a double
  click also shows that view, opening its window if hidden.

### 2026-12-19

- **ADDED** Memory map markers: a region of size 0 is a marker, a single address drawn as a line across the map
  (e.g. Applesoft HIMEM / LOMEM). In the Add form, leave Size empty; the `ADD_REGION` hypercall with size 0 sets
  one, and calling it again with the same name moves the marker.

- **ADDED** Console commands for the Memory Map: `REGION <name> <address> [size]` (no size: a marker, set again it
  moves), `UNREGION <name>`, `REGIONS` (list). The address gives the bank (`$2000` bank 0, `$12000` bank 1); `--all` shows it in every bank.

### 2026-12-14

- **CHANGED** `examples/demo.bas` uses `DEFINT` for the demo menu's numeric variables, with explicit integer
  suffixes on arguments read by MENU.FX. The slot ROM address `B` stays real.

- **CHANGED** Video card examples and their compiled BASIC files now live in `examples/videocard/`, with the
  `videocard-` filename prefix removed.

- **CHANGED** The [Applesoft2 workspace package](../../applesoft2) builds the ProDOS system file and provides the host compiler.
  `pnpm bas2tok` remains available from `vm6502`.

### 2026-12-13

- **CHANGED** Applesoft2 `DEF` / `FN`: the magic numbers are constants, defined where they are used (in the procs, or the file's top); the build is byte-identical. New `applesoft2/CLAUDE.md` with the rule: no magic numbers.

- **ADDED** Applesoft2 `DEFINT A-C,X`: the names without a suffix whose first letter is in the ranges are integer variables from there on (as
  `A%`, arrays too), so a program can run on integers without a `%` everywhere. The compiler does it (`tools/applesoft-compiler.ts`), the
  statement stays in the fast form for `LIST`, the runtime skips it (`DEF` + `INT`). A `DEF FN` parameter stays real. `DEF FN`'s
  `INCTP` / `LDA (TP)` pairs became a `NEXTTP` call to make room (the runtime had 1 byte left).

- **FIXED** Applesoft2's output hook survives a `PR#n`: the card's first character sets CSW to `$Cn07`, which dropped the hook, so a program's
  `PRINT CHR$(4);"..."` was printed instead of run (DEMO's menu: `Error 0 running COLOURS.80`). The hook takes the new CSW as the output and comes back, as DOS does.

- **ADDED** Applesoft2 chaining: `PRINT CHR$(4);"RUN NEXT"` from a program loads `NEXT` and runs it in place of the program. The hook leaves the
  runtime as an error does (back to `SP0`) and the command line's RUN loop starts the next program: the runtimes do not nest, a chain can be
  as long as it likes. A RUN that fails (no file, not a program) says why and the program goes on. `LOAD` stays prompt-only. The command line
  moved down to `$A900` (was `$AA00`) for the room.
- **ADDED** `&` under Applesoft2: MENU.FX (`examples/demo-menu.asm`, the demo's `&` and `&M`) runs on the ROM's Applesoft and on Applesoft2 (it
  tells them apart by `$C016`, the aux zero page). Under Applesoft2 the ROM's routines (`GETBYT`, `FRMEVL`...) are not there: it reads
  its arguments itself (numbers, simple variables found in the fast form's declaration table, string literals; the arrays `F$`, `T$`, `L$`
  by their cells), and tells an error by a code left at `AMPERRF` (`$9D80`), which `S_AMP` raises. Moved to `$2400` (it is 1.5K now),
  its zero page off the runtime's (`$D7`, `$D9`, `$DC/$DD`); `demo.bas` follows (`POKE 9216`, vector `$2401`).
- **FIXED** Applesoft2 `PRINT CHR$(4);"PREFIX": INPUT P$` (DEMO's start): from a program, `PREFIX` shows nothing and leaves the prefix for the
  next `INPUT`, as BASIC.SYSTEM does (it was printed, and `INPUT` waited for the keyboard). The line is kept at the end of `PATHBUF`'s page
  (`PENDLEN`, `PENDBUF`), taken by the runtime's `READLINE`.
- **ADDED** Applesoft2 `HIMEM:`, `LOMEM:` and `CLEAR` (step 11.4): each clears the variables, arrays, strings and the `FOR`/`GOSUB`
  stack, as the ROM's. `HIMEM:` moves the string heap's top (at most `$9C00`, the runtime's scratch above it; `?OUT OF MEMORY` if it is
  not above the banks), `LOMEM:` the variable banks' base (an address inside the fast form puts them at its end; `?OUT OF MEMORY` if the
  heap is not above them). Both are back to their defaults at each `RUN` (`HIMEMV`, `BANKSV`: `$9D7C`/`$9D7E`). The fast form's header
  has its end address (offset 15, `HEADER_SIZE` 17: **recompile the `.fast` files**).
- **ADDED** Applesoft2 `PRINT CHR$(4);"command"` from a program: while it runs, `CSW` is the command line's hook, which takes a CTRL-D and
  the text up to the CR as a command and runs it in the main world (`CALLMAIN`), so `BLOAD`, `BRUN`, `CATALOG`, `PREFIX`, `PR#` work
  from BASIC; `RUN`/`LOAD`/`LIST`/`QUIT` are refused there.
- **ADDED** Applesoft2 command line `BLOAD "path"[,A addr]` and `BRUN "path"[,A addr]`: a binary file (type `$06`) at its own address or at `addr`
  (`$hex` or decimal), between `$0300` and the command line; `BRUN` then calls it. The command line moved down to `$AA00` (was `$AC00`) for the room.
- **CHANGED** Applesoft2 is one tsAsm project, as tsAsm's `examples/asoft2`: `asoft2.yaml`, `asoft2.asm` (the segments `RELOCATOR`,
  `CLI`, `LISTER`, `STUB`, `RUNTIME`, each in a namespace) and a linker script, `asoft2.linker.asm`, which writes
  `build/ASOFT2.SYSTEM` and the images' addresses in the relocator's table. No more `.incbin` of four separately built files
  (`cli.yaml`, `lister.yaml`, `stub.yaml`, `applesoft2.yaml` are gone: one `tsasm asoft2.yaml`). The runtime is no longer padded
  to the card's 10K; the relocator copies the pages it takes. The tests cut the images out of the system file.
- **CHANGED** Applesoft2's main RAM is packed down from the stub: the stub's variables are a `STUBDATA` segment (reserved,
  not in the file), then the command line's path page, ProDOS' buffer, the directory block, the lister (`$B300`) and the
  command line (`$AC00`, was `$A000`): programs get the memory up to `$ABFF`. Asserts fail the build if a piece outgrows its slot.

### 2026-12-11

- **CHANGED** Applesoft2 `LIST` lists the fast form (the runtime's statement and the command line's): there is no standard
  program to read in a session of fast-form files, so it was useless there. The fast form holds no text, so the listing is
  rebuilt: keywords from the ROM's table, variables from the header's declaration table, numbers from the constants; it loses
  a `REM`'s text, a name's characters past the second, how a number was typed (`2.5E3` lists as `2500`), and `THEN GOTO n`
  lists as `THEN n`. It breaks a line at column 33 a character at a time, as the ROM does (tested against it). The code is the
  lister (`applesoft2/lister/lister.asm`, `tsasm lister/lister.yaml`), in main RAM at `$AC00` (633 bytes): the runtime's card
  is full. ASOFT2.SYSTEM installs it beside the command line; the runtime's `LIST` parses its range and calls it.
- **ADDED** Applesoft2 command line: `LOAD "path"` (a fast-form file into memory), `RUN` alone (runs the loaded program;
  `RUN "path"` loads it first), `LIST [n[-|,][m]]` (the loaded program, through the runtime: its range goes in `DIRECT`, a
  byte of the stub's page) and `PR# slot` (0-7, the monitor's `OUTPORT`; `PR#3` needs no space).
- **ADDED** Applesoft2 benchmark `applesoft2/samples/bench3.bas` (fast form only): `GOSUB` and 1000 x `G = G + 1` with real, integer
  accumulator, and integer `FOR I%`: 3.23M, 2.26M and 1.66M cycles (1.43x and 1.94x faster than real).
- **ADDED** Applesoft2 benchmarks (`docs/apple2/APPLESOFT2.md`, "Benchmarks"; programs in `applesoft2/samples/`: `rttest.bas`,
  `bench.bas`, `bench2.bas`): the fast form against ROM Applesoft, 1.53x on the smoke test, 1.15x on a computing one (1.4-1.6x
  on loops, integers and strings, 1.02x on `SQR`/`SIN`/`LOG`, the ROM's own code in both). The faster `SQR` idea is written down.
- **FIXED** Applesoft2 command line: `RUN` said `PROGRAM TOO BIG` on real ProDOS, which reports a short read with no error
  (only a read at the end is `$4C`): it now compares the bytes read with the request; the test's MLI does the same. The
  screen is cleared (`HOME`) before the banner. `applesoft2/samples/rttest.bas` is a runtime test program (`pnpm bas2tok
  --fast`, then `RUN "RTTEST.FAST"`).
- **ADDED** Applesoft2 stage 4, step 2: the command line (`applesoft2/cli/cli.asm`, `tsasm cli/cli.yaml`). `ASOFT2.SYSTEM`
  moves it to `$A000` (`$2000` is hi-res page 1) and jumps to it: a `]` prompt with `RUN "path"` (a fast-form file: ProDOS
  type `$06`, aux type = its address in `$0801-$7FFF`; `pnpm bas2tok --fast` writes `NAME.fast#06ADDR`), `CATALOG`/`CAT`
  `[path]`, `PREFIX [path]`, `HELP`, `QUIT`, through the MLI. Typing a program and `RUN` of it wait for the on-machine
  compiler. The test serves the MLI calls from a table of files.
- **ADDED** Applesoft2 stage 4, step 1: `ASOFT2.SYSTEM` (`applesoft2/system/`, `tsasm asoft2.yaml`), a ProDOS system program that
  installs the runtime in the **aux** language card (ProDOS owns the main one) and the stub at `$BD00`, under the `$BF00`
  global page (BITMAP checked, then marked). The stub now switches `ALTZP` (aux zero page, stack, card) and masks IRQs, the
  monitor's zero page `$20-$39` copied in and out. Tests load the runtime in the aux card (`applesoft2System.test.ts`
  runs the real loader and a program through the installed stub). Not yet: running a program from the system, the MLI.
- **ADDED** Disk editor: an entry moves up or down in its directory (Up / Down buttons of the entry bar, Alt+Up / Alt+Down),
  ProDOS and DOS 3.3: ProDOS starts the first system file it finds in the volume directory.
- **ADDED** Applesoft2 runtime, step 11.6: the runtime runs from the language card (bank 1, `$D000`, the monitor copied under
  it), entered through a stub in main RAM (`applesoft2/stub/`) that maps the card in and the ROM back; the ROM's routines
  (hi-res graphics, `FOUT`, `COS SIN TAN ATN RND`, `LOG SQR EXP` after a guard) through 9-byte thunks, the error messages and
  the keywords from the ROM's tables. 11,881 to 10,240 bytes, the card's 10K. Tests load the card as it will be.
- **ADDED** Applesoft2 runtime, step 11 (a), the error core. Errors end with ` IN <line>`, set `ERRNUM` (`$DE`, the
  ROM's codes: `CODES` in `core/errors.asm`) and `ERRLIN` (`$DA/$DB`); a bad `READ` item reports the `DATA`'s line.
  `ONERR GOTO` (`$D8` = `$80`, skips the rest of its line like the ROM), `RESUME`, `STOP` (`BREAK IN n`, not trapped) and
  `CONT` (the entry `CONTINUE`: `JSR` it after a `STOP`; `?CAN'T CONTINUE ERROR` otherwise). Compared against the ROM's
  Applesoft; the tests' ` IN n` stripping is gone. Left in step 11: `Ctrl-C`, the variable banks after the fast form,
  the language card, the corpus, the memory budget.

- **ADDED** Applesoft2 runtime, step 10 . The text and lo-res
  statements through the monitor (`statements/screen/`): `HOME`, `TEXT`, `GR`, `NORMAL`, `INVERSE`,
  `FLASH`, `COLOR=`, `PLOT`, `HLIN`, `VLIN`, `HTAB` (the wrap by the window's width, a new line each time), `VTAB`, with the
  ROM's ranges and errors. The machine statements (`statements/system/`): `POKE`, `CALL`, `WAIT`
  (with and without the xor), `&` (the vector at `$03F5`, TXTPTR on the statement's rest), `PR#`, `IN#`, and `POP`
  (shares `FINDGO` with `RETURN`). The functions (`expressions/sysfn.asm`): `PEEK`, `USR`, `PDL`, `POS`, `SCRN(`.
  An address is the ROM's `GETADR` (a negative one wraps: `PEEK(-16384)`). Compared against the ROM's Applesoft
  in `applesoft2Runtime.test.ts`. The hi-res statements (`statements/hires/` (one file per statement, `statements.asm` the index)): `HGR`, `HGR2`, `HCOLOR=`,
  `ROT=`, `SCALE=`, `HPLOT` (and `HPLOT TO`), `DRAW`, `XDRAW`, calling the ROM's graphics routines; compared with the
  ROM by hashing the screen memory (`probe` in the test helpers). They need the ROM's zero page (`$E0-$EA`, `$F9`), so
  the runtime's variables moved: TYPE, V0-V2, PTR, DST, DCLS to `$CE-$D6`, INTB to `$6F`, SP0 to `$71`.

- **ADDED** Applesoft2 runtime, step 9: `DATA`/`READ`/`RESTORE`, `INPUT`, `GET`. `DATA` is skipped at run time; `READ`
  walks the header's DATA table (`statements/data.statement.asm`), items as the ROM's (numbers through `FIN`, quoted or
  plain strings, an empty item, a trailing `,`, `?OUT OF DATA`, `?SYNTAX ERROR` after a bad item). `INPUT` and `GET`
  (`statements/input.statement.asm`, `get.statement.asm`) read through the monitor's `GETLN`/`RDKEY`: prompt string, `?`
  and `??`, `?REENTER` (the statement starts again), `?EXTRA IGNORED`; their strings are copied into the heap. LET's
  halves are now `VARTARGET` and `STOREVAL`, shared by the four. The test helpers can type keys (`boot(true)`, `typeKeys`,
  `runRom(source, keys)`). Known: the ROM's `GET` of a letter into a number was not compared (the ROM's `?REENTER`
  does not run in the harness): ours is `?SYNTAX ERROR`.

### 2026-12-10

- **ADDED** Applesoft2 runtime, step 8: arrays, `DEF FN`, and `LIST`. Arrays (`core/arrays.asm`): `DIM` (several per
  statement), real/integer/string elements, any number of subscripts up to 16, the auto-dimension of 10, `?BAD SUBSCRIPT`,
  `?REDIM'D ARRAY`, `?OUT OF MEMORY`; a cell per array in a bank, the block (dimensions, then elements, zeroed) at the
  end of the banks, below the heap (the collector runs if they meet); a string element owns its heap block like a
  variable. `DEF FN`/`FN` (`statements/def.statement.asm`): the body stays in the program, the parameter is saved and
  restored around the call, `?UNDEF'D FUNCTION`. `LIST` (`statements/list.statement.asm`, names in `core/tokens.asm`)
  prints the standard program from TXTTAB as the ROM does (`LIST n`, `n,m`, `n-m`, `-m`, `n-`; the keywords' spaces, the
  wrap at column 33, the program goes on after it). Also: `PRINT ...;TAB(n)` or `SPC(n)` at the end of a statement keeps
  the cursor (the ROM's); the error messages are stored without `?` and ` ERROR` (room for the new ones); the runtime
  moves to $4000 in the tests (9.8K); `core/defs.asm` maps the zero page, its free bytes included. Known: `DEF FN A$(X)`
  and `A%(X)` are `?SYNTAX ERROR` (the ROM: `?TYPE MISMATCH` for `$`).
- **ADDED** Applesoft2 runtime, step 7: strings and their heap. `+` and the comparisons on strings, `LEN`, `ASC`, `CHR$`,
  `STR$`, `VAL` (the ROM's FIN), `LEFT$`, `RIGHT$`, `MID$`, `FRE`, `?STRING TOO LONG`, `LET` of a computed string.
  The heap (`core/heap.asm`) grows down from HIMEM: a block is owner, length, bytes, length; a variable owns its block
  (assigning another's copies, a temporary is adopted), literals stay in the program. The collector (`GC`, run when
  the heap is full and by `FRE`) slides the live blocks up in one pass from the top, fixing the owners' descriptors and
  the values in flight (V, the strings in ESTK). The ROM's quirks kept: `LEFT$(x,0)` is `?ILLEGAL QUANTITY`. Known:
  `IF "A" THEN` is `?TYPE MISMATCH` (the ROM accepts it). Tested against the ROM, GC included. The runtime is 7.8K.
- **ADDED** Applesoft2 runtime, step 6: `^`, `SQR`, `RND`, `LOG`, `EXP`, `COS`, `SIN`, `TAN`, `ATN` (`float/trans.asm`: the
  ROM's own code and constants, disassembled from it, the calls renamed to the float library's; the polynomial
  evaluation, FPWRT, the RND seed at $C9 set at START if empty). A unary minus binds as `^` does (`-2^2` is 4, as the
  ROM's). `applesoft2Float.test.ts` compares each routine with the ROM's on the same inputs (the test driver clears the
  carry: EXP's `ADC` reads the caller's), `applesoft2Runtime.test.ts` the screens. Known: a real constant is rounded in
  the fast form, the ROM's FIN leaves digits in FACEXT, so `COS(1.5707963)` written as a constant differs from the
  ROM's in the last digits (through a variable, identical). The runtime is 6.3K.
- **ADDED** Applesoft2 runtime, step 5: reals in the language. The REAL bank, real constants and variables, mixed
  integer/real arithmetic (an integer result that does not fit, or a division with a remainder, goes to the floats; the
  expression stack's entries are 8 bytes), real comparisons / `AND` / `OR` / `NOT` / `IF`, `FOR`/`NEXT` on a real
  (`STEP` .5, 17-byte frames), `PRINT` of any number through `FOUT`, `,` (tab zones), `TAB(`, `SPC(`, `SGN`, `INT`,
  `ABS` (a function's argument: an `EVAL` nested in the stack). An integer variable takes the floor of a real. Errors
  start a new line when the cursor is not at the start of one, as the ROM's. `^` and the other functions are step 6.
  `applesoft2Runtime.test.ts` compares the screens with the ROM's Applesoft running the same program (`runRom` in
  `applesoft2.helpers.ts`), random expressions included.
- **CHANGED** The Applesoft2 sources in folders: `core/`, `statements/` (`*.statement.asm`), `expressions/`, `float/`.
- **ADDED** Applesoft2 runtime, step 4: the float library `float.asm` (moves, `FADD/FSUB/FMULT/FDIV`, `MUL10`, `DIV10`,
  `FLOAT`, `GIVAYF`, `QINT`, `INT`, `SGN`, `FCOMP`, `FIN`, `FOUT`), the ROM's 5-byte floats and algorithms, same zero
  page. `applesoft2Float.test.ts` runs each routine and the ROM's on the same inputs and compares the zero page, A and
  the text; the shared setup moved to `applesoft2.helpers.ts`.
- **ADDED** Applesoft2 runtime, step 3: integer expressions (`+ - * /`, unary minus, `AND OR NOT`, comparisons, the ROM's
  priorities, parentheses; `ops.asm`, `expr.asm`), `IF..THEN/GOTO`, `FOR`/`NEXT` (integer variables, `STEP`,
  `NEXT I,J`), `GOSUB`/`RETURN`, `ON..GOTO/GOSUB` (`stmt-ctl.asm`, the control stack), signed `PRINT`, the errors
  `?OVERFLOW`, `?DIVISION BY ZERO`, `?FORMULA TOO COMPLEX`, `?OUT OF MEMORY`, `?NEXT WITHOUT FOR`, `?RETURN WITHOUT
  GOSUB`. An error now unwinds the stack to START's caller. The fast form compiles `THEN n` as `THEN GOTO n`.
- **ADDED** Applesoft2 runtime: the variable banks (INT 2 bytes, STR 3, cleared at start, at $8000 for now), `LET`
  with or without the keyword on integer and string variables (`?TYPE MISMATCH`, `?ILLEGAL QUANTITY` above 32767),
  one-operand expressions (integer and string constants, variables), `PRINT` of integers and strings. The source is
  split by topic (`runtime.asm` includes `defs`, `loop`, `stmt-*`, `vars`, `expr`, `numout`, `errors`, `dispatch`).
- **ADDED** Applesoft2 runtime, stage 3 begun (`src/machines/apple2/applesoft2/`, tsAsm: `tsasm applesoft2.yaml`
  there, output in `build/`): the statement loop over the fast form (token dispatch through two 107-entry tables built
  in the source, `:` and line ends, the next-line link), `END`, `GOTO` (address + number, `?UNDEF'D STATEMENT` when it
  runs), `PRINT` of string literals with `;`; every other token is `?SYNTAX ERROR` for now. Placed at $6000 for the
  tests, the language card later. Tested on the headless //e (`applesoft2Runtime.test.ts`, skipped without `tsasm`).
- **ADDED** `pnpm bas2tok <file.bas> --fast`: the Applesoft2 fast form (docs/apple2/APPLESOFT2.md) of the tokenized
  program, into `<name>.fast` (`tools/applesoft-compiler.ts`): constants in binary (floats through the ROM's FIN
  algorithm on the traps' MUL10/DIV10/ADDACC, `tools/applesoft-float.ts`), variables in slots, GOTO/GOSUB/THEN/ON
  targets as address + number, DATA length-prefixed with its table, REM dropped. Tested (`applesoftCompiler.test.ts`).
- **ADDED** `pnpm bas2tok <file.bas>` (`src/machines/apple2/tools/`): an Applesoft listing to the tokenized program the //e
  holds ($0801: links, tokens, `$00 $00`), as the ROM's tokenizer makes it (spaces dropped, `?`, `GO TO`, the AT/ATN/TO
  quirks, REM and DATA as typed), written as `NAME#fc0801` for a disk or `load_binary`. It prints the pointers to set
  (TXTTAB, VARTAB, ARYTAB, STREND, PRGEND). Tested by a round trip through `listApplesoft`.
- **ADDED** MCP `send_file`: a host file written onto the disk in the drive (or a library disk) through the disk
  format's writer (`OpenedDisk.target`): a path on the disk, type and aux from arguments or a CiderPress-style name
  (`NAME#fc0801`), `replace`. Another format's writer (DOS 3.3, PET) needs only its `target`. `lib/disk/diskFile.lib.ts`,
  tested on ProDOS images; checked in the emulator on a scratch disk (written, name taken, replaced, no such directory).

### 2026-12-09

- **ADDED** `examples/demo-paint.asm` (PAINT, in DEMO's menu): a paint program for the video card and the AppleMouse.
  A 320x176 canvas, a toolbar under it (16 colours in complementary pairs, 8 PAT8 patterns, 4 tools: DRAW, ERASE,
  BOX, PAT8). The pen is FILLs between the mouse's last position and its new one (an L of two, no gaps); BOX and
  PAT8 drag a rubber band made of COPY XOR from solid lines in the VRAM (rows 200-377), the old band XORed away and
  the new one on in one list, then the shape drawn for good at the release. The cursor a hardware sprite. Keys: 1-4,
  B (paper = pen), C (clear), Esc (the keys but Esc ignored in a drag: a band on screen would stay). The palette is
  read at the start (PAL_DATA) and put back at the quit. BSAVE it as PAINT (2774 bytes at $4000). Checked in the
  emulator: a stroke, the band, a brick-patterned rect, clear, quit, the palette back (entry 1 set to 1, 2, 3 before,
  the same after).
- **ADDED** DEMO's menu scrolls (`examples/demo-menu.asm`, MENU.FX's `&M`): the list is a window of 17 rows on the
  entries, not one row an entry. The selection leaving it moves it (sel the first or the last row shown) and its
  rows are drawn again; inside it, only rows old and sel as before. MouseText arrows ($4B up, $4A down: the alternate charset, which `&M`
  switches on and `demo.bas` off) in column 39 of its first and last rows tell of entries above and below; titles are 21 columns now. The cursor a steady MouseText open apple ($41), set by `&M` through the console's port
  (`PRINT CHR$(3)` can't: it sets bit 7). The window's first entry kept in MENU.FX (`TOP`),
  restarted at 1 by old 0. MENU.FX now $2800-$2B0C (781 bytes): **BSAVE it again** in the disk's EXAMPLES folder.
  Checked in the emulator with 25 entries (jump down, in the window, jump up, to the last).
- **ADDED** MCP `screenshot`: `region` (x, y, width, height of the picture, clamped) crops to a rectangle, `scale`
  (1-8) enlarges it by whole pixels: fewer tokens, or a zoom on a detail (`VirtualMachine.screenshot`). Tested in
  `mcpScreenshot.test.ts`, `screenshotRegion.test.ts`.
- **FIXED** BREAKOUT: the ball seemed to rebound on the paddle's bottom. The masks see the ball two frames late (it
  was drawn sunk in the paddle, then put back). Now the paddle is also tested in software as the ball moves down
  (`SOFTPAD`: x within -5..31 of the paddle's, y in its rows): the ball is set on top of it before it is drawn.
  The masks stay for the paddle's sides.
- **ADDED** MCP `mouse`: the machine's mouse (the //e's AppleMouse in a slot) for an agent: the pointer at a point of
  the picture (`x`, `y`, 0..1, onto the clamping window, as the hover mode), a button down / up / click. Tested in
  `mcpMouse.test.ts`, checked live with a READMOUSE loop.
- **FIXED** MCP `type_keys` / `hold_key`: `\x0a` typed Return instead of the //e's Down arrow (its line feed read as a
  new line). A `\xNN` is now an exact key code (`unescapeKeys`, `keyCodeOf` in `escapes.ts`). Tested in
  `keyboard.test.ts`, `mcpKeyboard.test.ts`.
- **ADDED** The demo's breakout in stereo (`examples/demo-breakout.asm`, BREAKOUT), DEMOS.md's 2nd idea: 8 rows of
  16 bricks in the bitmap, each row textured by PAT8; the ball and the paddle sprites, their hits the card's
  collision masks (the ball put back where they saw it: their 2 frames' lag); each sound panned to the ball's x, a
  brick's pitch by its row (a pentatonic scale), the walls a tick (PLAY's offset), the ball lost a falling tone (SET
  its rate and volume a frame), a chord across the stereo for a wall cleared. Its 2 samples built by the 6502. The
  arrows or the AppleMouse; 3 balls, the score, the high score. Fourth in DEMO's menu, FONT out of it (FONTS shows
  its font; the file stays on the disk).

- **ADDED** MCP `screenshot`'s `border: false`: the picture alone, at its mode's own resolution (//e 560x192, the
  video card's bitmap 320x200, its text 640x200), not the buffer's (a pixel there a 1x2 or 2x2 block). A picture
  says its resolution (`ApplePicture.resolution`), the video sends it with its place (`setViewRect`'s `picture`,
  again when only it changes), `vm.screenshot({ border })` shrinks the crop to it (`shrinkPixels`). Tested in
  `videoCard.test.ts`, `png.lib.test.ts`, `mcpScreenshot.test.ts`.

- **ADDED** The demo's sampled keyboard (`examples/demo-keys.asm`, KEYS.FX; its launcher `demo-keys.bas`, KEYS),
  DEMOS.md's 6th idea: the //e's keys play a sound at their notes' Amiga periods on 8 voices, a note held while its
  key is down (AKD), then fading; <- -> bend the pitch, the pan by the key's place. The sounds: the song's samples
  (MODPLAYER's LOAD, not played; their names from the MOD's header in the card's RAM), 3 built-in looped waves.
  The AppleMouse too (its firmware, the pointer a sprite): a click on a key plays it (louder lower down), a drag a
  glissando, a click on the sound's name the previous / next. On screen a key a palette entry, glowing with its
  voice's volume; a level bar and the note a voice. Third in DEMO's menu, FONT.PIXELON out of it (FONTS shows
  Pixelon; the file stays on the disk).

- **ADDED** The hover mouse. The toolbar's mouse button opens a menu, the mode: Off, Hover (kept), Capture (the
  pointer lock, until Esc; its icon green, cyan in hover, grey off). In hover, while the machine runs, the pointer
  over the screen is the machine's mouse, no capture needed: sent as an absolute position on the picture (the
  mouse's "absolute" input, digital 6), which the AppleMouse card maps onto its clamping window, so its cursor
  stays under the host's (hidden there). Buttons on the screen; leaving it releases them. Paused, the screen is the
  debugger's (Ctrl-click). The video sends the picture's place with its view (`setViewRect`'s `picture`),
  `VirtualMachine.clientToPicture`. Tested in `mouse.test.ts`.

- **ADDED** The screen's position: a 3x3 anchor grid in the layout popover (the toolbar's last button, now
  "Layout · Theme") puts the machine's screen in a corner, on an edge or centered when there is room around it.
  Fit mode by `object-position`, integer / native by the viewport; the screen picker and the mouse card follow it
  (`canvasPointToBuffer`, tested). Saved with the layout.

### 2026-12-08

- **ADDED** The demo's intro (`examples/demo-intro.asm`, INTRO.FX): the song's title (its first 20 bytes, read from
  the sound card's RAM) under the subtitle; a loading screen in 320x200x8, at once (before MODPLAYER's install): the
  bar alone, 64 cells lit by LOAD's progress, in the rainbows' cycled colours. No video card: no intro (back to the
  menu). INTRO.FX's entry points: $4000 the intro, $4003
  the loading screen, $4006 the hook; `demo-intro.bas` BLOADs it and passes the hook to LOAD.
- **CHANGED** The demo's menu (`examples/demo.bas`, DEMO) at the volume's root: back to it by `RUN /VOL/DEMO`
  (after a binary, INTRO); a BASIC example run with the prefix at the root (`RUN EXAMPLES/...`), `RUN DEMO` at its
  prompt. INTRO from any prefix (INTRO.FX and DEMO by full pathnames).
- **ADDED** MODPLAYER (`examples/soundcard/modplayer.asm`, the API's version 5): LOAD takes an optional progress hook (an
  address after the pathname), JSR'd after each 512 bytes, A the part loaded (0-255). Its code in the bridge (the
  main stub had 13 bytes left). Tested (`soundcardModPlayer.test.ts`).

- **FIXED** The disk editor's styles (the New disk button, the tree's rows, the panels): its `.disk-editor` class
  went through `FloatingWindow`'s `windowClass` prop, gone; on the editor's own root now. Icon and name on one line
  again.

- **CHANGED** The breakpoint list is compact: one 20px line a breakpoint (smaller badge, checkbox, buttons), the
  address as wide as it needs (a range no longer cut), the add-hook button cyan and on the right, by the delete one.

- **CHANGED** The debugger's five panels (Registers, Stack, Trace, Disassembly, Memory) are `FloatingWindow`s:
  `LayoutPanel` gone, one implementation for every floating window. The panels get the windows' square corners,
  focused title bar, folding (a double-click on the bar); the console's SHOW / HIDE know them (`panel_registers`,
  `panel_stack`, `panel_trace`, `panel_disassembly`, `panel_memory`). New `FloatingWindow` options for them:
    - `resizable: "height" | "width"`: that axis alone resized, the other fitting the content (Registers, Stack);
    - `keepMounted`: closed, only hidden (display: none), the content keeping its state;
    - `scaleWithViewport`: position and size following the screen's size, in proportion (saved with the screen's
      size, scaled to the next one's);
    - `defaultOpen`: open the first time; `backdropBlur` (on by default): off for a content with fixed elements;
    - `reset()` (and the registry's `reset(id)`): back to the defaults, the layout picker's reset uses it.
      A layout saved before (`vm6502-app-layout`'s panels) is moved to the windows' own saved state once.

- **CHANGED** `FloatingWindow` resizes from every edge and corner, as the debugger's panels (grab areas straddling
  its border; folded, the sides only), the moved edge sticking to the screen's. The `snappableResize` option (edges
  only while docked, the corner otherwise) gone; the bottom right grip a hint only.

- **FIXED** `FloatingWindow` (a review of it):
    - a double-click on a button in the title bar (the console's) no longer folds the window, nor does pressing
      it start a drag: the bar's own controls are left out of both.
    - a window can't lose its title bar any more: dragged or resized, its bar stays on screen; restored from
      another screen's session, it's brought back on this one (no bigger than it, the bar in it).
    - `open({ x: 0 })`: a 0 is no longer ignored (x, y, width, height).
    - a window restored open at startup sends `open`, as any opening does: the disk editor's own watch for it gone.
    - the registry reads a window's title when asked: a log's or a note's renamed window found by SHOW / HIDE.
    - storage unavailable (private mode, quota): the state just isn't saved, no exception mid-drag.
- **CHANGED** `FloatingWindow` drags and resizes as the debugger's panels do (`trackPointer`, pointer capture, their
  12px snap), the screen's size read in one place; a resize never past the screen's edges; the state saved only
  when it changed (not on every resize of the browser for every window); `windowClass` gone (a `class` falls
  through); the body's background a theme's `--window-bg` if it sets one; the title bar's dead classes gone.

- **ADDED** `FloatingWindow`'s `collapsible` option: the window folds to its title bar (a double-click on it, or its
  chevron), remembered with its position. Docked to the bottom, it stays docked: folded, its bar at the edge;
  unfolded, it grows upwards. The console is collapsible, and has a close button (Ctrl+Shift+D opens it again).
- **CHANGED** `FloatingWindow`: square corners (the console's own `rounded-none` gone), a 24px title bar.

- **CHANGED** the toolbar's opacity (Panels · Theme) applies to every window, the console, the disk editor, the
  routine editor, the log and card windows (`FloatingWindow`), not only the debugger's panels and menu. Only a
  window's or a panel's content fades: its title bar stays opaque.

- **CHANGED** native traps from the machine's config (`MachineConfig.nativeTraps`: name, the module's `path` and
  `export`, a `scope`), loaded by the worker (`loaders/nativeTraps.loader.ts`) like the devices: the bus no longer
  knows of them (`IBus.nativeTraps` gone). A set's `scope` ("rom") is checked through `IBus.getScope` at the trap's
  address: the language card over the ROM, the code runs. `applesoft.math.ts` is `native/applesoft.traps.ts`.
  `FASTMATH` is the //e's own command (`commands/applesoft.commands.ts`), there only on that machine; without a
  parameter it says whether it is on.

- **CHANGED** `FASTMATH`: the rest of Applesoft's float routines trapped: MUL10, DIV10, the moves (MOVFM, MOVMF and
  its MOV1F / MOV2F / MOVVF entries, MOVAF, MOVFA, CONUPK), FLOAT, QINT, INT, SGN, SIGN, FCOMP, ROUND_FAC,
  NORMALIZE_FAC, ZERO_FAC, FIN's ADDACC; 30 entry points (`APPLESOFT_MATH_ENTRIES`), each checked against the ROM
  (50,000 random states once, 3,000 in the suite). A call charged 6 cycles (its RTS), not 60: never more than the
  ROM's. The loop of `+ * / -`, SQR, SIN: 48.9M cycles, 5.0M (10.3M before); a modulo by INT, SGN, ABS: 31.0M, 11.2M.

- **ADDED** native traps (`cpu/nativeTraps.ts`): a ROM's routines run in JS. On a trapped address the CPU calls the
  trap before the instruction there; it does the routine's work and its RTS, or declines and the code runs. Given
  by the bus (`IBus.nativeTraps`), off until turned on; one array lookup an instruction while on, nothing off.
- **ADDED** `FASTMATH ON|OFF`: Applesoft's FADD, FSUB, FMULT, FDIV (and their T entries) in JS
  (`machines/apple2/native/applesoft.math.ts`), while the ROM is what $D000-$FFFF reads. A port of the ROM's code,
  its quirks kept: the zero page, A, X, Y, P, SP and the stack's bytes as the ROM leaves them, its errors
  (?OVERFLOW, ?DIVISION BY ZERO) through its ERROR. Checked against the ROM on random states
  (`tests/applesoft.math.test.ts`; 50,000 a routine once, 3,000 in the suite). 60 cycles a call. A loop of `+ * / -`,
  SQR and SIN: 48.9M cycles, 10.3M with it (`docs/PROFILER.md`, Fast math).

- **ADDED** the profiler (`docs/PROFILER.md`): where the cycles go. `PROFILE ON` / `OFF` / `CLEAR` / `PROFILE
  [count]` in the console, the MCP's `profile`. The worker adds each instruction's cycles to its address and to the
  BASIC line it runs for (`MachineConfig.profileLine`: Applesoft's CURLIN, $75), off by default
  (`cpu/profiler.ts`); the report (`lib/profile.lib.ts`) sums them by region (`MachineConfig.profileRegions`: the
  interpreter, the firmware, BASIC.SYSTEM, the program), by line, by routine (the nearest label at or before an
  address) and by address, the time at the real clock (`MachineConfig.clockMhz`, 1.023 on the //e).
- **ADDED** `CYCLES`, the cycles run since power-on: in the console's expressions (`PRINT CYCLES`), set paused
  (`CYCLES = 0`), in the shared registers (`REG_CYCLES_OFFSET`, a Float64 the CPU keeps as it does its registers)
  and in save states. The MCP's registers give it (`cycles`), `run_until` and `step` the cycles they ran
  (`elapsed_cycles`): a timing between two points in two calls.
- **ADDED** Applesoft's ROM labels (`scripts/labels.applesoft.ts`, namespace APPLESOFT): its statements and
  functions (`ST_PRINT`, `FN_MID`… from the ROM's own dispatch tables), operators, and the internal routines the
  time goes to (PTRGET, FRMEVL, the float routines, the string ones, CHRGET in the zero page), checked on the ROM.
- **CHANGED** `examples/videocard-colours-80.bas`, profiled (`docs/PROFILER.md`): 32.8M cycles from RUN to END
  (32 s at 1.023 MHz), 74% in Applesoft's interpreting, line 170 22.1M (a float modulo per cell), line 150 6.6M.
  The rows made once, slices of one string, the hex digits in an array: 13.8M. `videocard-colours-40.bas` the same.
- **ADDED** `examples/demo-menu.asm` (MENU.FX, $2800): demo.bas' & commands. `&`: strings drawn straight into
  the text page in the card's console colours (its pen set through the CHAR port), padded, several segments a
  call; `&M sel, old`: the menu's rows and description read from the program's arrays (F$, T$, L$, in Applesoft's
  array space), a move one statement. Without the colours, a background is inverse. `demo.bas` draws with them
  (LOMEM $2C00): a move of the selection 18,800 instructions at 1.02 MHz (0.055 s), from 134,000 with the colours
  printed (93,000 before them). Applesoft's interpreting was the cost, not the printing (`docs/apple2/DEMOS.md`,
  The menu's &).
- **CHANGED** `examples/demo.bas`' menu: its titles and descriptions in lower case, and in the video card's console
  colours (version 4 on, PR#n): the title and the keys on blue bars, the names in yellow, the titles in grey, the one
  chosen white on blue, the description on dark grey; the cursor a steady `>` on the chosen row (Ctrl-C), the //e's
  checkerboard back on leaving. Without the card, as before (INVERSE).
- **FIXED** the video card's console: the first character printed after a key took the colours of the cell under
  the cursor when it was the same character (a space, often), not the pen's. The firmware's read of that cell, for
  CURSOR_ON, was taken for a character copied (a scroll's); CURSOR_ON now forgets it (`TextWatcher.forget`).
- **ADDED** `examples/demo-cycling.asm` (CYCLING): a night scene animated by palette cycling alone, the 6502
  waiting for a key once it is drawn. A waterfall, a lake, a volcano's lava (and its glow on the lake), twinkling
  stars: the card's 4 CYCLE ranges. The third of `docs/apple2/DEMOS.md`'s ideas; second in `demo.bas`' menu (17
  examples, the separator above the description gone: no row left).
- **FIXED** the video card's examples (`videocard-*.asm`, 11 of them) started by `nG` from the console at the BASIC
  prompt: back into the wrong ROM (a BRK). FINDCARD's scan reads $C3xx, which gives the $C800 space to the //e's
  80 columns (INTC8ROM), and the G had stopped the //e in the video card's firmware ($C800-$CFFF, its line input).
  FINDCARD now touches $CFFF, then the card's $Cn00, as `demo-intro.asm`'s does. FONT, FONT.PIXELON and FONTS end 7
  bytes further ($456F, $4557, $4C78).
- **ADDED** `examples/demo-intro.asm` (INTRO.FX) and its launcher `examples/demo-intro.bas` (INTRO): a demoscene
  intro, both cards together. A logo, rainbow lines and the letters' gradient cycled by the palette (CYCLE), a sine
  scroller of 22 sprites (Return of the Boss' glyphs doubled to 16x16), a starfield of 32 sprites behind the bitmap,
  a MOD by MODPLAYER (SONGS/AXEL.F.MOD), a level bar a channel from STATUS (its HITS, its volumes), the background
  flashing every 4 rows. 60 frames a second at 1 MHz. The first of `docs/apple2/DEMOS.md`'s ideas; INTRO first in
  `demo.bas`' menu (16 examples, the list a row up).
- **ADDED** `examples/demo.bas`, a menu of the examples BSAVEd in a ProDOS disk's EXAMPLES folder (the asm ones,
  COLOURS.40 / .80, IMU.TIMER, the volume's PLAY.MOD): the arrows choose, a description of the one chosen below,
  Return runs it; a binary run, the menu runs again (its choice kept at $3CF), EXPAND's 320x200x8 left on a key.
- **FIXED** `videocard-colours-80.bas` under ProDOS showing 40 columns: `PR#3` then `PR#n` with nothing printed
  between, the 80-column firmware never started; a `PRINT` between them, as without a DOS.
- **CHANGED** the disk editor writing to the disk in the drive (a rename, a delete, a move, files copied or added):
  the machine sees the change at once, no longer once the disk is inserted again (the "Insert it again" banners
  gone). `useDiskEditor.writeLibraryDisk`: the machine paused, the change made on the drive's bytes (its writes not
  saved yet in: no longer lost, nor overwriting the change when the drive saved them), sent to the drive
  (`vm.setDisk`) and to the library; a drive that doesn't hand out its disk (the PET's) gets it inserted again. A
  program with a file open on that disk may still write over it, as with a floppy swapped.
- **FIXED** the mini-assembler taking a label defined twice, the second one's value silently winning: a global, a
  local in its scope, an EQU (case doesn't matter) now an error in pass 1, `Duplicate label: NAME` with its line.
  The same local under two globals is still two labels.

### 2026-12-07

- **ADDED** the video card's line input (version 8, `VIDEOCARD.md`, The line input): its firmware, a $C800-$CFFF
  ROM (`video.card.firmware.ts`, a 65C02 listing assembled for its slot), $Cn05 handing the 40-column input over
  to it (MSLOT set, $CFFF). Reading for the //e's GETLN (found on the stack, under DOS 3.3's or BASIC.SYSTEM's
  hooks too), it edits the line: insert mode (Open-Apple-E; INSERT at $CnFD, replace at power on), in which DELETE
  takes out the character left of the cursor and Ctrl-D the one under it (replace mode: DELETE a ←, Ctrl-D
  nothing), ← stopped at the line's start, Return inside the line keeping its end. The host's Backspace is now the //e's DELETE ($7F, $FF at $C000, as on a real //e: no
  longer ←), its Delete Ctrl-D. The cursor shows the mode: the checkerboard in its place (replace), the
  underscore over the character (insert, `INSERT_CURSOR_GLYPH`); the cell put back before the wait, the
  motherboard's output no longer flashing it. `assembleListing` (`mini-assembler/listing.ts`): a listing assembled
  without the VM.
- **FIXED** the Apple keys with a letter on a Mac: Option-E (a dead key, "Dead") and the key after it ("é") were
  lost, the keyboard taking ASCII `key`s only. A letter or a digit the host turned into another character is now
  read from its place (`code`: KeyE, Digit1), its case from Shift (`AppleKeyboard.pressKey`).
- **ADDED** the video card's console at power on, without PR#n (`VIDEOCARD.md`, The console at power on): the //e's
  init script sets two hooks with the card's slot in their command: `vc_setvid` (on SETVID, $FE93: A the slot, on at
  OUTPORT, a PR#n: the reset's, DOS 3.3's) and `vc_basic_sys` (on reads of BASIC.SYSTEM's PR#0 vector, $BE10: $Cn00
  while it holds $FDF0). Without the card, the hooks removed and the routines not defined (the block last in the init,
  a RETURN); one turned OFF stays off, its slot kept up to date. The init prints `Video card console ON, slot n` (or
  OFF). A cold boot of DOS 3.3 and of ProDOS / BASIC.SYSTEM, Ctrl-Reset, all on the card's console.
- **ADDED** the console's `SLOTS` (each slot, its card's id and name, or the machine's own) and the expression
  functions `SLOT("id")` (a card's slot, 0: none), `CARD(n)` (a slot's card id, "": empty), `HOOK(type, address)`
  (0: no hook there, 1: on, 2: off). `slotContents` (`slots.lib.ts`), shared with the MCP's `get_slots`;
  `VirtualMachine.slots`.
- **ADDED** the disk editor moves files and directories: rows of the directory shown dragged (the ticked ones if
  the row dragged is ticked) and dropped on a directory of the tree (the volume's too: a closed one opens when held
  over it) or of the list (`useDiskMoveDrop.ts`, its own drag type: a file from the computer is still an import).
  Only a directory that can take them lights up: not theirs, not one of them or inside one. `DiskEditing.move`,
  `moveEntries`: those that can be, saved once, the others saying why in the bottom bar ("Not moved"); the editor
  follows them (view, trail, open directories). ProDOS only (`moveEntry`: the entry moved, no data block; a
  directory's header points to its new parent; a full directory grows a block; a locked entry, the name taken
  there, the full volume directory: an error, nothing written).
- **ADDED** the disk editor deletes files and directories: the ones ticked (directories get a tick; Copy to… takes
  the files ticked), Delete N… by Copy to… and Add files… (or Del / Backspace), confirmed in the bottom bar
  (`DiskEditing.remove`, `deleteEntries`: those that can be, saved once as an edit is, the others saying why in
  that bar; the editor back on its directory). ProDOS: a file (`deleteFile`), a directory and all it holds
  (`deleteDirectory`, once nothing in it is found locked: else nothing of it deleted); DOS 3.3 as DELETE does
  (`deleteDos33File`: its sectors freed in the VTOC, $FF in the entry, its T/S list track in the name's last byte:
  the row stays, deleted). `editEntry` and `deleteEntries` share `writeDisk`.
- **CHANGED** the disk editor's directory: a click picks a row, a double click (or Enter) opens it, Up / Down move,
  Esc drops it. The row picked has a bar (`DiskEntryBar.vue`): on a disk the format edits
  (`OpenedDisk.edit`, `DiskEditing`) its name, type, aux type, lock, written at once (`editEntry`, a locked entry
  unlocked before its rename, locked after). ProDOS: all four (`setEntryInfo`, a directory keeps DIR); DOS 3.3:
  name, type, lock (`dos33.write.ts`: 30 characters, a letter first, no comma). Renaming moved from `DiskTarget`
  to `DiskEditing`; the rows' pencils gone (a directory's header keeps its own).
- **FIXED** the MOD player's test (`soundcardModPlayer.test.ts`), still on the $7800 player: the library installed
  as BRUN does (its installer at $2000), LOAD / START / STOP through the API ($9800), the tempo's latch read in the
  aux memory, ALLOC_INTERRUPT at the install, reads of 512 bytes.
- **ADDED** the disk editor's viewers by file type: the machine lists them all (`disk.viewers`), a file's format
  says those its type fits (`DiskFile.viewers`, best first; `lib/disk/formats/apple2/fileViewers.ts` by ProDOS
  type, DOS 3.3 and Pascal mapped to it): a BAS file its listing, a BIN an 8K page at $2000 / $4000 HGR first, a
  text file the hex dump alone (always there). A file opens in the one it fits best; a pick holds while the files
  prefer the same one (`diskViewers.utils.ts`). Raw blocks stepped through from a file: its viewers.
- **ADDED** the disk editor's Applesoft listing (`DiskApplesoftView.vue`, `applesoft.utils.ts`): keywords, strings,
  REM / DATA coloured, a GOTO / GOSUB / THEN line number a link to its line, control characters as their pictures
  (␄). A DOS 3.3 A file as loaded at $0801 (its length taken out), a ProDOS BAS at its aux type.

- **CHANGED** the disk editor's file view: a file's blocks / sectors in runs (`linkRuns`, `diskLayout.utils.ts`):
  "37–841" one chip, opening its first; holes one after the other one chip. A group of more than 12 runs folded
  (its count and runs said), unfolded in a box of its own that scrolls: every block reachable (they stopped at 512,
  "+N more"), the viewer keeping its room. Index blocks still a line of their own.
- **ADDED** the disk editor's raw view, opened from a file's chip: the file's name (back to it), its block / sector
  in the group (Data block 15 / 819), typed or stepped through in the file's order (holes skipped), a data one's
  file offset.
- **ADDED** TRACKER's browser (`examples/soundcard/tracker.asm`, `docs/apple2/TRACKER.md`): a fullscreen list of a
  directory's entries on the video card (their names, types, sizes in K; the directories gold), the current
  volume's at first. The arrows choose, return lists a directory or LOADs and STARTs a song, ← the parent directory,
  ESC back. Opened by XCALL with no song loaded, and by L from the pattern's view (another song). The menu
  (`examples/soundcard/play.mod.bas`) runs the tracker first; its typed names only without a video card.
- **ADDED** the MOD player's CATALOG (`examples/soundcard/modplayer.asm`, command $0B, the API's version 4): a directory
  listed in the aux memory (its full pathname, then 20 bytes an entry: name, type, EOF), a block at a time through
  the main memory's MDIR. LOAD refuses a file that isn't a 4-channel MOD (M.K., M!K!, 4CHN, FLT4 at 1080): $F8.
  FULL moved to $95BC; an empty pathname is the current directory.
- **ADDED** the disk editor renames a file or a directory of a ProDOS disk (the root: the volume): a pencil by its
  name in the directory's table, the directory's title, the file's view; Enter renames (the ProDOS name it gets
  shown as it's typed), Esc doesn't. Written on the library's bytes and saved, the editor staying where it was under
  the new name; a disk in the drive offers to be inserted again. `renameEntry` / `renameVolume`
  (`prodos.write.ts`: a subdirectory's header renamed too, a locked entry or a name taken refused, GS/OS case bits
  cleared), `DiskTarget.rename` / `renameName`, `useDiskEditor().renameEntry`, `DiskRenameField.vue`. Tests:
  `diskWrite.test.ts`, `useDiskEditor.test.ts`.
- **CHANGED** TRACKER (`examples/soundcard/tracker.asm`): a sample's name that's a path (AXEL.F.MOD's
  `HD:Audio/instr/synbras`, an Amiga's `st-01:kick`) shows only what's after its last `/`, `:` or `\` (`:STRIP`,
  as the header is read).
- **CHANGED** TRACKER: the pattern moves a row at a time, no longer scrolling smoothly through a row's ticks (a row
  is played or it isn't): the row playing sits in the bar for all its ticks, its notes' attack to decay.
- **ADDED** the MOD player's STEP (`examples/soundcard/modplayer.asm`, command $0A, the API's version 3): paused, the next
  row played (its ticks), then paused again (the voices stopped, the row left the one played, STATUS's flags bit 5
  while it plays); RESUME from the next row. TRACKER's return key.
- **FIXED** the //e's $C3 page and $C800-$CFFF (`AppleBus`): SLOTC3ROM was read the wrong way round, $C3xx giving
  the internal ROM with it on (and setting INTC8ROM then), the slot's with it off. The reset (`$F8B7`) turns it
  on to look for an 80-column card's signature at $C305/$C307: it found the internal page (and the copy of it the
  machine loaded as slot 3's ROM, `romSlot3`, no longer loaded), took it for a card and left SLOTC3ROM on, the
  two mistakes cancelling. Now: no card in slot 3, SLOTC3ROM off, the internal $C3 page sets INTC8ROM (a write
  too), a slot's $Cn page selects its card's $C800-$CFFF ROM (`readExpansion`, writes `writeExpansion`), $CFFF
  reads the selected ROM's byte then releases it. `readPhysical` / `readAsCpu` (the disassembler's view) as
  the CPU's: $C800 not $C7FF, the selected card's expansion ROM. Tests: `expansionRom.test.ts`, `boot.test.ts`
  (PR#3 by the firmware, from $C800).

### 2026-12-04

- **ADDED** TRACKER (`examples/soundcard/tracker.asm`, `docs/apple2/TRACKER.md`): the MOD player's viewer on the
  video card's 320x200x8, in the aux memory ($4000, BRUN once, run by the library's XCALL). The pattern scrolling
  smoothly (a ring of 32 rows in the VRAM, a song's row drawn once as it comes in, one COPY a frame, TICK's
  fraction), the row playing through a bar; each channel's sample (number, name), its shape (64x16, from the
  card's RAM), its level; the title, position, pattern, speed, BPM. Pixelon in the card's font 7. Keys: ESC, space
  (PAUSE / RESUME), 1-4 (MUTE), the arrows (SETPOS). The menu (`examples/soundcard/play.mod.bas`) BRUNs it and runs
  it once a song plays; without a video card, a key stops the song as before. Tried on AXEL.F.MOD.
- **CHANGED** the MOD player (`examples/soundcard/modplayer.asm`, SOUNDCARD.md's step 7, Its API) is a library in the
  aux memory: a BIN at $2000 BRUN once (its installer: a 128K //e, the card, ProDOS's /RAM disconnected, its
  interrupt handler given to ProDOS once), a 2.5K stub in the main memory ($9000-$99FF: LOAD's MLI part, its
  buffers), its code in the aux ($0800-$1EFF), a bridge at $9800 in both banks. One entry point, the MLI's way
  (`JSR $9800`, the command, its parameters), from the main memory or the aux; BASIC's call block at $9806. New:
  STATUS (40 bytes: the position, row, tick, speed, BPM, pattern, ROWSEQ; each channel's sample, volume, period,
  effect, HITS), PAUSE, RESUME, SETPOS, MUTE, XCALL (aux code run: the tracker's way in). The handler saves the
  card's ADDR (a client reads the song's RAM, the song playing), claims T1 only when it's on. BASIC gets HIMEM
  35840 ($8C00), 6.5K more. The menu (`examples/soundcard/play.mod.bas`) calls it through the call block. Tried on
  AXEL.F.MOD: LOAD, START, STATUS, PAUSE, RESUME, SETPOS, MUTE, XCALL, the errors.
- **ADDED** the mini-assembler's `.PHASE address` / `.DEPHASE`: the code after it labelled for the address it runs
  at, written where it is (an image copied elsewhere, the aux memory). Its errors say their line, the listing's
  (ASM its line 1, comments and blank lines counted), and its text: `Line 1234: Branch target out of range
  (offset 136): BCS :MLCL`.
- **FIXED** the expression parser: a label defined later inside parentheses (`<(:END-:START)`) was an `Expected
  ')'` in the assembler's pass 1.
- **ADDED** the tracker's design (`docs/apple2/TRACKER.md`): a MOD's viewer on the video card's 320x200x8, in the
  aux memory, following the player through STATUS.
- **ADDED** the sound card's panel (`soundcard.panel.vue`, SOUNDCARD.md's step 6, Its panel), from its `info()`
  (`sound.card.info.ts`): its state (sample RAM used, samples, voices, mixer, IRQ, the last list); its voices (the
  sample, rate, volume, pan, where they are in it, the loop), mute and solo (`Voices.muted`, the debugger's, not
  in a save state) and stop all; its samples' waveforms (outlines), the voices playing them; the sample RAM by
  blocks of 256 bytes, each sample's in a colour, ADDR. A voice keeps its sample's number (`Voice.sampleIndex`).
- **FIXED** the disk editor didn't see the drive's writes: a BSAVE, a SAVE on the disk it shows, its catalog stayed
  as it was. The drive's writes saved to the library (`useDiskDrive().saveWrites`), the editor reads that disk again
  (`refreshDisk`), staying where it is.
- **CHANGED** the MOD player's menu (`examples/soundcard/play.mod.bas`) BLOADs MODPLAYER again, always: the
  SmartPort disk takes writes now, the player BSAVEd on it (tried on a ProDOS hard disk: BSAVE MODPLAYER, then
  PLAYMOD SAVEd, both there after a cold boot). Gone, its check for a player in memory, not saved.
- **ADDED** the //e's console commands `BSAVE name start:end` and `BLOAD name [address]`
  (`machines/apple2/commands/disk.commands.ts`): BASIC.SYSTEM's, without it, on the ProDOS disk in the drive as it
  is now (the machine paused meanwhile). BSAVE writes a BIN file (aux type: the start address), replacing a BIN
  file of that name; BLOAD loads at the aux type of a BIN file, any file at the address given, and says what didn't
  take (ROM, I/O). A name, or a pathname in quotes (`"/VOL/DIR/NAME"`, `"DIR/NAME"`). No disk, not a ProDOS one:
  an error. The worker's `getMedia` / `setMedia` (`vm.getDisk` / `vm.setDisk`): the drive's live disk, and new
  bytes for it, saved as the drive's writes are. ProDOS lib: `findPath`, `deleteFile`
- **ADDED** writes on the SmartPort card: WRITE (ProDOS block interface and SmartPort) writes the block, STATUS no
  longer says write-protected (BSAVE, SAVE… on a ProDOS disk). The block goes where it is in the file (a DOS-order
  .dsk reordered, a .2mg after its header); once the drive is idle (250 ms) or on an eject / insert, the card sends
  the file to the app (`mediaChanged`, with the key the disk was inserted with), which saves it to the library. A
  URL disk keeps its writes until ejected. A snapshot shares the disk: the next write copies it first, a state
  restored brings back the disk as it was. DOS 3.3's RWTS writes are still refused (write protected)
- **ADDED** a MOD player for the sound card, on the 6502 (`examples/soundcard/modplayer.asm`, SOUNDCARD.md's step 4,
  The MOD player): the Amiga's split, the in-card player (MOD, MODCTRL, SYNC / POS / ROW) dropped from the spec.
  MODPLAYER, a library under BASIC.SYSTEM at $7800 (BSAVEd; HIMEM: 29696, BASIC.SYSTEM's 1K buffer at $7400 under
  it): LOAD makes the pathname full (BASIC.SYSTEM leaves ProDOS's prefix empty: the last device's volume), reads
  the file through the MLI (OPEN,
  GET_EOF, READ 1.5K at a time, CLOSE), UPLOADs it to the card's RAM; START gives ProDOS its interrupt handler
  (ALLOC_INTERRUPT), the Mockingboard VIA's T1 ticking the song; STOP; ERR says why one failed. Its menu,
  `examples/soundcard/play.mod.bas`. ProTracker 4-channel MODs, read back through ADDR/DATA, one command list a
  tick; its effects (all but 7, E3 E4 E5 E7 EF), finetunes, the song looping. INTCXROM (on from the console's G,
  and in the ROM's IRQ entry) turned off for the VIA, then put back. 11.7% of the 6502 at 1 MHz on a busy song.
  Tested by assembling it with the console's ASM and running it on a //e, a fake MLI serving the file
  (`soundcardModPlayer.test.ts`). The card's version 3: PLAY's offset (3 bytes: 9xx)
- **ADDED** the sound card's voices (version 2, SOUNDCARD.md's step 3, `sound.card.voices.ts`): 32 of them, 256
  samples. SAMPLE ($02: address, length, loop start and length in frames; 8-bit signed or unsigned, 16-bit; a
  ping-pong loop), PLAY ($03: the rate in Hz or an Amiga period, volume 0-64, pan), SET ($04: rate / period,
  volume, pan of a playing voice), STOP ($05). Linear interpolation at the output's rate, the pan a balance. A
  sample without a loop ends: ENDED gives its voice (lowest first), the IRQ's bit 0, cleared once all are read.
  `AudioSource.advance`: with the sound off the speaker still ticks a source that has one, the voices moving on
  unheard (a program waiting for ENDED doesn't hang). RESET keeps the samples' definitions; the save state has the
  voices
- **ADDED** stereo sound (SOUNDCARD.md's step 2): `AudioSource.render` takes a left and a right channel, the
  speaker sends both (`{ type: "audio", left, right }`, their buffers transferred, not copied), `AudioSink.queue`
  plays them as a 2-channel buffer. The //e's speaker in the middle; the Mockingboard's first AY on the left, its
  second on the right, as the card's two outputs, a DC blocker each (also the sound card's Mockingboard)
- **ADDED** the sound card (`soundcard`, docs/apple2/SOUNDCARD.md, its step 1, version 1): a Mockingboard (its VIAs
  and AYs at $Cn00 / $Cn80, `MockingboardCard` inside) and its own registers at $C080 + slot * $10, which a
  Mockingboard doesn't decode: `"SC"` at $E-$F, the version at $D; 1M of sample RAM through ADDR (20 bits) / DATA;
  command lists (CMD / GO / STATUS, as the video card's), UPLOAD the //e's memory to the sample RAM by DMA; its
  IRQ register (enable, clear), ORed with the VIAs'. ENDED, SYNC, POS, ROW read their idle values until the voices
  and the MOD player. In the save state, the sample RAM with it
- **ADDED** the disk editor's import: files from the computer to a ProDOS directory (its "Add files…" button, or
  files dropped on it; the app's own drop then left alone). `DiskImportPanel`: each file's name on the disk (a
  ProDOS name, the extension dropped when it doesn't fit: `space_debris.mod`, `SPACE.DEBRIS`), its type by the
  extension (`.txt` TXT, `.sys` / `.system` SYS $2000, else BIN $0000: a MOD, data), its aux type, all editable;
  a TXT's line ends made CR. Written to the disk's bytes as the library has them, saved (as the copy panel).
  `DiskTarget.fileName / fileTypes / typeFor / importData`
- **ADDED** the video card's cursor shape (version 7): CURSOR ($0D: the glyph, flags OVERLAY / STEADY / HIDDEN, the
  frames on then off) and the console's Ctrl-C (a hex digit, the flags; a character, the glyph): `PRINT
  CHR$(3)"1_"`, a blinking underscore under the character. CURSOR_ON's value the character under the cursor (RDKEY's
  A, not its flashing form): the blink's off phase shows lowercase. Moved, the cursor shown at once. Errors:
  CURSOR.FLAGS, CURSOR.FRAMES. The firmware's control codes checked on the ROM ($CBB4): Ctrl-B, Ctrl-C free; Ctrl-F
  the 80-column firmware's cursor off, which the console takes
- **ADDED** the video card's console input (version 6, VIDEOCARD.md's The cursor): PR#n points KSW at $Cn05 too, as
  PR#3 does (BASIC.SYSTEM picks it up); IN#n (KSW at $Cn00) the same, no longer KEYIN. In 40 columns the cursor
  drawn by the card, the checkerboard over the cell blinking at the frame's pace: the //e's KEYIN blinks by counting
  loops, a blur at 4 MHz. RNDL / RNDH still counted; in 80 columns the //e's KEYIN. The ROM's CURSOR_ON ($CnFB,
  the card reading BASL + CH) and CURSOR_OFF ($CnFC); `ConsoleState.cursor`, in the save state. KSW taken from a
  ROM routine only (KEYIN, $C305, $Cn05), never from a hook in RAM: under DOS 3.3 a lowercase `pr#1` (Applesoft's
  PR#, DOS not wrapping the call) would overwrite DOS's input hook, `CATALOG` a `?SYNTAX ERROR` after. DOS 3.3 and
  BASIC.SYSTEM checked: both pick up $Cn07 and $Cn05
- **ADDED** the //e's power on: the text page ($400-$7FF, main and aux) holds runs of $00 and $FF (vertical
  stripes, 1, 2 or 4 bytes wide, picked at random), a few bits flipped, as the DRAMs come up, not the
  inverse @ of a zeroed memory (`AppleBus`'s constructor)
- **REMOVED** the video card panel's RAM / ROM switch (the text in the ROM's font, a view over the card's): a
  double-click on Fonts' ROM shows it for real. `VideoCard.romFontShown`, `VideoCardInfo.romFontShown` and the
  `romFont` action gone
- **ADDED** the video card's panel: its RAM fonts defined (their bytes not all 0), a button each after the ROM's,
  the shown one outlined. A click picks the font of the Glyphs tab (the lower part's VRAM / Glyphs tabs): its 320
  glyphs, 40 a row, a glyph's number and code on hover. A double-click shows that font, at once. Every font defined
  outlined in the VRAM view, dashed when not shown
    - `VideoCardInfo.fonts`; `video.card.font.ts`: `definedFonts`, `fontAt`; the card's `font` action
- **ADDED** `examples/videocard-fonts.asm`: the //e's text in four fonts, a key switching between them (FONT):
  the ROM's, and in RAM fonts 0-2 Return of the Boss, Pixelon and the emulator's debug bar's (arcade.font.ts,
  its lowercase drawn as capitals, its missing codes a solid block). Their glyphs as hex, a line a glyph
- **ADDED** the video card's TEXT command ($0C, version 5): a string from the //e's memory in one of the card's
  fonts (the ROM's, $FF, or a RAM one, 0-7): x, y, its address, its length (0: up to a 0 byte), the font, the
  advance (a cell's width: 8, 7 the //e's spacing, 6...), fg, bg, flags (RAW screen codes, ALT the alt charset's
  mouse text, TRANSPARENT). A cycle a character read; clipped, the characters past the right edge not read.
  Errors: FLAGS, FONT, ADVANCE. The card's tests: `TEXT`
- **CHANGED** the video card's fonts numbered (VIDEOCARD.md's step 9, The VRAM's layout): 8 RAM fonts at fixed
  places, 8 rows each from the VRAM's end down (font 0 at row 811, font 7 at 755). FONT takes flags (LOAD_ROM) and
  a font number (0-7, $FF the ROM's), 3 bytes, not an address (its RAM flag gone; FONT.ADDRESS now FONT.FONT).
  The console's default colour plane moved below the fonts, row 731 ($391C0, was 787)
    - `video.card.font.ts`: `FONT_COUNT`, `FONT_ROM`, `FONT_ROWS`, `FONTS_ROW`, `fontAddress(n)`
- **CHANGED** the examples printing in 320x200x8 (`videocard-expand`, `-collisions`, `-scroll-log`, `-invaders`):
  their texts a TEXT a string in the ROM's font; their glyph tables and line-building routines gone. The FONT ones
  (`videocard-font`, `-font-pixelon`, `-scroll-log-text`): font numbers
- **ADDED** the video card's panel: its version (as at $CnF2), the RAM font's number
- **ADDED** the video card's panel: its palette, the 256 entries as a 16x16 grid (refreshed with the panel: the
  palette port's writes and CYCLE shown), an entry's index and RGB on hover
- **ADDED** `examples/videocard-platformer.asm`: horizontal scrolling, a side-scrolling platformer's proof of
  concept. A level of 160 tile columns (8 screens), the camera following the hero both ways. The VRAM's rows are
  the screen's 320: a ring, world column x at VRAM x mod 320, DISPLAY's column the camera's mod 320; a 16x200
  black sprite masks the screen's left 16 columns (the NES's way), the columns under it redrawn (a TILE a run of
  tiles down a column) with the world's 320 further on (going right) or their own (going left). Blobs as SCROLLS
  sprites, stomped; ? blocks bumped, redrawn in the ring
- **CHANGED** the video card's panel: `Colour planes`, `none` or the foreground's and the background's addresses
  (the plane's and 80 further, an 80x24 block each, a row every 320 bytes), not `//e's` / `plane at`
- **FIXED** the video card's panel in the //e's modes: the Display frame drawn over the VRAM, though DISPLAY
  scrolls the //e's text there (the frame moving over a bitmap left by an earlier program, as if the VRAM showed
  the text). Now no frame; `text scroll: line N, column X`; the VRAM's first 200 rows dimmed, "Bitmap, not shown"
- **ADDED** `examples/videocard-scroll-log.asm`: DISPLAY scrolling a log up as its lines arrive (a terminal's
  window): each new line drawn in the VRAM's ring just below the screen, the display start eased down to it; 9-row
  lines, so none straddles the ring's seam (819 = 9 * 91). Space a burst, Esc back to the //e's modes
- **ADDED** `examples/videocard-scroll-log-text.asm`: the same log in the //e's text (40 or 80 columns, as the //e
  is), scrolled a dot at a time by DISPLAY. The row cut in two by the scroll (shown at the top and at the bottom)
  gets soft characters: a glyph a column in a RAM font, its lines turned from the old line's to the new one's, by
  a COPY a column. Two fonts, the hidden one written, then DISPLAY and FONT taken together at the VBL
- **FIXED** the mini-assembler (`ASM`, a dropped `.asm`):
    - a forward reference to a zero page symbol: sized absolute in pass 1, zero page in pass 2, the labels after
      it off by one. Now absolute in both (`.B` still forces zero page, in both)
    - a local label defined later under a global one: an error in pass 2 (the global label cleared the locals).
      The locals are now kept under the global label they follow
    - `LDA #$1234`: assembled `LDA #$34`, now an error (the range check never fired)
    - `.ORG` on an unknown symbol or beyond $FFFF: now an error (bytes written at NaN before)
    - `.DB`/`.DW` errors without their stray leading `"`
    - `LDA $1234, X`: assembled `LDA $1234` (the space hid the index, `X` read as the CPU's X), now `,X`; spaces
      around an operand's `,` `(` `)` dropped
    - an operand of more than one value (`LDA #1,2`): an error, not its first value
    - A, X, Y, SP, PC, P, FLAGS and the VR command's registers: names like the others in an operand, not the
      machine's registers (`readsRegisters` on `ExpressionParser`)
- **CHANGED** the mini-assembler takes `parseExpressions` alone (an operand: its first value); `asm.cmd.ts`'s
  helpers as module functions, one expression parser per assembly. `ASM`'s unused `SHOW` param dropped

### 2026-12-03

- **ADDED** the video card's sprites: SCROLLS (flags' bit 5), a position in VRAM rather than on the screen: the
  sprite scrolls with the bitmap (the display start), wrapping at its seams, its collisions where it shows. A
  level's still things set once, no work for the 6502 as it scrolls
    - `placeSprites` in `video.card.sprites.ts`: the visible sprites where they show this frame, for the picture
      and the collisions

- **CHANGED** the video card: 64 hardware sprites (32 before). The collision masks 16 bytes (COLL_INDEX 0-15):
  sprites 0-31's where they were (0-3 with a sprite, 4-7 with the bitmap), 32-63's at 8-11, 12-15. A save state
  from 32 sprites restores, the others hidden. `docs/apple2/VIDEOCARD.md`: how many sprites a 1 MHz 6502 can move
  (about 32 at each frame), sending only the part of the table that moves
    - `SPRITE_COUNT`, `COLL_BYTES`, `collisionBit` in `video.card.sprites.ts`; `findCollisions` returns the masks'
      bytes

- **ADDED** `docs/TOOLS.md`: the scripts, the reusable libraries, the console and the MCP server, linked from
  `CLAUDE.md` (where to look before writing a one-off script)
- **CHANGED** `docs/VIDEOCARD.md` moved to `docs/apple2/VIDEOCARD.md` (the //e's own); its references follow

- **ADDED** `pnpm img2vc`: a picture to the video card's bytes (docs/apple2/VIDEOCARD.md, Pictures). The sprites of a sheet
  found on its background (or rects given), resampled by majority (pixel art) or mean (photos, dithered), one palette
  cut by variance; a listing (ASCII art or hex `.DB`, the palette table, UPLOADs) or raw bytes, a PNG preview
    - `scripts/img2vc.mjs`, `src/lib/image-convert.lib.ts`; `decodePng` in `png.lib.ts` (every colour type and
      depth, tRNS; no dependency)

- **ADDED** `examples/videocard-invaders.asm`: a space invaders proof of concept, 29 hardware sprites (24 aliens
  marching and stepping down, faster as they fall; the ship, its shot, 3 bombs). The hits from the card's sprite
  with sprite mask; the explosion's 3 frames; the HUD EXPANDed from the card's font; the speaker's sounds. Its 16x16
  images reduced from a free pixel-art sheet (ASCII art, a letter a palette entry)
- **FIXED** the mini-assembler collapsed the spaces inside a string (`.STR "A   B"` gave `A B`): only the line's
  whitespace outside strings is collapsed now
    - `collapseSpaces` in `mini-assembler.ts`
- **CHANGED** `CLAUDE.md`: what the //e's video card is (the emulator's own), where its spec and examples are

- **REMOVED** the docked layouts (Auto, Video full height, Code full width) and their split handles: the debugger
  is always floating panels over the video. The layout button keeps the panels' opacity, their reset and the themes
    - `useAppLayout.ts` (no mode, splits, `autoLayout`), `AppLayout.vue` (a slot per panel, no teleports:
      `layoutTargets.ts` gone), `LayoutPanel.vue` (no `floating` prop), `LayoutPicker.vue`; `TogglableDisplay.vue`
      and `DebuggerPanelTitle.vue` gone, their docked frames dropped from `RegistersView`, `StackView`, `TraceView`
- **ADDED** the debugger menu folds to its title bar (a double-click on it, again to unfold; remembered), the bar
  staying where it is; folded, it still shows the tracing dot. It follows the panels' opacity
    - `DebuggerMenu.vue`, `MenuPosition.collapsed` in `useAppLayout.ts` (the panels' reset unfolds it)

- **FIXED** the video options' Canvas Size: Custom resized nothing (the video buffer is allocated once, at the
  machine's size). Width / Height now start at, and can't go below, the machine's own canvas size (its video conf,
  widened for its video cards); a bigger one is applied at the next machine reboot, a warning under them, while the
  size asked differs from the one it runs with, saying so
    - `VirtualMachine` (`options.canvas`, `withCanvasSize`), `savedCanvasSize` in `debug-overrides.lib.ts`; the
      `"note"` option type, its `message` and `level` (`DebugOptionList.vue`); `apple.video.ts` no longer resizes its renderers
- **CHANGED** the debug options are saved per machine (`debug-options-<machine>-<category>`); not saved for it yet,
  those saved before (shared) are read
    - `useDebugOptions.ts`, `savedDebugOverrides` / `debugOverridesKey` in `debug-overrides.lib.ts`
- **FIXED** the border sliders stopped at the 640x480 canvas' border (40 / 48): their range and default follow the
  canvas size; a saved number out of its option's range is brought back in it (a smaller canvas)
    - `VirtualMachine.withCanvasSize`, `clampToRange` in `useDebugOptions.ts`

- **ADDED** `CLAUDE.md`: the mini-assembler's syntax (labels, directives, numbers, the `<` `>` `^` byte operators)
- **CHANGED** the `.asm` examples: `#<LABEL` / `#>LABEL`, not `&$FF` / `/256`; the same bytes
- **FIXED** the mini-assembler took a comment after an instruction as its operand (`LDA :X ; zero page`); a `;` in a
  string still a character
    - `mini-assembler.ts` (`stripComment`); tests: `asm.cmd.test.ts`
- **CHANGED** ASM's report: each range written with its byte count (`Assembled $0300-$0300 (1 byte), $2000-$2001 (2 bytes)`),
  not a count of segments
    - `asm.cmd.ts`
- **ADDED** the video card's DISPLAY scrolls the //e's text, the card drawing it, 40 and 80 columns: its lines from
  the display start's row, wrapping at the text's height (rows * 8: 192; the background above and below not moving),
  its columns from the column's, wrapping at 320 (two of the 640's pixels). The memory behind a point follows it
    - `video.card.picture.ts` (`textScroll`, `drawText640`, `textToAddress`); `TEXT_LINES` in `video.card.text.ts`;
      `examples/videocard-scroll-text.asm`: the text page scrolled by the arrows, polling the VBL (no IRQ)

### 2026-12-02

- **ADDED** `examples/videocard-colours-40.bas`, `examples/videocard-colours-80.bas`: the video card's console in
  Applesoft, the //e's text in colours through PR#n and the colour codes (Ctrl-F, Ctrl-B and a hex digit): the 16 pens
  with their names, a pen a character, a background a cell, inverse (and flash in 40 columns), then a key scrolls the
  screen, the colours moving with the text; in 80 columns (PR#3, then PR#n), the 256 foreground / background pairs
- **ADDED** a machine's own kinds of files: `MachineConfig.files` (`FileHandlerConfig`: its extensions, a label, an
  action). The //e's and the PET's `.bas`, a BASIC listing typed on the keyboard as if pasted at the prompt, after
  `NEW`, then `RUN` (the enhanced //e's Applesoft takes its keywords in lower case too). A file dropped anywhere on the
  app goes to the machine's handler for its extension first, then the app's: an `.asm` listing runs in the console, a
  disk image goes in the drive (not only when dropped on the drive); another is refused with a toast naming the
  extensions taken. The MCP's `open_file({ path })` opens one the same way
    - `lib/file-handlers.lib.ts` (`routeFile`, `acceptedExtensions`, `typedFileText`); `useFileOpen.ts` (`openFile`,
      shared by the drop and the MCP); `useFileDrop.ts` (was `useAsmFileDrop.ts`); tests: `file-handlers.test.ts`,
      `mcpOpenFile.test.ts`
- **FIXED** the mouse stayed (its capture button, `MouseControl`) with no mouse card in a slot: it was in the //e's
  `MachineConfig.inputs`. A card type has its own `inputs` now (`SlotCardType.inputs`, the AppleMouse's in
  `slots.conf.ts`), there while it is in a slot
    - `VirtualMachine.inputs`: the machine's, then its cards' (one set per card type); `App.vue` (`hasMouse`,
      `hasGamepad`), `MouseControl.vue`, `GamepadControl.vue` and `joystickControls` read them
- **FIXED** the memory viewer's jump history: Back / Forward and the history list moved its index, not the view. A
  history per pane now (a split pane starts its own, a closed one's is dropped): the pane follows it, and a jump
  records where the pane was, so Back returns there. The jumps from outside (the disassembly's address / operand, the
  memory map, `set memview`, the screen picker) go in the pane they land on
    - `MemoryViewer.vue`: `historyName` (`memViewerHistoryName(id)`, `useMemView.ts`), `trackLocation`, `jumpTo`;
      `disposeAddressHistory` (`useAddressHistory.ts`)
- **ADDED** `examples/videocard-font-pixelon.asm`: `videocard-font.asm`'s program in "Pixelon" (StudioAKTYPE, 2024,
  freeware, non-commercial), a 5x7 pixel font read dot for dot, laid out as the ROM's: g j p q y a row of their bowl
  less, the brackets a middle row less, the half-dot glyphs (`` ' , ; " % / \ ` ``) redrawn. $4000-$4554
- **FIXED** the MCP's `type_keys` couldn't type Esc for an agent that passes its text as is: it decodes the console
  `KEY`'s escapes now (`\e`, `\n`, `\t`, `\xNN`, `\\`), `hold_key` too. Details: `MCP_CHANGELOG.md`
    - `src/lib/escapes.ts`: `readEscape`, `unescapeText`; the console's strings use it; tests: `mcpKeyboard.test.ts`
- **ADDED** the mini-assembler's binary numbers: `%01111100` and `0b01111100`. `%` is binary where a number is
  expected (an expression's start, after an operator, `,` or `(`), the modulo after a value (`7%%11`, `(9)%2`)
    - `tokenizer.ts`; tests: `asm.cmd.test.ts`
- **ADDED** the expressions' unary `<`, `>` and `^`: the low byte (bits 0-7), the high byte (8-15) and the bank byte
  (16-23), where a value starts, as in tsAsm and ca65; they bind first, `>LABEL+1` is `(>LABEL)+1`. A comparison or
  XOR after a value, as before. `LDA #<TABLE`, `.DB <$3F5C0, >$3F5C0, ^$3F5C0`; the console's expressions too
    - `expressionParser.ts`'s `nud`
- **CHANGED** `examples/videocard-font.asm`: its glyphs in binary (`.DB %…`, a row each), no more pictures packed at
  run time: no packing loop, no buffer at $6000; `<` / `>` / `^` for the addresses' bytes. $4000-$456C (1389 bytes,
  was $4000-$5A9E and $6000-$62FF)
- **ADDED** the video card's RAM font: FONT ($0A), the //e's text (40 and 80 columns, the card drawing them) in a
  font of the program's, in the VRAM, from the next VBL; the ROM's kept, back with flags 0 or RESET. 320 glyphs of 8
  bytes, numbered as the //e's hardware sees the codes: 0-255 the primary charset's, its $40-$7F flashing by their dots
  inverted; 256-319 the alt charset's $40-$7F. LOAD_ROM writes the ROM's glyphs there first, a font to edit; read at
  each frame, a glyph changed shows at once. Errors: unknown flags, a font past the VRAM's end. Its debug test, FONT:
  the TEXT40 test in a bold font. Its panel: the font's bytes (violet), its address
    - `video.card.font.ts`: `FONT_SIZE`, `FONT_FROM_ROM`; `video.card.text.ts`: `drawTextPage`'s `ramFont`
    - `VideoCard`: `setFont`, `fontAddress`, `ramFont`; the font in the save states (an older one: the ROM's)
- **CHANGED** the video card's VRAM: 256K (819 rows of 320), its address 18 bits (ADDR_HI's bits 0-1). Its version at
  $CnF2: 2. A save state with 128K of it: the rest 0
- **ADDED** the panels' actions: `useCardPanel`'s `action(name, value)`, through `IBus.panelAction` (the worker's
  `panelAction`), to the card's or the device's `action()`; the screen redrawn at once when paused. The video card's
  panel: a RAM / ROM switch beside a RAM font's address, the text in the ROM's font, the card's font kept
  (`romFontShown`, off at RESET, not saved)
- **ADDED** `examples/videocard-font.asm`: FONT in 6502, the //e's text in "Return of the Boss" (GameDevDan,
  FontStruct, free for non-commercial use), its 11-dot capitals reduced to 8x8. Its 96 glyphs are pictures (`.STR`,
  '#' a dot) the 6502 packs into bytes; FONT with LOAD_ROM at $3F5C0 (the mouse text kept), then ADDR / DATA write
  the primary charset's 256 codes (inverse, flashing and normal, from the same glyphs) and the alt's inverse
  lowercase. It prints a sample; a key switches between the ROM's font and it, Esc returns with it kept. At $4000

### 2026-12-01

- **ADDED** the bus clock: the cards and the devices count the //e's own 1.02 MHz (`BUS_MHZ`), not the CPU's cycles,
  as with a ZipChip or a TransWarp. At 20 MHz, or at Max, the video card's VBL still comes 60 times a second (an
  animation waiting for it keeps its pace), the Mockingboard's VIA timers (the music's tempo) and the //e's timer
  device theirs. At Max, the run loop measures the CPU's speed (over 1 ms, then windows doubling up to 100 ms; the
  last one taken back at the next switch to Max). The speaker, the paddles and the keyboard keep the CPU's cycles
    - `apple.bus.ts`: `registerTickHandler(…, bus)`, the cycles scaled by `busRatio` (a fraction carried per
      handler), their `nextEvent` converted back; `setClockSpeed`, `setMeasuredClock` (`bus.interface.ts`)
    - `cpu.65c02.ts`: `measureClock` in the max speed slices; tests: `busClock.test.ts`
- **FIXED** the //e's VBL ($C019, RDVBLBAR) was a flag toggled at each of the emulator's frames: it follows the //e's
  frame now (262 lines of 65 cycles of the bus clock, the VBL in the last 70), bit 7 clear in the VBL as on the //e.
  `videoCycle` in the saved states, in place of `fakingVBL` (dropped from the older ones)

- **ADDED** `examples/videocard-walk.asm`: a character walking, one sprite animated. Its 9 frames (standing, an
  8-pose walk cycle), 21x33, in one sheet UPLOADed off screen; at each VBL the 6502 moves it, picks the frame (the
  entry's image x, the next pose every 3 VBLs), turns it with FLIP_H and sends its entry. It walks BEHIND the bitmap:
  a tree and a rock (UPLOADed off screen, COPYed on the bitmap with a transparent colour) hide it, the sky where it
  walks being colour 0. The pictures are ASCII art (`.STR`), their letters' and digits' palette entries set to their
  colours, '.' the key colour. <- / -> held (AKD) to walk, Esc stops it. At $4000 (about 14K)

- **ADDED** `examples/videocard-collisions.asm`: the video tests' COLLISIONS in 6502, 8 balls (sprites 0-7)
  bouncing across blocks of the bitmap. At each VBL it reads the collision masks, lights their bits in a panel,
  moves the balls, recolours the ones hit, and sends one list (16 FILLs, SPRITES): about 1,900 cycles a frame by
  count, DMA included (11% of it). A key stops it
- **FIXED** the mini-assembler sized a `.DB` / `.DW` naming a label defined later 2 bytes short in pass 1 (1 for a
  `.DB`): `parseExpressions` dropped the value it could not resolve yet, and what followed it on the line (`&$FF`, the
  other items) too, so every label after it was off. It keeps a NaN in its place, and skips the rest of the item;
  pass 2 refuses one still unknown
    - `asm.cmd.ts`, `mini-assembler.ts`; tests: `asm.cmd.test.ts`
- **FIXED** the //e's `BR` (BANKSEL $C073) took any bank: `BR=5` read back 5 and the debugger labelled aux `$5:xxxx`,
  a bank the 128K //e hasn't, while aux stayed bank 1. BANKSEL now keeps aux within the banks there are, 1 (0 is
  main) to `lastAuxBank` (from the memory size: 1 on the //e). Writing 0, 3 or $FF gives 1
    - `apple.bus.ts`: `selectAuxBank`, `lastAuxBank`, also on the shared registers' sync and a state's restore
    - `apple.switches.ts`: BANKSEL's write; tests: `readAsCpu.test.ts`
    - `set.cmd.ts`: SET (and `name=`) on a virtual register tells the value it reads after the write, not the one
      asked (`BR=0` said `$00`); tests: `regs.cmd.test.ts`
- **RENAMED** the bus's and `VirtualMachine`'s side-effect-free reads and writes, after the view each gives (the
  entries below this one keep the old names):
    - `readDebug` → `readPhysical`, `readDebugRange` → `readPhysicalRange`, `writeDebug` → `writePhysical`: the
      inspector's view, the bank in the address (`$1:2000` the //e's aux RAM), `overrides` for the language card and
      $Cxxx ROM views
    - `peek` → `readAsCpu`: what the CPU would read now, through the current banking (ALTZP, RAMRD, 80STORE, LC)
    - `bus.interface.ts` documents the two views; the chips' `peek` (VIA, PIA) keeps its name
- **FIXED** a virtual register on a soft switch always read 0 (the //e's `BR`, on BANKSEL $C073: `SET BR 3` worked,
  REGS showed `BR=00`): `readPhysical` / `readAsCpu` read every $C0xx as 0. They now read what a read gives, without
  its side effects: the value where reading only reads, 0 where reading acts (a toggle, the language card, the
  strobe, a card's data port). The memory viewer shows the soft switches' values at $C000-$C0FF
    - `apple.switches.ts`: `peekHandlers`, filled by `onPureRead` (the status reads $C011-$C01F, BANKSEL, buttons,
      paddles, colors, the IMU); `apple.bus.ts` (`readPhysical`)
    - a device's `peek` / `peekSwitch`, a card's `peekIo` (optional, 0 without): the keyboard (latch and AKD, the key
      not taken nor the strobe cleared), the timer, the video card (DATA, PAL_DATA, COLL_DATA, their address not moved)
    - tests: `readAsCpu.test.ts` (was `peek.test.ts`)

### 2026-11-30

- **ADDED** the //e's console commands for its display (HELP group "Apple //e"):
    - `TEXT`, `GR`, `HGR` (and `TEXT2`… for page 2), `DHGR` (page 1 only), `MIXED [on|off]` set the //e's soft switches, as a
      program would. Only the switches: unlike Applesoft's, HGR doesn't clear the page nor set MIXED. DHGR turns 80COL
      on too; AN3 is touched only when it changes (a Video-7 card counts its sequences). With 80STORE on, PAGE2
      switches main / aux memory: the page 1 commands leave it alone, the page 2 ones refuse
    - `MODE <n>` sets the video card's mode (its MODE register: 0 the //e's modes, 1 320x200x8), the card found in
      its slot; an error without one (the //e's TEXT, GR… set it back to 0)
    - `VIEW <mode> [MIXED|FULL]` / `VIEW AUTO` shows a mode and page without touching the switches: the Video
      panel's Mode options, which it sets (the panel shows them)
    - `video.commands.ts`, `debug-overrides.lib.ts` (a panel's options set by a command), `useDebugOptions.ts`,
      `VirtualMachine.videoCards`
    - tests: `videoCommands.test.ts`
- **FIXED** the Video panel's Mode "GR" showed the //e's own mode; it now shows lo-res. **ADDED** its Mode "DHGR" and
  "Text Lines" (mixed / full screen)
    - `apple.video.ts` (`readFrame`), `debug.video.mode.conf.ts`
- **FIXED** with 80STORE on, the //e showed page 2 when PAGE2 was on (40-column text, GR, HGR): PAGE2 then selects
  main / aux memory, the page shown stays page 1 (the 80-column firmware's PAGE2 flips to reach aux memory showed
  page 2 for a moment). VIEW / the Video panel's page still shows page 2
    - `apple.video.ts` (`readFrame`)
    - tests: `videoCard.test.ts` (and the panel's GR, DHGR, mixed / full screen)
- **FIXED** a soft switch written from the main thread (a `vr`, the commands above) while paused wasn't shared until
  the machine ran: the video and the debugger still showed the old one. The worker now shares the switches after it
    - `cpu.worker.ts` (`ioWrite`), `cpu.65c02.ts` (`isCpuRunning`)
- **ADDED** a machine's own console commands: `MachineConfig.commands` (commands, or aliases of them), there while
  that machine is loaded, listed by HELP in a group named after the machine. A built-in command always wins: a machine
  command with its name is left out (a toast says so), and a test fails on it for every machine
    - `machine-commands.ts` (`setMachineCommands`, `findCommand`), `command-list.lib.ts` (`buildCommandList`, shared
      with the built-in list), `help.cmd.ts`, `cli-commands.lib.ts`, `useCommands.ts`, `useMachine.ts`
    - tests: `machine-commands.test.ts`
- **FIXED** the console printed a multi-line input's outputs again each time a line added one (a dropped `.asm`
  listing showed "Type '.' on a new line to finish." twice); that hint now shows only for a session the input opened
  and left open (typed by hand), not for a listing that ends it, nor over MCP
    - `CmdConsole.vue` (prints only the new outputs), `useCommands.ts` (the hint from `runNow`)
- **FIXED** `docs/apple2/VIDEOCARD.md`'s findCard with INTCXROM on (the //e's 80-column firmware interrupted by the
  debugger's G at the BASIC prompt): it read the internal ROM, found no card; it now turns INTCXROM off for its scan,
  then puts it back as it was
    - tests: `videoCardRom.test.ts`, INTCXROM on and off
- **ADDED** `examples/videocard-expand.asm`: the video card's EXPAND, a blue frame then white text in it, the card's
  slot found by its ID
- **ADDED** a mini-assembler listing (`.asm`) dropped anywhere on the app runs in the debugger console, as if pasted
  there; it must start with `ASM <address>` (blank lines and comments before it skipped), or a toast refuses it. A
  drop a disk drive handles is left to it; another file dropped is ignored, instead of the browser leaving the app
    - `useAsmFileDrop.ts` (mounted by `App.vue`), `asm-listing.utils.ts`; the history's source `file`
    - tests: `asm-listing.test.ts`
- **ADDED** the video card's ROM, which identifies it: the Pascal 1.1 protocol's signature ($Cn05 = $38, $Cn07 =
  $18, $Cn0B = $01), its device signature $A1 at $Cn0C (class $A, special purpose; ID 1), "VC" and the version of
  its registers and commands at $CnF0-$CnF2. Its Pascal entry points return IORESULT 3; $Cn00 (PR#n / IN#n) gives
  CSW or KSW back to COUT1 or KEYIN instead of running into a BRK. In the bus's slot ROM space, the debugger's
    - `video.card.rom.ts` (`writeVideoCardRom`), `video.card.ts`, `apple.bus.ts`
    - `docs/apple2/VIDEOCARD.md`: Identification, and `findCard`, the routine that finds its slot
    - tests: `videoCardRom.test.ts` (its code and `findCard` run by the CPU)
- **CHANGED** the video card's tester in its own directory: `slots/videocard/tester/` (`video.card.tester.ts`,
  `.tester.list.ts`, `.tester.display.ts`, `.tester.sprites.ts`)
- **ADDED** the video card's error codes: with ERROR, STATUS's bits 0-3 say why the list stopped and CMD is left at
  the bad command, whose opcode tells what the code means: each command its own codes from $1 (`VideoCardError.TILE`,
  `.COPY`, `.EXPAND`, `.DISPLAY`, `.CYCLE`, `.SPRITES`), the list's own $F (an unknown opcode) and $E (no END)
    - `video.card.commands.ts` (`ListResult.at`), `video.card.ts`, `STATUS_ERROR_CODE`
    - `docs/apple2/VIDEOCARD.md`: STATUS and its codes; the command lists, a section per command with its example
    - tests: `videoCard.test.ts`
- **ADDED** the video card's video tests for its new features ("Video card → Video Tests"): `FILL, TILE, PAT8`,
  `COPY` (each raster op, the transparent colour), `EXPAND, UPLOAD` (the font, opaque and transparent; an image and
  its pitch), `CYCLE` (4 ranges at their pace, up and down), `DISPLAY` (the whole VRAM scrolled diagonally,
  animated), `Sprites` (flips, in front and behind, priority, key colour, clipping), `Sprites: collisions` (8 balls
  bouncing across blocks, animated: a hit ball white or red, the masks' bits in a panel). They draw as a program
  would: command lists run by the card's own `runCommandList`; each test undoes the one before (VRAM, display start,
  cycling, sprites, palette)
    - `video.card.tester.ts`, `.tester.list.ts` (`TestList`: a list and its data), `.tester.display.ts`,
      `.tester.sprites.ts`; an animated test returns a step the picture calls at each frame, while in 320x200x8
    - tests: `videoCard.test.ts`
- **ADDED** the video card's sprites' collisions: at each VBL, those of the frame shown, sprite with sprite and sprite
  with the bitmap (its pixels not of colour 0, in front or behind), a bit per sprite; only the pixels shown count.
  They add up until read: COLL_INDEX ($D), COLL_DATA ($E, a byte, cleared, then the next). COLL ($F): their
  interrupt, pending after a frame with one, on the card's IRQ line with the VBL's
    - `video.card.sprites.ts` (`findCollisions`; the sprites' pixels walked once for drawing and collisions);
      `VideoCardReg.COLL_*`; RESET and the save state
    - `docs/apple2/VIDEOCARD.md`: the registers, the collisions
    - tests: `videoCard.test.ts`
- **ADDED** the video card's sprites, flipped and behind the bitmap: FLIP_H (mirrored), FLIP_V (upside down), BEHIND
  (shown only where the bitmap is colour 0, its background). The screen in layers: the sprites behind, the bitmap's
  pixels not of colour 0, the sprites in front; a lower id on top in each (no NES quirk)
    - `video.card.sprites.ts` (`SpriteFlag`, `BACKGROUND_COLOR`; `drawSprites` from the bitmap's row into the
      screen's); `docs/apple2/VIDEOCARD.md`
    - tests: `videoCard.test.ts`
- **ADDED** the video card's hardware sprites: 32 over the 320x200x8 bitmap, each a VRAM rect (its image) at a
  signed screen position (clipped; the display start does not move them), its key colour left out, a lower id on
  top. SPRITES ($09): entries (12 bytes) from a table in the //e's memory, by DMA, shown from the next VBL; a bad
  one is an ERROR and none is set; a hidden one is not checked (a table of zeros hides them all)
    - `video.card.sprites.ts`; `VideoCardCmd.SPRITES`, `CommandTarget.setSprites`; the picture draws them over each
      row; RESET and the save state
    - `docs/apple2/VIDEOCARD.md`: the sprites
    - tests: `videoCard.test.ts`
- **ADDED** the video card's display: its own frame in the 6502's cycles (262 lines of 65), the VBL from line 200.
  VBL register ($7): the IRQ pending, enabled, the VBL now; its interrupt on the card's IRQ line (`tick`,
  `nextEvent`: the VBL's start). DISPLAY: the display start (row, column; wrapping), from the next VBL: hardware
  scrolling, page flipping. CYCLE: 4 palette ranges cycling on their own, a step every n frames, up or down
    - `video.card.display.ts`; `VideoCardBus.updateIrq`; the commands act on a `CommandTarget` (the card); the
      picture draws from the display start; RESET and the save state
    - `docs/apple2/VIDEOCARD.md`: the display
    - tests: `videoCard.test.ts`
- **ADDED** the video card's EXPAND and UPLOAD commands: pixels from the //e's memory, by DMA (a cycle taken from the
  6502 per byte, as for the list; only the clipped rect's bytes read). EXPAND: 1bpp in a foreground and a background
  colour, or a transparent background (text: 8 pixels per byte). UPLOAD: a byte a pixel (sprites, tiles)
    - `video.card.commands.ts` (`VideoCardCmd.EXPAND`, `UPLOAD`; `runCommandList` counts the commands' DMA too);
      `docs/apple2/VIDEOCARD.md`
    - tests: `videoCard.test.ts`
- **ADDED** the video card's COPY command: a VRAM rect to another (off screen to screen: sprites; overlapping: a
  scroll, the source read first), clipped by both. Its op: COPY, XOR, OR or AND (on the colours' indexes), and
  TRANSPARENT, the source's pixels of a colour left out
    - `video.card.commands.ts` (`VideoCardCmd.COPY`, `VideoCardRop`); `docs/apple2/VIDEOCARD.md`
    - tests: `videoCard.test.ts`
- **ADDED** the video card's command lists: the 6502 points CMD ($A-$B) at a list in its memory and writes GO ($C);
  the card reads it by DMA (a cycle taken from the 6502 per byte) and runs its commands until END. FILL (a rect in a
  colour), TILE (a VRAM tile repeated over a rect, anchored to the VRAM's 0, 0), PAT8 (an 8x8 1bpp pattern,
  foreground and background). The VRAM is a 320-wide surface of 409 rows, rects clipped to it. GO read: STATUS
  (BUSY, never yet; ERROR, a bad command stopped the list)
    - `video.card.commands.ts` (`VideoCardCmd`, `runCommandList`, `VRAM_ROWS`); the card gets the bus
      (`VideoCardBus`: `read`, its DMA, and `tick`, the cycles it takes); CMD and STATUS in RESET and the save state
    - `docs/apple2/VIDEOCARD.md`: the command lists, their precedents
    - tests: `videoCard.test.ts`
- **ADDED** the video card's registers: the 6502 drives it (before, only its video tests did). Its 16 I/O bytes,
  `$C080 + slot * $10`: MODE, a 17-bit VRAM address (ADDR), a signed 16-bit step (STEP) the address moves by after
  each DATA access, DATA (read / write), the palette's PAL_INDEX and PAL_DATA (red, green, blue in turn). The VRAM
  grows to 128K: the bitmap at its start, the rest off screen
    - `video.card.regs.ts` (`VideoCardReg`, `VRAM_SIZE`), `VideoCard.readIo` / `writeIo`; RESET puts the registers
      back to their power-on values; the save state keeps them (one from before: their power-on values)
    - `docs/apple2/VIDEOCARD.md`: why the card must draw (the 6502's budget), the plan step by step, the registers
    - tests: `videoCard.test.ts`
- **ADDED** the video card draws the //e's text itself: in the //e's modes, its full-screen text is drawn by the card
  with an 8x8 font, through its palette, instead of the motherboard's 14x16 glyphs. TEXT320x200 in 40 columns,
  TEXT640x200 in 80 (a dot half as wide, as on the //e; aux then main, page 1 only). 192 lines, 4 of background above
  and below; the //e's page, charset, flashing and text colours. GR, HGR and the mixed screens: the motherboard's
  picture, as before. Shown 640x400, the motherboard's 560x384: the border follows the //e's mode
    - its font, `video.card.font.ts`: the //e video ROM's glyphs (7x8) in 8x8 cells, read from PrintChar21's outlines
      (a dot every 100 units), numbered as `charset.ts`'s glyphs (`GLYPH_MAPS`). The 8th column repeats the 7th for
      the inverse glyphs (their background joins the next cell's) and where a line goes on (underscore, mouse text)
    - drawn by `video.card.text.ts`; `PictureContext.ram`, the //e's memory, for a card to read
    - `ApplePicture.setFrame(frame)`: the //e's state, given before the picture's size and palette are read, for a
      picture whose size follows the //e's mode
    - the debug bar: `TEXT320x200 P1`, `TEXT640x200`; the memory under the pointer: the text page's
    - its video tests, `TEXT320x200: the //e's TEXT40 test` and `TEXT640x200: the //e's TEXT80 test`: the //e's
      modes, the default palette and the //e's test (the frame, normal, inverse and flashing text), run through
      `PictureContext.runTest`
    - tests: `videoCard.test.ts`
- **ADDED** the video card's own mode, 320x200x8: a byte per pixel in its VRAM (64000 bytes, row after row), an
  index in its 256-colour palette (RGBA; at power on the IIgs colours in 0-15, greys, a 6x6x6 cube). Shown doubled,
  640x400 (the card type's picture size, was 560x384). Not reachable from the 6502 yet: no I/O, no ROM
    - `VideoCard`: `mode` (`VideoCardMode`, `video.card.modes.ts`), `vram`, `palette`, `setMode`, `setColor`; RESET
      goes back to the //e's modes; in the save states
    - a picture can have a palette of its own (`ApplePicture.palette`), read every frame: in 320x200x8 the monitor
      shows with the card's, the border and the debug bar too (their colours its entries 0-15, the debug bar never
      translucent); the monitor's own back with the //e's modes or another output
    - its video test, "Video card → Video Tests" (shown while the monitor is on the card): `320x200x8: 256 colours`,
      the default palette, a white frame on the edges, the 256 colours in a 16x16 grid (`video.card.tester.ts`). Run
      once when chosen, not at every option change
    - the monitor redraws when the video options change, the machine paused or not
    - tests: `videoCard.test.ts`
- **ADDED** video cards: a card can have its own video output, and the monitor can be plugged into it, like the cable
  moved from the motherboard to the card. Before, the video was the machine's (`machine.video`): a card had no way to
  draw, and a video class set in the machine config stayed there with the card unplugged
    - `AppleVideo` is the monitor (buffer, border, debug bar, palette, view rect, debug overrides). Inside the border,
      the picture of the output it is plugged into (`ApplePicture`, `video/picture.ts`): the motherboard's
      (`MotherboardPicture`: the TEXT / GR / HGR / DHGR renderers, moved out of `AppleVideo`) or a video card's
    - a card has an output with `ISlotCard.createPicture(motherboard, context)`: it draws the //e's modes with the
      motherboard's picture and adds its own (composition). The `context`: the buffer, its size, the palette (the
      card's colours in 48-127) and `paletteChanged()`. The picture's size can change with its mode: the border and
      the view follow
    - its card type gives its picture's size (`SlotCardType.video`): the main thread makes the video buffer large
      enough for every video card in the slots (`videoConfigFor`, `slots.lib.ts`), so switching outputs needs no
      rebuild. Unplugged (a power cycle), the monitor is back on the motherboard
    - the monitor's output: `VirtualMachine.monitor` / `setMonitor(output)` (live; the worker's `setMonitor` →
      `Video.setMonitor`), 0 the motherboard, n the card in slot n. Saved per machine (`useSlots`: `vm6502_monitor`);
      by default the first video card's; video cards plugged in or out: back to the default (`resolveMonitor`).
      UI: Video settings → Monitor, shown with a video card
    - a card type's debug options (`SlotCardType.debug`), shown while it is in a slot
      (`VirtualMachine.getDebugOptions`); the "video" ones reach the card's picture (`ApplePicture.setDebugOverrides`)
    - the first card: `VideoCard` (`slots/videocard/`, "Video card", slots 1-2, 4-7), the motherboard's picture for
      now, its slot first in the debug bar (`S1 TEXT 40…`; option "Slot in the debug bar")
    - tests: `videoCard.test.ts` (outputs, sizes, border, live switch, overrides), `slots.lib.test.ts`,
      `virtualmachine.test.ts` (monitor, card options), `mcpSlots.test.ts`
- **FIXED** the video settings' border colour ignored: set while a repaint was pending (now at every power on:
  the monitor plugged in), the override was dropped; and before the options came, a forced repaint painted the
  border black (the override started at 0, not -1: none)

### 2026-11-25

Code review of the `VirtualMachine` class (`virtualmachine.class.ts` at `d0f383b`, with what it needed of
`cpu.worker.ts`, `cpu.65c02.ts`, `keyboardJoystick.ts` and the callers): 15 findings, all done (PRs #147–#154, the
last merged 2026-11-26).

- **FIXED** a machine that failed to start left `ready`, and every request after it, pending forever (an MCP tool that
  never returns, no "could not start" toast): `loadBus` returned on a missing bus module / class, `ready` resolved
  with no bus and the worker never got `init`; a worker `init()` that failed set `initState = "failed"` and told no
  one (#147)
    - `loadBus` throws; the worker posts `initFailed` and answers the queued requests with an error; the main thread
      rejects `ready` and the pending requests
- **FIXED** `terminate()` left the requests under way unanswered (an MCP `step` / `reset` / `saveState` in flight when
  the machine is switched) (#147)
    - `requests` holds `{ resolve, reject }`; `terminate()` rejects them (`"VM terminated"`) and the ones after it
- **FIXED** Ctrl/Cmd + a joystick key left the key down on the machine until the page lost focus: the keydown skipped
  the joystick (modifier held) and went to the worker, the keyup was taken by the joystick (no modifier check). Same
  when turning the keyboard joystick on with an arrow held (#147)
    - the codes whose keydown went to the worker always get their keyup there, whatever the joystick does
- **FIXED** `initVideo` called twice (`App.vue`, `useMachine.ts`) leaked a `VideoOutput` and started a second
  `requestAnimationFrame` loop (#147)
    - it destroys the previous output first, and starts the frame loop only when it isn't running
- **FIXED** trace overflow missed: detected by comparing `JSON.stringify(history[0])` between polls, which tight loops
  (identical JSR entries) fool once the ring buffer wraps (#151)
    - the worker counts the entries logged since the last clear (`getTraceTotal`) and sends that `total`; an overflow
      is the entries dropped (`total - history.length`) growing since the previous poll. The first poll after a
      clear / restart only sets the baseline
- **DONE** one class did too much (worker RPC, audio, DOM keyboard / paste listeners, joystick, video, trace, registers,
  memory, CSS / fonts) (#148)
    - `workerClient.class.ts` (request / reply, dispatch, teardown), `audioSink.class.ts`,
      `inputController.class.ts`; `VirtualMachine` keeps its public API and delegates. Video, trace and registers stay
- **DONE** the class depended on Vue and global app state: `traceOverflow` / `videoAspect` were `ref()`s, the
  constructor called `useMemoryMap().clearRegions()` (#149)
    - plain getters with `onTraceOverflow` / `onVideoAspect`, hypercalls out through `onHypercall`. `useMachine`
      resets the memory map, mirrors the two values into refs and wires `applyHypercall` (moved from
      `virtualmachine/hypercall.ts` to `lib/hypercallEffects.ts`). Nothing in `virtualmachine/` imports Vue or a
      composable
- **FIXED** module-level audio state: `audioCtx` / `nextStartTime` shared by every VM and outliving `terminate()`, the
  chunks scheduled played on after teardown, the schedule carried over to the next machine (#148)
    - an `AudioSink` per VM; `terminate()` stops what it queued. The `AudioContext` stays shared (browsers cap them,
      and once unlocked by a gesture it stays usable)
- **FIXED** register writes lost while running (the CPU keeps them in locals, `registersLive`), and nothing said so
  (#150)
    - `updateRegister` / `restoreRegisters` throw while running or starting (`assertPaused`); `pauseAndWait()` (the
      worker answers `pause`). The console's G wrote SP / PC into the shared buffer even when running: it now pauses,
      writes through `updateRegister` and resumes
- **FIXED** worker messages mixed two discriminators: `setPalette` / `setViewRect` came with `command` and fell into
  `default`; the `break` / `breakpointHit` cases did what `default` does (#151)
    - every video (Apple, PET, Klaus) posts them with `type`, own cases; the redundant cases gone. Klaus's per-frame
      `{ command: "syncState" }` (never fired, never handled) removed
- **FIXED** the generic VM hard-coded the Apple font: `loadCSS` checked `"16px PrintChar21"` after every CSS file,
  whatever the machine, and logged `Font loaded:` (#150)
    - removed: the Apple's bus (`generateApple2Assets`) and its video already wait for their own fonts
- **FIXED** nits (#152)
    - the "last `count` instructions recorded" doc comment moved from `getInterrupts` to `getInstructionTrace`
    - the register stack holds `readRegisters()` objects (was a positional `number[]`); `P` writes keep
      `FLAG_B_MASK | FLAG_5_MASK` (was `0x30`), the flag masks a module constant
    - `loadBus` indexes the module by the class name; `checkedRequest` unwraps `error` for the keyboard and
      save-state requests
    - every member is a method (no arrow-function fields); `sharedBuffer`, `videoBuffer`, `videoMemory` private, the
      fields set once `readonly`
- **FIXED** `read()` went through the main thread's copy of the bus, so a look at `$C0xx` flipped that copy's soft
  switches until the next `syncBusState`: `PEEK($C055)` turned `page2` on (80STORE: `[$400]` read aux), `gl
  c000.ffff` switched the language card, `$Cnxx` set `activeExpansionSlot` (never reset), and the copied devices'
  I/O isn't the machine's (#153)
    - `VirtualMachine.read` removed. The expression's `[addr]` / `PEEK` and a virtual register's `r` mode read with
      `peek`; the one-byte `hexdump` and `gl` with `readDebug`; `disassembler.ts` takes the read it's given. A real I/O
      read (a VR on a soft switch) would need a worker round trip: not done, `peek` gives 0 there
- **FIXED** callers wrote `sharedRegisters` directly, past `assertPaused`: `set A $12`, `run <address>`, the
  expression's `INC` lost their write on a running machine, silently (#154)
    - `writeRegister(view, reg, value)` in `shared-memory.ts`, next to `readRegisters`; `updateRegister` /
      `restoreRegisters` use it. `set <reg>` pauses, writes, runs on (as G); `run <address>` pauses first; `INC`
      throws on a running machine. Readers (expression registers, `handleJsrOutput`, MCP `describeRegisters`) use
      `getRegisters()`; `sharedRegisters` private. `set P` keeps B and bit 5, like the other `P` writers
    - test fakes: `fakeRegisters()` (`lib/tests/fakeRegisters.ts`); tests for `set` / `run` while running and `INC`

### 2026-11-15

- **FIXED** hypercalls from the aux language card (or aux zero page / stack) don't run: the BRK stops as a plain BRK.
  Noticed rehosting Captain Goodnight, whose tiny-dos runs in the aux LC (ALTZP on, `$D000`): its `dbgAddMemRegion`
  (`BRK $03`, `ADD_REGION`) at `$01:D1F9` stopped the boot with "brk", where the disassembler shows `!!ADD_REGION`
    - `cpu.65c02.ts` (BRK): `decodeHypercall` reads through `bus.readDebug(address)`, with 16-bit addresses
    - `apple.bus.ts` `readDebug`: a 16-bit address is the main bank, whatever ALTZP (and RAMRD / 80STORE) say. For
      `$D000-$FFFF` its default path reads `bank2` / main RAM: the CPU fetched the BRK from aux LC, the decoder
      reads main LC's bytes there, sees no hypercall byte
    - fix: the CPU decodes through `bus.peek` when the bus has one: `read`'s banking (ALTZP, RAMRD, 80STORE + PAGE2
      / HIRES, LC bank), `readDebug` on `$C000-$CFFF` so no soft switch is triggered. Not
      `readDebug((getBank(a) << 16) | a)`: `getBank` ignores 80STORE. Tests: `hypercall.test.ts` (real //e bus, call in
      aux LC with ALTZP on, its string in main RAM), `peek.test.ts` (aux LC, 80STORE), `brk.test.ts` (`peek` first)
    - captain-goodnight's tiny-dos can call `dbgAddMemRegion` again

- **FIXED** disassembly, jump history: after a Ctrl+click on a label, Back was sometimes disabled though the previous
  address was in the history (Back to A, then Ctrl+click from A: A matched the last entry, the index stayed at 0)
    - `useAddressHistory.ts`: `historyIndex` is the current entry (-1: empty), was one past the end; an address is
      skipped only when it is the current entry, the forward entries are dropped before it is added
    - a jump records where the view was, then where it goes (`trackLocation` / `recordJump`): Back from the first
      jump returns to its origin. Ctrl+click, the goto box, xref / procedure panels, the stack view, `disasmView`
    - `ProcContextFloatPanel.vue`: a leftover `jumpToAddress(0x2000)` (and `console.log`) before each jump, removed
- **DONE** disassembly, Ctrl+click follows on mousedown (on macOS Ctrl+click is a right-click, no `click`); Ctrl+hover
  underlines what it follows; `JMP (abs)` / `JMP (abs,X)` follow the pointer; ZP / `(zp)` operands open the memory view

- **DONE** disk editor, new disk and copying files: a DOS 3.3 disk doesn't boot (no Disk II, on purpose), its files
  copied to a ProDOS volume do
    - "New disk": a blank ProDOS volume (140K / 800K .po, 32MB .hdv), its boot blocks from a library disk or none;
      in the library, opened (`DiskNewPanel.vue`, the format's `newDisks` / `create`)
    - files ticked in a directory (or a file's "Copy to…"), to a library disk and one of its directories
      (`DiskCopyPanel.vue`): the source's `exportFile` gives the bytes and a ProDOS type, the target's
      `target.addFiles` writes them; saved to the library, the editor reads it again
    - `prodos.write.ts`: blank volume, seedling / sapling / tree files, a full subdirectory grows a block; names made
      ProDOS ones (`SOUND EDITOR 3.0` -> `SOUND.EDITOR.3`); a name taken, a full disk: refused, nothing written
    - DOS 3.3 -> ProDOS: B -> BIN at its address, A -> BAS $0801, I -> INT, T -> TXT (to the first $00), R -> REL
    - checked: PRODOS + BASIC.SYSTEM + a DOS 3.3 Applesoft HELLO copied to a new volume, it boots, CAT / LIST fine

- **DONE** disk editor, machine agnostic: it knew only Apple disks (DOS 3.3, ProDOS, 35 x 16 sectors) and showed
  every viewer, HGR on a PET too. The machine's config now names them (`disk.formats`, `disk.viewers`)
    - `lib/disk/diskFormat.type.ts`: what the editor shows of a disk (`OpenedDisk`): raw layout (tracks from 0 or 1,
      sectors per track, blocks or not), a tree of directories / files by ids, a volume map, what each sector holds
    - `lib/disk/formats/`: `apple2` (what `analyzeDisk` found, the sector order as a "reading" choice) and `cbm`
      (D64: BAM, flat directory, PRG load address, PETSCII names, decimal T/S)
    - `app/diskeditor/viewers/index.ts`: hex (always there), hgr, disasm; a viewer can ask for more than a sector (HGR: 8K)
    - the editor lists the library disks of the machine's drive only

Noticed while running `mock mini prodos T.dsk` (asimov `images/sound/`, a Mockingboard sample player: silent):

- **FIXED** console, `Worker: Not initialized` on each power on (`setDebugOverrides`, `setTraceSize`, `getTrace`):
  `DiskDriveLogs.vue` / `TraceView.vue` send them from an immediate watcher on `vm`, before the worker has its
  `init` (sent once the bus is loaded on the main thread), so they were dropped. Harmless as the values sent were the
  defaults, but a disk logging switched on at mount was lost. And a command coming while `init` was still loading
  the bus passed the check (`sharedBuffer` was set) and hit a `null` bus
    - `cpu.worker.ts`: what comes before `init` is done is queued, run in order once it is, then `ready` is posted;
      an `init` that failed drops the queue and refuses what comes after
- **DONE** Mockingboard slot: the card is in slot 7 (`MOCKINGBOARD_SLOT`, `apple.bus.ts`) because the mouse
  (`MouseCard`) is in slot 4, the Mockingboard's usual one. Software written for slot 4 doesn't find the card
    - the disk's player (`V15`, at $758A) has `$C4` hard-coded in 23 `STA` / `STY $C4xx` (both VIAs, $C400 / $C480);
      the BASIC's `POKE 30117,4` isn't the slot but the T1 latch low byte. Patched to `$C7` (23 POKEs of 199 after the
      `BLOAD V15`), its IRQ runs (the sample pointer moves) — whether it is heard there was not checked
    - decided: the slots as a machine setting, see below
- **DONE** slots, which card in which slot, set by the user (the //e; the default layout unchanged: clock 2, mouse 4,
  SmartPort 5, Mockingboard 7). A change power-cycles the machine (as swapping real cards: power off first)
    - `MachineConfig.slots` (`types/machine.interface.ts`): how many slots, the cards the machine takes (id, label, the
      slots each goes in), the default layout. None: no slots (the PET, KlausTest). The //e's: `conf/slots.conf.ts`
      (no card in slot 3: the 80-column firmware)
    - `apple.bus.ts`: `CARD_FACTORIES` builds a card by its id; the bus takes the layout as `BusOptions.slots`
      (`new BusClass(memory, options)`, on both threads: `VirtualMachine.busOptions`, then the worker's `init`).
      A disk with no `slot` goes to the first card that takes one (was slot 5, `DISK_SLOT`)
    - `lib/slots.lib.ts`: checking / merging a layout; `composables/useSlots.ts`: the user's, by machine, in
      localStorage (`vm6502_slots`), read by `loadMachine`
    - UI: `SlotsControl.vue` (toolbar, circuit-board icon, the machines with slots only): a select per slot, Defaults,
      Apply & power cycle
    - MCP: `get_slots` (`count` 0: no slots), `set_slots` (slot → card id / null, `default: true`), saved as the UI's

Noticed while chasing the squares shown instead of `@` on a page refresh (//e, text renderer "Font"):

- **FIXED** text, "Font" renderer: on a refresh the screen showed missing glyph boxes instead of `@`, often, and for
  good (a redraw seconds later still drew them). The worker loads its own `PrintChar21` / `PRNumber3`
  (`loadFont`, `apple.video.ts`), not awaited, so the first frame (the machine paused at reset) set `ctx.font` before
  they were in: the OffscreenCanvas context resolved it to a fallback font, which has no glyph for the private use
  code points of `appleCharCodeToUnicode` ($00 -> U+E140), and kept it once the fonts were loaded (cached by
  context and font string). Not the main thread: its atlas (`generateApple2Assets`) was fine every time
    - `text.ts`: `render40WithFont` / `render80WithFont` draw nothing until `setFontsReady()`
    - `apple.video.ts`: `loadFont` returns its promise; once both are in, `setFontsReady()` then a redraw (`tick()`)
- **FIXED** text, "Bitmap" renderer: `render40Bitmap` / `render80Bitmap` drew into the OffscreenCanvas but never called
  `copyToBuffer()`, so nothing of it reached the screen (unlike the "Font" ones). Its atlas didn't fit either (21px
  glyphs in 16x22 cells, scaled down to 14x16; plain ASCII only: no inverse, flashing, mouse text)
    - `video/charset.ts`: `appleCharCodeToUnicode` (shared), the glyphs (256 + the alt charset's 32 mouse text ones),
      a code -> glyph table per charset state (normal / flash phase / alt), as the "Font" renderer chooses them
    - `bus/apple.assets.ts`: the main thread draws each glyph once, same fonts and size as the "Font" renderer
      (16px, top-left), into a 1-bit mask (14x16 for 40 columns, 7x16 for 80)
    - `text.ts`: the "Bitmap" renderers write palette indices straight into the buffer (`blitGlyph`): no canvas,
      no `getImageData`, no colour matching
    - debug bar: the text renderer and its time per frame (`FNT 2.38` / `BMP 0.37`, ms, moving average) when text
      is on screen. Measured, same screen, running: 40 col FNT ~2.4 / BMP ~0.37 ms, 80 col FNT ~2.6 / BMP ~0.38 ms
- **FIXED** `loadFont` (`apple.video.ts`): the font URL is built from `import.meta.url.match(/http:\/\/[^/]+/)`, http only.
  Served over https, `baseurl` is undefined and `new URL("undefined/fonts/...")` throws in the `AppleVideo`
  constructor. `new URL(`fonts/${name}.ttf`, self.location.href)`? (Vite's `base` is `./`)
    - not relative to `self.location.href`: that's the worker script, the font would be looked for next to it
      (`assets/`, `src/virtualmachine/cpu/`). Root-absolute like `fonts.css`: `new URL(`/fonts/${name}.ttf`,
      self.location.href)`, built inside the promise so a bad URL is a warning, not a constructor throw
- **FIXED** `virtualmachine.class.ts`: `loadCSS()` (the `@font-face` of `fonts.css`) isn't awaited before `loadBus()`, which
  draws the 40/80 column atlases (`generateApple2Assets`, `document.fonts.load(...)`). If the CSS came last,
  `fonts.load` would find no face and resolve at once, drawing the atlas with a fallback font. Always in order so
  far, by luck: await `loadCSS()` before the payloads
    - `ready = loadCSS().catch(warn).then(loadBus)`: a CSS that fails to load doesn't stop the machine

### 2026-11-13

Noticed while chasing the speaker's sound (Conan late, Karateka silent):

- **FIXED** speaker, sound lagging further and further behind the game (seconds, then minutes): the samples were
  made from the emulated cycles at a fixed 1.023 MHz whatever the clock speed (at 2.8 MHz, ~2.7 s of sound per
  second), and the main thread queued every chunk after the previous one, never dropping any. Karateka's title
  music did toggle `$C030` (`$0D70` / `$0D86`), but played at the end of that queue: silent in practice
    - `speaker.ts`: samples at the pace of the clock the CPU runs at (`setClockSpeed`, from the worker's `setSpeed`;
      "Max" assumes 1.023 MHz). Faster than 1 MHz the pitch goes up, like an accelerator card with no slowdown
    - `virtualmachine.class.ts`: at most 150 ms of sound queued ahead (the extra chunks dropped), 30 ms of
      prebuffer after an underrun
- **FIXED** a hook `log spk PC;run` (on an `access` `$C030`-`$C03F` range) stopped the machine on each hit, as a
  plain breakpoint: not the range, but `log` refusing a first arg that is a name (`log spk PC`, `log spk A X+1`:
  "Unknown subcommand"), so the `run` after it never ran
    - `log.cmd.ts`: a first arg that isn't `open` / `close` / `clear` is logged by its value, like the others
- **FIXED** `log`: the values were logged in decimal (`log spk PC` gave `64098`), where the rest of the debugger
  shows hex; and a first value of 0 (`log spk 0`) logged nothing, taken as no args (only opened the window)
    - `log.cmd.ts`: whole numbers >= 0 in hex, by size (`$03`, `$FA62`, `$01C030`); the others as they are
- **FIXED** stack view flickering: a JSR row (`$00:01F5 │ 34 │ $00:1234:JSR $00:5678`, ~270px) didn't fit the
  16rem column, so the horizontal scrollbar came and went as return addresses showed up (every 250 ms tick)
    - `StackView.vue`: addresses without the bank (`$01F5`, `$1234:JSR $5678`; the tooltips keep `$00:xxxx`),
      horizontal overflow hidden

### 2026-11-09

- **DONE** disk editor: a floating window (`useFloatingWindows.ts`) to look inside a disk image from the library
  (`DiskDriveControl.vue` / `useDiskDrive.ts`), without booting it. The view depends on the disk's format:
    - DOS 3.3 with a catalog: VTOC, catalog, files (T/S lists), open a file's sectors
    - DOS 3.3 without a catalog (custom DOS, games): raw tracks / sectors (35 x 16 x 256)
    - ProDOS: volume directory, subdirectories, files (seedling / sapling / tree), raw blocks (512 bytes)
    - hex + ASCII dump (high-bit ASCII), track / sector or block navigation, the sector ordering (.dsk / .do / .po)
    - `DiskEditor.vue` (`app/diskeditor/`), opened from a library disk's "look inside" button or `show disk_editor`;
      parsing in `lib/disk/` (sector order detected, a .2mg header's taken; VTOC / bitmap maps show what holds each
      sector / block)
- **DONE** disk editor, viewers: the bytes of a file / sector / block shown as a hex dump (default) or an HGR
  picture (`DiskViewerSwitch.vue`, `DiskHgrView.vue`, rendering in `lib/disk/hgrImage.utils.ts`): color or mono; a file
  as loaded, raw sectors / blocks 8K from the one shown (Page Up / Down to align a picture)
- **DONE** HGR viewer, RLE-packed pictures (`$FE` runs, Conan's `unpack.asm`): `lib/disk/hgrRle.utils.ts` detects the
  variant (`FE value count` / `FE count value`, by columns / by lines) and the height (183 for Conan's backgrounds);
  unpacked on its own when shorter than a screen, or set by hand. Line by line, the height isn't detected (what
  follows the picture shows below it). A picture inside a file (WELCOME.DATA's second one) isn't looked for
- **DONE** disk editor, disassembler viewer (`DiskDisasmView.vue`, `lib/disk/disasmBytes.utils.ts`): 65C02, from the load
  address (Org editable), labels on / off, jumps inside the bytes as links; boot sector / block 0 at $0800, code
  from $0801. The debugger's disassembler with `detached` (no data formats, comments, hypercalls: they belong to
  the memory at those addresses) and `labels: false`
- **DONE** HGR viewer, sprites: a width in bytes (40, the default: the screen page, interleaved; less: rows one
  after the other, as sprites are stored), bytes skipped before the first row, zoom x1-x8 (`renderHgrRows`)

Noticed while adding Karateka's upside-down mode (a key held at boot):

- **FIXED** //e keyboard: reading `$C010` returns 0 (`apple.switches.ts`), where a //e gives AKD in bit 7 (1 = a key is
  down now, the `consts` comment says so). Software that checks "a key held" through `$C010` never sees it.
  Needs a key-down state from keydown / keyup (the worker gets both), and auto-repeat for a held key (the latch
  set again while it stays down)
    - `bus/apple.keyboard.ts`: `$C010` reads AKD and the latch. Down: a real key (keydown / keyup, all up on blur),
      the key held by `key hold` / `hold_key` (repeating, ~0.5 s then 15/s), a typed key until it is consumed
    - typed keys (paste, `type_keys`, `key "text"`) are queued in the worker and given to the program as it reads
      `$C000`, `key delay <cycles>` after it consumed the previous one; paused, they wait
- **FIXED** the //e's `$C011`-`$C01F` reads have the keyboard latch in their low 7 bits; ours read 0 there
    - `apple.switches.ts`: `flagWithLatch()` gives the status in bit 7 and the latch (no strobe) in bits 0-6

### 2026-11-08

Noticed while porting Karateka to a .po (its loader disassembled in the debugger):

- **FIXED** disassembler, labels with an offset: offsets >= 0 only, in hex (`+$0C`); LABELS takes sized labels
  (`$0200:$02FF INPUTBUF`) and attribute ranges (`$C080:$C0FF [noindex]`: no label on an indexed operand there)
    - `LDA $C08C,X` shows as `LDA LCBANK1_R+1,X`: indexed by the slot (X = $60), it's slot I/O (the Disk II
      data latch), not the language card. No soft switch label on an `,X` / `,Y` operand in $C080-$C0FF?
    - `STX STACK+-1`: `+-` when the offset is negative
    - negative offsets to an unrelated label: `KBD-1` for `$BFFF`, `KBD-6` for `$BFFA`
    - offsets in decimal and in hex side by side: `MSLOT-20` (= `$07E4`), `INPUTBUF+$0C`, `line72+5`
    - a rule: `label+offset` only for an offset >= 0 and inside the symbol's size (when known), always in hex

### 2026-04-01

- **DONE** need a cmd to desactivate a BP: `BD` / `BE [type] <address|range> | all`
- **DONE** need to be triggered once; hence the need to desactivate a BP: `ON <type> <address> once do "..."`
- **DONE** same apply for a HOOK (ON) -> OFF ?: `OFF <type> <address>` turns it off, `ON <type> <address>` back on
- **DONE** ON PC = $300 do nop: unquoted, `do` takes one command, up to `;` or `|>`; several commands go quoted, or in a routine (`do &routine`)

### 2026-03-31

- **DONE** REFACTO: registers in useMachine.... updated at everyframe in App.... Not sure it's the best way to do it:
  the frame loop lives in useMachine (`onUiFrame` for per-frame callbacks), synced every frame when paused and
  every 100 ms when running; code reads `vm.getRegisters()`, the reactive copy is for the views only

### 2026-03-23

- **FIXED** command `d` has a problem with range and data (pc is not updated ?); like `d $6300:$63ff` with `6300: .db <256>`:
  the range resumed at `addr + <count of displayed bytes>`, shortened to `...` for data blocks (and long hypercalls),
  so it went on 1 byte after the `.db` and decoded the data as code. Lines now carry their `size`

### 2026

- **DONE** "Run Until" Feature
  Enhance the run command (or create a new runUntil) to accept a target address. The VM would run and automatically pause when PC hits that address (effectively a temporary breakpoint).
  `run [<address>] until <target> [through]` (MCP: `run_until({ address, breakpoints: "honour" | "through" })`):
    - honour (default): the other breakpoints stop it on the way; the target stays armed, `run` goes on to it
    - through: they don't stop it, their hooks still run; until it stops for something else (pause, BRK...)
    - also: resuming from a read / write breakpoint runs the instruction (it stopped on the same access again)
- **DONE** step over / step out stop on a breakpoint inside the routine (they honour them, as run until does by default).
  A `through` for them too?
  Alt+F10 / Alt+Shift+F11 (Alt+click on the buttons), `step over|out [through]`, MCP `step({ mode, breakpoints })`:
    - honour: the step stays armed when a breakpoint stops it (step out too, now): `run` goes on to its end
    - through: the worker flags its breakpoint stops `stepThrough`, the main thread resumes after the hook
    - also: resuming from a PC breakpoint runs its instruction instead of stepping it (a step out ending on that RTS
      still stops); step out started on a breakpoint doesn't stop there at once
- **DONE** `set pc $300` fails: `params[0].match is not a function`

# History

- **FIXED** labels in routine; not working; the command is executed ! I reckon multilines are not working in routine

- **DONE** add a command to create a note -> comment
- **DONE** add a color setting for the line where the PC is for DisasmView

- **FIXED** command `buf` has a problem with the "rest"
- **FIXED** command `explain` doesn't work with pipe; like `buf flush dsprite |> explain --detailed`

-2- **DONE** -> scopepath
in disasm, the scope is from the location of the running code and it's not the same as the operand address.
for instance:
FCD2: STA $C006

FCD2 is rom
C006 is io

that means calling getLabelFromAddress returns nothing.
if an address has more than one scope, which one to use ?
do we prefix the addresses with the scope ? or in the comment, maybe ?

DONE.... ?

we need to have the ns inside the symbol so we can display it in the disasm

from
$00:FCDA 20 ED FD JSR COUT ; [rom] $FDED
to
$00:FCDA 20 ED FD JSR SYSTEM::COUT ; [rom] $FDED

-3- **DONE**
let's have a tiny assembler

-6- **DONE** - mini monitor
Memory Inspection Command
Idea: Add a command (e.g., mem or dump) to print a hex dump of a specific memory range to the output, useful for quick debugging without switching UI tabs.

-7- **DONE**
UNDEF addr
we need also UNDEF label

-8- **DONE**
we need to group the commands by theme for the HELP

-9- **DONE**
Scripts -> Routines - DONE
Add a script manager and a script editor like the note one
Script doesn’t have address but a name
; NO

> exec <url> | <name>
> ; YES
> do <name>
> Add a cmd to exec a script - DONE

-10- **DONE**
Add a cmd to add a list of labels; problem is CR is the end of the command
SOLVED: multilines commands

-11- **DONE**
Add script to execute to the machine config - DONE

-12-
Hooks - **DONE**
Like the one we had on v1
Set a hook at address and exec a command

> hook $3000 a=$10;x=$00
> Allow more than one command on a line; they should be separated by ; - DONE

-13- **DONE**
_logs_ -
A way to have small dedicated panels/windows for log.
One for hypercalls
One for a hook, for instance

A command to create such panel
To show it
To hide it

Commands to print to it

> log idx/name/id expr

-15- **NO** - IN DB INSTEAD, bps per disk (local, not global)

- Add cmd to clear BPs: bp clear - NO
- Add it to the script so choosing a machine clean up the bps- NO

File could be an URL -> for script or ROM data
Expr comma separated sub cmds
Registers
Address/label as byte/word/string

-16- **DONE** - minimonitor
Add a command to set memory values

<address> : <values>
Values comma separated 
Byte word or string
^^
Syntax problem with range
To fill mem with values
<range> : value(s)

What about conditional ?
IF expr THEN script/command
Take inspiration from shell ?

-16- **DONE**
fix minimmonitor; it needs to reparse the input string

-17- **DONE**
fix the bug : the MemView displays all zero at init.

-20- **DONE**
let's edit the BP address inline - so we can remove the "form"
we need to be able to edit the BP type inline

-21- **DONE**
let's add some function, like .hex(pc,4)... or something different like $pc
$a .... nope....
what about pc$ ... or pc.hex pc.lo pc.hi ?

-22- **DONE**
let's add some "virtual" registers to the machine; for the Apple 2e, $c019, BANKSEL

-26- **DONE**
check if multiline command work with pipe
print "print 65 \n end" |> routine test

-29- **FIXED**
init routine -> define a routine with pipe |> is not working

-30- **FIXED**
do routine |> write "txt" is not working....
we need to add to the end of the queue the pipe....

-32- **FIXED**
when the console window is snapped to the bottom and the app is started with a smaller browser window
the position of the window is not adjusted to the new bottom, i.e: it could be offscreen

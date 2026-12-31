# Applesoft2

A new Applesoft BASIC runtime for the //e, in 65C02 code, replacing the ROM's interpreter: a compiler turns the
standard tokenized program into a "fast form" (numbers in binary, variables in fixed slots, `GOTO` targets resolved),
a runtime executes it. Started as a draft on 2026-12-10; it now describes the code as built, with the plan for what is left.

Items marked **(verify)** are from memory: check them in the real binaries (ROM, DOS 3.3, BASIC.SYSTEM; see the
`apple2-rev-eng` skill) before relying on them.

## Contents

- [Goals and non-goals](#goals-and-non-goals)
  - [Compatibility levels](#compatibility-levels)
- [The pipeline](#the-pipeline)
- [Memory](#memory)
  - [Installed memory map](#installed-memory-map)
    - [MAIN RAM](#main-ram)
    - [AUX RAM](#aux-ram)
  - [The program's memory](#the-programs-memory)
- [The fast form](#the-fast-form)
  - [Program header](#program-header)
  - [The variable declaration table (the "stub")](#the-variable-declaration-table-the-stub)
  - [DEFINT](#defint)
  - [A line](#a-line)
  - [Tokens](#tokens)
  - [`LIST` spacing](#list-spacing)
  - [Line numbers: `GOTO`, `GOSUB`, `THEN n`, `ON..GOTO/GOSUB`, `ONERR GOTO`, `RUN n`](#line-numbers-goto-gosub-then-n-ongotogosub-onerr-goto-run-n)
  - [DATA](#data)
- [The runtime](#the-runtime)
- [Stub services](#stub-services)
- [ASOFT2.SYSTEM (ProDOS only, no BASIC.SYSTEM)](#asoft2system-prodos-only-no-basicsystem)
  - [ProDOS shell commands](#prodos-shell-commands)
  - [Relocatable commands](#relocatable-commands)
  - [`SHELL` statement](#shell-statement)
- [DOS and BASIC.SYSTEM](#dos-and-basicsystem)
- [Tests](#tests)
- [Benchmarks](#benchmarks)
- [Stages](#stages)
- [Open questions](#open-questions)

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

### Installed memory map

This is the layout when `ASOFT2.SYSTEM` reaches the `>` shell prompt. Address ranges are inclusive. Sizes count whole
pages where the [installer](../src/system/relocator.asm) copies or reserves them. Image sizes come from the end
symbols in the `build/asoft2.sym` file generated by `pnpm --filter applesoft2 build`.

#### MAIN RAM

| Address range   | Bytes | Contents                                              |
| --------------- | ----: | ----------------------------------------------------- |
| `$A400-$A4FF`   |   256 | Kernel reservation table (32 eight-byte records)      |
| `$A500-$ABFF`   | 1,792 | The ProDOS shell (`SHELL`)                            |
| `$AC00-$ACFF`   |   256 | The shell's command arguments                         |
| `$AD00-$B5FF`   | 2,304 | Resident kernel and memory service (`RESIDENT`)       |
| `$B600-$B7FF`   |   512 | Shared directory, `VAL` and string scratch. Alias expansion runs here on shell reentry. |
| `$B800-$BBFF`   | 1,024 | ProDOS file I/O buffer                                |
| `$BC00-$BCFF`   |   256 | The shell's quit and file-read helpers, the main/aux crossing (`STUBHELPERS`) |
| `$BD00-$BDFF`   |   256 | Entry stub and service dispatcher (`STUB`)             |
| `$BE00-$BEFF`   |   256 | Stub variables, service table and pending input (`STUBDATA`) |

The main RAM ranges above cover 6,912 bytes. The installer copies 5,120 bytes of shell, kernel and stub
pages in the instrumented build. It initializes the reservation table separately and sets the initial
HIMEM boundary at `$A400`. The instrumented kernel ends at `$B5FF`.
On each launch, BASIC requests three contiguous MAIN pages through `MemoryOp::AllocMem` and binds
the runtime to the returned address. `MEM MAP` shows this second MAIN claim under the same owner.
In ascending address order,
they hold the runtime workspace, the expression stack, and the `FOR` and `GOSUB` control stack. BASIC registers the
regions with the VM on entry and removes them on exit. The workspace page sets the upper limit for the BASIC heap and
binary loads while BASIC is active.
The installer marks the stub's helper, code and data pages at `$BC00-$BEFF` in the ProDOS bitmap, and copies them to
aux RAM too, for the crossing between main and aux (`AUXENTERADDR`/`AUXLEAVEADDR`). It also disconnects
`/RAM` (ProDOS 8 Technical Note #10): its volume is the aux 64K, which BASIC and EDIT use. ProDOS's global page starts
at `$BF00`. The system file loads at `$2000` and can be overwritten after startup, for example
when `HGR` clears hi-res page 1.

#### AUX RAM

| Address range | Bytes | Contents                                                   |
| ------------- | ----: | ---------------------------------------------------------- |
| `$0067-$0068` |     2 | `TXTTAB` pointer, initialized to `$0801`                    |
| `$00B1-$00C8` |    24 | `CHRGET` routine                                           |
| `$00C9-$00CD` |     5 | Random seed                                                |
| `$0800-$BBFF` | 46,080 | The running aux command's (`EDIT.AUX`)                    |
| `$BC00-$BEFF` |   768 | The stub's pages, copied from main: the crossing runs from both |
| `$D000-$DFFF` | 4,096 | Runtime (`RUNTIME`), language card bank 1                  |
| `$D000-$D6FF` | 1,792 | `LIST` statement parser and fast-form lister (`LISTER`), language card bank 2 |
| `$D700-$DAFF` | 1,024 | `ALIASES` file cache, language card bank 2                 |
| `$DB00-$DBFF` |   256 | Alias input save page, language card bank 2               |
| `$DC00-$DCFF` |   256 | BASIC runtime API dispatcher, language card bank 2        |
| `$DD00-$DEFF` |   512 | Alias expansion code (`ALIASOVERLAY`), copied to `$B600` to run, bank 2 |
| `$DF00-$DFFF` |   256 | VM memory map region names ([`MAPNAMES`](../src/system/segments.asm)), bank 2           |
| `$E000-$F7FF` | 6,144 | Runtime continued, shared language card area               |
| `$F800-$FFFF` | 2,048 | Monitor copy from ROM, including vectors                   |

The installer copies the monitor, the alias overlay and the region names. BASIC installs its runtime, lister and API dispatcher on first use.
The runtime calls the lister through the stub (`callTo` with `MAP_LC2`), which selects bank 2 and restores bank 1 on return. During execution,
the runtime also uses AUX zero-page workspace and the AUX hardware stack at `$0100-$01FF`. The stub copies the monitor's zero-page state
at `$0020-$0039` between MAIN and AUX on entry and exit.

The BASIC build writes `RUNTIME`, `LISTER` and `RUNTIMEAPI` to `BIN/BASIC.LC`.
On first use, BASIC checks the image version, copies the runtime to bank 1 and the lister and API dispatcher to bank 2, then seeds the aux zero page.
BASIC and EDIT use `BASIC_RUNTIME_COMPONENT` to identify the installed ABI version in the kernel's component registry.
Install ASOFT2.SYSTEM, BASIC, BASIC.LC and EDIT from the same build.
BASIC sets the stub's `LCVECTORADDR` before entering the runtime for RUN, CONT or LIST, including after a cached installation.
BASIC publishes the memory a disk command may load into as `LOADBASE` and `LOADTOP`, qualified by `resident::LOADMODE`
(`LM_BOUNDED` once they are valid, `LM_STRICT` while BASIC invokes a shell command). The system's VM memory map labels
live in the `MAPNAMES` segment in bank 2. BASIC registers its runtime and lister labels when it installs them.
Each BASIC invocation installs an output hook for shell commands issued by a running program. The runtime
uses an aux zero-page pointer for array scratch space, numeric temporaries, and saved `ONERR`, `RESUME`, and
`CONT` state. BASIC patches the runtime's high operand bytes for the remaining workspace fields and both stacks.

The public runtime entry at `$F7F3` is visible in both auxiliary language-card banks. Calls use `JSR` followed by a function
byte and a parameter-block address. Callers select aux zero page, aux stack and LC RAM, and mask interrupts before entering.
`BasicRuntimeCall::ListText` takes the addresses of a compiled program and a character sink in main RAM.
The complete calling convention is in `src/includes/basic.abi.asm`.
The linker appends those patch addresses to
`BIN/BASIC` after the shell's relocation table.

### The program's memory

`LOAD` and `RUN` load the fast-form program into MAIN at its file's load address within `$0801-$7FFF`.
Variables and arrays grow upward from `$8000` by default, and the string heap grows downward from the BASIC workspace (`HIMEM:`).
`LOMEM:` moves the variable banks and `HIMEM:` can lower the heap's upper bound.

## The fast form

Built from the standard form's token stream, so the tokenizer's quirks (spaces dropped, keywords found inside names,
`?` for `PRINT`) live in one place: the tokenizer. **The compiler never re-reads source text.**

### Program header

| Offset | Size |                                                               |
| ------ | ---- | ------------------------------------------------------------- |
| 0      | 2    | Magic/version `$A2 $08`                                       |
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

From a declaration such as `DEFINT A-C,X` onward in source order, an unsuffixed variable whose first letter
is in the declared ranges uses the integer slot. For example, `A` and `A%` share a slot, and `DIM C(3)` uses
the integer array `C%`. A `DEF FN` parameter keeps its real type.

`DEFINT` takes effect at compile time. The compiler assigns variable slots in source order, so a branch that
skips the declaration has no effect on the types. Standard Applesoft input represents it as `DEF` followed
by `INT`. The compiler emits a single `DEFINT` statement token followed by the letter ranges so `LIST` can show the
declaration. The runtime skips those bytes. `LIST` also prints integer variables with their `%` suffix based
on their slot class.

One option is to move declarations into a separate listing table. The compiler would record each declaration's
line number, position within the line, and letter ranges. `LIST` would merge those entries with the executable
statements in source order, and the runtime could drop its `DEFINT` handler. A line containing only a
declaration would keep its line header so it remains a valid branch target. Removing an inline declaration
would also need to preserve statement boundaries and the behavior of `IF ... THEN`.

### A line

| Size |                                                     |
| ---- | --------------------------------------------------- |
| 2    | Address of the next line (absolute; 0 for the last) |
| 2    | Line number                                         |
| n    | Statements, separated by `:` ($3A), ended by $00    |

The next-line address is **the** way to the next line: no scan for the $00, which can appear inside a number's bytes.
So the false `IF` is "go to the next line" with no search. A `REM` keeps its token and its text, as typed, wherever it
is (a statement's start, after `:` or after `THEN`): the text runs to the line's $00, is ASCII (bit 7 clear) and holds
no $00. In source files, indented, unnumbered rows after a `REM` continue the comment. The tokenizer joins them
with carriage returns ($0D), and those continuation bytes can extend the line past the 239-byte opening row limit.
The runtime never reads the comment text because `REM` goes to the next line through the link. A line that starts with `REM`
starts with a $00 before it: the runtime takes it for an empty line and goes to the next one without a dispatch, and
`LIST` skips that $00.

### Tokens

The compiler translates ROM tokens to the fast keyword numbers in [fast-keywords.json](../src/lib/fast-form/fast-keywords.json).
Statements and functions each occupy a contiguous range in their dispatch tables. The arguments to `&` keep their
ROM tokens for the machine-code handler. Version 7 changes the operand markers, version 8 keeps a `REM`'s text.
Recompile older files from BASIC source.

The operand markers are:

| Token           | Followed by      | Meaning                                                                   |
| --------------- | ---------------- | ------------------------------------------------------------------------- |
| $EC             | 1 byte           | Integer constant 0-255                                                    |
| $ED             | 1 byte           | Hexadecimal constant $0-$FF                                               |
| $EE             | 2 bytes (lo, hi) | Integer constant 256-65535                                                |
| $EF             | 2 bytes (lo, hi) | Hexadecimal constant $100-$FFFF                                           |
| $F0             | 5 bytes          | Real constant, the ROM's float                                            |
| $F1             | length, bytes    | String literal, with its length (the quotes dropped)                      |
| $F2 / $F3 / $F4 | 1 byte           | Simple REAL / INT / STR variable, by slot                                 |
| $F5 / $F6 / $F7 | 1 byte           | Array (REAL / INT / STR) by slot; `(` and the subscripts follow as tokens   |
| $F8             | 1 byte           | `FN` name (after `FN` or `DEF FN`), by slot                                 |
| $F9             | class, 2 bytes   | Reserved for a variable or array whose slot is above 255                   |

A negative number is the unary minus token and the constant. In compiled expressions, `$0` through `$FFFF`
represent the same numeric values as decimal 0 through 65535. `LIST` uses each constant's marker to choose decimal
or hexadecimal and prints hex in uppercase with no leading zeros. Line numbers and branch targets use decimal.
The host compiler handles hexadecimal expressions. `DATA` retains its existing syntax.

`LIST` reconstructs keywords from its own table, variables from the declaration table, and numbers from binary
constants. In a `REM`, it starts a new screen row at each carriage return and expands tabs to eight-column stops.
The fast form discards variable name characters past the second
and the original spelling of numbers.

### `LIST` spacing

The lister attaches a function's opening parenthesis in listings such as `LOG(I)`, `LEN(A$)`, `TAB(3)`, and `SPC(2)`.
In implicit assignments, `LET`, `FOR`, and `DEF FN`, it omits the space before the assignment's `=`, as in `G= 0`.
Comparisons keep their spaces, as in `IF G = 0`. Lines wrap at column 33 with an indent of 5.

Adding a space after every `:` is planned.

### Line numbers: `GOTO`, `GOSUB`, `THEN n`, `ON..GOTO/GOSUB`, `ONERR GOTO`, `RUN n`

The token is followed by **address (2) + line number (2)**: the address to jump to, the number for the
errors (`?UNDEF'D STATEMENT IN`, `ONERR` with `ERRLIN`, `RESUME`). `ON x GOTO a,b,c`: the commas stay, each target
is 4 bytes. `THEN n` is compiled as `THEN GOTO` + the 4 bytes (an address's first byte could be any token). A line that does not exist keeps address $0000: `?UNDEF'D STATEMENT` is raised **when the statement
runs**, not when compiling (it is what the ROM does).

### DATA

Each `DATA` token is followed by the two-byte address after its items, then a stream of typed items ending in
`$00`. The DATA table stores the address of the first item and the source line number for each statement in program
order. A zero word ends the table. `RESTORE` returns to the first table entry.

| Kind | Payload |
| ---- | ------- |
| `$01` | Empty field |
| `$02` | Unquoted text, length followed by bytes |
| `$03` | Overflowing numeric field, length followed by its text |
| `$04` | Invalid field, length followed by its text |
| `$EB` | Unsigned byte |
| `$ED` | Five packed real bytes and the unrounded guard byte |
| `$F5` | Quoted string, length followed by bytes inside the quotes |

Numeric `READ` loads the binary value directly. Both `LIST` and string `READ` format numeric fields from those same
bytes. For example, `0012` lists and reads as `12`. Quote a field as `"0012"` to preserve its spelling in a string read.
Recompile older fast files to use this format.

## The runtime

- **Statement loop**: fetch a token, jump through a 53-entry table (two byte tables lo/hi, `core/dispatch.asm`; the 25 functions have their own). `:` and line ends
  fall out of the loop. `CURLIN` ($75/$76) is set at each line, as programs read it.
- **Expressions**: the ROM's algorithm (precedence by operator priority, floats in FAC/ARG, temporaries on a stack),
  fed by the markers above: a constant or variable is _loaded_, not parsed or searched.
- **Floating point**: the ROM's 5-byte format and **its algorithms** (the rounding byte, the truncations), ported
  from `tools/applesoft.traps.ts`, which is already checked against the ROM. `PRINT 1/3`, `2^.5`, `STR$`, `VAL`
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
  TXTPTR $B8, the ROM's FRMNUM, CHKCOM, GETADR entries): a shim table at those addresses. An Applesoft2 `&` routine
  returns with `A = 0` on success or an `ERRNUM` code in `A` to raise a BASIC error.

Machine-code extensions can look up a workspace field with `JSR $BD00` followed by `.db $01`
(`Service::Workspace`). Pass the workspace selector in `Y`. The service returns the address of a two-byte
pointer in `A` (low) and `X` (high) with carry clear. An unknown selector or an empty handler slot returns carry set.
The call leaves the memory banking unchanged. Selectors 1–4 refer to auxiliary zero page while the runtime is active.

| Selector | Pointer stored at the returned address |
| -------: | -------------------------------------- |
| 0        | Current variable banks base (`LOMEM`)  |
| 1        | Fast-form program header               |
| 2        | Integer bank                           |
| 3        | String bank                            |
| 4        | Array bank                             |

`JSR $BD00` followed by `.db $03` (`Service::CallMain`) takes a native routine's address in A/X.
From the aux runtime it calls the routine with main zero page, main stack and ROM mapped. The routine can
enable ProDOS interrupts during playback. It returns with `RTS`; Applesoft2 masks IRQs before restoring
the aux runtime. Carry is clear on return, or set if called from the main environment. The callback's
registers are not returned.

## Stub services

A service is called by its id: `JSR $BD00` followed by the id byte. The stub's dispatch table has 28 slots
(`stub::MAX_SERVICE_COUNT`, `src/system/stub/data/dispatch-table.asm`); nobody chooses or knows a slot, the dispatcher
looks the id up. Ids `$80-$FF` are the shell's and the kernel's own (`ShellService`, `KernelService`), installed with
the table. Ids `$01-$7F` are for the commands and extensions, and `0` marks a free slot. An unknown id returns carry set.
Kernel services require binary mode (D clear) on entry. The stub preserves the caller's flags on entry to
the selected handler, so callers must leave decimal mode before invoking a kernel service.

A command registers a service with `JSR $BD06`, `A/X` (low/high) pointing to a four-byte `ServiceDescriptor`: the id,
the handler address (little-endian) and a banking byte. Registration takes place with main zero page and stack selected.
It takes the first free slot and returns carry set if the id is out of the commands' range or already offered, the
handler address is zero, or no slot is free.

The banking byte selects the mapping for the handler and the bank to restore on return.

| Value | Mapping for the call | Return mapping |
| ----: | -------------------- | -------------- |
| `$00` | Keep current mapping | Keep mapping left by the handler |
| `$40` | Language-card bank 1 | Bank 1 |
| `$80` | ROM                  | Bank 1 |
| `$C0` | Language-card bank 2 | Bank 1 |

Set bit 1 (`$02`) to select bank 2 on return with any of these mappings.

`ShellService::Call` (the `callTo address, flags` macro in `src/includes/shell.intf.asm`) calls a routine with no slot:
the address and the banking byte follow the id inline, and the registers reach the routine as the caller set them.
The runtime reaches the lister and the ROM's routines this way.

`KernelService::GetRamInfo` (the `getRamInfo` macro in `src/includes/kernel.intf.asm`) returns a read-only pointer in
`A/X` to the resident RAM inventory. Call with main RAM, zero page and stack selected. Carry is clear on success
and set if the service is unavailable. The block starts with the little-endian total in KiB, including main RAM,
followed by a 32-byte bitmap of the auxiliary `$C073` selectors. Selector `n` is bit `n & 7` of byte `n >> 3`.
Each physical bank is represented by its lowest selector, so a caller can find gaps or group adjacent set bits
into ranges. The bitmap describes installed memory. Applesoft2 uses auxiliary bank 0, and callers must account for
any other software using the expansion banks before writing to them. Commands that switch banks must reselect
bank 0 before returning to Applesoft2.

Nested commands can call services registered by their parent. When a disk command returns, even with a
nonzero status, the shell clears the slots owned by that invocation. BASIC registers `Workspace`, `RomGet` and
`CallMain` (`src/shell/commands/basic/services.asm`).

## ASOFT2.SYSTEM (ProDOS only, no BASIC.SYSTEM)

Decision: for now Applesoft2 targets **ProDOS alone**. No BASIC.SYSTEM, no DOS 3.3: the section "DOS and BASIC.SYSTEM"
below is parked (it matters again if we ever sit under BASIC.SYSTEM). What we ship is one ProDOS system program,
`ASOFT2.SYSTEM` (file type `$FF`), assembled and linked with tsAsm from `src/system/asoft2.yaml` (its sources in
`src/system/`), which ProDOS starts like any `.SYSTEM` file: loaded at `$2000`, run with the MLI at `$BF00` ready.

What it holds and does:

- **The image**: the relocator (this file's code, at `$2000`), then the payloads it installs: the stub (the
  `STUBHELPERS`, `STUB` and `STUBDATA` segments), the shell and the resident kernel (`SHELL`, `RESIDENT`), the alias
  overlay (`ALIASOVERLAY`) and the memory map's region names (`MAPNAMES`). The BASIC command ships separately as
  `BIN/BASIC`, its runtime and lister as `BIN/BASIC.LC`.
- **Start**: checks the machine (an enhanced //e or //c with 128K), installs the stub and the payloads (below), marks
  the stub's pages in the ProDOS `BITMAP`, then opens the `>` shell prompt. A program runs from BASIC: `BASIC RUN NAME`.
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
   stub also handles `ALTZP` switches.
2. **Where the stub goes**. The relocator reserves the stub at `$BC00–$BEFF` using ProDOS's bitmap. The first page holds shell
   helpers, the second holds the entry stub and dispatcher, and the third holds the stub variables and service table.
3. **`$0300-$03FF` vectors**: ProDOS sets `$3D0` (warm start) and `$3F0-$3FF` (BRK, RESET, `&` at `$3F5`, the
   interrupt vector): the `&` shim must live with them.
4. **Interrupts**: ProDOS's interrupt dispatcher is in the main card; with the card (or `ALTZP`) switched, an IRQ
   during the runtime must find a handler: the relocator installs a ProDOS interrupt handler (`ALLOC_INTERRUPT`) that
   is in main RAM and restores our state, or the runtime runs with interrupts masked outside the stub.
5. **The file's origin**: a `.SYSTEM` file runs at `$2000`, and the relocator moves the payloads out (the runtime into the
   card, the stub up): the image is bigger than `$2000-$9600`? (it is ~11K plus the relocator: it fits below `$9600`).

**Step 1, done** (`src/system/relocator.asm`, `src/system/asoft2.yaml`; tests `applesoft2System.test.ts`): ProDOS uses the whole
main card (both banks of `$D000`, `$E000-$FFFF`: kernel, drivers, interrupt handlers), so point 1 is settled as (a):

- The runtime and the monitor's copy go to the **aux language card** (bank 1). The stub entry is at `STUB = $BD00`.
  The relocator checks all three stub pages in the BITMAP, marks them as used, and copies them into main RAM.
- The stub switches `ALTZP` on entry (the aux zero page, stack and card), `SEI`, and back on exit (`PLP`). The monitor's
  zero page `$20-$39` (window, cursor, CSW, KSW) is copied in and out; the rest of the aux zero page is the runtime's
  and lasts between calls (CONT). Programs' `PEEK`/`POKE` of the zero page and the stack see the aux ones.
- The relocator gives the aux zero page what no ProDOS start leaves there: the ROM's CHRGET (`$B1-$C8`), the seed
  (`$C9-$CD`), TXTTAB. A machine without the aux 64K or the enhanced ROM is refused.
- Not yet: running a program (prompt, `RUN`), the MLI through the stub (an MLI call with `ALTZP` on reaches the aux
  card: every file statement goes through a stub entry), interrupts (masked while the runtime runs), `$3F5` `&`.

From the workspace root, `pnpm --filter applesoft2 build` writes `ASOFT2.SYSTEM` and the disk commands to `packages/applesoft2/build/`. Following
tsAsm's `examples/asoft2`, `src/system/segments.asm`
defines the segments (each assembled at its run address), `src/system/asoft2.asm` includes the parts, each in its namespace; `src/system/asoft2.linker.asm` writes the file and each image's address in the relocator's table (`t_*`);
the test puts it on a ProDOS disk (`send_file`, type
`$FF`, `NAME#ff2000`) and boots it in the emulator (the `vm6502` MCP tools), then runs the corpus through it. The
headless tests of the runtime keep their own loader (`installRuntime`) until the system program replaces it.

**Step 2, done** (`src/shell/shell.asm` and `src/shell/commands/basic/cli/basic.asm`; tests in `applesoft2System.test.ts`): the command lines.
The relocator installs the resident kernel and shell at `$AC00` and opens the `>` prompt. The shell relocates
`BIN/BASIC`, which opens the `]` prompt and supports `LOAD`, `RUN`, `CONT`, `LIST`, `PR#`, `SHELL`, `HELP`, `EXIT`, and `QUIT`.
Both prompts use the monitor's `GETLN` and share the ProDOS file I/O buffer at `$B800`. See the
[installed memory map](#installed-memory-map) for the resident code and buffers.

- `BASIC` starts a fresh session each time: it forgets the program a previous session loaded, and runs its arguments as
  the first line (`BASIC RUN DEMO`).
- `RUN` loads a **fast-form file** at the address in its ProDOS auxiliary type, checks the magic and version (`$A2 $08`), and calls
  the stub. `pnpm bas2tok --fast` defaults to `NAME.fast#f10801` (ProDOS type `$F1`, auxiliary type `$0801`).
  Use `--fast-address` to set a different address. A program lives in
  `$0801-$7FFF`. A file ending exactly at `$7FFF` fits. The kernel reserves every page touched before
  reading. An oversized file, a reservation conflict or a full table produces `PROGRAM TOO BIG`.
  If the load fails before READ, the previous program and its `CONT` state survive. A failed transfer,
  a close error after READ or an invalid fast-form header invalidates that program. Back at the
  prompt the text mode is restored.
- Also `LOAD "path"` (a fast-form file into memory), `RUN` alone (the loaded program), `LIST [range]` (the loaded program, listed
  back from the fast form by the runtime's own `LIST`, implemented in `src/shell/commands/basic/runtime/lister/lister.asm`).
- Compile BASIC source on the host. At the `]` prompt, `CONT` resumes a program paused by `STOP` or Ctrl-C, and
  `SHELL command` runs a shell command from the same prompt.
- **Commands from a program**, the DOS way: `PRINT CHR$(4);"BLOAD X,A$6000"`. While a program runs, `CSW` points at the command line's
  `HOOK`: output goes through to the real one, except a CTRL-D and what follows up to the CR, which is a command. It runs in
  the main world (`CALLMAIN`: the stub's way out and in again: main zero page, stack and ROM, the monitor's zero page copied both
  ways), so the MLI works; the command's own output goes through the hook. BASIC takes `RUN` and `PR#` (the hook keeps
  up with the new output); its other prompt commands (`LOAD`, `LIST`, `HELP`, `SHELL`, `CONT`, `EXIT`, `QUIT`) report
  `NOT FROM A PROGRAM`. Any other line goes to the shell (`ShellService::Execute`): built-ins, aliases, `BIN` commands.
  At the `]` prompt, an unknown command is a `SYNTAX ERROR`: use `SHELL`.
  `RUN X` from a program is a chain: it loads `X` and flags `CHAIN`; the hook then drops the runtime's stack to `SP0` (an error's way out)
  and the command line's RUN loop starts `X` (variables are cleared, as a RUN does). The runtimes never nest. If `X` cannot be loaded the
  message is printed and the program goes on.
- Programs use `SHELL` or the output hook for ProDOS access.

### ProDOS shell commands

`ASOFT2.SYSTEM` starts at the `>` prompt. `BASIC` loads `BIN/BASIC` from disk and opens the `]` prompt.
`EXIT` (or `QUIT`) at the `]` prompt returns to the shell. The runtime stays installed in the aux card, but the next
`BASIC` starts a fresh session. The shell uses the startup ProDOS prefix's volume for `/VOLUME/BIN` lookup. If the
prefix is empty at startup, `CD /VOLUME` supplies the volume. Once set, the command directory stays fixed for
the session. Built-in names take precedence over disk files. Disk command names are looked up in uppercase
and are limited to one ProDOS filename component.

- `CD [path]` and `PREFIX [path]` read or change the working prefix. Use `CD /` or `PREFIX /` for the
  root of the current working volume. If the prefix is empty, supply a volume name with `CD /VOLUME`.
- `CATALOG [-l] [path]` lists a directory from the shell. Use `-l` before the path to show the ProDOS type mnemonic, decimal byte length, and modification time on one row per entry. The 40-column format uses `YYMMDD HH`; wider displays show `YYYY-MM-DD HH:MM` and the hexadecimal auxiliary type. Directory names end in `/` and their size and auxiliary type fields are blank. An unset date appears as `-`, and unrecognized type codes appear in hexadecimal. If you omit the path, it lists the current prefix. Copy `BIN/CATALOG` as `BIN/CAT` for the short name.
- `MD path` creates one ProDOS subdirectory under an existing parent. Use an absolute pathname or a pathname relative to the current prefix, optionally in double quotes.
  A regular file produces `NOT A DIRECTORY`. An incomplete directory produces `DIRECTORY STRUCTURE DAMAGED`.
  The shell prints a nonzero command exit status for either case and for ProDOS read or close failures.
- `TYPE path` displays a text file, optionally in double quotes. Bit 7 is ignored, CR ends a line, and the other control characters are skipped. Space pauses and any key resumes, ESC or CTRL-C stops. A directory produces `NOT A FILE`.
- Install `BIN/BLOAD` and `BIN/BRUN` from the same build as `ASOFT2.SYSTEM`. The kernel places both command images.
  Run `BLOAD -h` or `BRUN -h` to display usage.
  `BLOAD "path"[,A addr]` reads a ProDOS binary at its auxiliary type address or at the supplied address.
  The address can be hexadecimal (`$hex`) or decimal. The complete file must fit from `$0300` up to
  the byte before BASIC’s workspace while BASIC is active, or through `$A4FF` at the shell.
  Every page touched must also be available. For example, a load crossing into the text screen
  (`$0400–$07FF`) fails before any file bytes are written. Empty files are rejected.
  The binary can reuse the loader’s own command area after control passes to the stub.
  `BRUN` calls the binary with its pages reserved, so nested shell commands respect the running image.
  On return the bytes remain in RAM, but a later load can overwrite them.
- `PR# slot` routes output to a slot. Slot `0` restores screen output. BASIC also has its own `PR#` statement.
- `CLS` and `HOME` clear the screen.
- `COLS 40` and `COLS 80` switch between 40 and 80 columns through the 80-column firmware in slot 3.
- `ECHO text` prints its arguments.
- `EDIT` opens a full-screen editor in 80 columns (`COLS 80` first). Its code, `BIN/EDIT.AUX`, runs in aux RAM. From the
  BASIC prompt, open `EDIT` without a filename and press Open-Apple S to compile the text into MAIN memory.
  If the program would overlap a reserved page, `OUT OF MEMORY` leaves the previous program intact.
  See [the editor plan](../src/shell/commands/edit/PLAN.md).
- `MON` runs the ROM monitor behind a `*` prompt of its own. It reads each line itself, then:
  - a line that starts with `!` goes to the shell (`*!CATALOG`);
  - `Q` alone returns to the shell;
  - a line with a character the monitor should not see gets a beep and is dropped: Ctrl-B and Ctrl-C (the ROM's
    BASIC), `!` (the enhanced //e's mini-assembler), `W` and `R` (the cassette), and any character that is not one
    of the monitor's commands;
  - any other line, upper-cased, goes to the monitor's line parser (`$FF70`) with a Ctrl-Y in place of its Return.
    The monitor's USR command (Ctrl-Y, `JMP $3F8`) comes back to `MON`, which does what the Return does (`BL1`,
    `$FE00`: show `300.301`) and gives its prompt again. Ctrl-Y alone acts as an empty line.

  `MON` hooks no input or output vector, so Ctrl-K (`IN#`) and Ctrl-P (`PR#`) work as in the ROM monitor. It sets
  `$3F8` for its USR command and restores it on exit. Its limits:
  - The mini-assembler is not available.
  - A program run with `G` that never returns keeps the machine. One that ends in a `BRK` lands at the ROM monitor's
    own prompt: Ctrl-Y there comes back to `MON`, as `$3F8` still points to it.
  - The allowed characters are the enhanced //e's monitor commands. A ROM that lacks one of them takes it as an error
    and goes to its own prompt: Ctrl-Y comes back.
  - A line of 255 characters is dropped: no room is left for the Ctrl-Y.
- Numeric arguments (`BLOAD`/`BRUN` addresses, `COLS`, `PR#`, BASIC's `LIST` range) accept decimal or `$`-prefixed hexadecimal.
- `ALIAS [NAME[=COMMAND] | -D NAME]` lists, looks up, sets, or deletes aliases in
  the startup volume's root `ALIASES` text file. The shell loads the file on the first
  alias lookup and invalidates the 1 KiB cache when the editor (`BIN/ALIAS`) runs. It expands one
  command word before disk command lookup at the shell prompt or through BASIC's
  `SHELL` statement, and retains the argument tail.
- `MEM` shows installed RAM and expansion bank ranges. `MEM MAP` lists live reservations, including
  MEM itself. From BASIC, use `SHELL MEM MAP`. Page ranges are inclusive hexadecimal values and sizes
  are decimal bytes. `LC1` and `LC2` identify the two language-card windows, `LC*` their shared upper
  memory. `ALL` covers an entire expansion bank. Unlisted memory may still be in use.
- `HELP` lists built-in shell commands, and `QUIT` returns to ProDOS.

A command file is a ProDOS `CMD` (`$F0`) with auxiliary type `$0000`: every command is relocatable (below), and the
kernel reserves its pages below HIMEM. The commands are `BASIC`, `ALIAS`, `ECHO`, `CATALOG`,
`COLS`, `EDIT`, `MD`, `MEM`, `MON`, `TYPE`, `BLOAD`, and `BRUN`. A command finds the files next to it (`EDIT.AUX`) through the
`binDir` macro (`ShellService::BinDir`, `src/includes/shell.intf.asm`), which gives the shell's `BIN` path.

The loader rejects disk commands targeting the shared scratch buffer at `$B600-$B7FF`. A nested shell
call can overwrite all 512 bytes with the alias overlay. Commands using `CMD_SCRATCH` must preserve
any data they need across a shell call elsewhere.

The shell calls the entry point after closing the file. On entry, `A` holds the length of the argument tail and
`X`/`Y` hold its low/high address in a buffer separate from the monitor input buffer, which ProDOS can overwrite.
Bytes have bit 7 set, and the tail ends in `$8D`.
The shell skips spaces before the tail and preserves the remaining characters, including quotes and case.
`RTS` returns with status in `A`. Zero means success. The shell displays a nonzero status in hex.

Commands run with main zero page and stack selected and the monitor ROM mapped. They may use `$06`–`$07` as
scratch. Leave the stack balanced, the main banks selected, and BASIC state intact. The ProDOS I/O buffer at
`$B800` is available for the command's own file operations. Close those files before returning. See `src/shell/commands/echo/echo.asm`
for a complete command.

### Relocatable commands

A command with the aux type `$0000` has no address: the shell reserves two pages per ProDOS block below the current load limit.
It then reads and patches the file. These commands use tsAsm
relocatable segments (`reloc: true`). The assembler records a fixup for each address it writes. The linker scripts call
`WRITE_RELOC_COMMAND` from `src/includes/relocs.linker.asm` to write the header, code, and table:

```text
offset 0   BRK ($00)            ; the header: the code cannot run unrelocated (the shell checks it)
offset 1   version (1)
offset 2   .dw table offset     ; from the file's start: the size of the header and the code
offset 4   the code             ; the entry: the shell calls it (DEST + RELOC_HEADER)
...
table      the distance from one high byte of an address to the next (1 to 254), 0 at the end
```

The linker adds the header size to each internal address so it is relative to the file's start. At load time,
`RELOCATE` (`shell.asm`) checks that the table ends within the file and that every fixup falls within the code
before adding the load page to each byte the table lists. A fixup of an address
(`lda label`, `.dw label`) patches its high byte, one of a high byte (`lda #>label`) patches
itself, and `lda #<label` is left alone. Addresses outside the segment (the ROM's, the resident kernel's) are plain numbers with
no fixup. What tsAsm forbids in a relocatable segment is what cannot be relocated: `lda #label`, a branch to a fixed address,
a label as zero-page operand. The command's memory map region starts at the page it went to.

### `SHELL` statement

At the BASIC prompt, enter a command directly, for example `SHELL CD /VOL/WORK`.
The command takes the rest of the line, including embedded quotes and colons.
In a compiled program, `SHELL` takes a BASIC string expression.

`SHELL a$` and `PRINT CHR$(4);a$` send a command line through the same BASIC output hook. Both can run supported
built-ins and commands from the shell's `BIN` directory.

The host compiler uses the old `SHLOAD` token for `SHELL` and reserves names that start with `SHELL` because tokenized input
omits spaces. The statement sends CTRL-D, the string, and a CR through the output hook. The command dispatcher
looks up built-ins, aliases, and commands in `BIN`.
A failure in `SHELL` sets `ERR_SHELL` (253, `PEEK(222)`) after the shell's own message, which `ONERR GOTO` catches.
The CTRL-D form reports failures through the shell's output.
The line is parsed as `GETLN`'s: upper case.

- **The line**: the runtime copies the string to `IBUF` + CR and calls `EXEC` in the main world (`CALLMAIN`, as the CTRL-D
  hook does): the shell parses it as it parses a `GETLN` line. A bare `SHELL` is a syntax error (no sub-shell prompt).
  The loader rejects attempts to launch a second BASIC while the session is active.
- **Errors**: the status the command returns (a nonzero `A`) and the shell's own failures (not found, out of memory) are
  raised as a BASIC error, which `ONERR GOTO` can catch, not only printed as `MSGEXIT`.
- **Placement**: from BASIC, commands use whole free pages above the loaded program, variables, and arrays, and below
  the page containing the bottom of the string heap. They load at the top of that range. An image that cannot fit
  produces `?PROGRAM TOO BIG`.
- The kernel places relocatable images below live MAIN claims and clamps BASIC's upper limit to
  the current HIMEM page. It checks fixed images at their requested address. Commands can use
  `MemoryOp::AllocMem` with a nonzero page count in X and `MemorySpace::Main` in Y. On success
  A/X hold the handle (low/high) and Y holds the first page. The kernel chooses placement and
  releases the pages on command exit. On failure carry is set and HIMEM stays unchanged.
- `MemoryOp::AllocLargest` takes `MemorySpace::Main` in Y and grants the largest contiguous range
  eligible for automatic placement. Y returns the first page and A/X point to the read-only
  `MemoryRegion` containing the count and handle. The same ownership and cleanup rules apply.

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

- **Method.** Boot the disk (`tokenize` with `pnpm bas2tok --fast`, `send_file` the `NAME#fc0801` and the `NAME.fast#f10801`).
  ROM: from the first `NEWSTT` (`$D7D2`, TXTPTR `$0800`) to the next `GETLN` (`$FD6A`). Fast: from the stub's runtime entry in that build
  (`$BD00`) to the instruction after the command line's call (`$A1FD`). Per section: `bench2.bas` has a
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
    4. _Done_: the float library (`src/shell/commands/basic/runtime/float/float.asm`), ported from `tools/applesoft.traps.ts` (instruction by instruction, the
       ROM's zero page: FAC `$9D`, ARG `$A5`, FACEXT `$AC`): the moves (`MOVFM`, `MOVMF`, `MOVFA`, `MOVAF`, `CONUPK`,
       `ROUND`), `FADD`/`FSUB`/`FMULT`/`FDIV` (and their T entries), `MUL10`, `DIV10`, `FLOAT`, `GIVAYF` (16 bits),
       `QINT`, `INT`, `SGN`, `FCOMP`, `NEGOP`, then `FIN` (text to float, read through the ROM's CHRGET at `$B1`) and
       `FOUT` (float to text at `$0100`), both from the ROM's code. Checked against the ROM on the same inputs
       (`applesoft2Float.test.ts`: the zero page, A and the text compared after each routine, every pair of 33 values).
       Hooked to the statements in step 5. The runtime is now 5.4K (4.3K before step 5): the test programs sit at `$A000`.
    5. _Done_: reals in the language. The REAL bank, constants and variables in expressions, `LET` of a
       real (an integer variable takes the floor of a real, as the ROM's: `?ILLEGAL QUANTITY` beyond 16 bits), mixed
       integer/real arithmetic (two integers stay integers; a result that does not fit, a division with a remainder or
       a real on either side go to the floats, the ROM's `FADDT`..`FDIVT`), comparisons, `AND`/`OR`/`NOT` and `IF` on
       reals, `FOR`/`NEXT` on a real variable (a 17-byte frame; `FOR I%` stays accepted, the ROM says `?SYNTAX`),
       `PRINT` of any number (`FOUT`), `,` (the tab zones), `TAB(` and `SPC(`, and the functions `SGN`, `INT`, `ABS`
       (a function's argument is an `EVAL` nested in the expression stack: `BASE`). The expression stack's entries are
       8 bytes (31 deep). Tested against the ROM's Applesoft on the same programs (`runRom`, with a random
       expressions test); A constant above 32767 is a real.
    6. _Done_: `^` and the other numeric functions: `SQR`, `RND`, `LOG`, `EXP`, `COS`, `SIN`, `TAN`, `ATN`
       (`src/shell/commands/basic/runtime/float/mathfn.asm`: the ROM's `FPWRT`, the polynomial evaluation and its constants, disassembled from the ROM,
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
       restores it (`?UNDEF'D FUNCTION`). `LIST [n][-|,][m]` lists the fast form with the spacing described above.
       The program resumes after listing. Known: `DEF FN A$`/`A%` give `?SYNTAX ERROR`. The runtime is 9.8K (the tests
       put it at `$4000`).
    9. _Done_: `DATA`/`READ`/`RESTORE`, `INPUT`, `GET`. `READ` walks compiled records via the header's DATA table
       (binary numbers, quoted or plain strings, empty items, `?OUT OF DATA`);
       `INPUT` and `GET` use the monitor's `GETLN`/`RDKEY` (the `?`/`??` prompts, `?REENTER`, `?EXTRA IGNORED`), their
       strings copied into the heap. Tested against the ROM (keys typed through the keyboard device). Known: `GET` of a
       letter into a number is `?SYNTAX ERROR`; The runtime is 10.6K.
    10. _Done_: the text and lo-res statements through the monitor (`HOME`, `TEXT`, `GR`, `NORMAL`, `INVERSE`, `FLASH`,
        `COLOR=`, `PLOT`, `HLIN`, `VLIN`, `HTAB`, `VTAB`), the hi-res ones through the ROM's graphics routines (`HGR`, `HGR2`,
        `HCOLOR=`, `HPLOT` and `HPLOT TO`, `DRAW`, `XDRAW`, `ROT=`, `SCALE=`), `POKE`/`CALL`/`WAIT`/`&`/`PR#`/`IN#`/`POP`,
        `PEEK`/`USR`/`PDL`/`POS`/`SCRN(`: the ROM's ranges and errors, tested against it (the hi-res by hashing the
        screen memory). The ROM's graphics state is its zero page (`$E0-$EA`, `$F9`): the runtime's own bytes there
        moved out (TYPE, V0-V2, PTR, DST, DCLS to `$CE-$D6`, INTB to `$6F`, SP0 to `$71`; see `src/shell/commands/basic/runtime/core/defs.asm`), so a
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
        2. _Done_: `Ctrl-C` polls `$C000` before each statement and clears the strobe at `$C010` only for Ctrl-C.
           A `GET` already waiting for a key also breaks on Ctrl-C. The statement check takes 8 cycles when
           execution continues, measured in the emulator. `ONERR`
           receives `ERRNUM` 255 and the interrupted line, and `RESUME` executes the pending statement. Otherwise,
           the runtime prints `BREAK IN n` and `CONT` at the prompt starts at that statement. `CONT` is also available
           after `STOP`, where it starts at the following statement.
        3. The ROM's errors not raised yet: `?NEXT WITHOUT FOR` in every case (a `NEXT` of another variable, inside a
           `GOSUB`), `?RETURN WITHOUT GOSUB`, `?OUT OF MEMORY` (control stack full, banks against the heap),
           `?SYNTAX ERROR` of a statement written wrong, `?UNDEF'D STATEMENT` for `RUN n`; the known differences of
           steps 7-9 (`IF "A" THEN`, `GET` into a number, `DEF FN A$`). One test per message, against the ROM.
        4. _Done_: `HIMEM:`, `LOMEM:`, `CLEAR` (each clears the variables, as the ROM's; the defaults come back at each `RUN`). Left:
           `SPEED=`, `TRACE`/`NOTRACE`, `NEW`, `RUN`, `LOAD`/`SAVE`
           hooks (the (verify) items stay for stage 4), `SHLOAD` (an error: no tape).
        5. The memory layout: the variable banks after the fast form (not at `$8000`), `HIMEM` and `SBUF` no longer
           fixed addresses (the header gives them), the tests' placements (`$4000`, hi-res page 2) no longer needed.
        6. _Done_. The runtime lives in aux language-card bank 1 at `$D000`, with the monitor copied at `$F800`.
           The main-RAM stub exposes dispatch at `$BD00`, BASIC runtime entry at `$BD03`,
           and service registration at `$BD06`. `Service::RomGet` reads a ROM
           byte at `(SA),Y`. The dispatcher skips the selector on return and uses a table of word addresses and flags to
           select RAM, ROM, or a language-card bank. It preserves A, X, Y, and the target's returned status across
           bank restoration. The ROM's error handler never returns to the dispatcher. Calls without guards include the
           hi-res graphics `HGR HGR2 HPOSN HPLOT0 HGLIN DRAW XDRAW`, `FOUT`, and `COS SIN TAN ATN RND`. `LOG` (> 0), `SQR`
           (>= 0), `EXP` (< 127 ln 2 = 88.0297, `LN127`) are checked first, `^` stays ours (its guards are LOG's and
           EXP's). The runtime reads error messages directly from the ROM with `Service::RomGet` (`ERRNUM` is the code
           from the ROM's table, `$D260 + code`). Saved: 1.6K (11,881 to 10,240
           bytes: **the card's 10K, to the byte**: any addition needs another saving first; `.assert` in `src/shell/commands/basic/runtime/runtime.asm`).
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
- A variable above 255 per class: kept (the `ExtendedVar` escape) or an error `?OUT OF MEMORY`? (Real programs rarely
  have 256 reals.)
- Aux RAM for the fast form and the variables, to leave the main RAM to the program: when.

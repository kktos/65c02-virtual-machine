# Applesoft2

Applesoft2 runs precompiled Applesoft BASIC programs on an enhanced Apple IIe with 128K and ProDOS. This package contains the 65C02 runtime, the host compiler and tokenizer, and sample programs.

Run these commands from the workspace root with Node.js 24 and pnpm. The system build needs tsAsm 2.1 or later (`tsasm` on your PATH).

```sh
pnpm --filter applesoft2 build
pnpm --filter applesoft2 bas2tok /path/to/program.bas --fast
pnpm --filter applesoft2 test
```

The build produces `build/ASOFT2.SYSTEM` inside this package. Install it on a ProDOS volume as file type `$FF`. By default, the conversion command writes `program#fc0801` and `program.fast#f10801` beside the source. Copy the fast-form file to ProDOS as type `$F1` (`AS2`) with the auxiliary type encoded in its filename. Install `BIN/BASIC` from the same build as described below. Start `ASOFT2.SYSTEM`, type `BASIC` at the `>` shell prompt, then type `RUN "PROGRAM.FAST"` at the `]` prompt. The first time, `BASIC` installs the runtime and the lister in the aux language card from `BIN/BASIC.LC`, which has to be next to it.

The `]` prompt runs compiled programs. Use `LOAD` and `LIST` to inspect a program, `RUN` to start it, and `CONT` to resume after `STOP` or Ctrl-C. Type `HELP` for the available commands.

Both formats default to `$0801`. Use `--address` to change the standard program's address or `--fast-address` with `--fast` to change the fast program's address.

Compiled expressions accept hexadecimal literals such as `$C030` (up to `$FFFF`). `LIST` displays them in hex.
The startup banner shows the fast-form file version and a local build subversion, for example `APPLESOFT2 8.0`.
The runtime and inspector require version 8 fast files. Recompile version 5 to 7 files from BASIC source with `bas2tok --fast`.
Each successful `pnpm build` increments the subversion. The first build after a format version change or after
deleting the `build/` directory starts at 0.

In vm6502, startup adds the installed regions to the debugger's Memory Map. The shell maps each disk command's
loaded bytes under its ProDOS name until the command returns. Main RAM is Bank 0 and
auxiliary RAM is Bank 1, which shows both language-card banks. To build for physical hardware, run
`pnpm --filter applesoft2 build --hardware` from the workspace root. Both builds write the same output path.

The VM-target build publishes `asoft2.sym`, `basic.sym`, the combined `applesoft2.sym` sidecar, and `symbols.json`
in `packages/vm6502/public/applesoft2/`. The manifest lists all three files and gives the combined sidecar
priority when labels share an address and scope. With the disk inserted, open **Disk Library**, enter
`applesoft2/` under **Symbol source**, and click **Load**. The VM remembers the URL for that disk and reloads it
on insertion. You can also use `applesoft2/applesoft2.sym` directly to keep the original symbol namespaces.
Use symbols from the same build as the binaries installed on the disk.

`pnpm test` in this package runs the compiler and inspector tests, plus the runtime, floating-point, and
ProDOS system tests on the headless Apple IIe from `vm6502`. The integration tests use `tsasm` to build
the system file and are skipped if it is unavailable.

## Use the ProDOS shell

Create a `BIN` directory at the root of your ProDOS volume. When upgrading, replace `ASOFT2.SYSTEM` and the
command files below together. `BASIC`, `BASIC.LC`, `BLOAD`, `BRUN`, and `ALIAS` use addresses from the same build.

| Build output | ProDOS path | File type | Auxiliary type |
| --- | --- | --- | --- |
| `build/BASIC#f00000` | `BIN/BASIC` | `$F0` | `$0000` |
| `build/BASIC.LC#06d000` | `BIN/BASIC.LC` | `$06` | `$D000` |
| `build/ECHO#f00000` | `BIN/ECHO` | `$F0` | `$0000` |
| `build/CATALOG#f00000` | `BIN/CATALOG` | `$F0` | `$0000` |
| `build/MD#f00000` | `BIN/MD` | `$F0` | `$0000` |
| `build/COLS#f00000` | `BIN/COLS` | `$F0` | `$0000` |
| `build/MEM#f00000` | `BIN/MEM` | `$F0` | `$0000` |
| `build/TYPE#f00000` | `BIN/TYPE` | `$F0` | `$0000` |
| `build/EDIT#f00000` | `BIN/EDIT` | `$F0` | `$0000` |
| `build/EDIT.AUX#060800` | `BIN/EDIT.AUX` | `$06` | `$0800` |
| `build/MON#f00000` | `BIN/MON` | `$F0` | `$0000` |
| `build/ALIAS#f00000` | `BIN/ALIAS` | `$F0` | `$0000` |
| `build/BLOAD#f00000` | `BIN/BLOAD` | `$F0` | `$0000` |
| `build/BRUN#f00000` | `BIN/BRUN` | `$F0` | `$0000` |

`ASOFT2.SYSTEM` opens the `>` prompt at startup. `BASIC` starts a fresh session at the `]` prompt.
You can pass the first line as arguments, for example `BASIC RUN DEMO`. `EXIT` (or `QUIT`) returns to the shell.

```text
>ECHO Hello from disk
Hello from disk
>BASIC
]RUN PROGRAM.FAST
]EXIT
>
```

Use `HELP` at either prompt for its built-in commands. At the shell prompt, `CLS` and `HOME` clear the screen.
Use `BLOAD -h` and `BRUN -h` for their usage.
Numeric command arguments accept decimal or `$`-prefixed hexadecimal, for example `COLS $28`,
`BLOAD CODE,A=$6200`, or `LIST $0A-20`.
`COLS 40` and `COLS 80` switch the screen between 40 and 80 columns, through the 80-column firmware in slot 3.
`MEM` shows total installed RAM and the hexadecimal ranges of expansion bank selectors. The auxiliary bank at
`$00` is used by Applesoft2 and appears separately.
From the BASIC prompt in 80-column mode, `EDIT` or `SHELL EDIT` displays the loaded program.
Install both EDIT files with `BASIC` and `BASIC.LC` from the same build. Reboot after upgrading so BASIC
reloads its runtime and lister into the auxiliary language card.
`TYPE path` displays a text file: space pauses it (any key goes on) and ESC or CTRL-C stops it.
`MD path` creates one directory under an existing parent. For example, use `MD WORK` under the current prefix or
`MD /OTHER.VOL/BIN` to prepare a second volume for the shell commands.
`LOAD`, `RUN`, and `LIST` work at the BASIC prompt. Use the shell
for `BLOAD`, `BRUN`, `CD`/`PREFIX`, `PR#` output routing, `IN#` input routing, and `QUIT`.

Use `CD /` or `PREFIX /` to go to the root of the current working volume.

The shell uses the volume in the startup ProDOS prefix for command lookup. If the prefix is empty, type
`CD /VOLUME` to set it before running a disk command. Later `CD` commands
change the working prefix while command lookup keeps using the same `BIN` directory. See the
[command file format and calling convention](docs/APPLESOFT2.md#prodos-shell-commands) to write more commands.

### Shell aliases

At the `>` prompt, `ALIAS LL=CATALOG -l` defines a shortcut. Then `LL /VOL/WORK` runs
`CATALOG -l /VOL/WORK`. Use `ALIAS` to list the definitions, `ALIAS LL` to show one,
and `ALIAS -D LL` to remove it.

The definitions live in the ProDOS text file `/VOLUME/ALIASES` on the same volume as
the shell's `BIN` directory. The shell can use a hand-edited file with one
`NAME=COMMAND` per line and a maximum file size of 1 KiB. Run `ALIAS` to pick up edits
made outside the editor. Aliases match the first word case-insensitively and expand
once. They can override disk commands, so `ALIAS CATALOG=CATALOG -l` supplies a
default option. Built-in commands take priority.

## Inspect a fast-form program

Use `bas2md` to tokenize a BASIC source file and inspect its compiled structure in one command.

```sh
pnpm --filter applesoft2 bas2md /path/to/program.bas
```

It writes `program#fc0801`, `program.fast#f10801`, and `program.fast.md` beside the source.

`tok2md` reads an Applesoft2 fast-form binary and writes Markdown.
The report shows the header fields, variable declarations, typed DATA values, and each line's links, tokens,
and operands. Tables include file offsets, load addresses, and raw bytes.

```sh
pnpm --filter applesoft2 tok2md '/path/to/program.fast#f10801' --out /tmp/program.md
```

Omit `--out` to write to standard output. The tool infers the load address from the binary. You can pass
`--address 0x0801` to check the file against a known load address.

See the [runtime and fast-form documentation](docs/APPLESOFT2.md) for the file format and implementation details.

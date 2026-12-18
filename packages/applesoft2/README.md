# Applesoft2

Applesoft2 runs precompiled Applesoft BASIC programs on an enhanced Apple IIe with 128K and ProDOS. This package contains the 65C02 runtime, the host compiler and tokenizer, and sample programs.

Run these commands from the workspace root with Node.js 24 and pnpm. The system build needs tsAsm 2.1 or later (`tsasm` on your PATH).

```sh
pnpm --filter applesoft2 build
pnpm --filter applesoft2 bas2tok /path/to/program.bas --fast
pnpm --filter applesoft2 test
```

The build produces `build/ASOFT2.SYSTEM` inside this package. Install it on a ProDOS volume as file type `$FF`. By default, the conversion command writes `program#fc0801` and `program.fast#060801` beside the source. Copy the fast-form file to ProDOS as type `$06` with the auxiliary type encoded in its filename. Start `ASOFT2.SYSTEM` and use `RUN "PROGRAM.FAST"`.

The `]` prompt also accepts immediate BASIC statements. Type `HOME` to clear the screen or `PRINT 6*7` to evaluate an expression. After `LOAD "PROGRAM.FAST"`, type `GOTO 100` to start at line 100.

Both formats default to `$0801`. Use `--address` to change the standard program's address or `--fast-address` with `--fast` to change the fast program's address.

Compiled expressions accept hexadecimal literals such as `$C030` (up to `$FFFF`). `LIST` displays them in hex.
The startup banner shows the fast-form file version and a local build subversion, for example `APPLESOFT2 7.0`.
The runtime and inspector require version 7 fast files. Recompile version 5 and 6 files from BASIC source with `bas2tok --fast`.
Each successful `pnpm build` increments the subversion. The first build after a format version change or after
deleting the `build/` directory starts at 0.

In vm6502, startup adds the installed regions to the debugger's Memory Map. Main RAM is Bank 0 and
auxiliary RAM is Bank 1, which shows both language-card banks. To build for physical hardware, run
`pnpm --filter applesoft2 build --hardware` from the workspace root. Both builds write the same output path.

`pnpm test` in this package runs the compiler and inspector tests, plus the runtime, floating-point, and
ProDOS system tests on the headless Apple IIe from `vm6502`. The integration tests use `tsasm` to build
the system file and are skipped if it is unavailable.

## Use the ProDOS shell

Create a `BIN` directory at the root of your ProDOS volume. The build also produces `build/ECHO#06b700`.
Install it as `BIN/ECHO` with ProDOS type `$06` and auxiliary type `$B700`. With the ProDOS prefix set to a path
on that volume, type `SHELL` at the BASIC prompt.

```text
]SHELL
>ECHO Hello from disk
Hello from disk
>BASIC
]
```

Use `HELP` for the shell's built-ins. The shell takes its command directory from the volume in the prefix when
first entered. `CD` changes the working prefix while command lookup keeps using that directory. See the
[command file format and calling convention](docs/APPLESOFT2.md#prodos-shell-commands) to write more commands.

## Inspect a fast-form program

Use `bas2md` to tokenize a BASIC source file and inspect its compiled structure in one command.

```sh
pnpm --filter applesoft2 bas2md /path/to/program.bas
```

It writes `program#fc0801`, `program.fast#060801`, and `program.fast.md` beside the source.

`tok2md` reads an Applesoft2 fast-form binary and writes Markdown.
The report shows the header fields, variable declarations, typed DATA values, and each line's links, tokens,
and operands. Tables include file offsets, load addresses, and raw bytes.

```sh
pnpm --filter applesoft2 tok2md '/path/to/program.fast#060801' --out /tmp/program.md
```

Omit `--out` to write to standard output. The tool infers the load address from the binary. You can pass
`--address 0x0801` to check the file against a known load address.

See the [runtime and fast-form documentation](docs/APPLESOFT2.md) for the file format and implementation details.

# Applesoft2

Applesoft2 runs precompiled Applesoft BASIC programs on an enhanced Apple IIe with 128K and ProDOS. This package contains the 65C02 runtime, the host compiler and tokenizer, and sample programs.

Run these commands from the workspace root with Node.js 24 and pnpm. The system build needs `tsasm` on your PATH.

```sh
pnpm --filter applesoft2 build
pnpm --filter applesoft2 bas2tok /path/to/program.bas --fast
pnpm --filter applesoft2 test
```

The build produces `build/ASOFT2.SYSTEM` inside this package. Install it on a ProDOS volume as file type `$FF`. The conversion command writes standard tokenized BASIC and a fast-form file beside the source. Copy the fast-form file to ProDOS as a binary file, preserving the load address encoded in its filename. Start `ASOFT2.SYSTEM` and use `RUN "PROGRAM.FAST"`.

The startup banner shows the fast-form file version and a local build subversion, for example `APPLESOFT2 3.0`.
Each successful `pnpm build` increments the subversion. The first build after a format version change or after
deleting the `build/` directory starts at 0.

The compiler tests run in this package. The headless Apple IIe integration tests run through `vm6502` and use `tsasm` to build the system file.

## Inspect a fast-form program

Use `bas2md` to tokenize a BASIC source file and inspect its compiled structure in one command.

```sh
pnpm --filter applesoft2 bas2md /path/to/program.bas
```

It writes `program#fc0801`, `program.fast#06xxxx`, and `program.fast.md` beside the source. The `xxxx`
suffix encodes the fast-form load address.

`tok2md` reads an Applesoft2 fast-form binary (the `.fast#06xxxx` file from `bas2tok --fast`) and writes Markdown.
The report shows the header fields, variable declarations, typed DATA values, and each line's links, tokens,
and operands. Tables include file offsets, load addresses, and raw bytes.

```sh
pnpm --filter applesoft2 tok2md '/path/to/program.fast#064000' --out /tmp/program.md
```

Omit `--out` to write to standard output. The tool infers the load address from the binary. You can pass
`--address 0x4000` to check the file against a known load address.

See the [runtime and fast-form documentation](docs/APPLESOFT2.md) for the file format and implementation details.

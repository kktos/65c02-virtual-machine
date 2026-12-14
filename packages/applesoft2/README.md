# Applesoft2

Applesoft2 runs precompiled Applesoft BASIC programs on an enhanced Apple IIe with 128K and ProDOS. This package contains the 65C02 runtime, the host compiler and tokenizer, and sample programs.

Run these commands from the workspace root with Node.js 24 and pnpm. The system build needs `tsasm` on your PATH.

```sh
pnpm --filter applesoft2 build
pnpm --filter applesoft2 bas2tok /path/to/program.bas --fast
pnpm --filter applesoft2 test
```

The build produces `build/ASOFT2.SYSTEM` inside this package. Install it on a ProDOS volume as file type `$FF`. The conversion command writes standard tokenized BASIC and a fast-form file beside the source. Copy the fast-form file to ProDOS as a binary file, preserving the load address encoded in its filename. Start `ASOFT2.SYSTEM` and use `RUN "PROGRAM.FAST"`.

The compiler tests run in this package. The headless Apple IIe integration tests run through `vm6502` and use `tsasm` to build the system file.

See the [runtime and fast-form documentation](docs/APPLESOFT2.md) for the file format and implementation details.

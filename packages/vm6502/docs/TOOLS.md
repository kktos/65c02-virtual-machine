# Tools

What there is to build, convert, measure and drive things with, before writing a one-off script. Commands run from
`packages/vm6502` (`pnpm <script>`; paths given to them are the caller's).

## Scripts (`scripts/`, `pnpm` scripts)

| Command                              | What                                                                                                                                                                                                                                                             |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `pnpm img2vc <picture> [options]`    | A picture (PNG; JPEG and others through macOS's sips) to the //e video card's bytes: sprites from a sheet, a screen, a photo; a listing or raw bytes, one palette, a PNG preview. `--help`; [apple2/VIDEOCARD.md, Pictures](apple2/VIDEOCARD.md#pictures-img2vc) |
| `pnpm bas2tok <file.bas>`            | An Applesoft listing to its tokenized bytes (`NAME#fc0801`), to put in memory (MCP `load_binary`, then the pointers it prints) or on a disk without typing it at the prompt. `--help`                                                                            |
| `pnpm bench:cpu [seconds]`           | The CPU core's speed, headless (bundled with vite: never measure speed under vitest). `pnpm bench:cpu apple <disk.po>`: a //e booting it. [PERF.md](PERF.md)                                                                                                     |
| `pnpm roms:pet`                      | Fetches the PET 3032's ROMs (not committed) into `public/roms/pet/`                                                                                                                                                                                              |
| `node scripts/gen-themes.mjs`        | Generates `src/themes.css`, the UI's colour themes                                                                                                                                                                                                               |
| `pnpm test`, `npx vitest run <path>` | The tests                                                                                                                                                                                                                                                        |
| `pnpm oxfmt`, `pnpm oxlint`          | Format and lint: before every commit                                                                                                                                                                                                                             |

## Libraries worth reusing (`src/lib/`)

`png.lib.ts` and `image-convert.lib.ts` have no DOM, no Node and no `@/` import: the scripts import them as they
are (Node runs `.ts` files). The others go through vite (`scripts/bench-cpu.mjs` bundles first).

- `png.lib.ts`: `encodeIndexedPng` (an 8-bit indexed PNG), `decodePng` (any PNG to RGBA)
- `image-convert.lib.ts`: `findBackground`, `findSprites`, `medianCut`, `convert`, `toAsm`, `toBytes`, `preview` (img2vc's work)
- `mini-assembler/`: the console's assembler (`assemble`, `collapseSpaces`, `stripComment`); `assembleListing`
  (`listing.ts`), a listing to bytes without the VM (symbols given, `<` `>` `+` `-`): a card's firmware
- `disassembler.ts`, `opcodes.ts`: the 6502 / 65C02 opcodes, disassembly
- `disk/`: disk formats (DOS 3.3, ProDOS, D64), HGR images (`hgrImage.utils.ts`, `hgrRle.utils.ts`)

## In the emulator

- **The debugger console**: `help` lists its commands, `help <name>` details one. Among them `ASM <address>` (the
  mini-assembler, syntax in [CLAUDE.md](../CLAUDE.md)), `SEARCH`, breakpoints and hooks, routines, logs, `KEY`,
  `SLOTS` (the slots and their cards). In expressions: `SLOT("videocard")` (a card's slot, 0: none), `CARD(1)` (a
  slot's card id, "": empty), `HOOK("pc", $FE93)` (0: no hook there, 1: on, 2: off), with `HEX`, `PEEK`, `LEN`...
- **The profiler** ([PROFILER.md](PROFILER.md)): `PROFILE ON`, run, `PROFILE`: the cycles by region, BASIC line,
  routine, address (the MCP's `profile`). `CYCLES` in expressions, `elapsed_cycles` from `run_until` / `step`.
- **Fast math**: `FASTMATH ON`, Applesoft's float arithmetic in JS (native traps, `cpu/nativeTraps.ts`).
- **Dropping a file** on the app (or the MCP's `open_file`): a `.asm` listing assembled (its first line
  `asm <address>`), a `.bas` typed at the prompt, a disk image put in the drive.
- **The MCP server** (`../vm6502-mcp`, the tools defined in `src/lib/mcp/tools.ts`): an agent drives the emulator
  running in a tab opened with `?mcp`. Memory, registers, breakpoints, run until, screenshots, the screen's text,
  keys typed or held, disks (`send_file`: a host file written onto the disk in the drive), slots, save states, the console's commands. [MCP_CHANGELOG.md](MCP_CHANGELOG.md)
- **Examples** (`examples/`): video card programs (`videocard-*.asm`, `videocard-colours-*.bas`), the IMU's timer
  (`imu-timer.asm`).

## Elsewhere

- `../65c02-virtual-machine/`: the previous version of the emulator (`pnpm dev:legacy` at the root). Its `tools/`
  has an older 6502 assembler and an Applesoft compiler, not used by vm6502.
- **tsAsm**, the user's 6502 assembler (its own repo): the examples' listings and img2vc's are written for it too.

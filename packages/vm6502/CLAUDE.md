# vm6502

6502/65C02 emulator (Apple //e, PET…) in a Vue app, with a debugger console and an MCP server (`src/lib/mcp`).

## Tools

[`docs/TOOLS.md`](docs/TOOLS.md): the scripts (`pnpm img2vc`, `bench:cpu`...), the reusable libraries, the console,
the MCP server. Look there before writing a one-off script; add a tool there when you make one.

## Before a commit

- `pnpm oxfmt` and `pnpm oxlint` in this package
- Type check: `pnpm exec vue-tsc -p tsconfig.app.json --noEmit` (`-p .` checks nothing: the root tsconfig only
  holds references)
- Tests: `npx vitest run <path>`; changes go in `docs/CHANGELOG.md` (and `docs/MCP_CHANGELOG.md` for MCP tools)

## Where things live

- CPU, opcodes, cycles, IRQ/NMI, breakpoints, save states → `src/virtualmachine/cpu/` (runs in a worker: `cpu.worker.ts`), `src/lib/opcodes.ts`
- the worker ↔ UI, shared memory → `src/virtualmachine/` (`virtualmachine.class.ts`, `workerClient.class.ts`), `cpu/shared-memory.ts`
- a machine's config (bus, devices, video, commands, slots) → `src/machines/<machine>/<machine>.machine.ts`, `MachineConfig` in `src/types/machine.interface.ts`, loaded by `cpu/loaders/`
- //e softswitches, $C0xx, banks, aux, LC, 80STORE → `src/machines/apple2/bus/` (`apple.switches.ts`, `softswitches.consts.ts`), `apple.bus.ts`; design: `docs/MMU.md`
- //e text, GR, HGR, DHGR, charset → `src/machines/apple2/video/`
- //e keyboard, timer, devices → `src/machines/apple2/devices/`, `conf/devices.conf.ts`; `docs/DEVICES.md`
- the //e's video card, sound card (the emulator's own, not real hardware) → `src/machines/apple2/slots/videocard/`,
  `slots/soundcard/`; overview in `src/machines/apple2/CLAUDE.md`
- slots, $Cn00, $C800, a card → `src/machines/apple2/slots/` (SmartPort, mouse, Thunderclock, Mockingboard, video, sound), `conf/slots.conf.ts`, `src/lib/slots.lib.ts`
- Applesoft, FASTMATH, native traps → `src/machines/apple2/native/`, `cpu/nativeTraps.ts`
- //e ROM symbols, labels → `src/machines/apple2/scripts/labels.*.ts`, `bus/symbols.consts.ts`
- PET, CBM drive, IEEE-488 → `src/machines/pet/`, `src/machines/chips/cbm/`
- VIA 6522, PIA 6821, IMU (interrupts) → `src/machines/chips/`; `docs/IMU.md`
- CPU conformance (Klaus Dormann's suite) → `src/machines/klaus-test-suite/`
- console command (generic) → `src/commands/*.cmd.ts`, registered in `src/commands/index.ts`
- console command (one machine's) → its `commands/` (the //e: `src/machines/apple2/commands/`)
- expressions (`PEEK`, `SLOT()`...), param parsing → `src/lib/expressionParser/`, `src/lib/param-compiler.lib.ts`, `cli-params.lib.ts`
- disassembly, symbols, comments, formats (metadata) → `src/lib/disassembler.ts`, `src/lib/metadataStore.ts`, `src/app/debugger/`
- debugger UI (memory view, disasm, regs, trace, BPs) → `src/app/debugger/`, state in `src/composables/use*.ts`
- disk images (DOS 3.3, ProDOS, D64), disk editor → `src/lib/disk/`, `src/app/diskeditor/`, `src/composables/useDisk*.ts`
- toolbar, layout, machine/slot/speed/sound pickers → `src/app/layout/`, `src/app/machine/`
- profiler → `src/virtualmachine/cpu/profiler.ts`, `src/lib/profile.lib.ts`; `docs/PROFILER.md`
- MCP tools → `src/lib/mcp/tools.ts` (server: `../vm6502-mcp`); `docs/MCP_TODO.md`
- speed, perf → `docs/PERF.md`, `pnpm bench:cpu`
- plans, ideas → `docs/TODO.md`

Tests sit next to their code in `tests/` folders (`src/machines/apple2/tests/`, `src/virtualmachine/cpu/tests/`,
`src/lib/tests/`, `src/composables/tests/`...).

## tsAsm (assembler and linker)

The Applesoft2 runtime and other projects are built with tsAsm (`tsasm <project>.yaml`). Its docs, for when you write
or change such a project:

- assembler (syntax, segments, namespaces, macros, `.once`): `../../../tsasm/REFERENCE.md` (the tsasm repo, next to this one)
- linker scripts (`.OUTPUT`, `.WRITE`, `.symbol()`, `.segment()`): `../../../tsasm/src/linker/linker_script.md`
- a worked example, one ProDOS system file made of several segments: `../../../tsasm/examples/asoft2/README.md`
  (the model for `src/machines/apple2/applesoft2/`: `asoft2.yaml`, `asoft2.asm`, `asoft2.linker.asm`)

## Rules and gotchas

- **Machine-specific stays in its machine**: a feature or console command only one machine has exists only when
  that machine is selected. Declare it in its `MachineConfig` (a class + path loaded at run time, like `bus` /
  `devices` / `video`; its commands in its own command set). The generic bus, CPU and worker don't grow
  feature-specific methods.
- **No Disk II card**, on purpose: the //e boots from SmartPort only. Don't propose one; for a DOS 3.3 disk, work
  on the disk side (copy to ProDOS, rehost the loader).
- **A src edit reloads the VM**: under `pnpm dev`, any change in `src/` (an edit, `pnpm oxfmt`) cold-boots the
  emulated machine: memory cleared, whatever was loaded gone. Finish the edits before testing in the emulator, or
  redo the setup after.
- **Aligned listings** (bytes in tests, tables): a bare `// oxfmt-ignore` on the line before. Not
  `// biome-ignore`, not `// oxfmt-ignore: reason` (both ignored).

## Checking a change in the emulator

`pnpm dev`, the app opened with `?mcp` in its URL: the `vm6502` MCP tools drive it (`status` first; `screenshot`,
`screen_text`, `read_memory`, `type_keys`, `run_until`, `exec_command` for console commands). Raise the speed for
long runs.

## The mini-assembler

The console's `ASM <address>` (`src/commands/asm.cmd.ts`, `src/lib/mini-assembler/`, expressions in
`src/lib/expressionParser/`). A listing (`examples/*.asm`) is console input: `asm $6000`, the lines, then `.` alone
to end it. Dropped on the app or pasted in the console, it assembles in two passes and writes the bytes.

- **Labels**: `:NAME` is local (not saved as a symbol), `NAME:` global (saved). A global label starts a new scope
  for the locals (a global EQU doesn't): `:LOOP` under `A:` and under `B:` are two labels, a local defined later in
  its scope found. A label without either (`START LDA #1`) is read as a mnemonic: an error. Case doesn't matter.
- **EQU**: `:NAME EQU $C087` (or `.EQU`). A name defined twice (a label, an EQU, in its scope): an error.
- **Comments**: `;` to the end of the line, on a line of its own or after an instruction (not inside a string).
- **Its report**: each range written (a `.ORG` starts another) and its byte count: `Assembled $6000-$60F2 (243 bytes)`.
- **Directives**: `.ORG`, `.DB`/`.BYTE`, `.DW`/`.WORD`, `.STR "text"` (strings also in `.DB`); `.PHASE addr` /
  `.DEPHASE`: the code between labelled for `addr`, written where it is (an image an installer copies, the aux).
- **Errors** say their line (the listing's, ASM its line 1) and its text.
- **Numbers**: `$FF`, `255`, `%01111100` or `0b01111100` (`%` after a value is the modulo).
- **Byte operators**, prefix, as in tsAsm/ca65 — use them, not `&$FF` or `/256`:
    - `<X` low byte (bits 0-7), `>X` high byte (8-15), `^X` bank byte (16-23, 24-bit addresses)
    - `LDA #<:TABLE` / `LDA #>:TABLE`, `.DB <$3F5C0, >$3F5C0, ^$3F5C0`
    - They bind first: `>:T+1` is `(>:T)+1`; write `>(:T+1)` for the high byte of `:T+1`.
- **Size forcing**: `LDA.B` (zero page) / `LDA.W` (absolute). Otherwise a value ≤ $FF is zero page, a forward
  reference absolute (in both passes, whatever its value: the labels after it don't move).
- Run it: `6000G` in the console, `CALL 24576` from BASIC.

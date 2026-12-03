# vm6502

6502/65C02 emulator (Apple //e, PET…) in a Vue app, with a debugger console and an MCP server (`src/lib/mcp`).

## Before a commit

- `pnpm oxfmt` and `pnpm oxlint` in this package
- Tests: `npx vitest run <path>`; changes go in `docs/CHANGELOG.md` (and `docs/MCP_CHANGELOG.md` for MCP tools)

## The mini-assembler

The console's `ASM <address>` (`src/commands/asm.cmd.ts`, `src/lib/mini-assembler/`, expressions in
`src/lib/expressionParser/`). A listing (`examples/*.asm`) is console input: `asm $6000`, the lines, then `.` alone
to end it. Dropped on the app or pasted in the console, it assembles in two passes and writes the bytes.

- **Labels**: `:NAME` is local (not saved as a symbol), `NAME:` global (saved; it clears the locals). A label
  without either (`START LDA #1`) is read as a mnemonic: an error. Case doesn't matter.
- **EQU**: `:NAME EQU $C087` (or `.EQU`).
- **Comments**: `;` to the end of the line, on a line of its own or after an instruction (not inside a string).
- **Its report**: each range written (a `.ORG` starts another) and its byte count: `Assembled $6000-$60F2 (243 bytes)`.
- **Directives**: `.ORG`, `.DB`/`.BYTE`, `.DW`/`.WORD`, `.STR "text"` (strings also in `.DB`).
- **Numbers**: `$FF`, `255`, `%01111100` or `0b01111100` (`%` after a value is the modulo).
- **Byte operators**, prefix, as in tsAsm/ca65 — use them, not `&$FF` or `/256`:
    - `<X` low byte (bits 0-7), `>X` high byte (8-15), `^X` bank byte (16-23, 24-bit addresses)
    - `LDA #<:TABLE` / `LDA #>:TABLE`, `.DB <$3F5C0, >$3F5C0, ^$3F5C0`
    - They bind first: `>:T+1` is `(>:T)+1`; write `>(:T+1)` for the high byte of `:T+1`.
- **Size forcing**: `LDA.B` (zero page) / `LDA.W` (absolute). Otherwise a value ≤ $FF is zero page, a forward
  reference absolute.
- Run it: `6000G` in the console, `CALL 24576` from BASIC.

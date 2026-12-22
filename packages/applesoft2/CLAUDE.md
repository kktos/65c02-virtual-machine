# Applesoft2 (tsAsm project)

Build with `pnpm build` in this folder. See the [tsAsm references](../vm6502/CLAUDE.md#tsasm-assembler-and-linker).

## Rules

- **No magic numbers**: always a constant, never a bare literal for a marker, token, size, offset or count.
  Expressions of constants are fine (`ldy #REAL_SIZE-1`). Characters (`#'('`) and `0`/`1` as plain zero, one
  or a loop's start are not magic.
- **Declare constants** with `.equ` for fixed names, `.const` for names computed from expressions, and `.enum`
  for related values that share a namespace. Let consecutive enum members auto-increment.
- **Scope the constants**: one used by a single `.proc` is defined inside it (a `.proc` is a namespace: no
  collision); one shared by a file's procs, at the top of that file; only what several files use goes in
  `src/shell/commands/basic/runtime/core/defs.asm` (for example, `ExprEntry`); what the runtime shares with other
  units (the fast form's markers and tokens) goes in `src/lib/` (`src/lib/fast-form/`).
- **Check a refactor is byte-exact**: build before and after (`git stash`), `cmp build/ASOFT2.SYSTEM`.
- Multi-line comments: `/* */`.
- **Document what is called with `/** */`**: macros, procs, functions and labels that other code calls get a structured
  block on its own lines directly above the definition, with no blank line between. The summary comes first, then the
  tags: `@param name - description` for each macro argument, `@in REG - description` for a register or flag the
  caller sets, `@out REG - description` for what it returns (`C`, `Z`, `A`, `X`, `Y`). Descriptions may span lines and
  use Markdown. The VS Code extension shows the block on hover for macros only for now, but write it for every
  routine that is called, as in `src/includes/shell.intf.asm`. A plain `/* */` stays for comments on the code inside.

```asm
/**
 * Reads a word into a length-prefixed buffer.
 * @param destination - Buffer address.
 * @in Y - Starting offset.
 * @out C - Clear on success.
 */
				.macro	readWord destination
```
- **Zero-page indirect**: use `lda (ptr)` and the other 65C02 `(zp)` forms for offset zero when the index
  setup is unnecessary. Use indexed addressing for the remaining offsets.
- **Flags instead of CMP**: `LDA` sets N and Z, so a state variable of up to three values is chosen as `0` (Z: `beq`/`bne`),
  `$80` (N: `bmi`/`bpl`) and `1` (the rest), and tested right after the load with no `cmp #value` (`HOOKSTATE` in
  `src/system/resident/resident.asm`: `HOOK_IDLE`/`HOOK_COLLECT`/`HOOK_EXEC`). The flags survive a branch, so a `bne :busy` target can `bmi` at once.
  Only a state that is read after a load of it, nothing between.
- **Reuse an RTS**: when an `rts` is reachable by a `Bxx` (±127 bytes), branch to it rather than adding one. Local labels
  don't cross a global label's scope: make the `rts`'s label global (`DONE:` in `src/system/resident/resident.asm`). A loop's own `rts` after
  a `bne :loop` is a fall-through: `bra :loop` removes it when the loop can't end by the wrap.
- **Tail call**: `jsr X` then `rts` is `jmp X` (one byte and 6 cycles less), when the `rts` isn't a branch target. For a
  CLI error, `errorout MSG` (macro in `src/system/resident/macros.asm`) replaces `printerror MSG` + `rts`.
- **Test first, then increment**: `iny` between a `lda` and its branch overwrites Z, forcing a `cmp #0`. Start Y at
  `$FF` and `iny` before the `lda` so the branch reads the load's flags (one more `iny` after the loop).
- **Literal segment addresses**: a `.segment NAME { start: ... }` takes numbers, never `namespace::SYMBOL`, so the segment is
  the only source of truth for its address. Other code derives from it (`.segment("X").start`), not the reverse. A symbol
  in a segment start also breaks the build when `segments.asm` is included before the namespace defining it.
- **Segments gathered, includes autonomous**: keep the `.segment` definitions together in a segments file (`src/system/segments.asm`;
  several are fine, one per domain). An included file carries its own `.segment` selection and `.namespace`
  inside itself, not around the `.include` in its parent.

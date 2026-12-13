# Applesoft2 (tsAsm project)

Built with `tsasm asoft2.yaml` in this folder (see the tsAsm pointers in the package's `CLAUDE.md`).

## Rules

- **No magic numbers**: always a constant (`.equ`), never a bare literal for a marker, token, size, offset or
  count. Expressions of constants are fine (`ldy #REAL_SIZE-1`). Characters (`#'('`) and `0`/`1` as plain zero, one
  or a loop's start are not magic.
- **Scope the constants**: one used by a single `.proc` is defined inside it (a `.proc` is a namespace: no
  collision); one shared by a file's procs, at the top of that file; only what several files use goes in
  `core/defs.asm` (`M_*` markers, `TOK_*` tokens...).
- **Check a refactor is byte-exact**: build before and after (`git stash`), `cmp build/ASOFT2.SYSTEM`.
- Multi-line comments: `/* */`.

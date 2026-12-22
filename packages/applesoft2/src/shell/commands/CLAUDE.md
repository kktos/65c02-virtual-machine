# Shell commands

Each folder is one disk command, a ProDOS `CMD` file (`$F0`) in `/VOLUME/BIN`.

- **Relocatable**: assemble the command in a `reloc: true` segment and write it with `WRITE_RELOC_COMMAND`
  (`src/includes/relocs.linker.asm`), auxiliary type `$0000`. The shell picks its load address. No fixed-address commands.
- **Only the public interfaces**: reach the stub, the shell and the kernel only through `src/includes/*.intf.asm`,
  `*.abi.asm` and `src/shell/includes/stub.calls.asm` (`dispatch`, `callTo`, the argument macros). Never use a
  `resident::` or `shell::` symbol, and never link against `build/asoft2.sym`. Why: a command must keep working when
  ASOFT2.SYSTEM is rebuilt and its addresses move.
- Missing a service? Never fall back to an import: propose a solution (for example a new `ShellService`/`KernelService`
  id in the shell or kernel interface) and ask for confirmation before adding it.
- Known exceptions, still to migrate: `binload`, `alias` and `basic` (imports from `asoft2.sym`). Don't copy them.
- Calling convention and file format: `docs/APPLESOFT2.md#prodos-shell-commands`; a minimal example: `echo/echo.asm`.

# Shell commands

Each folder is one disk command, a ProDOS `CMD` file (`$F0`) in `/VOLUME/BIN`.

- **Relocatable**: assemble the command in a `reloc: true` segment and write it with `WRITE_RELOC_COMMAND`
  (`src/includes/relocs.linker.asm`), auxiliary type `$0000`. The shell picks its load address. No fixed-address commands.
- **No fixed addresses in main RAM**: the shell can load a command anywhere below HIMEM, so its code and data are all
  relocatable, and it never reserves a page of main RAM of its own. The only fixed addresses a command uses are the
  stub's entries (`src/includes/stub.entrypoints.asm`) and the machine's: ROM, I/O, ProDOS's global page. Need code at
  a known address, such as a main/aux crossing? It goes in the stub (`AUXENTERADDR`/`AUXLEAVEADDR`): propose it there.
- **Aux RAM**: the stub owns `$BC00-$BEFF` (`STUB_FIRST_PAGE`) in aux RAM as in main; a command's aux code and data stay
  below it.
- **Only the public interfaces**: reach the stub, the shell and the kernel only through `src/includes/*.intf.asm`,
  `*.abi.asm` and `src/shell/includes/stub.calls.asm` (`dispatch`, `callTo`, the argument macros). Never use a
  `resident::` or `shell::` symbol, and never link against `build/asoft2.sym`. Why: a command must keep working when
  ASOFT2.SYSTEM is rebuilt and its addresses move.
- Missing a service? Never fall back to an import: propose a solution (for example a new `ShellService`/`KernelService`
  id in the shell or kernel interface) and ask for confirmation before adding it.
- Known exceptions, still to migrate: `binload`, `alias` and `basic` (imports from `asoft2.sym`). Don't copy them.
- Calling convention and file format: `docs/APPLESOFT2.md#prodos-shell-commands`; a minimal example: `echo/echo.asm`.

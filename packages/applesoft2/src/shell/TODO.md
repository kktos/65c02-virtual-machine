# Applesoft2 shell TODO

## Check `MD <path>` with ProDOS

- [ ] Boot ProDOS with `BIN/MD` installed. Create `BIN` on a second volume and confirm it with `CATALOG`.

## Remaining BASIC dependencies

The stub has a global service table. BASIC supplies its handlers and banking settings, and the shell clears the slots owned by a command when it returns.

### Shell

- [ ] `LOADCOMMAND` reads BASIC's `HSTATE` to detect calls from a running program. It uses `LOADBASE` and `LOADTOP` to keep disk commands out of live BASIC memory. The shell's `ALIAS` path also checks `LCREADY` before using those bounds at the shell prompt. [Command loading](shell.asm#L180)
- [ ] `CD` checks `HSTATE` before initializing the shell's `BIN` path. BASIC uses the shell's `SHELLONLY` boundary to keep programs from invoking the shell's `QUIT`. [CD](shell.asm#L28) · [Built-in command table](shell.asm#L368)

### Resident and stub

- [ ] `PR#` reinstalls BASIC's output hook when called from a program. `PREFIX` can queue its result for BASIC's next `INPUT`. [Resident commands](../system/resident/resident.asm#L415)
- [ ] The resident stores BASIC's session state, output hook and immediate compiler vectors, immediate token buffer bounds, and the immediate-mode name table that survives a BASIC reload. [Resident state](../system/resident/resident.asm#L518)
- [ ] `LCENTER` still calls BASIC's runtime at the fixed `RUNTIME_ORG` address. Stub data still holds BASIC's direct-mode flag and the `LIST` line range. [Runtime entry](../system/stub/stub.asm#L167) · [Stub data](../system/stub/stubdata.asm#L17)
- [ ] The VM build names BASIC's runtime and lister regions and removes them when the shell quits. [Region names](../system/regions.asm#L11) · [VM cleanup](../system/stub/stub.asm#L16)

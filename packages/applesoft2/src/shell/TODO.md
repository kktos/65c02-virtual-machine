# Applesoft2 shell TODO

## Check `MD <path>` with ProDOS

- [ ] Boot ProDOS with `BIN/MD` installed. Create `BIN` on a second volume and confirm it with `CATALOG`.

## Remaining BASIC dependencies

The stub has a global service table. BASIC supplies its handlers and banking settings, and the shell clears the slots owned by a command when it returns.

### Shell

- [x] `LOADCOMMAND` no longer reads BASIC's state: BASIC keeps the resident `LOADMODE` (`LM_BOUNDED`: `LOADBASE`/`LOADTOP` are valid, `LM_STRICT`: a program is calling) and the shell tests it with `BIT`. [Command loading](shell.asm#L180)
- [x] `CD` no longer reads `HSTATE`: it tests `LOADMODE`'s `LM_STRICT` (set exactly while a program calls) before initializing the shell's `BIN` path. BASIC still uses the shell's `SHELLONLY` boundary to keep programs from invoking the shell's `QUIT`. [CD](shell.asm#L28) · [Built-in command table](shell.asm#L368)

### Resident and stub

- [ ] `PR#` reinstalls BASIC's output hook when called from a program. `PREFIX` can queue its result for BASIC's next `INPUT`. [Resident commands](../system/resident/resident.asm#L415)
- [x] BASIC's session state (the command buffer, hook character, immediate compiler vector, token buffer bounds, `LIST` range, `CALLVEC`, `LOADAT`, `CHAIN`, `LCREADY` and the immediate-mode name table) lives in a block the resident only reserves (`SESSION`, `SESSION_SIZE` bytes); its layout is BASIC's own ([session.asm](commands/basic/session.asm)). What stays in the resident is what the resident or the shell reads: `HSTATE`, `HOOKVEC`, `ORIGCSW`, `LOADED`, `READY`, `LOADBASE`/`LOADTOP`/`LOADMODE` and `LCENTRY` (which defaults to `RUNTIME_ORG`). [Resident state](../system/resident/resident.asm#L518)
- [x] `LCENTER` calls the aux card's program through the resident `LCENTRY` (BASIC's relocator sets it to `RUNTIME_ORG`), and the direct-mode flag and `LIST` range (`DIRECT`, `DIRECT_FIRST`, `DIRECT_LAST`) moved from the stub data to the resident's BASIC state, so the stub names nothing of BASIC's. [Runtime entry](../system/stub/stub.asm#L167) · [Resident state](../system/resident/resident.asm#L518)
- [x] The stub deletes the regions by the common `MAP_PREFIX` (the VM removes by name prefix), so it no longer names BASIC's runtime and lister regions; BASIC's `ADDREGIONS` adds them. [Region names](../system/regions.asm#L5) · [VM cleanup](../system/stub/stub.asm#L16)

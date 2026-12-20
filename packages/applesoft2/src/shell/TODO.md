# Applesoft2 shell TODO

## Check `MD <path>` with ProDOS

- [x] Boot ProDOS with `BIN/MD` installed. Create `BIN` on a second volume and confirm it with `CATALOG`.

## Argument services for the commands

`ReadPath` and `ReadInt` are done ([args.asm](args.asm)). Each further service must save more command bytes than it costs the shell: the SHELL segment already moved down a page for `ReadInt`.

- [x] `AtEnd`: Y = offset, skips the spaces and returns Z set at CR (Y at it). Replaces the trailing-text loops in `cols.asm` and `md.asm`; `binload.asm` could drop its use of the resident `NEXT_NONSPACE` and `AFTER`.
- [x] `Usage`: A/X = text; prints `USAGE: `, the text and a CR. Replaces the message loops of `cols.asm` and `type.asm`.
- [ ] `ReadHex`: the hex twin of `ReadInt` (`$` or bare), for `BLOAD`/`BRUN` addresses and monitor-like commands. Likely a radix mode of `ReadInt` rather than a new service.
- [x] `ReadWord`: a bare identifier into a buffer, upper-cased, for `ALIAS` and `NAME=value` or `-flag` arguments. Stops at a space, CR or `=` and returns the stopping character in A. `ALIAS` is its first caller (23 bytes saved, with its `KEY` sharing `BACKPATH`).
- [ ] `ReadOption`: match a keyword against a table and return its index, for switches, subcommands and named choices (`ON|OFF`, `ADD|DEL|LIST`, `-R`). Blocked until a command takes a keyword argument; build it on `ReadWord`.
- [ ] `PrintNumber`: a service wrapper over `PRNUM` for commands that print sizes and counts.

## Command context

- [ ] Add a shell-owned `GetCommandContext` service through the fixed stub dispatcher at `$BD00`. Keep the existing command entry contract with the argument length in `A` and the argument pointer in `X/Y`.
- [ ] Have the service return a pointer to a read-only record containing its size, the argument pointer and length, and the memory ceiling from before the command loaded. Keep the record valid for the invocation, including while a nested command runs. Define the record and selector in the checked-in shell interface.
- [ ] Use the context's memory ceiling in `BLOAD` and `BRUN` to remove their direct import of `shell::COMMANDHIMEM`. [Binary loader](commands/binload/binload.asm)

## Remaining BASIC dependencies

The stub has a global service table. BASIC supplies its handlers and banking settings, and the shell clears the slots owned by a command when it returns.

### Shell

- [x] `LOADCOMMAND` no longer reads BASIC's state: BASIC keeps the resident `LOADMODE` (`LM_BOUNDED`: `LOADBASE`/`LOADTOP` are valid, `LM_STRICT`: a program is calling) and the shell tests it with `BIT`. [Command loading](shell.asm#L180)
- [x] `CD` no longer reads `HSTATE`: it tests `LOADMODE`'s `LM_STRICT` (set exactly while a program calls) before initializing the shell's `BIN` path. BASIC still uses the shell's `SHELLONLY` boundary to keep programs from invoking the shell's `QUIT`. [CD](shell.asm#L28) · [Built-in command table](shell.asm#L368)

### Resident and stub

- [ ] `PR#` reinstalls BASIC's output hook when called from a program. `PREFIX` can queue its result for BASIC's next `INPUT`. [PR#](shell.asm#L488) · [PREFIX](shell.asm#L511)
- [x] BASIC's session state (the command buffer, hook character, immediate compiler vector, token buffer bounds, `LIST` range, `CALLVEC`, `LOADAT`, `CHAIN`, `LCREADY` and the immediate-mode name table) lives in a block the resident only reserves (`SESSION`, `SESSION_SIZE` bytes); its layout is BASIC's own ([session.asm](commands/basic/session.asm)). What stays in the resident is what the resident or the shell reads: `HSTATE`, `HOOKVEC`, `ORIGCSW`, `LOADED`, `READY`, `LOADBASE`/`LOADTOP`/`LOADMODE` and `LCENTRY` (which defaults to `RUNTIME_ORG`). [Resident state](../system/resident/resident.asm#L518)
- [x] `LCENTER` calls the aux card's program through the resident `LCENTRY` (BASIC's relocator sets it to `RUNTIME_ORG`), and the direct-mode flag and `LIST` range (`DIRECT`, `DIRECT_FIRST`, `DIRECT_LAST`) moved from the stub data to the resident's BASIC state, so the stub names nothing of BASIC's. [Runtime entry](../system/stub/stub.asm#L167) · [Resident state](../system/resident/resident.asm#L518)
- [x] The stub deletes the regions by the common `MAP_PREFIX` (the VM removes by name prefix), so it no longer names BASIC's runtime and lister regions; BASIC's `ADDREGIONS` adds them. [Region names](../system/regions.asm#L5) · [VM cleanup](../system/stub/stub.asm#L16)

## Resident routines only the shell uses

Found by grepping the references outside `resident.asm`. Only the shell, `aliases.asm` and the shell commands use these, not BASIC.

- [x] `QUITCMD`, `PRNUM`, `PREFIX` with `PATHPARMS`, `PREFIXPARMS` and `QUITPARMS`: moved into `shell.asm`; the SHELL segment now starts at `$AA00` to make room (`ReadInt` took one more page).
- [ ] `FILEINFO`: only `shell.asm` calls it directly, and BASIC reaches it through `LOADFILE`. Check that `LOADFILE` is the other caller, then move it.
- [ ] `READFILE`: used by `shell.asm` and `alias.asm`; BASIC reaches it only through `LOADFILE`.
- [ ] `PRINTERRORCODE`: used by `shell.asm` and `aliases.asm` only.
- [ ] `NEXT_NONSPACE` and `AFTER`: only `binload.asm` uses them (a shell command).
- [ ] `INFOPARMS`, `OPENPARMS`, `READPARMS`, `CLOSEPARMS`: the shell commands may use their own copies (`catalog.asm`, `alias.asm`); check the references before moving.

Used by BASIC only, and so candidates for its command image: `HOOKON`, `ORIGCSW`, `HOOKVEC`, `LOADFILE`, `LOADFAIL`, `LOADED`, `QUOTED`, `MSGNOPROG`, `MSGNOTPROG`, `MSGNOTHERE`. `HSTATE` stays: `PRNUM` and `PREFIX` read it. `ERRMSG` stays too: the shell's `errorout` macro calls it. `FILEINFO` and `READFILE` stay while BASIC loads files through `LOADFILE` (a copy in BASIC would duplicate about 160 bytes). `SESSION` is BASIC's already.

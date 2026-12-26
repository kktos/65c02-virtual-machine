# Applesoft2 shell TODO

## Check `MD <path>` with ProDOS

- [x] Boot ProDOS with `BIN/MD` installed. Create `BIN` on a second volume and confirm it with `CATALOG`.

## Argument services for the commands

`ReadPath` and `ReadInt` are done ([args.asm](args.asm)). Each further service must save more command bytes than it costs the shell: the SHELL segment already moved down a page for `ReadInt`.

- [x] `AtEnd`: Y = offset, skips the spaces and returns Z set at CR (Y at it). Replaces the trailing-text loops in `cols.asm` and `md.asm`; `binload.asm` could drop its use of the resident `NEXT_NONSPACE` and `AFTER`.
- [x] `Usage`: A/X = text; prints `USAGE: `, the text and a CR. Replaces the message loops of `cols.asm` and `type.asm`.
- [x] `ReadHex`: `ReadInt` accepts decimal and `$`-prefixed hexadecimal for all numeric shell arguments.
- [x] `ReadWord`: a bare identifier into a buffer, upper-cased, for `ALIAS` and `NAME=value` or `-flag` arguments. Stops at a space, CR or `=` and returns the stopping character in A. `ALIAS` is its first caller (23 bytes saved, with its `KEY` sharing `BACKPATH`).
- [ ] `ReadOption`: match a keyword against a table and return its index, for switches, subcommands and named choices (`ON|OFF`, `ADD|DEL|LIST`, `-R`). Blocked until a command takes a keyword argument; build it on `ReadWord`.
- [x] `PrintNumber`: prints an unsigned 24-bit value in decimal (A/X/Y = low/mid/high), right-aligned in a field of the given width. `CATALOG` uses it for sizes, replacing its own routine. The SHELL segment moved down to `$A900` for it, and the stub's last service slot is taken (the dispatch test now claims the slot below `Usage`).

## Command context

- [x] The memory ceiling is a zero-page byte, `CMD_HIMEM` (`$05`, in [shell.intf.asm](../includes/shell.intf.asm)). The shell saves the outer value on the stack, sets it before it calls a command and restores it after, so nested commands each see their own. `BLOAD` and `BRUN` read it and no longer import `shell::COMMANDHIMEM`. [Binary loader](commands/binload/binload.asm)
- [ ] A `GetCommandContext` service returning a record (size, argument pointer and length, ceiling) only when a second field needs sharing: the record would replace the byte, and `size` gives it room to grow.

## Remaining BASIC dependencies

The stub has a global service table. BASIC supplies its handlers and banking settings, and the shell clears the slots owned by a command when it returns.

### Shell

- [x] `LOADCOMMAND` no longer reads BASIC's state: BASIC keeps the resident `LOADMODE` (`LM_BOUNDED`: `LOADBASE`/`LOADTOP` are valid, `LM_STRICT`: a program is calling) and the shell tests it with `BIT`. [Command loading](shell.asm#L180)
- [x] `CD` no longer reads `HOOKSTATE`: it tests `LOADMODE`'s `LM_STRICT` (set while BASIC invokes a shell command) before initializing the shell's `BIN` path. The shell's `Execute` service enforces the `SHELLONLY` boundary for callers such as BASIC. [CD](shell.asm#L32) · [Shell dispatch](execute.asm#L44)

### Resident and stub

- [ ] `PR#` reinstalls BASIC's output hook when called from a program. `PREFIX` can queue its result for BASIC's next `INPUT`. [PR#](shell.asm#L488) · [PREFIX](shell.asm#L511)
- [ ] Investigate `HOOKSTATE`: it looks like BASIC's state, so why is it in the kernel? Only BASIC writes it ([hook.asm](commands/basic/cli/hook.asm), [run.asm](commands/basic/cli/run.asm), [basic.asm](commands/basic/cli/basic.asm)). The shell reads it only in `PR#` and `PREFIX`, to know whether a running program called them. `LOADMODE`'s `LM_STRICT` may already answer that: the hook sets it along with `HOOK_EXEC` and clears it along with `HOOK_IDLE`, and `CD` already tests it. If so, `HOOKSTATE` moves into the `session` namespace. Rename it `HOOK_STATE` in either case, to match the `HOOK_*` values. [Resident state](../system/resident/resident.asm#L514)
- [ ] Investigate whether `PENDBUF`/`PENDLEN` are necessary when `PREFIX` is called under `HOOKSTATE` (`HOOK_EXEC`). Check how original Applesoft BASIC / BASIC.SYSTEM handles the result: would the standard input buffer `sys::IBUF` (`$0200`) suffice? Verify its lifetime and possible overwrites between the command and the next `INPUT` (e.g. another shell command or `GET`) before removing the pending buffer and its extra copy. [PREFIX](shell.asm#L537) · [READLINE](commands/basic/runtime/statements/input.statement.asm#L101)
- [x] BASIC's session state (the command length, hook character, runtime entry mode, `LIST` range, `CALLVEC`, `LOADAT`, `CHAIN`, `LCREADY`, `LOADED` and `READY`) lives in a block the resident only reserves (`SESSION`, `SESSION_SIZE` bytes); its layout is BASIC's own, in the `session` namespace ([session.asm](commands/basic/session.asm)). What stays in the resident is what the resident or the shell reads: `HOOKSTATE`, `HOOKVEC`, `ORIGCSW`, `LOADBASE`/`LOADTOP`/`LOADMODE` and `LCENTRY` (which defaults to `RUNTIME_ORG`). [Resident state](../system/resident/resident.asm#L510)
- [x] `LCENTER` calls the aux card's program through the resident `LCENTRY` (BASIC's relocator sets it to `RUNTIME_ORG`), and the direct-mode flag and `LIST` range (`DIRECT`, `DIRECT_FIRST`, `DIRECT_LAST`) moved from the stub data to the resident's BASIC state, so the stub names nothing of BASIC's. [Runtime entry](../system/stub/stub.asm#L167) · [Resident state](../system/resident/resident.asm#L510)
- [x] The stub deletes the regions by the common `MAP_PREFIX` (the VM removes by name prefix), so it no longer names BASIC's runtime and lister regions; BASIC's `ADDREGIONS` adds them. [Region names](../system/regions.asm#L5) · [VM cleanup](../system/stub/stub.asm#L16)

## BASIC input

- [ ] Investigate simplifying numeric `GET`: it reads a single character but currently uses `IBUF`, `TXFROM`, `PARSEITEM` and `FIN` to parse it. Check original Applesoft BASIC behaviour for non-digit input (especially spaces, commas and signs), then consider converting ASCII `'0'`–`'9'` directly to a numeric value and reusing the normal assignment/conversion path for integer and real targets, without touching `IBUF`. Compare code size and verify compatibility before replacing the parser. [GET](commands/basic/runtime/statements/get.statement.asm#L22) · [PARSEITEM](commands/basic/runtime/statements/data.statement.asm#L232)

## Resident routines only the shell uses

Found by grepping the references outside `resident.asm`. Only the shell, `aliases.asm` and the shell commands use these, not BASIC.

- [x] `QUITCMD`, `PRNUM`, `PREFIX` with `PATHPARMS`, `PREFIXPARMS` and `QUITPARMS`: moved into `shell.asm`; the SHELL segment now starts at `$AA00` to make room (`ReadInt` took one more page).
- [ ] `FILEINFO`: only `shell.asm` calls it directly, and BASIC reaches it through `LOADFILE`. Check that `LOADFILE` is the other caller, then move it.
- [ ] `READFILE`: used by `shell.asm` and `alias.asm`; BASIC reaches it only through `LOADFILE`.
- [ ] `PRINTERRORCODE`: used by `shell.asm` and `aliases.asm` only.
- [ ] `NEXT_NONSPACE` and `AFTER`: only `binload.asm` uses them (a shell command).
- [ ] `INFOPARMS`, `OPENPARMS`, `READPARMS`, `CLOSEPARMS`: the shell commands may use their own copies (`catalog.asm`, `alias.asm`); check the references before moving.

Used by BASIC only, and so candidates for its command image: `HOOKON`, `ORIGCSW`, `HOOKVEC`, `LOADFILE`, `LOADFAIL`. `HOOKSTATE` stays: `PRNUM` and `PREFIX` read it. `ERRMSG` stays too: the shell's `errorout` macro calls it. `FILEINFO` and `READFILE` stay while BASIC loads files through `LOADFILE` (a copy in BASIC would duplicate about 160 bytes). `SESSION` is BASIC's already.

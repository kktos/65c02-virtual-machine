# Shell modules

**Design proposal.** Load a relocatable library into main RAM on first use, initialize it once and keep it
available until the command that loaded it returns. A module exports an interface that its caller can use
repeatedly. The first client is the [stream dispatcher](STREAMS.md#loading-modules-on-demand). A converter,
device driver or shared library can use the same loader without implementing a stream.

The shell already loads relocatable commands. The work here is to separate loading an image from running a
command, then give loaded modules a lifetime, a compatibility check and a way to export an interface.
The names and binary layouts below are proposals. No module service exists yet.

## Table of contents

- [Commands and modules](#commands-and-modules)
- [A first load and a cache hit](#a-first-load-and-a-cache-hit)
- [Loader interface](#loader-interface)
  - [Names and identity](#names-and-identity)
  - [Operations](#operations)
- [Image and ABI](#image-and-abi)
  - [Existing relocation format](#existing-relocation-format)
  - [Proposed module header](#proposed-module-header)
  - [Initialization and exports](#initialization-and-exports)
- [Memory placement](#memory-placement)
  - [Bounds and reservations](#bounds-and-reservations)
  - [Worked example](#worked-example)
  - [Buffers and scratch space](#buffers-and-scratch-space)
- [Ownership and cleanup](#ownership-and-cleanup)
  - [Nested commands](#nested-commands)
  - [Dependencies and rollback](#dependencies-and-rollback)
  - [Command return](#command-return)
- [Implementation and tests](#implementation-and-tests)
- [Open decisions](#open-decisions)

## Commands and modules

| Concern | Disk command | On-demand module |
| --- | --- | --- |
| Lookup | Command name in BIN | Module class and name under BIN |
| Placement | Relocatable commands load below the active limit | Same placement rules, below the current command and prior reservations |
| Entry | Receives command arguments | Initializer returns an export descriptor |
| Owner | New invocation | Current invocation |
| Return | Command ends and its memory is reclaimed | Caller receives the interface and the image stays live |
| Repeated use | Another invocation | Reuse the initialized image |
| Cleanup | Shell unwinds the invocation | Finalize before the owning invocation unwinds |

```text
                     Relocatable loader
                  read · validate · relocate
                             │
             ┌───────────────┴───────────────┐
             ▼                               ▼
        Disk command                    Module on a miss
             │                               │
      Create child owner              Keep current owner
             │                               │
      Run command entry               Run initializer
             │                               │
      Return exit status              Return descriptor
             │                               │
      Release child scope             Reuse loaded code
                                             │
                                      Owner returns
                                             │
                                      Finalize and release
```

Share file I/O, bounds checks and relocation. Keep command argument parsing, aliases, exit status reporting and
creation of a new owner in the command path. Calling a module initializer through
[CALLCOMMAND](../system/stub/stub.helpers.asm) would remove its registrations as soon as it returned.

## A first load and a cache hit

Suppose a command opens `@SERIAL:2`, closes it and later opens `@SERIAL:1`.

1. The stream dispatcher finds no SERIAL provider. It asks for the Stream class, name SERIAL and the stream
   interface version it understands. The slot number belongs to the stream provider.
2. The loader finds no visible module with that key. It reserves a record and pages, loads
   `BIN/STREAMS/SERIAL`, relocates the image and checks its header.
3. The initializer returns a descriptor. The stream dispatcher validates the provider name and entry point,
   then registers it under the loading command's owner. Only now is the provider visible.
4. The dispatcher calls Open for slot 2. Close releases the port and that stream's context. The descriptor
   and code stay valid. The second Open goes straight through the registry and receives slot 1.
5. On command return the shell closes any outstanding streams, finalizes SERIAL, unregisters it and
   restores the previous memory ceiling.

```text
Command starts
  ├─ OpenStream @SERIAL:2
  │    ├─ Load and initialize SERIAL
  │    └─ Open port 2
  ├─ CloseStream ───────── release port 2, keep SERIAL
  ├─ OpenStream @SERIAL:1
  │    └─ Reuse SERIAL and open port 1
  ├─ CloseStream ───────── release port 1
  └─ Command returns ───── finalize SERIAL and reclaim its pages
```

For a converter the same load could return a table of conversion routines. The loader never parses stream
paths, assigns stream IDs, interprets converter inputs or knows how to release a serial port.

## Loader interface

### Names and identity

Use a **class and canonical name** as the cache key. The class selects a shell-controlled directory and a
descriptor validator. Only Stream needs a directory initially. A later Converter class could map to
`BIN/CONVERTERS` without competing with a stream of the same name.

Resolve relative to the shell's pinned [BIN directory](shell.asm). Fold names to uppercase, require one legal
ProDOS component, check the full path length and reject truncation. Never use a caller-supplied directory or
search the current prefix. Check compatibility on cache hits too. An incompatible visible version returns an
error instead of silently loading a second copy.

A command can also publish an interface directly. For example, BASIC registers PROGRAM and the shell owns FILE.
The stream registry checks these first. Neither requires a disk module or an entry in the module cache.

### Operations

Start with internal routines. Only expose a shell selector once a command needs to load a module directly.
Commands and modules must reach system services through the public includes and stub, without importing
private shell addresses from a symbol file.

| Proposed operation | Result and responsibility |
| --- | --- |
| `ReservePages(count)` | Reserve contiguous whole pages in the current scope and return the base page |
| `LoadRelocatable(path, bounds)` | Load and validate one image, apply fixups and return base, payload start and payload end |
| `LoadModule(class, name, version)` | Return a borrowed descriptor, loading, initializing and publishing it on a miss |
| `ReleaseScope(owner)` | Finalize and forget the owner's modules before restoring the saved ceiling |

For a public LoadModule, pass A/X as the low/high address of a main RAM request containing class, a pointer to a
length-prefixed name and the required interface version. Return the descriptor address in A/X with carry clear.
On failure set carry and return the error in A. Copy any name needed beyond the call into stable storage.

The caller may invoke the exported interface until the owner returns. It may release an instance through that
interface at any time. There is no public ReleaseModule in the first version. A caller cannot safely unload a
library while a child, callback or another module holds an address inside it.

## Image and ABI

### Existing relocation format

Reuse the [linker writer](../includes/relocs.linker.asm), [format constants](../includes/abi.asm),
[RELOCBOUNDS](../system/stub/stub.helpers.asm) and [RELOCATE](shell.asm). Today the outer file layout is:

```text
file base + 0     RELOC_TRAP
          + 1     RELOC_VERSION
          + 2     word offset of relocation table from file base
          + 4     relocatable segment
table offset      distances between high-byte fixups, terminated by zero
```

The linker accounts for the header when encoding segment-relative targets. Page alignment leaves low bytes
unchanged. The loader checks the table before patching high bytes in a second pass. Keep the existing checks
for header, offsets, distance limits, file bounds and terminator. Retain the original page-aligned base
separately from the payload address. The command path currently adjusts DEST to the entry after relocation.

Build each module as a single relocatable segment. Keep its header, export table, local routines, constants and
static state in that segment. Calls outside the image use the stable public ABI. Reusing the file encoding does
not require treating a module as an executable shell command.

### Proposed module header

Give the payload a small, inspectable header so an ordinary command or incompatible module can be rejected
**before calling any of its code**. One possible layout follows. All words are little-endian.

| Payload offset | Size | Field |
| --- | --- | --- |
| 0 | 3 | Module signature, proposed ASCII `MOD` |
| 3 | 1 | Module ABI version |
| 4 | 1 | Interface class |
| 5 | 1 | Class interface version |
| 6 | 2 | Relocated initializer address |
| 8 | 2 | Relocated finalizer address, zero if absent |

The outer relocation version describes how to load bytes. The module ABI version describes how to initialize
and finalize. The class version describes the returned descriptor. Use exact version matching initially.
Validate header extent, signature, versions, class and nonzero required pointers. Check targets against the
relocated payload, excluding the relocation table and header. Reserve a distinct file identity or add a
command-side rejection check so the command loader cannot jump into module metadata. Settle this before
shipping disk modules. Format checks catch incompatible images. Loaded machine code must still be trusted.

### Initialization and exports

Call the validated initializer under the current owner with main zero page, main stack and ROM mapped. Return
with the same mapping and stack discipline. Use carry clear and A/X for the address of a stable descriptor
inside the module. On failure use carry set and an error in A. The initializer cleans up its own partial work
before returning an error. It may acquire dependencies through the loader.

The class adapter checks the complete descriptor and any embedded names and callable pointers before publishing.
For Stream this is the [provider ABI](STREAMS.md#provider-abi). For a stateless converter it could be a single
entry address. Keep per-use state in separate contexts when concurrent users are allowed.

A finalizer takes no arguments in this proposal. Invoke it once for a successful initialization, including
when descriptor validation or publication subsequently fails. It releases module-wide resources. It may use
already initialized dependencies and must leave the caller's mapping intact. Forbid new loads during teardown.
Record a cleanup error and continue unwinding the remaining modules.

## Memory placement

### Bounds and reservations

Reserve pages downwards in main RAM. Auxiliary RAM already holds EDIT's buffer and compiler workspace, and
BASIC uses the auxiliary stack and language card. No permanent handler area is needed.

```text
upper = current HIMEMPAGE
lower = active safe lower page
if BASIC child bounds apply
    upper = min(upper, LOADTOP)
    lower = max(lower, LOADBASE)
reject zero pages, arithmetic overflow or count > upper - lower
base = upper - count
reserve [base, upper)
HIMEMPAGE = base
```

Check that lower does not exceed upper before subtracting. Use the legal free interval for this invocation,
excluding screen, shared buffers, live program images and other reserved regions. If a contiguous safe interval
cannot be established, fail the load. A marker on the VM memory map alone cannot protect memory.

- [BASIC](commands/basic/cli/basic.asm) derives child bounds from its program end, workspace, arrays and strings.
  Preserve its rules for an uninitialized workspace. The strict branch in [SHELLFILE](shell.asm) currently
  selects LOADTOP directly. Clamp subsequent command and module loads to the reduced ceiling as well.
- [CMD_HIMEM](../includes/shell.intf.asm) is the ceiling from **before** the active command loaded. Leave it
  unchanged when loading a module. Save the current ceiling at every rollback boundary.
- The current command loader budgets two pages per ProDOS block used. Include the relocation table in the
  reservation, bound the actual read to the allocated range and reject incomplete images. Keep the full
  reservation initially. Measure any benefit before reclaiming relocation-only pages.
- Lower the ceiling before an initializer can recurse. Pass the original exclusive upper limit explicitly to
  the bounded file reader. Update the VM's HIMEM marker and add/remove regions for live modules.
- Audit other writers, including BLOAD, fixed-address command exceptions, named program loads and EDIT's
  compilation limit. A cached image remains live after the last stream closes.

### Worked example

These addresses illustrate a command loading two modules and one buffer. They are not fixed placements.

```text
         Both streams open               After closing BAS
$A000 ┌────────────────────────┐      ┌────────────────────────┐  Saved ceiling
      │ COPY           8 pages │      │ COPY                   │
$9800 ├────────────────────────┤      ├────────────────────────┤
      │ BAS decoder    4 pages │      │ BAS decoder     cached │
$9400 ├────────────────────────┤      ├────────────────────────┤
      │ File buffer    4 pages │      │ File buffer   reusable │
$9000 ├────────────────────────┤      ├────────────────────────┤
      │ SERIAL         2 pages │      │ SERIAL          active │
$8E00 ├────────────────────────┤      ├────────────────────────┤  HIMEMPAGE
      │ Free pages             │      │ Free pages             │
      └────────────────────────┘      └────────────────────────┘  Lower bound
```

Closing BAS first makes its file buffer reusable. Raising HIMEM to $9800 at that point would expose SERIAL to
the next load. Keep the ceiling at $8E00 until scope teardown. When COPY returns, discard its reservations
and restore $A000. No code moves and no reference count is needed.

### Buffers and scratch space

Keep module code and static tables for the scope, private contexts for each live instance, and large work
buffers in separately reserved pages. Reuse free buffer pages within the owning scope to bound repeated opens.
If peak retention becomes costly, consider deferred reclamation of contiguous free blocks at the allocation
frontier before introducing a general heap or a public AllocPages/FreePages API.

The resident file reader uses its own 1 KB ProDOS buffer. A live file stream must have a different page-aligned
buffer if another module can load while it is open. Close the loader's file before entering module code.
Do not retain descriptors, names or saved call state in CMD_SCRATCH, PATHBUF or shared MLI parameter blocks.
Preserve any outer loader state still needed across nested calls, including bounds, destination, argument
pointers and error status. Finish using shared relocation scratch before calling an initializer.

## Ownership and cleanup

### Nested commands

Use the active [CURRENT_OWNER](../system/stub/stub.helpers.asm) and a bounded module table. Each record needs
a stable key, owner, state, image bounds, descriptor, finalizer and initialization order. Store the order
separately from allocation order if an initializer loads another module.

```text
BASIC                              owns PROGRAM
└─ Outer command                   owns converter A and its buffers
   └─ Child command                borrows A and owns driver B

Return order
  Child returns ────────────────►  finalize B, keep A and PROGRAM
  Outer command returns ────────►  finalize A, keep PROGRAM
  BASIC returns ────────────────►  unregister PROGRAM
```

Look up ready modules in the current and ancestor scopes only. A child borrows an ancestor's code. Charge new
instance storage to the consumer and clear all references to it before the child returns. Never attach a
child-owned dependency to a longer-lived parent's static state. A persistent INSTALL command would require
different ownership rules.

### Dependencies and rollback

Use the states **free → loading → ready → finalizing → free**. Reserve the record before loading. A request
for a loading module signals a dependency cycle. Bound the depth by both table capacity and available stack.
Distinguish a missing file, bad image, incompatible interface, cycle, exhausted table, insufficient memory,
initializer failure and publication failure. Preserve underlying ProDOS errors where possible.

For each cache miss, save the ceiling and the position in the successful-initialization list. Commit the
module only after validation and publication. On failure unwind work since that checkpoint, remove provisional
records and map entries, and restore the saved ceiling. Leave pre-existing modules and open resources intact.
Do not let provisional resources escape to unrelated callers during initialization.

For example, A reserves pages and its initializer loads B. B finishes first. If A succeeds, the completion
order is B then A, so finalize A before B. If A fails, discard its partial state and finalize B only if this
attempt introduced B. A prior cache hit for B survives the rollback. A later failure to open an instance of a
successfully published A leaves A cached.

### Command return

Hook cleanup inside [CALLCOMMAND](../system/stub/stub.helpers.asm) after the command returns and before its
service table sweep and owner decrement. Coordinate with [the command wrapper](../system/resident/resident.asm)
and [shell ceiling restore](shell.asm).

1. Save command status. Close outstanding instances while all providers are callable. For streams close filters
   before their underlying streams.
2. Finalize owned modules in reverse completion order. Keep dependencies callable until their turn.
3. Remove published interfaces, module records, VM regions and owned service registrations. Restore the parent
   owner and scratch state.
4. Restore the saved ceiling, CMD_HIMEM and mapping. Preserve an earlier command failure over cleanup errors.

Prompt-level built-ins that load modules need an explicit temporary scope. Otherwise owner zero would retain
their modules for the shell session. Limit the first implementation to invocations with a defined cleanup path.

## Implementation and tests

1. **Extract the common image loader.** Preserve existing command behavior and relocation checks. Follow the
   [project's build and comparison rules](../../AGENTS.md). Exercise ordinary commands, malformed relocation
   tables and nested execution from BASIC.
2. **Add reservations and scopes.** Test exact fit, one page short, subtraction underflow, BASIC bounds and a
   child load when LOADTOP exceeds current HIMEMPAGE. Verify sentinel bytes around live images and restored
   ceiling, owner, mapping and map entries on every exit.
3. **Prove the generic ABI.** Use a tiny test library with an exported routine and initialization/finalization
   counters. Load it at two addresses. Reject command images, bad headers, wrong versions and invalid pointers
   before calling them. Verify cache reuse, separate instance state and reinitialization in a later invocation.
4. **Exercise dependencies and faults.** Cover A → B, A → B → A, table exhaustion, failed relocation, failed
   initialization, rejected exports, failed finalization and child borrowing. Check rollback with both newly
   loaded and previously cached dependencies.
5. **Connect streams.** Load MEM on demand, then load another module with FILE open. Verify the remaining file
   bytes, out-of-order closes, repeated opens and early command exit. Follow the
   [stream test plan](STREAMS.md#delivery-and-verification) in the
   [headless system suite](../../tests/applesoft2System.test.ts). Measure resident bytes, peak pages and stack
   usage before fixing table capacities.

## Open decisions

- Choose ProDOS file identification, module signature, version numbers and error codes. Decide whether to
  rename the shared linker writer while retaining compatibility with existing command builds.
- Measure the module record size and maximum nesting that fit in the shell. Decide where to keep rollback
  checkpoints and whether to support dependencies in the first implementation.
- Decide when to expose LoadModule to commands, how additional interface classes register validators and
  whether built-ins need temporary scopes. No persistent installation or general heap is required for streams.

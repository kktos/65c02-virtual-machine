# Applesoft2 memory management

**Kernel memory service (foundation implemented; remaining design proposal).** The kernel should be able to answer four questions for the shell, BASIC and extensions.
What RAM exists? Which bytes are in use? Who owns them? Where can the next allocation fit?

The agreed approach is **hybrid**. Describe regions to the byte, allocate ordinary RAM in 256-byte pages,
leave small objects to their owners and initially allocate expansion RAM in whole banks. Start by observing
the existing system. Give the manager responsibility for placement once its accounting agrees with the
machine. The [module loader](MODULES.md) and [stream providers](STREAMS.md) are early clients.

The memory manager belongs to the resident kernel, not to the shell. The shell, BASIC, commands and modules are
clients. Allocation records describe physical ownership; the loader decides whether an image can execute in
a particular mapping. MAIN and AUX selectors are not interchangeable execution targets. Ordinary commands and
modules continue to execute in MAIN; arbitrary AUX command execution is a separate future ABI.

## Implemented foundation

[KernelService::Memory](../includes/kernel.intf.asm) is a single dispatch selector, with the implementation in
[system/resident/memory.asm](../system/resident/memory.asm). It works without VM instrumentation.
A selects the MemoryOp, X and Y carry operation-specific arguments (low/high for a word), and
results use A, X and Y as needed. Carry set indicates an error in A.
As with all kernel services, callers must be in binary mode (D clear) on entry.
BankState returns the encoded state in A: Available = 0, Absent = 1, System = 2, Leased = $80.
Inside the kernel, FIND_BANK returns these values with the corresponding Z (available) and N (leased) flags;
the public BankState call returns the state in A and owner in X, not these N/Z guarantees.

| Operation | Current behavior |
| --- | --- |
| MainBounds | Returns the legacy candidate MAIN page interval, clamping strict BASIC bounds to HIMEM. It is not a grant or a free-space report. |
| MainRange | Returns the exclusive end of the contiguous MAIN range from a byte address, within a caller-supplied ceiling. The query creates no reservation. |
| AllocMem | X = page count, Y = memory space (currently MAIN). Returns the handle in A/X and the first page in Y. |
| AllocLargest | Y = MAIN. Returns the first page in Y and a read-only pointer to the granted MemoryRegion in A/X. |
| FreeMem | X/Y = handle low/high. Releases an AllocMem or AllocLargest grant owned by the active command. |
| GetRegions | Returns a read-only MAIN pointer (A/X) and slot count (Y) for the unified reservation table. Skip slots whose Space is Unused. |
| BankState | Queries an actual AUX selector: absent (including mirrors), system (0), available or leased, with the lease owner. |
| AllocBank | Leases the lowest available nonzero physical AUX selector. |
| ReserveBank | Leases one specified nonzero physical selector. |
| FreeBank | Releases a live lease using its opaque 16-bit handle; only the invoking owner can release it. |

The [bootstrap](../system/relocator.asm) dedicates the MAIN page immediately below SHELL to the
reservation table. Its address doubles as initial HIMEM. This lets the kernel use absolute indexed
access before any allocation service is available. INIT_REGIONS copies 96 bytes of fixed records
from the installer and clears the remaining 160 bytes on every boot. The high MAIN system reservation
covers the table itself. Commands obtain its address and capacity through GetRegions.

The table has 32 eight-byte records (256 bytes). Twelve entries are initialized
with conservative fixed reservations, including each LC window and shared upper LC separately. The
remaining 20 slots cover command images, workspaces, transfers and expansion bank leases.
Space identifies an unused slot (zero),
a paged physical region, or AuxBank (a whole physical expansion bank, with both page fields zero).
Fixed reservations have owner and handle zero and the Fixed flag; a dynamic lease has a nonzero owner
and handle. Unused slots have no meaningful fields except Space. Other pages are unclassified, not free.
Handles are nonzero and never reused within a system session; after $FFFF successful grants the service
refuses further grants until restart. A command return releases all its leases, including on an error
status, before its owner number can be reused.
Owner zero may query but cannot acquire leases. Neither reservation nor release changes the MMU or clears RAM.
Clients must restore selector zero and the MAIN mapping before calling the service or returning. A bank lease
is storage ownership, not a flat pointer or permission to run arbitrary code from the bank.

AllocMem and AllocLargest currently use the conservative MAIN window. Interior gaps, AUX0 page allocations, BASIC heap
loans and the module loader remain planned. BASIC still manages its growing heap outside the table. The
fixed portion of the reservation table is conservative, not a byte-accurate occupancy map. The shell and resident kernel
move down three pages to make room for this service, keeping fixed scratch and stub addresses unchanged.
Rebuild the system and all disk commands together, since some existing commands import resident addresses.

## Table of contents

- [Implemented foundation](#implemented-foundation)
- [What exists today](#what-exists-today)
- [Memory spaces](#memory-spaces)
- [Regions and reservations](#regions-and-reservations)
  - [Exact bytes and whole pages](#exact-bytes-and-whole-pages)
  - [Region records](#region-records)
  - [Finding free space](#finding-free-space)
- [Kernel interface](#kernel-interface)
  - [Allocation requests](#allocation-requests)
  - [Placement and HIMEM](#placement-and-himem)
- [Ownership and cleanup](#ownership-and-cleanup)
- [BASIC and EDIT](#basic-and-edit)
- [Expansion RAM](#expansion-ram)
- [MEM and the VM map](#mem-and-the-vm-map)
- [Roadmap and verification](#roadmap-and-verification)
  - [Command loader reservations](#command-loader-reservations)
  - [Removing BASIC dependencies from the kernel](#removing-basic-dependencies-from-the-kernel)
  - [Following milestones](#following-milestones)
- [Open decisions](#open-decisions)

## What exists today

| Mechanism | What it tells us |
| --- | --- |
| [PROBERAM](../system/relocator.asm) | Total installed RAM and one selector per distinct auxiliary bank, accounting for mirrored selectors |
| [GetRamInfo](../includes/kernel.intf.asm) | Read-only startup inventory, including main RAM in TotalKiB and auxiliary bank zero in AuxBanks |
| [MEM](commands/mem/mem.asm) | RAM inventory and expansion ranges, plus live reservations via MEM MAP |
| [HIMEMPAGE and the command loader](shell.asm) | Current upper limit for top-down placement and the ceiling saved across command calls |
| [BASIC child bounds](commands/basic/cli/basic.asm) | The whole pages a child can use without overwriting BASIC's program, variables, arrays or strings |
| [CURRENT_OWNER](../system/stub/stub.helpers.asm) | Active command invocation and the service registrations to remove on return |
| [ProDOS BITMAP](../system/relocator.asm) | Main pages marked taken from ProDOS's perspective, including the stub pages claimed at startup |
| [VM region names](../system/regions.asm) | Labels used by the emulator to display memory occupied by the system |

Keep three responsibilities separate. The **inventory** describes hardware and stays immutable until exit.
The **manager** records live reservations and their owners. The **allocator** searches for a legal placement
and commits a reservation. MEM and the emulator consume the manager's information. Neither display is needed
for allocation on real hardware.

## Memory spaces

A 16-bit address alone does not identify memory on the Apple //e. A location needs a space, a selector where
applicable, and an address. Distinguish the following cases.

| Space | Initial policy |
| --- | --- |
| Main RAM | Place commands, modules and directly accessible buffers in approved ranges |
| Auxiliary bank 0 | Track the screen, stub, BASIC and EDIT reservations explicitly. Relocate EDIT before sharing these pages |
| Main language card | Protect ProDOS, drivers and interrupt code |
| Auxiliary language card | Track the runtime, lister, monitor and map names according to their actual mappings |
| Expansion banks | Lease distinct detected banks as whole units, excluding selector zero |

Model separately banked language-card windows and count shared physical storage only once. Exclude I/O,
unavailable mappings and protected system areas from ordinary allocations. A free main address says nothing
about the corresponding auxiliary address. A whole-bank lease gives exclusive use of that bank's accessible
storage. It does not create a flat 64 KiB pointer through the I/O window.

Seed the map from the actual [system segments](../system/segments.asm), startup reservations and live system
state. Include zero page, stack, input buffer, display pages, shell, kernel, stub in both banks, shared scratch
and ProDOS I/O buffers. Respect the startup disconnection of /RAM and existing ProDOS bitmap claims. Preserve
the distinction between transient relocator space and the installed system. Derive boundaries from symbols
and installation results so moving a segment does not invalidate a second hand-maintained address table.

## Regions and reservations

### Exact bytes and whole pages

Use half-open ranges internally. The start belongs to the region and the end is the first byte beyond it.
MEM can display inclusive final addresses. Allow an exclusive end of $10000 in calculations without wrapping
to zero.

For example, a BASIC program from $0801 through $327B has these bounds:

| View | Range | Meaning |
| --- | --- | --- |
| Exact bytes | [$0801, $327C) | What BASIC reports and MEM displays as $0801–$327B |
| Occupied pages | [$08, $33) | All pages touched by the program |
| Next possible whole page | $33 | First candidate above this program, subject to all other constraints |

Round occupied ranges **outward** and free intervals **inward**. The bytes at $0800 and $327C–$32FF do
not form allocatable pages. An owner can use padding within its own reservation. Only a genuinely free whole
page becomes available to another owner.

A page allocation records its full reserved extent even if the image occupies fewer bytes. Keep descriptive
subregions separate from exclusive claims. For example, EDIT may own one auxiliary reservation and describe
its code, gap buffer and compiler workspace inside it. Count the parent once. Shared scratch may have several
uses under the same reservation. A label neither authorizes reuse nor consumes extra pages.

### Region records

The implemented eight-byte page-based record already carries space, bank, first page, page count,
owner, flags and a word handle. Exact byte bounds and diagnostic names remain open for future extensions.

| Field | Purpose |
| --- | --- |
| Space and selector | Distinguish main, auxiliary and language-card locations |
| Start and extent | Preserve exact byte bounds and recover the protected extent |
| Owner | System or active invocation responsible for release |
| Kind and flags | Allocation policy, lifetime and descriptive attributes |
| Name | Stable label or name ID for MEM and the VM |
| Handle | Opaque allocation identity, potentially encoded by the table slot and generation |

A minimal page-only sketch of bank, start page, page count, owner, flags and a word name pointer costs seven
bytes per record, or 224 bytes for 32 records. **That is a lower bound.** Budget the extra space for byte
precision, mapping identity, full-bank lengths, names, stale-handle checks and any separate detail records.
A byte cannot directly express 256 pages. Use a wider count or an explicit whole-bank representation.
Measure the assembled footprint before fixing capacities. Keep name storage valid until the record is removed.

Possible attributes include system, fixed, allocated, locked, executable, read-only, shared and reclaimable.
Initially enforce ownership and placement in kernel calls. Executable and read-only describe intent on this
machine. Reclaimable would require a discard protocol before the kernel could evict anything. An address
handed to a caller stays stable for the life of the allocation.

### Finding free space

Start with an ordered list of occupied ranges in each space. Intersect the permitted allocation window with
the gaps between protected ranges. Merge overlapping page coverage for accounting, including adjacent byte
regions that share a page. Releasing one such region cannot free the page while the other is still live.
Reject conflicting claims before modifying the map. Do not equate an unclassified address with free RAM.

A page bitmap is another option. At one bit per 256-byte page it costs 32 bytes per 64 KiB bank.

| Installed RAM | Bitmap for every physical page |
| --- | ---: |
| 128 KiB | 64 B |
| 256 KiB | 128 B |
| 512 KiB | 256 B |
| 1 MiB | 512 B |
| 4 MiB | 2 KiB |
| 16 MiB | 8 KiB |

A bitmap speeds up occupancy checks but still needs owner and lifetime records. The region list suits
infrequent command and buffer allocations. Add an index only if measurements justify the resident cost.

## Kernel interface

Use `KernelService::Memory` with the operation in A. The [kernel interface](../includes/kernel.intf.asm)
defines the available selectors. The kernel chooses placement and assigns the current command as owner.

| Operation | Input | Result | Status |
| --- | --- | --- | --- |
| AllocMem | Memory space, nonzero page count | First page and handle | MAIN implemented |
| AllocLargest | Memory space | First page, page count and handle for the largest usable contiguous range | MAIN implemented |
| FreeMem | Handle from AllocMem or AllocLargest in X/Y (low/high) | Release a live allocation owned by the caller | MAIN implemented |
| MainRange | Pointer to a MainRangeRequest in X/Y (low/high) | Exclusive end of the range in A/X (low/high) | MAIN implemented |

MainRange takes byte addresses in `Start` and `Limit`. It clips the end at the first MAIN
reservation or the end of ordinary MAIN, whichever comes first. If the starting byte is
occupied or the ceiling is at or below it, the returned end equals `Start`.
Set `Replace` to zero for an ordinary query. EDIT supplies BASIC's retained program handle
so the kernel can skip that program's reservation when it starts on the requested page.
The query works with a full table, requires no active owner, and leaves ownership and HIMEM intact.
Call again before using the bound if reservations can change in the meantime.

### Allocation requests

Allocations consist of contiguous, page-aligned 256-byte pages. Callers accept the returned address.
The public API has no fixed address, address bounds or direction argument. Fixed reservations for
hardware, system structures and fixed-address file transfers stay internal to the kernel and loader.

```asm
    ldx #WORKSPACE_PAGES
    ldy #MemorySpace::Main
    memoryService MemoryOp::AllocMem
    bcs :failed
    sty WORKSPACE_PAGE
```

On success carry is clear, A/X hold the opaque handle (low/high) and Y holds the high byte of
the base address. The low byte is zero. On failure carry is set and A holds a MemoryError.
For AllocLargest, supply only the space in Y. Since the page count, first page and two-byte
handle do not fit in three registers, A/X return a read-only pointer to the live record.
Y returns its FirstPage. Read PageCount and Handle from that record before release.

```asm
    ldy #MemorySpace::Main
    memoryService MemoryOp::AllocLargest
    bcs :failed
    sty BASE_PAGE
    sta CMD_PTR
    stx CMD_PTR+1
    ldy #MemoryRegion.PageCount
    lda (CMD_PTR),y
```

Both allocation operations reject unsupported spaces with InvalidBank. Command exit automatically releases
outstanding allocations. FreeMem releases an allocation early and leaves its bytes intact. Copy the handle
out of the AllocLargest record before releasing it. FreeMem returns NotOwner for another invocation’s live
MAIN allocation and InvalidHandle for stale handles, bank leases and the caller’s protected loader records.
Use FreeBank for whole expansion banks and LoadImage to release retained images.

The handle identifies the reservation. The returned address supports direct access without a lookup on each
byte. Keep allocations stationary. Small objects such as BASIC strings, stream contexts and parser state are
managed privately inside their owners' reservations.

Reject zero size, arithmetic wrap, unsupported mappings, unavailable banks, conflicting claims, invalid or
foreign handles, locked releases and exhausted record capacity. Distinguish table exhaustion from insufficient
contiguous space. On failure leave existing allocations, ownership, HIMEM and the VM map intact. Do not recycle
a buffer that still belongs to an open device or ProDOS file.

### Placement and HIMEM

Initially retain high-to-low allocation in the current safe window. For BASIC children clamp the exclusive
ceiling to the lower of HIMEMPAGE and LOADTOP and respect LOADBASE as a floor. Apply the same bounds to nested
loads. CMD_HIMEM describes the ceiling before the current command loaded and must survive module loads.

AllocLargest uses the same automatic placement policy as AllocMem. Each dynamic MAIN claim
intersecting the window lowers the ceiling to its first page. Restarting the scan at that ceiling
keeps the result independent of slot order. Fixed ranges below the ceiling raise the floor to
their exclusive end. The kernel grants the remaining interval in one record, or returns NoMemory
if it is empty. The page below the text screen and gaps above live command images are outside
the normal automatic allocation window. The kernel only updates HIMEM after the grant succeeds.

Freeing above HIMEM leaves the ceiling in place. Freeing the allocation at HIMEM raises the ceiling to the
first remaining MAIN claim above it or CMD_HIMEM, whichever comes first. The same LOADBASE and LOADTOP
checks still apply to subsequent bounded requests. Only allocate into interior gaps after loaders, BLOAD,
BASIC, EDIT compilation and other writers all respect reservations.

## Ownership and cleanup

Use CURRENT_OWNER while an invocation is active. System reservations use owner zero. The same nesting depth
can be reused after a return, so remove all owned records before reusing that identity and reject stale handles.
Define a temporary scope for allocating prompt-level built-ins.

```text
System
  Shell, kernel, stub and permanent buffers
  BASIC invocation
    CLI, live program and workspace
    EDIT invocation
      EDIT binary and auxiliary workspace
      SERIAL module
      Private file buffer
```

On every return, including errors, close streams and other active instances, finalize modules in reverse
dependency order, unregister services and then release owned memory. Keep cleanup code, labels and buffers
alive until their last use. Restore the parent owner, ceiling, banks and status. A child borrowing its parent's
provider cannot free the parent's code. The module cache and per-stream contexts can have different owners.

Prefer reserving long-lived results in the destination owner's scope. For example, BASIC supplies the program
destination and EDIT commits into it. If a later use case requires TransferOwnership, specify consent and
lifetime rules before exposing it. Installed components surviving a command must belong to a surviving scope.

## BASIC and EDIT

BASIC requests three MAIN pages with AllocMem and binds the runtime to the returned page.
BASIC retains the program at its actual load address. The planned heap allocator will use AllocLargest
above the program. BASIC manages growth within the arena.
While it runs, the arena is reserved to BASIC; it may temporarily lend the unused
whole-page interval to a child on suspension. The kernel must grant and track those loans explicitly, not
infer that unsynchronized private workspace is free. Persistent modules and callbacks that can grow the heap
must not outlive or invalidate the loan.

Synchronize its occupied ranges when it gives control to the shell,
using [SETLOADBOUNDS and LOADBOUNDS](commands/basic/cli/basic.asm) as the starting point.

```text
Higher addresses
    BASIC CLI and protected system memory
    Strings
    FRETOP   ── upper edge of free workspace
    Whole pages available to children
    STREND   ── end of variables and arrays
    Variables and arrays
    Program at its actual load address
Lower addresses
```

This is the usual layout. Account for the actual program end even if LOMEM places variables below the program.
Handle an uninitialized workspace separately. Report precise program, variable and string extents where known,
but expose only BASIC's permitted child window for allocation. Other gaps may be needed when execution resumes.

While BASIC is suspended, prevent services that change its heap from invalidating the published bounds.
Refresh the map after a program replacement. Release child claims before returning control and let BASIC
resume managing the workspace. No kernel call is needed for each string allocation or garbage collection move.

[EDIT](commands/edit/PLAN.md#memory) still loads EDIT.AUX at $0800 and uses assembly-time
addresses for the gap buffer and compiler scratch. Before enabling AUX page grants alongside EDIT,
make EDIT.AUX relocatable and use AllocMem in AUX for its image and compiler scratch. Apply fixups
and bind the compiler tables to the returned addresses. Then use AllocLargest in AUX for the gap
buffer and derive both buffer limits from its result. Respect the screen and stub reservations.
Test discontiguous free ranges, a moved image, a smaller buffer and cleanup on partial startup.
Keep the MAIN compilation destination separate and protect the previous program on failure.

## Expansion RAM

Use the immutable 32-byte AuxBanks bitmap as the authority for valid selectors. The implemented bounded
reservation table is also the authority for active claims; no separate occupancy bitmap is necessary for
its 32 slots (20 initially available for dynamic allocations).
Skip bank zero, absent selectors and aliases. Allocate by actual selector, never by assuming banks are
consecutive. Failed requests leave the table and handle counter unchanged. A bitmap may be added later if
measurements justify it.

Centralize bank selection and restoration. The [RamWorks selector](../includes/io.asm) is write-only, so keep
track of the active selector in software or enforce a known bank-zero boundary. Preserve the caller's stack,
zero page, interrupt state and mapping through access routines. Test restoration after errors and nested calls
before allowing general clients. Subdivide individual banks into pages later if demand warrants it.

Possible clients include larger EDIT documents, multiple buffers, undo history, additional BASIC images,
a module image cache, large data buffers, a RAM-backed stream such as `@RAM:MYBUFFER` and eventually a RAM
disk. Cached executable images still need a valid execution mapping and relocation when loaded into main RAM.

## MEM and the VM map

Plain `MEM` reports installed RAM and expansion selector ranges. `MEM MAP` calls GetRegions once
and prints occupied slots in table order. It makes no allocations or nested command calls during the
walk. The command identifies its own MAIN record by its relocated entry page. For example, these
rows show a system reservation, MEM at the shell prompt and a whole expansion lease.

```text
SPACE    SEL PAGES   BYTES OWNER
MAIN     $00 $A5-$BF  6912 SYSTEM
MAIN     $00 $9F-$A4  1536 $01 MEM
AUX BANK $FF ALL     65536 $07
```

Selectors, inclusive page numbers and invocation owners are hexadecimal. SYSTEM means owner zero.
LC1 and LC2 distinguish the language-card windows and LC* denotes shared upper memory.
Unlisted memory is unclassified. The table cannot yet support free-space totals.

The disk command grew from 376 to 821 bytes. With a ProDOS sapling index block and two data blocks,
the loader reserves six pages. The resident image is unchanged. At the shell prompt the map normally
shows 13 records (12 fixed and MEM). Running under BASIC adds the parent image and its three-page allocation.

Future views can distinguish hardware capacity from the current allocation window and report
the largest contiguous allocation alongside totals.

| Proposed command | View |
| --- | --- |
| MEM | Extend the inventory with per-space totals and largest available extents |
| MEM MAIN | Main RAM ranges with start, inclusive end, size, owner and name |
| MEM AUX | Auxiliary bank zero and its mapped regions |
| MEM BANK 3 | Physical selector 3, its availability and owner |
| MEM FREE | Allocatable gaps and placement restrictions |
| MEM OWNERS | Reservations grouped by owner |
| MEM MODULES | Loaded modules, owners and reserved sizes |

For example, an excerpt of MEM MAIN might show these illustrative, page-aligned claims:

```text
START END   BYTES OWNER  REGION
$8000 $84FF  1280 BASIC  VARIABLES
$8500 $95FF  4352        FREE
$9600 $99FF  1024 EDIT   SERIAL MODULE
$9A00 $A1FF  2048 EDIT   COMMAND
```

Generate VM region updates from the same committed
changes, retaining descriptive labels and markers. With VM instrumentation disabled the kernel must make
identical placement decisions.

## Roadmap and verification

The unified table tracks whole expansion bank leases, disk command images, command workspaces
and the loaded BASIC program. MAIN and AUX0 coverage remains partial. Keep each change usable
on a stock //e and preserve existing shell and BASIC behavior.

| Milestone | Scope | PR |
| --- | --- | --- |
| Kernel foundation | Inventory physical memory and track reservations and bank leases through GetRegions | [#431](https://github.com/kktos/65c02-virtual-machine/pull/431) |
| Command ownership | Reserve shell command images and release them on return | [#433](https://github.com/kktos/65c02-virtual-machine/pull/433) |
| MEM MAP | Display the live reservation table | [#434](https://github.com/kktos/65c02-virtual-machine/pull/434) |
| Shared scratch | Keep disk commands out of the scratch buffer | [#436](https://github.com/kktos/65c02-virtual-machine/pull/436) |
| MAIN placement | Place fixed and relocatable commands in the kernel | [#437](https://github.com/kktos/65c02-virtual-machine/pull/437) |
| BLOAD and BRUN | Check destinations and protect running binaries | [#438](https://github.com/kktos/65c02-virtual-machine/pull/438) |
| LoadProgram | Reserve program transfers for BASIC and EDIT | [#439](https://github.com/kktos/65c02-virtual-machine/pull/439) |
| EDIT compilation | Protect live MAIN reservations during compilation | [#440](https://github.com/kktos/65c02-virtual-machine/pull/440) |
| Service lookup | Share the resident service scan and recover eight bytes | [#441](https://github.com/kktos/65c02-virtual-machine/pull/441) |
| AllocMem | Allocate contiguous MAIN pages for BASIC’s workspace and stacks | [#442](https://github.com/kktos/65c02-virtual-machine/pull/442) |
| Bootstrap | Initialize the region table below SHELL | [#443](https://github.com/kktos/65c02-virtual-machine/pull/443) |
| AllocLargest | Grant the largest eligible contiguous MAIN range | [#444](https://github.com/kktos/65c02-virtual-machine/pull/444) |
| Persistent program | Retain the loaded BASIC program at its actual MAIN address | [#445](https://github.com/kktos/65c02-virtual-machine/pull/445) |
| Resident space | Track the program slot in BASIC and recover 113 resident bytes | [#446](https://github.com/kktos/65c02-virtual-machine/pull/446) |
| BASIC session | Move the session into BASIC’s workspace and recover 16 resident bytes | [#448](https://github.com/kktos/65c02-virtual-machine/pull/448) |
| Output hooks | Let BASIC supply the legacy Ctrl-D handler and share shell port routines | [#450](https://github.com/kktos/65c02-virtual-machine/pull/450), [#451](https://github.com/kktos/65c02-virtual-machine/pull/451) |
| LoadImage | Use a generic image loader for BASIC and EDIT | [#452](https://github.com/kktos/65c02-virtual-machine/pull/452) |
| Runtime defaults | Build and boot ASOFT2.SYSTEM independently of BASIC | [#453](https://github.com/kktos/65c02-virtual-machine/pull/453) |
| FreeMem | Release command-owned MAIN allocations early by handle and recover the contiguous window | [#457](https://github.com/kktos/65c02-virtual-machine/pull/457) |

### Command loader reservations

[LOADCOMMAND](shell.asm) asks the kernel for the load window and supplies an image size in pages.
LOAD_BOUNDS clamps strict BASIC children and bounded ALIAS calls to the lower of LOADTOP and HIMEM.
The shell starts the invocation before opening the file. READIMAGE uses ProDOS GET_EOF on the same open
reference as READ. It rejects empty files, overflow and insufficient space before writing. A fixed
image takes the ceiling of EOF in pages. A relocatable image takes two pages per ProDOS block,
including index blocks, even when EOF is smaller. READ requests exactly EOF and must transfer it all.
The VM marker describes the bytes read, so it can be smaller than the reservation.

[ALLOC_MAIN](../system/resident/memory.asm) takes a nonzero page count in A and a fixed first
page in X, or X = 0 for automatic placement. LOWPAGE and LIMITPAGE hold the kernel's load window.
Automatic requests start at the top and lower the ceiling to each earlier dynamic MAIN reservation
in the window, restarting the scan so slot order cannot affect placement. Fixed requests must fit
exactly where requested. Both paths check fixed reservations and share slots and handles with
expansion leases. On success A returns the first page. Carry set reports a MemoryError without
committing a record. The shell sets the READ destination only on success.

The shared
scratch buffer [$B600, $B800) stays under its permanent system reservation. The loader rejects
disk command images there before READ because [alias expansion](shell.asm) can overwrite both
pages on a nested shell call. Fixed-address commands elsewhere obey the normal MAIN bounds.
[ENDCOMMAND](../system/stub/stub.helpers.asm) releases the current owner's claims and services on
failure or return, before restoring the parent owner. The existing two-pass relocator validates all
fixups against the transferred image before applying any.

[BLOAD and BRUN](commands/binload/binload.asm) normalize the file address or explicit override
and check the starting page against BINFIRST and CMD_HIMEM. After the final jump out of the
loader image, [READ_BINARY](../system/stub/stub.helpers.asm) retires only the current owner's MAIN
record at HIMEMPAGE. It restores the caller's ceiling and uses READIMAGE on the binary.
The page count rounds up the sum of the destination's low byte and the 24-bit file length.
The read starts at the exact byte address. An overlap, overflow or oversized file fails before READ.

The destination reservation protects the transfer and, for BRUN, execution through the binary's RTS.
Nested commands see the running binary in the table. Cleanup drops the reservation without erasing
the output. As before, later loads may reuse those bytes. A read error can leave a partial transfer,
but BRUN will not execute it.

[LoadImage](../system/resident/image.asm) opens an image at the file's fixed address,
checks its type and full byte extent against caller-supplied policy, and reserves every
page touched through READ and CLOSE. Shell command loading shares the open, size, read
and close routines. A temporary load releases its reservation on return. A retained
image returns a handle. Only the active owner can replace or release its retained image.
Replacing it needs neither another slot nor a new handle, even when the table is full.

After CLOSE, [BASIC](commands/basic/cli/load.asm) validates the AS2 signature, header
length and exclusive `FastHeader.End` against the bytes read, then updates its claim
to exclude file padding. [EDIT](commands/edit/edit.asm) uses the same validation for
named temporary loads. BASIC's EXIT releases its program alongside its command image
and workspace.

The kernel returns errors without printing. V is clear if READ never started, so a
failed preflight preserves BASIC's loaded program and continuation. A read, short
transfer or close error after READ sets V and releases the transfer claim. BASIC
also releases its claim and invalidates the program after header validation fails.

Before entering AUX, EDIT passes BASIC's output bounds and retained program handle to
MainRange. A first save requires a free slot and handle. The AUX editor performs no calls
that can change reservations between the query and compilation. The compiler checks the
complete layout before writing. EDIT reports the new extent through ProgramChanged.
BASIC commits its claim before returning from that callback, with its own owner selected
for the no-I/O call.

[BASIC](commands/basic/cli/relocator.asm) calls AllocMem before installing BASIC.LC. One
record covers the runtime workspace, expression stack and control stack. BASIC checks that
the returned page leaves room for the default variable banks. The kernel uses ALLOC_MAIN to
place the allocation below existing claims and lowers HIMEM only after success. Command return
releases the allocation and restores the previous HIMEM, including on installation failure.

[BASIC](commands/basic/cli/basic.asm) still derives child bounds from the program end, STREND and
FRETOP once initialized. Variables and strings still need arena accounting.

The instrumented build leaves SHELL at $A600 and RESIDENT at $AE00. Compared with 4269629,
SHELLEND moves from $AC65 to $ACE9 (+132 bytes), RESIDENTEND from $B561 to $B5FB (+154 bytes).
Removing the scratch exception subsequently saves 27 shell bytes and 10 resident bytes.
The allocator and message redistribution move SHELLEND from $ACCE to $ACEC (+30 bytes)
and RESIDENTEND from $B5F1 to $B5FD (+12 bytes), leaving 20 and 3 bytes respectively
before the argument page and directory buffer. Sharing the reader with BLOAD/BRUN moves
SHELLEND to $ACF8, RESIDENTEND to $B5FC and the stub helper end to $BCF3. This leaves 8, 4
and 13 bytes respectively. Sharing the program transfer removes the old bounded reader.
Sharing the service scan in [#441](https://github.com/kktos/65c02-virtual-machine/pull/441)
moves RESIDENTEND from $B5EA to $B5E2. AllocMem used the remaining 30 bytes up to DIRBUF.
Moving the table to $A500–$A5FF brings RESIDENTEND back to $B500, leaving 256 bytes for kernel
growth. AllocLargest moves RESIDENTEND to $B54B, leaving 181 bytes. The last kernel page is
copied again, bringing the instrumented system file back to 6,912 bytes. SHELLEND remains $ACE0
with 32 bytes free, and the stub helper has 13 bytes free. The largest ordinary MAIN interval
between fixed claims is now [$0800, $A500), 157 pages. The nested lease test
uses 16 of 32 records at peak (12 fixed, two images, two leases) and returns to 12 after both calls.

Persistent program accounting moves RESIDENTEND from $B54B to $B5FA (+175 bytes), leaving
six bytes before DIRBUF. SHELLEND and the system file size are unchanged. A BASIC session
with a loaded program uses 15 records (12 fixed, image, workspace and program). A replacement
uses the same 15. Child bounds and the ordinary MAIN interval at the shell are unchanged.

Moving program ownership tracking into BASIC and sharing the automatic MAIN allocation path
moves RESIDENTEND from $B5FA to $B589 (113 bytes recovered, 119 free). The instrumented BASIC
command grows from 3,144 to 3,188 bytes, still seven data blocks. The shell, region table,
largest ordinary MAIN interval and peak program record count are unchanged.

### Removing BASIC dependencies from the kernel

The goal is to build and boot ASOFT2.SYSTEM without BIN/BASIC or BASIC-specific definitions.
BASIC should load as an ordinary disk command. Keep child execution bounds, HIMEM, command
status, memory ownership and cleanup in the kernel. The four steps below are complete.
See the [BASIC access audit](commands/basic/AUDIT.md) for the kernel interfaces used by BASIC.

1. **Move the session into BASIC’s workspace (complete).** The 16-byte session follows
   the command path at offset $AB. The workspace uses 187 bytes, leaving 69 free before
   the expression stack. On entry BASIC clears the session, binds CLI operands to the
   allocated page and rebases cached bank 1 operands by the change in page number.
   The [bank 2 lister](commands/basic/runtime/statements/list.statement.asm) reads the
   mode and LIST range through `WORKPTR`. Rebuild BASIC, BASIC.LC and EDIT together
   for [runtime ABI version 4](../includes/basic.abi.asm).
   EXIT releases the existing three-page lease. RESIDENTEND moves from $B589 to $B579
   (135 bytes free). Instrumented BASIC grows from 3,188 to 3,354 bytes, still seven data
   blocks. The 157-page MAIN interval and 15 records with a loaded program are unchanged.
2. **Generalize output hooks (complete).** BASIC provides the legacy Ctrl-D handler
   and keeps its parser state in its workspace. The [shell](ports.asm) installs the
   hook for the runtime call, forwards output to the current sink, and restores CSW
   before BASIC can exit. Compiled `PR#` and `IN#` use the same port routines as the
   shell commands. A running program's `PREFIX` queues a line for its next `INPUT`,
   including across output redirection. Rebuild ASOFT2.SYSTEM, BASIC, BASIC.LC and EDIT
   together for [runtime ABI version 5](../includes/basic.abi.asm).
3. **Replace LoadProgram with LoadImage (complete).** BASIC and EDIT supply the AS2
   range `[$0801, $8000)`, file types and header validation. The kernel supports
   temporary and retained images, owner-checked replacement and release, and reports
   whether a failed transfer may have changed memory. BASIC commits EDIT saves before
   child commands resume. Rebuild ASOFT2.SYSTEM, BASIC, BASIC.LC and EDIT together for
   [runtime ABI version 6](../includes/basic.abi.asm). The candidate MAIN interval
   is now `[$0800, $A400)` (156 pages). The instrumented kernel ends at $B5FF.
4. **Remove runtime defaults (complete).** The stub exposes a language-card entry vector that
   returns until a client supplies an entry. BASIC sets the vector each time it enters the runtime.
   BASIC and EDIT use a client-assigned registry slot to identify the installed runtime version.
   ASOFT2.SYSTEM builds without BASIC headers and boots without BIN/BASIC or BASIC.LC.
   The headless tests exercise ECHO on that boot, BASIC installation and reuse, and EDIT with
   an absent or incompatible runtime. The instrumented resident kernel still ends at `$B5FF`.

### Following milestones

1. **FreeMem (complete, Part VII).** The [kernel interface](#kernel-interface) supports
   early release of command-owned MAIN allocations. The instrumented kernel grows by 88 bytes
   and ends at $B557 after moving down one page with the shell. The reservation table moves to
   $A300–$A3FF, and the largest ordinary MAIN interval is now `[$0800, $A300)` (155 pages).
   Rebuild ASOFT2.SYSTEM and the disk commands together.
2. **MAIN queries and writer migration (complete).** EDIT joins command loading, BLOAD/BRUN
   and BASIC program loads in using kernel checks on their MAIN destinations. Shell and ProDOS
   scratch writes use existing fixed reservations. BASIC's runtime heap remains under the
   arena milestone below, so automatic allocation continues to avoid interior gaps.
   Headless tests cover exact fits, fragmentation, overflow, first saves and replacement
   with a full table. A normal EDIT replacement uses 16 records at peak, returning to 15
   when EDIT exits and 12 when BASIC exits. A repeated full-table test exercises all 32
   records and verifies cleanup after each invocation.
   The instrumented kernel grows by 159 bytes, from $B557 to $B5F6, leaving 10 bytes
   before DIRBUF. The system file stays at 7,424 bytes and the largest ordinary MAIN
   interval remains `[$0800, $A300)` (155 pages).
3. **BASIC arena and loans.** Use AllocLargest for the heap after accounting for the
   program and runtime workspace. BASIC owns and manages
   its internal program, variables, arrays and strings; the kernel sees an arena, not individual objects.
   When BASIC is suspended, use LOADBASE/LOADTOP as the starting point for explicitly lending unused
   whole pages to child commands. Keep the parent's claim and lending constraints authoritative, track
   child claims without double counting, and revoke loans before BASIC resumes. Do not allow heap
   growth or persistent child allocations to invalidate a loan. Test workspace initialization,
   LOMEM/HIMEM, program replacement, nested commands and error unwinding.
4. **AUX allocations and transfers.** Keep whole expansion leases working. Add page allocations in
   supported AUX mappings when required, respecting AUX0's fixed reservations and whole-bank claims.
   Use them to relocate EDIT.AUX and size its gap buffer dynamically.
   Introduce bank-aware access helpers with explicit mapping, zero-page, stack and interrupt restoration.
   Test stock 128 KiB and sparse/mirrored expansion hardware, overlaps, failed transfers and nested calls.
   Measure resident size and bank-switching cost before adding more allocation policies.
5. **Modules, streams and alternative execution mappings.** Use the manager for
   [module placement](MODULES.md#memory-placement), rollback and buffer reuse. Verify child borrowing,
   strict BASIC bounds and a live file during another load. Continue with
   [streams](STREAMS.md#delivery-and-verification), EDIT and other commands. Executing code from an AUX
   bank is a separate ABI/MMU design problem; defer it until storage ownership, mapping and cross-bank
   calls are well defined. Do not assume that reserving an AUX bank makes it executable.

Use the [headless system tests](../../tests/applesoft2System.test.ts) for integration coverage. Keep the
[project build and comparison rules](../../AGENTS.md) for behavior-preserving refactors. At each milestone,
compare resident bytes, peak table use, largest usable MAIN extent and ownership after repeated invocations.

## Open decisions

- The eight-byte record, 32-slot capacity and nonrecycled session handles are established. Revisit capacity
  only after measuring usage; decide on name storage, byte-precise descriptions and any snapshot convention if needed.
- Decide how the kernel and ProDOS coordinate dynamically protected pages without disturbing existing claims.
- Specify which BASIC callbacks can run while its workspace is on loan, and how they refresh bounds.
- Keep fixed reservations in the unified table; measure their footprint before considering alternative packing.
- Defer movable allocations, ownership transfer and eviction until a client needs them; implement sub-bank
  allocation only after the MAIN allocator and AUX mapping contracts are established.

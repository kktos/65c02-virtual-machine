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
| GetRegions | Returns a read-only MAIN pointer (A/X) and slot count (Y) for the unified reservation table. Skip slots whose Space is Unused. |
| BankState | Queries an actual AUX selector: absent (including mirrors), system (0), available or leased, with the lease owner. |
| AllocBank | Leases the lowest available nonzero physical AUX selector. |
| ReserveBank | Leases one specified nonzero physical selector. |
| FreeBank | Releases a live lease using its opaque 16-bit handle; only the invoking owner can release it. |

The resident reservation table has 32 eight-byte records (256 bytes). Twelve entries are initialized
with conservative fixed reservations, including each LC window and shared upper LC separately. The
remaining 20 slots can hold dynamic whole expansion bank leases. Space identifies an unused slot (zero),
a paged physical region, or AuxBank (a whole physical expansion bank, with both page fields zero).
Fixed reservations have owner and handle zero and the Fixed flag; a dynamic lease has a nonzero owner
and handle. Unused slots have no meaningful fields except Space. Other pages are unclassified, not free.
Handles are nonzero and never reused within a system session; after $FFFF successful grants the service
refuses further grants until restart. A command return releases all its leases, including on an error
status, before its owner number can be reused.
Owner zero may query but cannot acquire leases. Neither reservation nor release changes the MMU or clears RAM.
Clients must restore selector zero and the MAIN mapping before calling the service or returning. A bank lease
is storage ownership, not a flat pointer or permission to run arbitrary code from the bank.

MAIN and AUX0 page allocations, MAIN command accounting, BASIC workspace loans, MEM map reporting and the
module loader are **not implemented yet**. In particular BLOAD/BRUN and LoadProgram still use legacy bounds;
granting arbitrary MAIN allocations now could allow one of those writers to overwrite an allocation. The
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
  - [Next PR: command loader reservations](#next-pr-command-loader-reservations)
  - [Following milestones](#following-milestones)
- [Open decisions](#open-decisions)

## What exists today

| Mechanism | What it tells us |
| --- | --- |
| [PROBERAM](../system/relocator.asm) | Total installed RAM and one selector per distinct auxiliary bank, accounting for mirrored selectors |
| [GetRamInfo](../includes/kernel.intf.asm) | Read-only startup inventory, including main RAM in TotalKiB and auxiliary bank zero in AuxBanks |
| [MEM](commands/mem/mem.asm) | Total KiB and expansion selector ranges, skipping bank zero |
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
| Auxiliary bank 0 | Track the screen, stub, BASIC and EDIT reservations explicitly. Allow fixed claims first |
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

Keep GetRamInfo unchanged. The remaining operations are proposals for extending the memory service. The single
kernel selector with suboperations conserves [stub dispatch slots](../system/stub/data/dispatch-table.asm).
Use A for the operation and pass any MAIN RAM parameter-block pointer in X/Y (low/high), carry clear on
success and carry set with an error in A on failure. Publish the eventual ABI through the kernel includes.

| Operation | Contract |
| --- | --- |
| GetRamInfo | Return the installed RAM inventory |
| MainBounds | Implemented: legacy candidate window; not a grant or a free-space report |
| GetRegions | Implemented: read-only pointer and slot count; diagnostic clients enumerate occupied records themselves |
| ReservePages | Claim a specific page range after checking mapping, bounds and conflicts |
| AllocPages | Choose a suitable contiguous page range and return a handle and location |
| AllocLargest | Reserve the largest contiguous page range matching the request constraints |
| FreeMemory | Release an owned allocation by handle |
| ResizeMemory | Shrink or extend in place when legal, preserving the original on failure |
| ReleaseOwner | Kernel cleanup of the departing invocation after resources have been closed |

### Allocation requests

Specify a location constraint (MAIN, AUX, EXPANSION or eventually ANY_DATA), size in the appropriate unit,
placement direction, flags and a diagnostic name. Add stricter alignment or bounds when a consumer needs
them. The kernel supplies the current owner. ANY_DATA requires a caller able to handle every possible
returned mapping. A directly addressed executable or MLI buffer must request a compatible space explicitly.

```text
AllocPages
    Location    MAIN
    Pages       4
    Direction   HIGH
    Name        SERIAL BUFFER

Example result
    Handle      7
    Space       MAIN
    Address     $9400

FreeMemory(7)
```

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

If a lower allocation is still live, freeing a higher one cannot raise the ceiling past it. During the
transition distinguish space reusable by a private pool from space available to arbitrary commands. Only
allocate into interior gaps after loaders, BLOAD, BASIC, EDIT compilation and other writers all respect
reservations. Ultimately derive a compatible HIMEM from the contiguous window safe for legacy callers.
A single ceiling cannot describe every free interval.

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

BASIC requests a contiguous, address-constrained MAIN arena from the kernel (ideally the largest usable range
compatible with its fixed program load address and workspace). The fixed-address request is a normal memory
manager operation, not a special BASIC placement algorithm in the kernel. BASIC alone manages the contents
and growth of its heap. While it runs, the arena is reserved to BASIC; it may temporarily lend the unused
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

[EDIT](commands/edit/PLAN.md#memory) illustrates both sides of the design. Claim its fixed auxiliary ranges
around the existing screen and stub. Describe the gap buffer and compiler scratch separately. In main RAM
protect the output image against every still-live reservation, including cached modules below EDIT itself.
A failed compile leaves the previous program and its ownership intact.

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

Keep today's installed RAM and expansion ranges. Add per-space totals for reserved pages, immediately
allocatable pages and largest contiguous allocation. Report expansion availability in banks. Distinguish
hardware capacity from the current allocation window and show withheld space separately where useful.
Twelve KiB free in two six-KiB gaps cannot satisfy a ten-KiB contiguous request.

| Proposed command | View |
| --- | --- |
| MEM | Installed RAM, per-space totals and largest available extents |
| MEM MAP | First extension: enumerate occupied records from GetRegions, including the MEM command itself |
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

MEM itself is a loaded command. Show its own footprint explicitly if reporting the live map. Avoid allocating
during enumeration or detect map changes and restart. Generate VM region updates from the same committed
changes, retaining descriptive labels and markers. With VM instrumentation disabled the kernel must make
identical placement decisions.

## Roadmap and verification

Deliver the changes in small PRs, keeping the merged kernel foundation usable on a stock //e and preserving
existing shell and BASIC behavior during the transition. The unified table is already the authority for
whole expansion bank leases; it is not yet a complete account of MAIN or AUX0.

| Milestone | Scope | Status |
| --- | --- | --- |
| [#431](https://github.com/kktos/65c02-virtual-machine/pull/431) | Kernel foundation: physical inventory, unified reservations, bank leases, GetRegions | Merged |
| Next PR | Shell command reservations and owner lifecycle; existing placement retained | Planned |
| Following PR | MEM MAP: display the reservation table | Planned |
| Then | General MAIN page allocator and migration of legacy writers | Planned |
| Then | BASIC arena allocation and temporary loans | Planned |
| Then | AUX page allocation and bank-aware access | Planned |
| Later | Module loader, stream providers, EDIT integration and alternative execution mappings | Planned |

### Next PR: command loader reservations

Make [LOADCOMMAND](shell.asm) the first MAIN-memory client of the kernel. Keep the current placement
algorithm (page-aligned fixed-address commands and relocatable commands placed high-to-low using the
existing limits). Record what it actually reserves, rather than introducing a new independent placement
policy or making the whole table look complete. The shell still chooses where to load; the kernel validates
and records the reservation.

1. Determine the image's required page range using the existing file information and placement rules.
   For relocatable commands, record the conservative extent currently reserved from the ProDOS block
   count; never let a file read or relocation exceed the claimed extent. Handle empty images and
   arithmetic overflow before writing. Retain the current BASIC child bounds and command-buffer rules.
2. Establish the new invocation owner before claiming memory or reading the image. Today
   [CALLCOMMAND](../system/stub/stub.helpers.asm) increments CURRENT_OWNER only before execution.
   Separate the begin/end owner lifecycle from the call itself, so a failed load or relocation can
   also unwind it. Preserve the parent owner, its HIMEM/CMD_HIMEM and its service registrations.
3. Before writing any command bytes, have the kernel claim the required MAIN pages in the unified
   table under that owner. Use an internal fixed-range reservation primitive initially, with ownership,
   mapping, bounds, overlap and table-capacity checks. Reuse the existing handle policy and release
   mechanism. A fixed-address command is a normal exact-range request, not an exception to accounting.
4. Commands loaded into the already-reserved system command/alias scratch area need explicit handling:
   keep its underlying fixed reservation owned by the kernel, preserve the existing reuse rules, and
   do not count the same pages twice or free the permanent reservation on command return. If active
   use must be tracked, model it as a bounded borrow rather than an independent overlapping allocation.
5. Load and relocate only inside the recorded extent, publish the existing VM markers, and execute
   under the same owner. Keep the legacy HIMEM/load bounds behavior for the duration of this PR.
6. On every exit (including failed read, invalid relocation or an error return), remove the invocation's
   service registrations and release its dynamic reservations before reusing its owner number. Restore
   the parent owner, bounds, mapping and return status. Do not write to a failed or conflicting claim.

This is a transitional reservation/validation step, not a general public MAIN allocator. In particular,
BLOAD/BRUN, LoadProgram, BASIC and EDIT still have independent write paths. Identify them and document
their current limits; do not allow arbitrary new MAIN allocations until all relevant writers enforce
the same reservations. Persistent BLOAD/BRUN data and BASIC program results must not automatically
be treated as temporary allocations belonging to the command that wrote them.

Acceptance criteria:

- The fixed table survives repeated commands unchanged. A live ordinary disk command has a MAIN record
  with the correct owner and conservative page range; no live claim remains after it returns.
- Parent and child commands have distinct owners and nonconflicting claims; child cleanup leaves the
  parent's memory and services intact, including when a child returns an error.
- A failed claim (including a full unified table), read or relocation does not leave a record, register
  a service, reuse a live owner or corrupt any still-live allocation. Verify rollback and sentinel bytes.
- Exercise fixed-address and relocatable commands, the system scratch/alias path, strict BASIC child
  bounds, exact fit, one-page shortage, and repeated nested invocations.
- Existing commands, BLOAD/BRUN and BASIC tests retain their current behavior. Compare the observed
  reservations with the existing VM map, and verify identical behavior with VM instrumentation disabled.
  Measure the resident footprint and peak table use; do not enlarge the table silently.

### Following milestones

1. **MEM MAP.** Extend [MEM](commands/mem/mem.asm) to call GetRegions once and enumerate the returned
   read-only table (A/X pointer, Y slot count), skipping Space = Unused. Display fixed and dynamic
   reservations with space, selector, page range or whole-bank extent, size and owner. Keep the current
   MEM inventory output. Sorting, grouping, totals and formatting belong in the transient MEM command,
   not in the resident kernel. Include MEM's own reservation; call unclassified areas unclassified,
   not free. Avoid allocations or nested commands while reading the live table. Add more views only
   when justified by the available accounting.
2. **General MAIN allocation and writer migration.** Implement ReservePages, AllocPages, AllocLargest,
   FreeMemory and ResizeMemory as needed (see [Kernel interface](#kernel-interface)). Generalize the
   loader's internal reservation primitive rather than creating a second table or independent allocator.
   Start with the existing safe high-to-low window. Migrate the command loader, BLOAD/BRUN, LoadProgram
   and other MAIN writers to the manager, modeling persistent destinations and checking all overlaps.
   Do not expose arbitrary MAIN allocation to clients or enable interior-gap placement until legacy
   writers and the BASIC arena are accounted for. Derive compatible bounds from the reservations as
   placement moves to the kernel. Test exact fits, fragmentation, overflow, in-place resize, table
   exhaustion, stale handles, foreign frees, out-of-order frees and rollback.
3. **BASIC arena and loans.** Have BASIC request a contiguous MAIN arena compatible with its program's
   actual fixed address and runtime workspace, ideally as large as possible. BASIC owns and manages
   its internal program, variables, arrays and strings; the kernel sees an arena, not individual objects.
   When BASIC is suspended, use LOADBASE/LOADTOP as the starting point for explicitly lending unused
   whole pages to child commands. Keep the parent's claim and lending constraints authoritative, track
   child claims without double counting, and revoke loans before BASIC resumes. Do not allow heap
   growth or persistent child allocations to invalidate a loan. Test workspace initialization,
   LOMEM/HIMEM, program replacement, nested commands and error unwinding.
4. **AUX allocations and transfers.** Keep whole expansion leases working. Add page allocations in
   supported AUX mappings when required, respecting AUX0's fixed reservations and whole-bank claims.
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

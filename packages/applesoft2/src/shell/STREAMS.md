# Shell streams

**Design proposal.** This extends [EDIT's stream sketch](commands/edit/PLAN.md#later-streams-basics-program-read-as-a-file).
The calls, paths and modules below are planned interfaces. Existing commands continue to work during migration.

A command asks for bytes. The bytes may come from disk, a serial port, memory, or a program being listed as the
command reads it. Only the provider knows how to produce them. The shell resolves the name once, manages open
streams and loads missing providers on demand. ProDOS and its MLI entry stay unchanged.

The first version supports sequential reads. Keep the stream interface binary-transparent. Character display,
high-bit handling, CR/LF conversion, document naming, compilation and safe replacement of files belong to
consumers or explicit filters.

## Table of contents

- [What a user can type](#what-a-user-can-type)
  - [Resolution](#resolution)
- [Consumer interface](#consumer-interface)
  - [OpenStream](#openstream)
  - [ReadStream](#readstream)
  - [CloseStream and errors](#closestream-and-errors)
- [Handler registry and open streams](#handler-registry-and-open-streams)
  - [Provider ABI](#provider-abi)
  - [Filters and nested calls](#filters-and-nested-calls)
- [Loading modules on demand](#loading-modules-on-demand)
- [Memory and lifetime](#memory-and-lifetime)
  - [Placement](#placement)
  - [Command scopes](#command-scopes)
  - [Three kinds of storage](#three-kinds-of-storage)
- [Providers and consumers](#providers-and-consumers)
  - [FILE and MEM](#file-and-mem)
  - [PROGRAM and the lister coroutine](#program-and-the-lister-coroutine)
  - [BAS and AS2](#bas-and-as2)
  - [EDIT and TYPE](#edit-and-type)
- [Delivery and verification](#delivery-and-verification)
- [Later extensions and open decisions](#later-extensions-and-open-decisions)

## What a user can type

| Path | Bytes produced |
| --- | --- |
| `FOO.BAS`, `/HD/SOURCES/FOO.BAS` | Contents of a relative or absolute ProDOS file |
| `@FILE:FOO.BAS` | Same bytes as `FOO.BAS`, including for a binary file |
| `@PROGRAM` | Raw text listing of the current Applesoft2 program |
| `@AS2:FOO` | Text listing of the fast-form program in FOO |
| `@BAS:FOO` | Text decoded from a classic tokenized Applesoft file |
| `@SERIAL:2` | Bytes received from the serial port in slot 2 |
| `@MEM:$0800,$0100` | 256 bytes of memory starting at $0800 |
| `@NULL` | Immediate end of stream |

```text
TYPE @PROGRAM
COPY @PROGRAM HELLO.BAS
EDIT @SERIAL:2
EXEC @SERIAL:2
TYPE @AS2:HELLO
DUMP @MEM:$0800,$0100
```

These illustrate consumers as they acquire stream support. COPY can initially write through its existing file
operations where available. Reading an interactive source requires an explicit way to finish or cancel input.
EXEC would execute incoming commands, so it should only be used with a trusted source.

### Resolution

```text
stream-path = ordinary-path | "@" handler [ ":" argument ]
```

1. A path without a leading `@` goes to FILE. A leading `@` always selects a provider. Unknown providers are errors.
2. Split only at the first colon. Fold the handler name to uppercase. Pass the remaining bytes unchanged to the
   provider, including any further colons. The provider defines the meaning of an absent or empty argument.
3. Look up the name in the registry. On a miss, try the module in the shell's `BIN/STREAMS` directory. Resolve BIN
   as the shell does for commands, independently of the current ProDOS prefix. Never search the working directory.
4. Call the provider's Open operation. Keep its registry slot and private context in the stream table. Further
   operations use the ID alone.

Use a length-prefixed main RAM string. The command parser handles quoting before resolution. Preserve argument
case when parsing a stream path. Today's `readPath PathMode::Upper` would uppercase the whole thing. Allow room for
the prefix in addition to a full ProDOS path. Apply `prodos::PATHMAX` to the file argument, and check the assembled
module path separately. Reject truncation. For disk lookup require a single legal ProDOS name component, never
a path supplied as a handler name. Reject an empty name and invalid names before lookup.

## Consumer interface

Expose one new `ShellService::Stream` selector through [shell.abi.asm](../includes/shell.abi.asm) and macros in
[shell.intf.asm](../includes/shell.intf.asm). The [stub table](../system/stub/data/dispatch-table.asm) has 28 slots
shared by system and command services. A single selector keeps the number of providers independent of that limit.

Proposed calling convention: A/X point to a main RAM parameter block, low byte first, and Y selects the operation.
Use the shell's normal main zero page, main stack and ROM mapping. C clear means success. On failure C is set and
A is the error code. Other registers are scratch. The macros below describe the intended interface. Exact field
offsets, operation numbers and new error values are to be assigned in the ABI include.

| Operation | Macro | Input | Output on success |
| --- | --- | --- | --- |
| OpenStream | `streamOpen OPEN_PARAMS` | Path pointer (word) | ID (byte), Flags (byte), Size (3 bytes) |
| ReadStream | `streamRead READ_PARAMS` | ID (byte), Buffer (word), Request (word) | Transferred (word) |
| CloseStream | `streamClose STREAM_ID` | Address of the ID byte | Stream released |
| RegisterStreamHandler | `streamRegister DESCRIPTOR` | Provider descriptor | Name available to the owner and its children |

All multibyte fields are little-endian. The ID is an opaque nonzero byte, independent of the MLI refNum. The path
and parameter blocks need only survive the call. A provider that needs an argument later copies it. The caller
owns the destination buffer and may change its address and request size between reads.

### OpenStream

| Proposed flag | Mask | Meaning |
| --- | --- | --- |
| SizeKnown | $01 | Size is the exact byte count the stream will produce |
| Seekable | $02 | Reserved for future seek support |
| Interactive | $04 | Reads may wait for external input |

Size is a 24-bit count, as for ProDOS. A known zero means an empty stream. Ignore Size when SizeKnown is clear.
FILE obtains it with GET_EOF. MEM knows its length. SERIAL is interactive with unknown length. PROGRAM, AS2 and
BAS have unknown output length even when the binary input length is known. Avoid a sizing pass over the listing.

Open either returns a usable stream or unwinds all resources acquired for this attempt. Reserve a slot before
calling the provider so nested opens cannot claim it. Publish the ID only on success.

### ReadStream

| Result for a nonzero request | Meaning |
| --- | --- |
| C clear, 1 ≤ Transferred ≤ Request | Consume exactly those bytes. A short read is legal |
| C clear, Transferred = 0 | EOF. Further reads return EOF until close |
| C set, A = error | No bytes delivered by this call |

A zero-length request succeeds with zero transferred and leaves the stream unchanged. It cannot probe EOF.
Validate the ID and the destination range before writing. Never wrap past the end of addressable memory.
If a provider discovers EOF or an error after producing bytes, return those bytes first and report the terminal
condition on the next nonzero read. Preserve native ProDOS errors where possible. FILE translates ProDOS
`EOF_ERROR` ($4C) to the stream EOF convention.

For SERIAL, wait interruptibly for the first byte, then return whatever is available up to Request. No input
yet is different from EOF. Define the device's end-of-input and cancellation policy before enabling interactive
imports. A future nonblocking mode could return WouldBlock.

```text
id, flags, size = OpenStream(path)
try
    if SizeKnown(flags) and size > capacity then fail TooBig
    repeat
        n = ReadStream(id, buffer, chunkSize)
        if n = 0 then break
        consume(buffer, n)
finally
    CloseStream(id)
```

The example assumes a bounded consumer such as EDIT and a positive chunk size. Check capacity during consumption
as well. A full buffer can still fit the stream exactly, so distinguish EOF from one more byte.

### CloseStream and errors

Close on success, error, overflow and early stop. Close releases the provider's resources, including child streams,
device state and suspended execution. Invalidate the ID even if cleanup reports an error. Reject an invalid,
already closed or foreign ID. Preserve an earlier read or processing error over a cleanup error. Report a close
failure if it is the only failure. Never recycle a resource still in use by ProDOS after a failed close.

Distinguish unknown provider, malformed path, bad module, duplicate registration, registry or stream table full,
invalid ID, busy provider, insufficient memory and interruption. Keep a missing provider distinct from FILE's
`FILE NOT FOUND` ($46). Only the latter may mean a new document to EDIT.

## Handler registry and open streams

```text
        EDIT          TYPE          COPY          EXEC
          │             │             │             │
          └─────────────┴──────┬──────┴─────────────┘
                               ▼
                     ShellService::Stream
                               │
              ┌────────────────┴────────────────┐
              ▼                                 ▼
          Open(path)                     Read / Close(id)
              │                                 │
       Handler registry                  Open stream table
       name → provider  ── on success ─► ID → provider + context
              │                                 │
              └────────────────┬────────────────┘
                               ▼
                    Provider entry points
             ┌───────────┬─────┴─────┬───────────┐
             ▼           ▼           ▼           ▼
            FILE      PROGRAM       AS2       SERIAL
             │           │           │           │
         ProDOS MLI   BASIC       Loaded       Serial
                      lister      AS2 image    hardware
```

The **registry** holds one record per provider. Store its name or stable descriptor pointer, entry point, provider
owner and, for loaded modules, the information needed for finalization. Reject duplicate names case-insensitively,
null entry points and exhausted tables. A descriptor must remain valid while registered.

The **open stream table** holds one record per open instance. Start by budgeting four slots. A minimal entry
needs a handler index (1 byte), consumer owner (1), context pointer (2) and state flags (1), or 20 bytes for four.
Account separately for ID validation, dependencies, registry storage and any additional state when measuring the
implementation. An opening or closing slot is unavailable for reuse. Detect re-entry on the same active ID.

The context belongs to the provider. FILE needs a refNum and I/O buffer address, MEM a cursor and remaining count,
SERIAL device state, and PROGRAM a single suspended listing. A provider may refuse another open with Busy. Sharing
one module's code never implies sharing a cursor.

### Provider ABI

Use a descriptor with a name pointer and one entry pointer. Y selects Open, Read or Close. A/X point to a
per-call record exposing the consumer parameters, the resolved argument for Open and the stream's context pointer.
Open supplies the context. Read and Close receive it back. Use the same carry/error convention as the consumer API.
The entry runs in main RAM under the normal shell mapping. A provider needing another bank owns the crossing and
must restore the caller's mapping. Keep module initialization and optional finalization separate from stream calls.

A three-vector descriptor would also work. Prefer a single dispatch entry so adding an operation does not move
the existing fields. Finalize the record layout, version check and finalizer convention before shipping modules.

| Provider | Registration | Lifetime |
| --- | --- | --- |
| FILE | Built into the shell, owner zero | Shell session |
| PROGRAM | BASIC calls RegisterStreamHandler alongside its other services | BASIC invocation, visible to child commands |
| SERIAL, BAS, AS2, MEM and other modules | Shell registers the descriptor returned by the module initializer | First use through return of the loading command |

Use the ownership model of [RegisterService](../system/resident/register-service.asm). Keep two separate owners.
The **provider owner** keeps the code alive. The **consumer owner** is the invocation that opened the stream.
For example, BASIC owns PROGRAM and its child TYPE owns the listing ID. Returning from TYPE closes the listing
and leaves PROGRAM registered. Returning from BASIC removes PROGRAM.

```text
BASIC starts
  ├─ RegisterService Workspace
  ├─ RegisterService ProgramChanged
  ├─ RegisterStreamHandler PROGRAM
  ├─ SHELL
  │    ├─ TYPE @PROGRAM           ── each command opens and closes
  │    ├─ EDIT @PROGRAM              its own listing in turn
  │    └─ COPY @PROGRAM FOO.BAS
  └─ BASIC exits                 ── unregister PROGRAM
```

### Filters and nested calls

```text
OpenStream("@BAS:@SERIAL:2")
  └─ BAS.Open("@SERIAL:2")
       └─ OpenStream("@SERIAL:2")
            └─ SERIAL.Open("2")

Read requests     Consumer ─────────► BAS ─────────► SERIAL
Returned bytes    Consumer ◄── text ─ BAS ◄─ tokens ─ SERIAL
```

A filter owns its underlying ID and closes it on failure or close. It may read ahead and retain input or partial
output between calls. Other possible compositions include `@HEX:@FILE:HELLO`, `@HEX:@MEM:$0800,$0100` and
`@UPPER:@SERIAL:2`. Each layer consumes a stream slot.

Allow nested calls from the start. Preserve the outer operation, argument, context, pointers and return state
across inner calls. A single global current-stream variable or parameter block would corrupt the outer call.
Bound nesting by available slots and stack space. Detect recursive initialization of a provider still loading.
Track dependencies so forced cleanup closes the outer filter first and never closes an inner ID twice.

## Loading modules on demand

Resolve `@SERIAL:2` to `BIN/STREAMS/SERIAL` on a registry miss. The shell locates BIN relative to the system
installation. Example layout:

```text
BIN/
    BASIC
    EDIT
    EDIT.AUX
    TYPE
    STREAMS/
        SERIAL
        BAS
        AS2
        MEM
        HEX
```

The [generic module loader](MODULES.md) owns placement, relocation, ABI checks, initialization, caching and
rollback. The stream dispatcher supplies the Stream class, canonical provider name and required interface
version. Its adapter validates the returned [provider descriptor](#provider-abi) and registers it once.
The initializer must not register the same name a second time.

Call Open only after publication. A failed Open releases its partial stream resources and leaves the initialized
module available for another attempt. See [ownership and cleanup](MODULES.md#ownership-and-cleanup) for nested
loads, provider lifetime and failure handling.

## Memory and lifetime

### Placement

Load relocatable code and static data **downwards in main RAM below the consuming command**. Reserve no fixed
handler area. EDIT uses auxiliary memory for the editor, gap buffer and compiler workspace. BASIC also uses the
auxiliary language card and stack. Leave these areas and the stub's fixed pages alone.

```text
                     Main RAM during EDIT @SERIAL:2
High addresses   ┌─────────────────────────────────────┐
                 │ Shell, kernel, stub and ProDOS      │
                 ├─────────────────────────────────────┤
                 │ BASIC CLI and workspace             │
                 │ BASIC strings                       │
                 ├─────────────────────────────────────┤ ◄─ Earlier load ceiling
                 │ EDIT command                        │
                 ├─────────────────────────────────────┤
                 │ SERIAL module                       │
                 ├─────────────────────────────────────┤ ◄─ Current HIMEMPAGE
                 │ Free whole pages                    │
                 ├─────────────────────────────────────┤ ◄─ Protected lower bound
                 │ BASIC variables and arrays          │
                 │ BASIC program                       │
                 ├─────────────────────────────────────┤
Low addresses    │ Screen, input buffer, stack and ZP  │
                 └─────────────────────────────────────┘
```

This example assumes BASIC is active. Each additional module or private buffer lowers the ceiling again.
The [worked example](MODULES.md#worked-example) shows two modules and a file buffer. Use actual bounds rather than assuming any BASIC address is fixed.

- `resident::HIMEMPAGE` is the current exclusive ceiling. `CMD_HIMEM` records the ceiling **before** the running
  command loaded. Using the latter for a module could overwrite the command.
- With BASIC's child bounds active, the exclusive upper page is `min(HIMEMPAGE, LOADTOP)`. The lower page is at
  least `LOADBASE`. [BASIC's bounds](commands/basic/cli/basic.asm) round inward from FRETOP and STREND and
  protect the program end. Respect the uninitialized workspace case too.
- Otherwise use the shell's legal load range, protecting any live program image, shared buffers, screen and
  reserved regions. Check subtraction for underflow and reject an allocation below the floor before loading.
- Apply the lowered ceiling to **all** subsequent loads, including nested commands. The current strict branch
  in [shell.asm](shell.asm) takes LOADTOP directly. Fix that when factoring the loader. Audit fixed-address
  exceptions and other memory writers as well.
- The existing relocatable command loader budgets two pages per ProDOS block used. Include relocation data in
  the load budget and measure actual module cost. Update the VM's HIMEM marker and module regions on load and
  release. A map annotation alone does not reserve memory.

Example with hypothetical page reservations and an initial ceiling of $A000:

| Operation | New exclusive ceiling | Newly reserved |
| --- | --- | --- |
| Load COPY | $9800 | 2 KB |
| Load BAS for `@BAS:HELLO` | $9400 | 1 KB |
| Reserve underlying file buffer | $9000 | 1 KB |
| Load SERIAL for `@SERIAL:2` | $8E00 | 512 bytes |
| Close both streams | $8E00 | No new pages. Closed resources can be reused |
| Tear down COPY's modules and buffers | $9800 | Command alone remains |
| Return from COPY | $A000 | Original ceiling restored |

### Command scopes

Keep module code until its loading command exits. Closing the final stream releases device and file resources
immediately. A second open in the same scope reuses the module. This avoids repeated disk loads and handles
arbitrary close order without moving code. The cost is peak memory retained by a long-running command.

A child command starts below all its parent's live allocations. It can use an ancestor's registered provider.
Charge new stream storage to the consumer's scope, and never leave pointers into a child in a parent module
after the child returns. A child's new modules disappear when the child returns.

Extend [CALLCOMMAND](../system/stub/stub.helpers.asm) cleanup while CURRENT_OWNER and all service entries are
still valid. On every return path, including a failed command:

1. Close streams belonging to the departing consumer and any still referencing a departing provider. Respect filter
   dependencies. Preserve the command's status across cleanup.
2. Run module finalizers in reverse initialization order while their dependencies are still available.
3. Remove owned stream registrations and ordinary services, then restore the previous owner.
4. Discard the scope's pages and map entries. Restore the saved HIMEM and outer command state.

Do not raise HIMEM on an arbitrary close. Closing BAS while SERIAL is below it would expose live SERIAL code
to the next load. For version one, reuse freed buffer pages within the scope. If measurements justify earlier
reclamation, mark freed blocks and pop contiguous free blocks at the allocation frontier. A general free list
with splitting and coalescing costs more resident code and introduces fragmentation.

### Three kinds of storage

| Storage | Lifetime | Placement |
| --- | --- | --- |
| Module code, tables, static data | Command scope | Relocated image |
| Per-open context | Open through Close | Provider-managed slots or private storage |
| Large work buffers | Reserved on demand, reusable after close | Whole pages owned by the scope |

A page number fits in one byte. Keep page allocation internal initially. A later `AllocPages(count) → page`
and `FreePages(page)` service could expose the same allocator if other commands need it.

**ProDOS buffers need special care.** Every open file needs a dedicated, page-aligned 1 KB I/O buffer in addition
to the caller's read destination. [TYPE](commands/type/type.asm) currently uses the shell's shared I/O buffer.
The loader itself needs that buffer to read another module. Prefer reserving four private pages per open FILE
stream and keeping the loader buffer free. Reuse those pages after a successful close. A shared-buffer prototype
must enforce exclusivity across all MLI users, including the loader, and return Busy on conflict. It cannot
support the example of loading SERIAL while a file remains open.

`CMD_SCRATCH` points into shared shell RAM. Never keep a context, path or unread filter data there across shell
calls. EDIT's proposed page-sized read into scratch is safe only if the service guarantees the delivered bytes
survive return and EDIT consumes them before another call. Otherwise use a private destination.

## Providers and consumers

### FILE and MEM

FILE maps Open to OPEN and GET_EOF, Read to READ, and Close to CLOSE. Close on failure after OPEN, including
GET_EOF failure. Preserve the error that caused the unwind. Keep file type policy outside the generic byte reader.
MEM is a small second provider for testing dispatch, known sizes and independent cursors. Specify its bank and
allowed ranges before exposing it, including how to avoid reads with I/O side effects.

### PROGRAM and the lister coroutine

The existing [raw lister](commands/basic/runtime/lister/lister.asm) pushes characters to a sink through CSW.
ReadStream pulls a bounded chunk. Use the independent main and auxiliary stack areas selected by ALTZP to bridge
the two. This avoids storing a second complete listing or rewriting the lister as a resumable state machine.

```text
Main stack (consumer)                      Auxiliary stack (BASIC)
ReadStream(id, buffer, 128) ─────────────► LISTRAW
                                             └─ LISTLINE
                                                  └─ Format token
                                                       └─ Sink fills buffer
Return 128 bytes            ◄───────────── Suspend inside the sink
Consume bytes                                       │
ReadStream(id, next, 64)    ─────────────► Resume the sink
                                             └─ Continue the same token
Return final bytes          ◄───────────── Lister returns normally
Next nonzero read returns EOF
CloseStream(id) ─────────────────────────► Release listing state
```

- Open checks BASIC's prompt and loaded-program state, following ListForEdit's restrictions. Refuse an executing
  program and a second listing. Capture the initial runtime state. No sizing pass is needed.
- The first read installs the raw sink. On each yield save the auxiliary stack pointer and required registers,
  restore the main stack, zero page, memory mapping and interrupt state, and return to the consumer. Resume with
  the next destination and count. Keep the caller's buffer pointer only for the active read.
- While open, guard BASIC services and any other use of the suspended runtime, auxiliary stack or live workspace.
  Keep the lock until Close. Ensure a nested command cannot overwrite that state.
- Close must also work before the first read, in the middle of a formatted number, after interrupt, and at EOF.
  Discard the continuation, restore the original auxiliary stack, sink, bank and runtime state, and release the
  lock. Test Esc in TYPE followed by another LIST and a fresh open.

### BAS and AS2

Classic tokenized Applesoft (`$FC`) is a candidate for sequential decoding from another stream. Applesoft2 fast
form (`$F1`) uses addresses, a header and declaration tables. Its existing lister needs a loaded image. Initially
wrap the named-program load and listing path used by EDIT, retaining its runtime and prompt checks. Protect the
program area from module allocations, and check the image fits before loading. Do not promise arbitrary stream
composition for AS2 until the decoder can support it. A listing reproduces LIST's canonical text with the
[known fast-form losses](commands/edit/PLAN.md), including original number spelling and long variable names.

### EDIT and TYPE

Migrate TYPE first. Keep display filtering, pause, Esc and Ctrl-C in TYPE. Use it to validate the lifetime of a
partially consumed stream. Then feed EDIT's existing sink from one chunk loop, retaining preview, overflow checks
and the gap buffer hand-off. Close input before entering the editor.

```text
              Main RAM                         Auxiliary RAM
                                            $BC00 ┌───────────────────┐
FILE ─────┐                                       │ Compiler scratch  │
PROGRAM ──┼─► ReadStream ─► EDIT sink       $9000 ├───────────────────┤
AS2 ──────┤                    └─────────────────►│ Gap buffer        │
SERIAL ───┘                             BUF_START ├───────────────────┤
                                                  │ EDIT.AUX          │
                                            $0800 └───────────────────┘
```

The [editor](commands/edit/aux/editor.asm) derives BUF_START from the size of EDIT.AUX.

Keep [phase 4 document decisions](commands/edit/PLAN.md#phase-4-files-in-and-out) in EDIT:

- Bare EDIT at the BASIC prompt uses PROGRAM when a program is loaded. Preserve the empty-buffer cases.
- For an ordinary named file, inspect its ProDOS type. TXT opens as FILE. An absent file creates an empty named
  document. AS2 uses the listing provider with its existing restrictions. Reject unsupported file types. A
  `.BAS` source name denotes TXT in this workflow, distinct from the `@BAS` decoder.
- Explicit stream imports need no implicit file target. Keep TEXTPATH, PROGPATH and MEMORY separate from the
  input ID. Prompt for a name when saving an unnamed import. Keep text save, Save As, temporary-file replacement,
  compilation and ProgramChanged under EDIT's control.
- Closing input can leave cached code below BIN/EDIT. Cap the compiler's main RAM limit at the lowest live
  reservation as well as EDIT's existing limits. Alternatively release a complete input scope before compilation
  once no live references remain. Never compile over a cached module.
- Retire ListForEdit only after PROGRAM and named AS2 listing work through streams and no consumer still needs it.

## Delivery and verification

1. **Loader and FILE.** Extract the relocatable loader, enforce nested bounds, add command cleanup, registry,
   stream table and macros. Test ordinary and explicit FILE paths, empty and exact-sized files, short reads,
   EOF, zero request, invalid IDs, native errors and failed closes. Compare existing command behavior before and
   after factoring the loader.
2. **TYPE.** Exercise pause, cancellation and repeated invocations. Check that failed commands leave the parent
   owner, mapping, services, open files and HIMEM intact.
3. **On-demand MEM.** Test first load, cache hit after close, independent instances, child reuse and out-of-order
   closes. Try unknown names, bad images, duplicate names, failed initialization, table exhaustion and low memory.
   Load a second module while FILE is open and verify the remaining bytes. Measure resident and per-module cost.
4. **EDIT text input.** Test TXT, new documents, unsupported types, known and unknown sizes, exact capacity and
   overflow. Verify BASIC workspace and module bytes survive importing and compiling.
5. **PROGRAM and AS2.** Compare every output byte with the existing raw listing at varied chunk sizes, including
   one byte, boundaries inside tokens, REM with embedded CR and exact multiples of the request. Exercise early
   close, blocked runtime calls, prompt restrictions, normal return and reopening.
6. **SERIAL and filters.** Test partial availability, cancellation while waiting, nested reads, failed inner opens,
   dependency cleanup and stack limits. Verify behavior on the headless //e with the existing
   [system tests](../../tests/applesoft2System.test.ts).

## Later extensions and open decisions

- **Writing.** Reserve room for Open modes Read, Write and Append, and `WriteStream(id, buffer, size)`. This
  enables `COPY FOO.BAS @SERIAL:2`, `COPY @SERIAL:2 CAPTURE.TXT` and `COPY @MEM:$0800,$0100 DUMP.BIN`.
  PROGRAM remains read-only. Compiling and committing BASIC's workspace stays with EDIT.
- **Seeking and polling.** Define capabilities and operations only when a consumer needs them. Settle serial
  framing, end-of-input, cancellation and whether to expose nonblocking reads.
- **ABI and memory budget.** Measure registry and stream counts, choose ID reuse rules and error numbers, and
  settle descriptor versioning, module file identification, finalizer format and maximum nesting. Check whether
  retaining pages until command return leaves enough room for EDIT on realistic BASIC workspaces.
- **Scope.** Keep first-use loading and command-scoped caching as the default. Consider earlier page reclamation
  or persistent installation only if the workload warrants the additional ownership and allocator machinery.

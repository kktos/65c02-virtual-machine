				.once
				.include	"stub.intf.asm"

/* Kernel services require binary mode (D clear) on entry. Callers must leave decimal mode
   before calling; the stub restores the caller's flags before entering the handler. */
				.enum	KernelService { LoadProgram = SYSTEM_ID + $20, MarkCommandFailed, GetComponent, SetComponent, GetRamInfo, Memory }
				.enum	KernelComponent { BasicRuntime }
COMPONENT_ABSENT	.equ	0
				.enum	LoadErrorSource { ProDOS = 0, Kernel }
				.enum	LoadError { InvalidPath = 0, NotBinary, AddressOutOfRange, TooLarge }

RAM_AUX_SELECTORS	.equ	$100
RAM_AUX_BITMAP_BYTES	.equ	RAM_AUX_SELECTORS/8

				.struct	RamInfo {
					TotalKiB		.word
					AuxBanks		.res	RAM_AUX_BITMAP_BYTES
				}

/*
 * LoadProgram reserves the destination for a synchronous transfer in the active command.
 * The file must fit within $0801-$7FFF. The service releases its reservation after CLOSE.
 * BASIC uses the internal LOAD_CLAIMED entry to retain the same loader’s grant.
 * A/X = low/high address of a length-prefixed pathname in main RAM.
 * C clear: A/X = low/high address of the loaded file.
 * C set: A = error code (ProDOS MLI or LoadError), X = LoadErrorSource. No diagnostic is printed.
 * C set, V clear: READ never started. The caller can keep its program.
 * C and V set: the transfer may have overwritten the program area. Invalidate the program.
 * Call with main zero page and stack selected and the monitor ROM mapped.
 *
 * MarkCommandFailed records a command failure for the active SHELL statement.
 * It takes no arguments and preserves A, X, Y and carry.
 *
 * GetComponent reads the registered version for component X (a KernelComponent ID) and preserves X and Y.
 * C clear: A is the version, or COMPONENT_ABSENT if the component is absent.
 * C set: unknown component ID.
 *
 * SetComponent stores A as the version for component X, or clears it if A is COMPONENT_ABSENT.
 * C clear on success, set for an unknown component ID.
 * Component versions are reset on system startup and persist across command invocations.
 */

/**
 * Returns the RAM inventory measured at startup. Call with main RAM, zero page and stack selected.
 * The block remains valid until Applesoft2 exits. Treat it as read-only.
 * TotalKiB includes main RAM. In AuxBanks, selector n is bit (n & 7) of byte (n >> 3), low bit first.
 * The bitmap holds one selector per physical aux bank, including bank 0, which Applesoft2 uses.
 * @out C - Clear on success, set by the dispatcher on older systems without this service.
 * @out A,X - Main RAM pointer to RamInfo, low and high bytes.
 */
				.macro	getRamInfo
					dispatch	KernelService::GetRamInfo
				.end

/* Memory service (A = operation). Call with MAIN reads, writes, zero page and stack selected.
   The kernel places and reserves MAIN command images for the shell. MainBounds grants no pages.
   AUX selector zero is reserved to the system. Expansion leases do not change the mapping.
   Synchronous, non-reentrant service; do not call from interrupt handlers. */
				.enum	MemoryOp { MainBounds, BankState, AllocBank, ReserveBank, FreeBank, GetRegions, AllocMem, AllocLargest }
				.enum	MemorySpace { Unused = 0, Main, Aux, MainLC1, MainLC2, MainLCShared, AuxLC1, AuxLC2, AuxLCShared, AuxBank }
/* Unused slots have Space = Unused; their other fields are unspecified. Bank is zero for MAIN
   and base AUX. AuxBank reserves a whole physical expansion bank; FirstPage and PageCount are zero.
   Fixed reservations have owner and handle zero. */
				.enum	MemoryRegionFlag { Fixed = 1, Program }
				.struct	MemoryRegion {
					Space			.byte
					Bank			.byte
					FirstPage		.byte
					PageCount		.byte
					Owner			.byte
					Flags			.byte
					Handle			.word
				}
/* State values encode the N and Z flags returned by memory::FIND_BANK: zero is available,
   negative is leased, and positive is unavailable. The public BankState service returns A/X. */
				.enum	MemoryBankState { Available = 0, Absent, System, Leased = $80 }
				.enum	MemoryError { InvalidOp = 1, InvalidBank, Busy, NoMemory, TableFull, InvalidHandle, NotOwner, NoOwner, HandleExhausted }

/**
 * Queries or reserves physical memory using KernelService::Memory.
 * @param operation - MemoryOp selector.
 * @in D - Clear (kernel calling convention).
 * @in X - AllocMem: nonzero count of contiguous pages, held until command exit.
 * @in Y - AllocMem/AllocLargest: MemorySpace::Main. Other spaces return InvalidBank.
 * @in X - BankState/ReserveBank: physical AUX selector.
 * @in X,Y - FreeBank: lease handle, low/high.
 * @out C - Clear on success; set on failure, A = MemoryError.
 * @out D - Clear.
 * @out A,X,Y - AllocMem: opaque handle low/high and first page (address = Y * PAGE_SIZE).
 * @out A,X,Y - AllocLargest: read-only MemoryRegion pointer low/high and first page.
 * Read PageCount and Handle from this record while the allocation is live.
 * @out A,X - MainBounds: candidate lower and exclusive upper MAIN pages (not free-memory accounting).
 * @out A,X,Y - GetRegions: read-only MAIN pointer to the MemoryRegion table and its slot count.
 * Unused slots have Space = Unused. Entries can change on subsequent allocation/release calls.
 * @out A,X - BankState: MemoryBankState and owner (zero when not leased).
 * @out A,X,Y - AllocBank/ReserveBank: opaque handle low/high, and physical AUX selector.
 * Handles belong to the active command, and are released automatically when it returns.
 * The bank contents are unspecified, and the caller must restore bank zero after accessing a lease.
 */
				.macro	memoryService operation
					lda		#operation
					dispatch	KernelService::Memory
				.end

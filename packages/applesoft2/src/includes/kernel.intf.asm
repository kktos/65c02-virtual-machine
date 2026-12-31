				.once
				.include	"stub.intf.asm"

/* Kernel services require binary mode (D clear) on entry. Callers must leave decimal mode
   before calling; the stub restores the caller's flags before entering the handler. */
				.enum	KernelService { MarkCommandFailed = SYSTEM_ID + $21, GetComponent, SetComponent, GetRamInfo, Memory, LoadImage }
/* Client ABIs assign component IDs in [0, COMPONENT_COUNT). */
COMPONENT_COUNT	.equ	3
COMPONENT_ABSENT	.equ	0
				.enum	LoadErrorSource { ProDOS = 0, Kernel }
				.enum	LoadError { InvalidPath = 0, NotBinary, AddressOutOfRange, TooLarge, InvalidClaim }

RAM_AUX_SELECTORS	.equ	$100
RAM_AUX_BITMAP_BYTES	.equ	RAM_AUX_SELECTORS/8

				.struct	RamInfo {
					TotalKiB		.word
					AuxBanks		.res	RAM_AUX_BITMAP_BYTES
				}

				.enum	ImageOp { Temporary, Retain, Claim, Release }
				.struct	ImageRequest {
					Path			.word	0	; Pascal pathname
					Types			.word	0	; count followed by the accepted ProDOS types
					First			.word	0	; inclusive byte bound
					Limit			.word	0	; exclusive byte bound
					Start			.word	0
					Length			.word	0
					Handle			.word	0
					Flags			.byte	0	; optional MemoryRegionFlag::Program
				}

/*
 * LoadImage (A/X = main-RAM ImageRequest, Y = ImageOp) is synchronous and non-reentrant.
 * Temporary and Retain read a fixed image at the file's aux type, in [First, Limit).
 * Both return its Start and Length. Temporary releases the reservation after CLOSE.
 * Retain and Claim return an owned handle; a nonzero Handle replaces only that live
 * image of the active command, preserving the handle. Claim reserves Start/Length
 * without I/O. Release clears the owned Handle.
 * Keep the request and its input buffers in the calling command, outside the image.
 * C clear on success. C set returns a LoadError or ProDOS code in A and its source in X.
 * V clear on failure preserves the previous claim. V set means READ may have changed
 * memory, so the kernel has released the claim and cleared Handle for a retained load.
 * Call with main reads, writes, zero page and stack selected and monitor ROM mapped.
 *
 * MarkCommandFailed records a command failure for the active SHELL statement.
 * It takes no arguments and preserves A, X, Y and carry.
 *
 * GetComponent reads the registered version for component ID X and preserves X and Y.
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
				.enum	MemoryOp { MainBounds, BankState, AllocBank, ReserveBank, FreeBank, GetRegions, AllocMem, AllocLargest, CheckRegionCapacity, FreeMem, MainRange }
/* Byte addresses. Replace is zero or the handle of a retained program starting on Start's page. */
				.struct	MainRangeRequest {
					Start		.word
					Limit		.word
					Replace		.word
				}
				.enum	MemorySpace { Unused = 0, Main, Aux, MainLC1, MainLC2, MainLCShared, AuxLC1, AuxLC2, AuxLCShared, AuxBank }
/* Unused slots have Space = Unused; their other fields are unspecified. Bank is zero for MAIN
   and base AUX. AuxBank reserves a whole physical expansion bank; FirstPage and PageCount are zero.
   Fixed reservations have owner and handle zero. */
				.enum	MemoryRegionFlag { Fixed = 1, Program, Image = 4, Allocation = 8 }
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
 * Queries, reserves or releases physical memory using KernelService::Memory.
 * @param operation - MemoryOp selector.
 * @in D - Clear (kernel calling convention).
 * @in X - AllocMem: nonzero count of contiguous pages.
 * @in Y - AllocMem/AllocLargest: MemorySpace::Main. Other spaces return InvalidBank.
 * @in X - BankState/ReserveBank: physical AUX selector.
 * @in X,Y - FreeBank: lease handle, low/high.
 * @in X,Y - FreeMem: handle from AllocMem or AllocLargest, low/high.
 * @in X,Y - MainRange: pointer to a read-only MainRangeRequest, low/high.
 * @out A,X - MainRange: exclusive end, low/high. Returns Start when occupied, outside
 * ordinary MAIN, or when Limit is at or below Start. A matching program handle excludes
 * only that program's reservation. The query requires no owner or free slot and grants no pages.
 * MainRange clobbers CMD_PTR. Repeat it if reservations can change before using the result.
 * @out C - Clear on success; set on failure, A = MemoryError.
 * @out D - Clear.
 * @out A,X,Y - AllocMem: opaque handle low/high and first page (address = Y * PAGE_SIZE).
 * @out A,X,Y - AllocLargest: read-only MemoryRegion pointer low/high and first page.
 * Read PageCount and Handle from this record while the allocation is live.
 * FreeMem accepts only live allocations of the active command. Releasing at HIMEM
 * raises it to the next live MAIN claim or the caller's saved ceiling.
 * @out C - CheckRegionCapacity: clear if a new slot and handle are available to the active command.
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

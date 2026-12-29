/* Kernel-owned memory service. Command images, workspaces and whole expansion banks share the same slots.
   Legacy writers still use independent bounds; never advertise its candidate
   window as unconditionally free. No code in this service switches the MMU. */
				.segment	RESIDENT
				.namespace	memory

REGION_COUNT	.equ	32
REGION_BYTES	.equ	REGION_COUNT*.size(MemoryRegion)
BIT_MASK		.equ	7
HANDLE_BYTE_MAX	.equ	$FF
				.assert	.size(MemoryRegion) == 8, "region scan stride"
				.assert	REGION_BYTES == PAGE_SIZE, "region scans terminate when Y wraps"

/**
 * Advances Y by one record. Z is set after the final slot; A is clobbered.
 * @in Y - Current byte offset.
 * @out Y - Next byte offset.
 * @out Z - Set when the offset wraps to zero.
 */
				.macro	nextRegion
					tya
					clc
					adc		#.size(MemoryRegion)
					tay
				.end

/**
 * Dispatches a memory operation under the current command owner.
 * @in D - Clear (kernel calling convention).
 * @in A - MemoryOp.
 * @in X,Y - Operation-specific arguments; see kernel.intf.asm.
 * @out C - Set on error, A = MemoryError; otherwise operation-specific result.
 */
SERVICE:
				cmp		#.size(MemoryOp)
				bcs		:invalidOp

				/* Move the first argument from X to A; Y passes through unchanged. */
				phx
				asl
				tax
				pla
				jmp		(TABLE,x)

:invalidOp
				lda		#MemoryError::InvalidOp
				sec
				rts

TABLE:
				.dw		MAIN_BOUNDS, BANK_STATE, ALLOC_BANK, RESERVE_BANK, FREE_BANK, GET_REGIONS, CLAIM_WORKSPACE
				.assert	.pc-TABLE == .size(MemoryOp)*2, "one entry per memory operation"
				.assert	.pc-TABLE <= PAGE_SIZE, "memory dispatch offsets must fit in X"

/**
 * Reports the legacy candidate MAIN window, clamped to strict child bounds.
 * @out A,X - Lower and exclusive upper pages; equal if empty.
 * @out C - Clear.
 */
MAIN_BOUNDS:
				ldy		#0
/**
 * Include valid BASIC bounds for ALIAS even outside strict mode.
 * @in Y - Nonzero for ALIAS.
 * @out A,X - Lower and exclusive upper pages, clamped to HIMEM.
 * @out C - Clear.
 */
LOAD_BOUNDS:
				lda		#>resident::BINFIRST
				ldx		resident::HIMEMPAGE
				bit		resident::LOADMODE
				bmi		:bounded
				bvc		:check
				cpy		#0
				beq		:check
:bounded
				lda		resident::LOADBASE
				cpx		resident::LOADTOP
				bcc		:check
				ldx		resident::LOADTOP
:check
				stx		BOUND_TOP
				cmp		BOUND_TOP
				bcc		:done
				txa
:done
				clc
				rts

/**
 * Finds the physical selector's state without changing the mapping.
 * @in A - Selector.
 * @out A - MemoryBankState.
 * @out X - Owner if leased, otherwise zero.
 * @out Y - Clobbered.
 * @out C - Clear.
 */
BANK_STATE:
				ldx		#0
				jsr		FIND_BANK
				bpl		:done
				ldx		REGIONS+MemoryRegion.Owner,y
:done
				clc
				rts

/**
 * Determines whether a physical selector exists and whether it has a lease.
 * @in A - Selector.
 * @out A - MemoryBankState.
 * @out Z - Set if available, clear otherwise.
 * @out N - Set if leased, clear otherwise.
 * @out Y - Record offset if leased; otherwise clobbered.
 * @out X - Preserved.
 */
FIND_BANK:
				sta		REQUEST_BANK
				tay
				beq		:system
				and		#BIT_MASK
				tay
				lda		BITS,y
				pha
				lda		REQUEST_BANK
				lsr
				lsr
				lsr
				tay
				pla
				and		resident::RAM_INFO.AuxBanks,y
				beq		:absent
				ldy		#0
:scan
				lda		REGIONS+MemoryRegion.Space,y
				beq		:next
				lda		REGIONS+MemoryRegion.Bank,y
				cmp		REQUEST_BANK
				beq		:leased
:next
				nextRegion
				bne		:scan
				lda		#MemoryBankState::Available
				rts
:leased
				lda		#MemoryBankState::Leased
				rts
:absent
				lda		#MemoryBankState::Absent
				rts
:system
				lda		#MemoryBankState::System
				rts

/**
 * Allocates the first available physical expansion bank in selector order.
 * @out A,X,Y - Lease handle (low/high) and selector; C set on failure.
 */
ALLOC_BANK:
				lda		#1
:scan
				jsr		FIND_BANK
				beq		CLAIM_BANK
				inc		REQUEST_BANK
				lda		REQUEST_BANK
				bne		:scan
				lda		#MemoryError::NoMemory
				sec
				rts

/**
 * Reserves one specific physical expansion bank.
 * @in A - Selector.
 * @out A,X,Y - Lease handle (low/high) and selector; C set on failure.
 */
RESERVE_BANK:
				jsr		FIND_BANK
				beq		CLAIM_BANK
				bmi		:busy
				lda		#MemoryError::InvalidBank
				bra		:failed
:busy
				lda		#MemoryError::Busy
:failed
				sec
				rts

/**
 * Commits a validated available bank to a free record and issues a unique session handle.
 * @out A,X,Y - Lease handle (low/high) and selector; C set on failure.
 */
CLAIM_BANK:
				jsr		NEW_REGION
				bcs		:done
				lda		REQUEST_BANK
				sta		REGIONS+MemoryRegion.Bank,y
				lda		#0
				sta		REGIONS+MemoryRegion.FirstPage,y
				sta		REGIONS+MemoryRegion.PageCount,y
				lda		#MemorySpace::AuxBank
				sta		REGIONS+MemoryRegion.Space,y
				lda		NEXT_HANDLE
				ldx		NEXT_HANDLE+1
				ldy		REQUEST_BANK
:done
				rts

/**
 * Allocate a session handle and owner. Caller publishes Space last.
 * @out C - Clear with slot in Y, set with MemoryError in A.
 */
NEW_REGION:
				lda		stub::CURRENT_OWNER
				beq		:noOwner
				ldy		#0
:scan
				lda		REGIONS+MemoryRegion.Space,y
				beq		:slot
				nextRegion
				bne		:scan
				lda		#MemoryError::TableFull
				bra		:failed
:slot
				/* Never recycle a handle during one boot. Fail rather than wrap. */
				lda		NEXT_HANDLE
				and		NEXT_HANDLE+1
				cmp		#HANDLE_BYTE_MAX
				beq		:exhausted
				inc		NEXT_HANDLE
				bne		:commit
				inc		NEXT_HANDLE+1
:commit
				lda		NEXT_HANDLE
				sta		REGIONS+MemoryRegion.Handle,y
				lda		NEXT_HANDLE+1
				sta		REGIONS+MemoryRegion.Handle+1,y
				lda		stub::CURRENT_OWNER
				sta		REGIONS+MemoryRegion.Owner,y
				lda		#0
				sta		REGIONS+MemoryRegion.Flags,y
				sta		REGIONS+MemoryRegion.Bank,y
				clc
				rts
:noOwner
				lda		#MemoryError::NoOwner
				bra		:failed
:exhausted
				lda		#MemoryError::HandleExhausted
:failed
				sec
				rts

/**
 * Claims the pages immediately below HIMEM until the command returns.
 * @in A - Page count from SERVICE.
 * @out A - New HIMEM page on success, MemoryError on failure.
 * @out C - Set on failure.
 */
CLAIM_WORKSPACE:
				cmp		#0
				beq		NO_ROOM
				sta		REQUEST_PAGES
				jsr		MAIN_BOUNDS
				sta		resident::LOWPAGE
				txa
				cmp		resident::HIMEMPAGE
				bne		NO_ROOM
				jsr		PLACE_MAIN		; X is nonzero for a usable window, so never retry below a conflict
				bcs		:done
				sta		resident::HIMEMPAGE
:done
				rts

NO_ROOM:
				lda		#MemoryError::NoMemory
				sec
				rts

/**
 * Reserve a contiguous MAIN range in the LOWPAGE..LIMITPAGE load window.
 * Automatic placement takes the top of the window. Never search interior gaps
 * while legacy writers can still use them. Publish only after all checks pass.
 * @in A - Page count.
 * @in X - Fixed first page, or zero for automatic placement.
 * @out C - Clear with first page in A and slot offset in Y, set with MemoryError in A.
 */
ALLOC_MAIN:
				cmp		#0
				beq		NO_ROOM
				sta		REQUEST_PAGES
				lda		resident::LIMITPAGE
				cmp		#>.segment("SHELL").start+1
				bcs		NO_ROOM
				cpx		#0
				bne		FIXED_MAIN
/**
 * Try the range ending just below the supplied ceiling.
 * @in A - Exclusive upper page.
 * @in X - Zero permits downward retry. Nonzero requires an exact fit.
 * @in REQUEST_PAGES - Nonzero page count.
 * @out C - Clear with first page in A and slot offset in Y, set with MemoryError in A.
 */
PLACE_MAIN:
				sta		BOUND_TOP
				sec
				sbc		REQUEST_PAGES
				bcc		NO_ROOM
				cmp		resident::LOWPAGE
				bcc		NO_ROOM
				sta		REQUEST_FIRST
				bra		CHECK_MAIN
FIXED_MAIN:
				cpx		resident::LOWPAGE
				bcc		NO_ROOM
				stx		REQUEST_FIRST
				txa
				clc
				adc		REQUEST_PAGES
				bcs		NO_ROOM
				cmp		resident::LIMITPAGE
				beq		:fits
				bcs		NO_ROOM
:fits
				sta		BOUND_TOP
CHECK_MAIN:
				ldy		#0
:scan
				lda		REGIONS+MemoryRegion.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				lda		REGIONS+MemoryRegion.FirstPage,y
				cmp		BOUND_TOP
				bcs		:next
				adc		REGIONS+MemoryRegion.PageCount,y
				cpx		#0
				bne		:overlap
				/* Keep automatic allocations below every live dynamic MAIN claim.
				   Restart at a strictly lower ceiling, independent of slot order. */
				cmp		resident::LOWPAGE
				bcc		:next
				beq		:next
				ldx		REGIONS+MemoryRegion.Owner,y
				beq		:overlap
				ldx		#0
				lda		REGIONS+MemoryRegion.FirstPage,y
				bra		PLACE_MAIN
:overlap
				cmp		REQUEST_FIRST
				beq		:next
				bcs		:busy
:next
				nextRegion
				bne		:scan
				jsr		NEW_REGION
				bcs		:done
				lda		REQUEST_FIRST
				sta		REGIONS+MemoryRegion.FirstPage,y
				lda		REQUEST_PAGES
				sta		REGIONS+MemoryRegion.PageCount,y
				lda		#MemorySpace::Main
				sta		REGIONS+MemoryRegion.Space,y
				lda		REQUEST_FIRST
:done
				rts
:busy
				lda		#MemoryError::Busy
				rts

/**
 * Releases a lease only if its handle is live and the current command owns it.
 * @in A,Y - Handle, low/high (SERVICE moved the caller's X into A).
 * @out C - Set on failure, A = MemoryError.
 */
FREE_BANK:
				sta		REQUEST_HANDLE
				phy
				plx
				ldy		#0
:scan
				lda		REGIONS+MemoryRegion.Space,y
				cmp		#MemorySpace::AuxBank
				bne		:next
				lda		REQUEST_HANDLE
				cmp		REGIONS+MemoryRegion.Handle,y
				bne		:next
				txa
				cmp		REGIONS+MemoryRegion.Handle+1,y
				bne		:next
				lda		REGIONS+MemoryRegion.Owner,y
				beq		:invalid
				cmp		stub::CURRENT_OWNER
				bne		:foreign
				lda		#MemorySpace::Unused
				sta		REGIONS+MemoryRegion.Space,y
				clc
				rts
:next
				nextRegion
				bne		:scan
:invalid
				lda		#MemoryError::InvalidHandle
				bra		:failed
:foreign
				lda		#MemoryError::NotOwner
:failed
				sec
				rts

/**
 * Release the slot saved across a synchronous program transfer. No command
 * dispatch or allocation occurs between the grant and this release.
 * @in Y - Slot offset returned by ALLOC_MAIN.
 * @out A,X,C - Transfer result preserved.
 */
END_TRANSFER:
				pha
				lda		#MemorySpace::Unused
				sta		REGIONS+MemoryRegion.Space,y
				pla
				rts

/**
 * Retire only the departing binary loader image. The stub has taken control
 * and HIMEMPAGE still identifies the image, even for nested invocations.
 * @out C - Clear when the current owner's MAIN image was found.
 */
RETIRE_IMAGE:
				ldx		stub::CURRENT_OWNER
				beq		:missing
				ldy		#0
:scan
				lda		REGIONS+MemoryRegion.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				txa
				cmp		REGIONS+MemoryRegion.Owner,y
				bne		:next
				lda		resident::HIMEMPAGE
				cmp		REGIONS+MemoryRegion.FirstPage,y
				beq		:found
:next
				nextRegion
				bne		:scan
:missing
				sec
				rts
:found
				lda		#MemorySpace::Unused
				sta		REGIONS+MemoryRegion.Space,y
				clc
				rts

/**
 * Releases all claims belonging to the departing invocation, before the owner id is reused.
 * @out A,X,Y - Clobbered.
 */
RELEASE_OWNER:
				ldx		stub::CURRENT_OWNER
				beq		:done
				ldy		#0
:scan
				txa
				cmp		REGIONS+MemoryRegion.Owner,y
				bne		:next
				lda		#MemorySpace::Unused
				sta		REGIONS+MemoryRegion.Space,y
:next
				nextRegion
				bne		:scan
:done
				rts

/**
 * Returns the unified reservation table for diagnostics.
 * @out A,X - Read-only MAIN pointer (low/high).
 * @out Y - Slot count, including unused slots.
 * @out C - Clear.
 */
GET_REGIONS:
				lda		#<REGIONS
				ldx		#>REGIONS
				ldy		#REGION_COUNT
				clc
				rts

/* Protect these ranges from future general allocation. The language-card windows are
   split physically; the common upper eight KiB is counted once per bank.
   The rest of MAIN/AUX0 is unclassified, not necessarily available. */
TEXT_FIRST		.equ	$04
TEXT_END		.equ	$08
IO_FIRST		.equ	$C0
LC_FIRST		.equ	$D0
LC_SHARED		.equ	$E0
ADDRESS_END		.equ	$100

/**
 * Emits a fixed reservation in physical pages (exclusive end).
 * @param space - MemorySpace.
 * @param first - First page.
 * @param end - Exclusive end page.
 */
				.macro	fixedRegion space, first, end
					.res	MemoryRegion { Space: space, FirstPage: first, PageCount: end-first, Flags: MemoryRegionFlag::Fixed }
				.end

REGIONS:
				fixedRegion	MemorySpace::Main, 0, >resident::BINFIRST
				fixedRegion	MemorySpace::Main, TEXT_FIRST, TEXT_END
				fixedRegion	MemorySpace::Main, >.segment("SHELL").start, IO_FIRST
				fixedRegion	MemorySpace::Aux, 0, >sys::IBUF
				fixedRegion	MemorySpace::Aux, TEXT_FIRST, TEXT_END
				fixedRegion	MemorySpace::Aux, >STUB_FIRST_PAGE, >STUB_FIRST_PAGE+system::STUBPAGES
				fixedRegion	MemorySpace::MainLC1, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::MainLC2, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::MainLCShared, LC_SHARED, ADDRESS_END
				fixedRegion	MemorySpace::AuxLC1, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::AuxLC2, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::AuxLCShared, LC_SHARED, ADDRESS_END
				.assert	.pc-REGIONS <= REGION_BYTES, "fixed reservations exceed capacity"
				.ds		REGION_BYTES-(.pc-REGIONS)

BITS:			.db		%00000001, %00000010, %00000100, %00001000, %00010000, %00100000, %01000000, %10000000
REQUEST_BANK:	.db		0
REQUEST_FIRST:	.db		0
REQUEST_PAGES:	.db		0
BOUND_TOP:		.db		0
NEXT_HANDLE:	.dw		0
REQUEST_HANDLE:	.db		0

				.end	namespace

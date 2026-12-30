/* Kernel-owned memory service. Command images and whole expansion banks share the same slots.
   Legacy writers still use independent bounds; never advertise its candidate
   window as unconditionally free. No code in this service switches the MMU. */
				.segment	RESIDENT
				.namespace	memory

REGIONS			.equ	.segment("SHELL").start-PAGE_SIZE	; bootstrap owns the page below the shell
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
				.dw		MAIN_BOUNDS, BANK_STATE, ALLOC_BANK, RESERVE_BANK, FREE_BANK, GET_REGIONS, ALLOC_MEM, ALLOC_LARGEST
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
				bmi		BANK_BUSY
INVALID_BANK:
				lda		#MemoryError::InvalidBank
				bra		BANK_FAILED
BANK_BUSY:
				lda		#MemoryError::Busy
BANK_FAILED:
				sec
				rts

/**
 * Commits a validated available bank to a free record and issues a unique session handle.
 * @out A,X,Y - Lease handle (low/high) and selector; C set on failure.
 */
CLAIM_BANK:
				jsr		NEW_REGION
				bcs		ALLOC_DONE
				lda		REQUEST_BANK
				sta		REGIONS+MemoryRegion.Bank,y
				lda		#0
				sta		REGIONS+MemoryRegion.FirstPage,y
				sta		REGIONS+MemoryRegion.PageCount,y
				lda		#MemorySpace::AuxBank
				sta		REGIONS+MemoryRegion.Space,y
				ldy		REQUEST_BANK
RETURN_HANDLE:
				lda		NEXT_HANDLE
				ldx		NEXT_HANDLE+1
ALLOC_DONE:
				rts

/**
 * Allocate contiguous pages in the current command window. Keep HIMEM
 * below live allocations for legacy callers until command return.
 * @in A - Page count from SERVICE.
 * @in Y - MemorySpace, currently Main only.
 * @out A,X,Y - Handle low/high and first page on success.
 * @out C - Set on failure with MemoryError in A.
 */
ALLOC_MEM:
				cpy		#MemorySpace::Main
				bne		INVALID_BANK
				pha
				jsr		MAIN_BOUNDS
				sta		resident::LOWPAGE
				stx		resident::LIMITPAGE
				pla
				ldx		#0
				jsr		ALLOC_MAIN
				bcs		ALLOC_DONE
				sta		resident::HIMEMPAGE
				tay
				bra		RETURN_HANDLE

/**
 * Grant the largest contiguous range eligible for automatic MAIN placement.
 * @in Y - MemorySpace, currently Main only.
 * @out A,X - Read-only pointer to the live MemoryRegion, including count and handle.
 * @out Y - First page.
 * @out C - Set on failure with MemoryError in A.
 */
ALLOC_LARGEST:
				cpy		#MemorySpace::Main
				bne		INVALID_BANK
				jsr		MAIN_BOUNDS
				sta		resident::LOWPAGE
				stx		resident::LIMITPAGE
				stz		REQUEST_PAGES	; internal largest request, never used for AllocMem(0)
				ldx		#0
				jsr		PLACE_MAIN
				bcs		ALLOC_DONE
				sta		resident::HIMEMPAGE
				tya						; REGIONS is page aligned
				ldx		#>REGIONS
				ldy		REQUEST_FIRST
				rts

/**
 * Allocate a session handle and owner. Caller publishes Space last.
 * @out C - Clear with slot in Y, set with MemoryError in A.
 */
NEW_REGION:
				jsr		CHECK_SLOT
				bcs		:done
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
:done
				rts

/**
 * Check for a free slot and handle without consuming either.
 * @out C - Clear with offset in Y, set with MemoryError in A.
 */
CHECK_SLOT:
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
				rts
:noOwner
				lda		#MemoryError::NoOwner
				bra		:failed
:exhausted
				lda		#MemoryError::HandleExhausted
:failed
				sec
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
/**
 * Place a validated page request, using zero internally for the largest range.
 * @in X - Fixed first page or zero for automatic placement.
 * @out C - Clear with first page in A and record offset in Y, set with MemoryError in A.
 */
PLACE_MAIN:
				lda		resident::LIMITPAGE
				cmp		#>REGIONS+1
				bcs		NO_ROOM
				cpx		#0
				bne		:fixed
:place
				sta		BOUND_TOP
				ldy		REQUEST_PAGES
				bne		:sized
				lda		resident::LOWPAGE
				bra		:first
:sized
				sec
				sbc		REQUEST_PAGES
				bcc		NO_ROOM
				cmp		resident::LOWPAGE
				bcc		NO_ROOM
:first
				sta		REQUEST_FIRST
				bra		:check
:fixed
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
:check
				ldy		#0
:scan
				cpy		REPLACE
				beq		:next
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
				bra		:place
:overlap
				cmp		REQUEST_FIRST
				bcc		:next
				beq		:next
				ldx		REQUEST_PAGES
				bne		:busy
				sta		REQUEST_FIRST	; fixed region raises the floor for the largest range
:next
				nextRegion
				bne		:scan
				lda		REQUEST_PAGES
				bne		:grant
				lda		BOUND_TOP
				sec
				sbc		REQUEST_FIRST
				bcc		:empty
				beq		:empty
				sta		REQUEST_PAGES
:grant
				ldy		REPLACE
				cpy		#NO_SLOT
				bne		:publish
				jsr		NEW_REGION
				bcs		:done
:publish
				clc
				lda		REQUEST_FIRST
				sta		REGIONS+MemoryRegion.FirstPage,y
				lda		REQUEST_PAGES
				sta		REGIONS+MemoryRegion.PageCount,y
				lda		#MemorySpace::Main
				sta		REGIONS+MemoryRegion.Space,y
				lda		REQUEST_FIRST
:done
				rts
:empty
				jmp		NO_ROOM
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

/* Only synchronous fixed placement may replace a live slot. Leave it published
   through preflight and reuse it only after every other claim has been checked. */
NO_SLOT			.equ	$FF				; not a record offset
REPLACE:		.db		NO_SLOT
PROGRAM_OWNER:	.db		0

/**
 * Locate the BASIC service owner and its single persistent MAIN record.
 * @out Y - Record offset or NO_SLOT.
 * @out A - BASIC owner or zero.
 */
FIND_PROGRAM:
				lda		#Service::ProgramChanged
				jsr		resident::FIND_SERVICE
				ldy		#NO_SLOT
				lda		#0
				bcs		:done
				lda		stub::DISPATCHTABLE+ServiceEntry.Owner,x
				tax
				ldy		#0
:scan
				lda		REGIONS+MemoryRegion.Flags,y
				cmp		#MemoryRegionFlag::Program
				bne		:next
				lda		REGIONS+MemoryRegion.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				txa
				cmp		REGIONS+MemoryRegion.Owner,y
				beq		:found
:next
				nextRegion
				bne		:scan
				dey
:found
				txa
:done
				sta		PROGRAM_OWNER
				rts

/**
 * Publish BASIC's checked program extent, including saves made by EDIT.
 * @in A,Y - First and exclusive end pages. Zero first probes, both zero release.
 * @out C - Set if BASIC is absent or capacity unavailable.
 */
SET_PROGRAM:
				sta		resident::LOWPAGE
				sty		resident::LIMITPAGE
				jsr		FIND_PROGRAM
				beq		:missing
				lda		resident::LIMITPAGE
				beq		:drop
				ldx		resident::LOWPAGE
				bne		:place
				cpy		#NO_SLOT
				bne		:ok
				jmp		CHECK_SLOT
:place
				sec
				sbc		resident::LOWPAGE
				bcc		:missing
				sty		REPLACE
				jsr		ALLOC_MAIN
				ldx		#NO_SLOT
				stx		REPLACE
				bcs		:done
				lda		PROGRAM_OWNER
				sta		REGIONS+MemoryRegion.Owner,y
				lda		#MemoryRegionFlag::Program
				sta		REGIONS+MemoryRegion.Flags,y
:ok
				clc
:done
				rts
:missing
				sec
				rts
:drop
				cpy		#NO_SLOT
				beq		:ok
				clc
/**
 * Drop a failed or temporary transfer, or a program rejected by BASIC.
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

BITS:			.db		%00000001, %00000010, %00000100, %00001000, %00010000, %00100000, %01000000, %10000000
REQUEST_BANK:	.db		0
REQUEST_FIRST:	.db		0
REQUEST_PAGES:	.db		0
BOUND_TOP:		.db		0
NEXT_HANDLE:	.dw		0
REQUEST_HANDLE:	.db		0

				.end	namespace

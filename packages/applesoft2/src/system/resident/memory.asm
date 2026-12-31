/* Kernel-owned memory service. Command images and whole expansion banks share the same slots.
   Legacy writers still use independent bounds; never advertise its candidate
   window as unconditionally free. No code in this service switches the MMU. */
				.segment	RESIDENT
				.namespace	memory

REGIONS			.equ	.segment("SHELL").start-PAGE_SIZE as MemoryRegion	; bootstrap owns the page below the shell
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
				.dw		MAIN_BOUNDS, BANK_STATE, ALLOC_BANK, RESERVE_BANK, FREE_BANK, GET_REGIONS, ALLOC_MEM, ALLOC_LARGEST, CHECK_SLOT
				.dw		FREE_MEM, MAIN_RANGE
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
				ldx		REGIONS.Owner,y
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
				lda		REGIONS.Space,y
				beq		:next
				lda		REGIONS.Bank,y
				cmp		REQUEST_BANK
				beq		:leased
:next
				nextRegion
				bne		:scan
				tya						; scan wrapped to zero (Available)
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
				sta		REGIONS.FirstPage,y
				sta		REGIONS.PageCount,y
				lda		REQUEST_BANK
				sta		REGIONS.Bank,y
				lda		#MemorySpace::AuxBank
				sta		REGIONS.Space,y
				ldy		REQUEST_BANK
RETURN_HANDLE:
				lda		NEXT_HANDLE
				ldx		NEXT_HANDLE+1
ALLOC_DONE:
				rts

/**
 * Allocate contiguous pages in the current command window. Keep HIMEM
 * below live allocations for legacy callers.
 * @in A - Page count from SERVICE.
 * @in Y - MemorySpace, currently Main only.
 * @out A,X,Y - Handle low/high and first page on success.
 * @out C - Set on failure with MemoryError in A.
 */
ALLOC_MEM:
				cpy		#MemorySpace::Main
				bne		INVALID_BANK
				tax						; reject zero before it can mean largest
				bne		AUTO_MAIN
				jmp		NO_ROOM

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
				lda		#0				; internal largest request
/**
 * Allocate downward and update HIMEM only after placement succeeds.
 * @in A - Page count or zero for the largest grant.
 * @out A,X,Y,C - As for ALLOC_MEM or ALLOC_LARGEST.
 */
AUTO_MAIN:
				sta		REQUEST_PAGES
				pha
				jsr		MAIN_BOUNDS
				sta		resident::LOWPAGE
				stx		resident::LIMITPAGE
				ldx		#0
				jsr		PLACE_MAIN
				plx						; restore request kind without changing carry
				bcs		ALLOC_DONE
				sta		resident::HIMEMPAGE
				lda		#MemoryRegionFlag::Allocation
				sta		REGIONS.Flags,y
				txa
				beq		:largest
				ldy		REQUEST_FIRST
				bra		RETURN_HANDLE
:largest
				tya						; REGIONS is page aligned
				ldx		#>REGIONS
				ldy		REQUEST_FIRST
				rts

/**
 * Allocate a session handle and owner. Caller publishes Space last.
 * @out C - Clear with slot in Y and zero in A, set with MemoryError in A.
 */
NEW_REGION:
				jsr		CHECK_SLOT
				bcs		:done
				inc		NEXT_HANDLE
				bne		:commit
				inc		NEXT_HANDLE+1
:commit
				lda		NEXT_HANDLE
				sta		REGIONS.Handle,y
				lda		NEXT_HANDLE+1
				sta		REGIONS.Handle+1,y
				lda		stub::CURRENT_OWNER
				sta		REGIONS.Owner,y
				lda		#0
				sta		REGIONS.Flags,y
				sta		REGIONS.Bank,y	; carry still clear from CHECK_SLOT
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
				lda		REGIONS.Space,y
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
				tay						; test the count without relying on incoming flags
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
				lda		REGIONS.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				lda		REGIONS.FirstPage,y
				cmp		BOUND_TOP
				bcs		:next
				adc		REGIONS.PageCount,y
				cpx		#0
				bne		:overlap
				/* Keep automatic allocations below every live dynamic MAIN claim.
				   Restart at a strictly lower ceiling, independent of slot order. */
				cmp		resident::LOWPAGE
				bcc		:next
				beq		:next
				ldx		REGIONS.Owner,y
				beq		:overlap
				ldx		#0
				lda		REGIONS.FirstPage,y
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
				sta		REGIONS.FirstPage,y
				lda		REQUEST_PAGES
				sta		REGIONS.PageCount,y
				lda		#MemorySpace::Main
				sta		REGIONS.Space,y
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
				phy
				plx
				ldy		#MemorySpace::AuxBank
				jsr		FIND_OWNED_HANDLE
				bcs		:done
				lda		#0
				jmp		END_TRANSFER
:done
				rts

/**
 * Release an AllocMem or AllocLargest grant of the current command.
 * @in A,Y - Handle, low/high (SERVICE moved the caller's X into A).
 * @out C - Clear on success or set with MemoryError in A.
 */
FREE_MEM:
				phy
				plx
				ldy		#MemorySpace::Main
				jsr		FIND_OWNED_HANDLE
				bcs		:done
				lda		REGIONS.Flags,y
				and		#MemoryRegionFlag::Allocation
				beq		INVALID_HANDLE
				lda		REGIONS.FirstPage,y
				jsr		END_TRANSFER
				cmp		resident::HIMEMPAGE
				bne		:released

				/* Recover the contiguous window above the old HIMEM. A release
				   above HIMEM leaves the intervening live claim in charge. */
				lda		CMD_HIMEM
				sta		BOUND_TOP
				ldy		#0
:scan
				lda		REGIONS.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				lda		REGIONS.FirstPage,y
				cmp		resident::HIMEMPAGE
				bcc		:next
				cmp		BOUND_TOP
				bcs		:next
				sta		BOUND_TOP
:next
				nextRegion
				bne		:scan
				lda		BOUND_TOP
				sta		resident::HIMEMPAGE
				.if		VM_MEMORY_MAP
					jsr		shell::MARKHIMEM
				.end
:released
				clc
:done
				rts

/**
 * Find the active owner's live slot in the requested memory space.
 * @in A,X - Handle, low/high.
 * @in Y - Required MemorySpace.
 * @out Y - Slot offset on success.
 * @out C - Clear on success or set with MemoryError in A.
 */
FIND_OWNED_HANDLE:
				sty		BOUND_TOP
				sta		REQUEST_HANDLE
				ldy		#0
:scan
				lda		REQUEST_HANDLE
				cmp		REGIONS.Handle,y
				bne		:next
				txa
				cmp		REGIONS.Handle+1,y
				bne		:next
				lda		REGIONS.Space,y
				cmp		BOUND_TOP
				bne		INVALID_HANDLE
				lda		REGIONS.Owner,y
				beq		INVALID_HANDLE
				cmp		stub::CURRENT_OWNER
				bne		:foreign
				clc
				rts
:next
				nextRegion
				bne		:scan
				bra		INVALID_HANDLE
:foreign
				lda		#MemoryError::NotOwner
				sec
				rts
INVALID_HANDLE:
				lda		#MemoryError::InvalidHandle
				sec
				rts

/* Only synchronous fixed placement may replace a live slot. Leave it published
   through preflight and reuse it only after every other claim has been checked. */
NO_SLOT			.equ	$FF				; not a record offset
REPLACE:		.db		NO_SLOT

/**
 * Restore ordinary placement after a synchronous replacement attempt.
 * @out A,X,Y,C,V - Preserved.
 */
CLEAR_REPLACE:
				pha
				lda		#NO_SLOT
				sta		REPLACE
				pla
				rts

/**
 * Release the specified MAIN slot after a transfer or at its owner’s request.
 * @in Y - Slot offset returned by ALLOC_MAIN.
 * @out A,X,C - Transfer result preserved.
 */
END_TRANSFER:
				pha
				lda		#MemorySpace::Unused
				sta		REGIONS.Space,y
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
				lda		REGIONS.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				txa
				cmp		REGIONS.Owner,y
				bne		:next
				lda		resident::HIMEMPAGE
				cmp		REGIONS.FirstPage,y
				beq		:found
:next
				nextRegion
				bne		:scan
:missing
				sec
				rts
:found
				clc
				bra		END_TRANSFER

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
				cmp		REGIONS.Owner,y
				bne		:next
				lda		#MemorySpace::Unused
				sta		REGIONS.Space,y
:next
				nextRegion
				bne		:scan
:done
				rts

/**
 * Clip a byte range to the first MAIN reservation, independent of slot order.
 * @in A,Y - MainRangeRequest pointer, low/high.
 * @out A,X - Exclusive end, or the start address for an empty range.
 * @out C - Clear.
 */
MAIN_RANGE:
				sta		resident::PTR
				sty		resident::PTR+1
				ldy		#MainRangeRequest.Start+1
				lda		(resident::PTR),y
				sta		REQUEST_FIRST
				ldy		#MainRangeRequest.Limit+1
				lda		(resident::PTR),y
				cmp		#>REGIONS
				bcc		:limit
				lda		#>REGIONS			; ordinary MAIN ends at the region table
:limit
				sta		BOUND_TOP
				lda		#0
				bcs		:range				; clipped ceiling is page aligned
				dey
				lda		(resident::PTR),y
:range
				sta		RANGE_END_LO
				cmp		(resident::PTR)		; Start is the first word
				lda		BOUND_TOP
				sbc		REQUEST_FIRST
				bcc		:empty
				ldy		#MainRangeRequest.Replace
				lda		(resident::PTR),y
				tax
				iny
				lda		(resident::PTR),y
				sta		REQUEST_HANDLE
				ldy		#0
:scan
				lda		REGIONS.Space,y
				cmp		#MemorySpace::Main
				bne		:next
				lda		REGIONS.FirstPage,y
				cmp		BOUND_TOP
				bcc		:check
				bne		:next
:check
				cmp		REQUEST_FIRST
				bcc		:overlap
				beq		:overlap
				sta		BOUND_TOP
				stz		RANGE_END_LO
				bra		:next
:overlap
				lda		REQUEST_FIRST
				sec
				sbc		REGIONS.FirstPage,y
				cmp		REGIONS.PageCount,y
				bcs		:next
				cmp		#0
				bne		:empty
				/* Only the retained program beginning here can be excluded. */
				lda		REGIONS.Flags,y
				and		#MemoryRegionFlag::Program|MemoryRegionFlag::Image
				cmp		#MemoryRegionFlag::Program|MemoryRegionFlag::Image
				bne		:empty
				txa
				ora		REQUEST_HANDLE
				beq		:empty
				txa
				cmp		REGIONS.Handle,y
				bne		:empty
				lda		REQUEST_HANDLE
				cmp		REGIONS.Handle+1,y
				bne		:empty
:next
				nextRegion
				bne		:scan
				lda		RANGE_END_LO
				ldx		BOUND_TOP
				bra		:done
:empty
				lda		(resident::PTR)
				ldx		REQUEST_FIRST
:done
				clc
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
RANGE_END_LO:	.db		0

				.end	namespace

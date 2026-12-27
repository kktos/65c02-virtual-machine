/* Kernel-owned memory service. The first exclusive allocations are whole expansion banks.
   MAIN is still controlled by the existing loader and BASIC; never advertise its candidate
   window as unconditionally free. No code in this service switches the MMU. */
				.segment	RESIDENT
				.namespace	memory

LEASE_COUNT		.equ	8
BIT_MASK		.equ	7
HANDLE_BYTE_MAX	.equ	$FF
				.struct	BankLease {
					Owner		.byte
					Bank		.byte
					Handle		.word
				}
LEASE_BYTES		.equ	LEASE_COUNT*.size(BankLease)
				.assert	LEASE_BYTES < $100
				.assert	.size(BankLease) == 4, "lease scan stride"

/**
 * Dispatches a memory operation under the current command owner.
 * @in Y - MemoryOp.
 * @in A,X - Operation-specific arguments; see kernel.intf.asm.
 * @out C - Set on error, A = MemoryError; otherwise operation-specific result.
 */
SERVICE:
				cld
				cpy		#.size(MemoryOp)
				bcs		:invalidOp

				/* Keep the arguments while turning Y into a word-table offset.
				   The original X is now in Y, needed only by FREE_BANK. */
				pha
				phx
				tya
				asl
				tax
				ply
				pla
				jmp		(TABLE,x)

:invalidOp
				lda		#MemoryError::InvalidOp
				sec
				rts

TABLE:
				.dw		MAIN_BOUNDS, BANK_STATE, ALLOC_BANK, RESERVE_BANK, FREE_BANK, FIXED_REGION
				.assert	.pc-TABLE == .size(MemoryOp)*2, "one entry per memory operation"
				.assert	.pc-TABLE <= PAGE_SIZE, "memory dispatch offsets must fit in X"

/**
 * Reports the legacy candidate MAIN window, clamped to strict child bounds.
 * @out A,X - Lower and exclusive upper pages; equal if empty.
 * @out C - Clear.
 */
MAIN_BOUNDS:
				lda		#>resident::BINFIRST
				ldx		resident::HIMEMPAGE
				bit		resident::LOADMODE
				bpl		:check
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
				jsr		FIND_BANK
				ldx		#0
				cmp		#MemoryBankState::Leased
				bne		:done
				ldx		LEASES+BankLease.Owner,y
:done
				clc
				rts

/**
 * Determines whether a physical selector exists and whether it has a lease.
 * @in A - Selector.
 * @out A - MemoryBankState.
 * @out Y - Record offset if leased.
 * @out X - Clobbered.
 */
FIND_BANK:
				sta		REQUEST_BANK
				tax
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
				lda		LEASES+BankLease.Owner,y
				beq		:next
				lda		LEASES+BankLease.Bank,y
				cmp		REQUEST_BANK
				beq		:leased
:next
				iny
				iny
				iny
				iny
				cpy		#LEASE_BYTES
				bcc		:scan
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
				cmp		#MemoryBankState::Available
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
				cmp		#MemoryBankState::Available
				beq		CLAIM_BANK
				cmp		#MemoryBankState::Leased
				beq		:busy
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
				lda		stub::CURRENT_OWNER
				beq		:noOwner
				ldy		#0
:scan
				lda		LEASES+BankLease.Owner,y
				beq		:slot
				iny
				iny
				iny
				iny
				cpy		#LEASE_BYTES
				bcc		:scan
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
				lda		REQUEST_BANK
				sta		LEASES+BankLease.Bank,y
				lda		NEXT_HANDLE
				sta		LEASES+BankLease.Handle,y
				lda		NEXT_HANDLE+1
				sta		LEASES+BankLease.Handle+1,y
				lda		stub::CURRENT_OWNER
				sta		LEASES+BankLease.Owner,y
				lda		NEXT_HANDLE
				ldx		NEXT_HANDLE+1
				ldy		REQUEST_BANK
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
 * Releases a lease only if its handle is live and the current command owns it.
 * @in A,Y - Handle, low/high (SERVICE saved the caller's X in Y).
 * @out C - Set on failure, A = MemoryError.
 */
FREE_BANK:
				phy
				plx
				ldy		#0
:scan
				cmp		LEASES+BankLease.Handle,y
				bne		:next
				pha
				txa
				cmp		LEASES+BankLease.Handle+1,y
				beq		:matched
				pla
				bra		:next
:matched
				pla
				lda		LEASES+BankLease.Owner,y
				beq		:invalid
				cmp		stub::CURRENT_OWNER
				bne		:foreign
				lda		#0
				sta		LEASES+BankLease.Owner,y
				clc
				rts
:next
				iny
				iny
				iny
				iny
				cpy		#LEASE_BYTES
				bcc		:scan
:invalid
				lda		#MemoryError::InvalidHandle
				bra		:failed
:foreign
				lda		#MemoryError::NotOwner
:failed
				sec
				rts

/**
 * Releases all leases belonging to the departing invocation, before the owner id is reused.
 * @out A,X,Y - Clobbered.
 */
RELEASE_OWNER:
				ldx		stub::CURRENT_OWNER
				beq		:done
				ldy		#0
:scan
				txa
				cmp		LEASES+BankLease.Owner,y
				bne		:next
				lda		#0
				sta		LEASES+BankLease.Owner,y
:next
				iny
				iny
				iny
				iny
				cpy		#LEASE_BYTES
				bcc		:scan
:done
				rts

/**
 * Enumerates conservative fixed, system-owned reservations, rather than describing every live byte.
 * @in A - Zero-based region index.
 * @out A,X - MAIN pointer to a MemoryRegion; C set at end.
 */
FIXED_REGION:
				cmp		#FIXED_COUNT
				bcs		:end
				asl
				asl
				clc
				adc		#<FIXED_REGIONS
				ldx		#>FIXED_REGIONS
				bcc		:done
				inx
:done
				clc
				rts
:end
				lda		#MemoryError::InvalidRegion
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
				.assert	.size(MemoryRegion) == 4

/**
 * Emits a fixed reservation in physical pages (exclusive end).
 * @param space - MemorySpace.
 * @param first - First page.
 * @param end - Exclusive end page.
 */
				.macro	fixedRegion space, first, end
					.res	MemoryRegion { Space: space, FirstPage: first, PageCount: end-first }
				.end

FIXED_REGIONS:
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
FIXED_END:
FIXED_COUNT		.equ	(FIXED_END-FIXED_REGIONS)/.size(MemoryRegion)

BITS:			.db		%00000001, %00000010, %00000100, %00001000, %00010000, %00100000, %01000000, %10000000
REQUEST_BANK:	.db		0
BOUND_TOP:		.db		0
NEXT_HANDLE:	.dw		0
LEASES:			.ds		LEASE_BYTES

				.end	namespace

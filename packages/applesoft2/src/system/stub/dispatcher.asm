/*
 * JSR DISPATCHADDR / .db id. The id is looked up in IDS; its index selects a four-byte row of the table.
 * ShellService::Call takes the target and the flags from the three bytes after it, into a row of its own.
 * Bank switches preserve the caller's current zero page and stack.
 * The patched operands are consumed before the target can call DISPATCH again.
 * Each call keeps its bank-restoring return address on its own stack frame.
 */
				.proc	DISPATCH
STACK				.equ	$0100
SAVED_BYTES			.equ	4			; P, A, X, Y
INNER_RET_LO		.equ	SAVED_BYTES+1
PATCHED_ADDRESS		.equ	$FFFF

ENTRY:
					jsr		:setup
:bank1
					php
					io::useLCBank1
					plp
:return
					rts
:bank2
					php
					io::useLCBank2
					plp
					rts

:setup
					php
					sei
					pha
					phx
					phy

					tsx
					txa
					cld
					clc
					adc		#INNER_RET_LO
					tax
					tay					; Y indexes the inner return's low byte
					inx
					inx					; X indexes the outer return's low byte
					inc		STACK,x		; point the saved return at the inline selector
					bne		:fetchlo
					inx
					inc		STACK,x
					dex
:fetchlo
					lda		STACK,x
					sta		:fetch+1
					inx
					lda		STACK,x
					sta		:fetch+2
:fetch
					lda		PATCHED_ADDRESS
					jsr		resident::LOOKUP_SERVICE
					bcs		:invalid

					lda		DISPATCHTABLE+ServiceEntry.Target,x
					sta		:invoke+1
					lda		DISPATCHTABLE+ServiceEntry.Target+1,x
					sta		:invoke+2

					lda		#RETURN_LC2
					bit		DISPATCHTABLE+ServiceEntry.Flags,x
					bmi		:rom_or_lc2
					bvs		:lc1
					bne		:toBank2
					lda		#<(:return-1)
					bra		:setreturn
:rom_or_lc2
					bvs		:lc2
					io::useROM
					bra		:returnbank
:lc1
					io::useLCBank1
					bra		:returnbank
:lc2
					io::useLCBank2
:returnbank
					; The switch access changed N, V and Z. Reload bit 1.
					lda		#RETURN_LC2
					bit		DISPATCHTABLE+ServiceEntry.Flags,x
					beq		:call

:toBank2
					lda		#<(:bank2-1)
:setreturn
					sta		STACK,y
:call
					ply
					plx
					pla
					plp
:invoke
					jmp		PATCHED_ADDRESS

:invalid
					lda		#<(:return-1)
					sta		STACK,y
					ply
					plx
					pla
					plp
					sec
					rts

					.assert	>(:bank1-1) == >(:return-1)
					.assert	>(:bank1-1) == >(:bank2-1)

				.end	proc

				.assert	.pc <= .segment("STUBDATA").start, "dispatcher exceeds stub code page"

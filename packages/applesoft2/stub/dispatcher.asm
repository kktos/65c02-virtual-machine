/*
 * JSR DISPATCHADDR / .db Service::Name. Each selector indexes a three-byte row.
 * The banked services run with the interpreter's aux stack and IRQs masked.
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
					cmp		#resident::SERVICE_COUNT
					bcs		:invalid
					sta		:scale+1
					asl					; A = 2*selector, carry clear for a valid selector
:scale
					adc		#0
					tax

					lda		resident::DISPATCHTABLE+ServiceEntry.Target,x
					sta		:invoke+1
					lda		resident::DISPATCHTABLE+ServiceEntry.Target+1,x
					sta		:invoke+2

					lda		#RETURN_LC2
					bit		resident::DISPATCHTABLE+ServiceEntry.Flags,x
					bmi		:rom_or_lc2
					bvs		:lc1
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
					bit		resident::DISPATCHTABLE+ServiceEntry.Flags,x
					beq		:call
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

				.assert	.pc <= STUBVARS, "dispatcher exceeds stub code page"

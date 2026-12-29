/**
 * Finds the table row of a service, for the stub's dispatcher. ShellService::Call takes no row from the caller: the
 * address and the flags that follow its id are copied into the Call row and skipped on return.
 * @in A - The service id.
 * @in X - Index of the outer return's high byte on the stack, whose address is the id's.
 * @out C - Clear if the service is there; set if no slot has the id.
 * @out X - The row's offset in the table.
 */
				.proc	LOOKUP_SERVICE
CALL_STACK			.equ	$0100
CALL_OPERAND_BYTES	.equ	3			; ShellService::Call: the address and the flags
CALL_PATCHED		.equ	$FFFF

ENTRY:
					cmp		#ShellService::Call
					bne		:find

					pha
					lda.w	CALL_STACK-1,x
					sta		:inline+1
					lda		CALL_STACK,x
					sta		:inline+2
					phx
					ldx		#1
:inline
					lda		CALL_PATCHED,x
					sta		stub::CALL_ENTRY-1,x
					inx
					cpx		#CALL_OPERAND_BYTES+1
					bcc		:inline

					plx
					lda.w	CALL_STACK-1,x
					clc
					adc		#CALL_OPERAND_BYTES
					sta.w	CALL_STACK-1,x
					bcc		:skipped
					inc		CALL_STACK,x
:skipped
					pla
:find
					; Fall through with the service id in A.
				.end

/**
 * Searches backwards through IDS, preserving the dispatcher's stack index in Y.
 * @in A - Service id, or zero to find a free slot.
 * @out C - Set if no slot matches.
 * @out A - Slot index on success.
 * @out X - ServiceEntry byte offset on success.
 */
				.proc	FIND_SERVICE
					ldx		#stub::MAX_SERVICE_COUNT-1
:scan
					cmp		stub::IDS,x
					beq		:found
					dex
					bpl		:scan
					sec					; X is $FF: no such id
					rts
:found
					txa
					pha
					asl
					asl
					tax
					pla
					; The row offset fits in X, so the second ASL cleared carry.
					rts
				.end

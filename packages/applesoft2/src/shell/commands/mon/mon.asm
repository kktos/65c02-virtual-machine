/*
 * MON: the monitor, entered at $FF65 as from BASIC's CALL -151, with a line of its '*' prompt that starts with "!"
 * run by the shell ("!CATALOG"). Q alone, or Ctrl-Y, returns to the shell. A = argument length, X/Y = its address.
 *
 * The monitor never returns, so the command hooks it twice: the input vector (KSW), whose Return it reads before
 * GETLN takes it, and the Ctrl-Y vector (USRADR). Both leave through the stack pointer saved on entry.
 */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/charmap.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"
				.option	charmap coutChar

JMP_SIZE		.equ	3				; a JMP abs: the opcode and the address
LOWER_CASE_BIT	.equ	$20				; set, a letter is lower case
QUIT_LENGTH		.equ	1				; "Q" alone

				.segment	MON { reloc: true }
				.segment	MON
MONCMD:
				tax						; no argument: the shell has skipped the spaces before it
				beq		:start
				usage	MSGUSAGE
				rts
:start
				ldx		#JMP_SIZE-1
:saveusr
				lda		sys::USRADR,x
				sta		OLDUSR,x
				dex
				bpl		:saveusr
				lda		#OPCODE_JMP
				sta		sys::USRADR
				lda		#<LEAVE
				sta		sys::USRADR+1
				lda		#>LEAVE
				sta		sys::USRADR+2

				tsx
				stx		SAVESP
				jsr		HOOK
				jmp		sys::MON

/**
 * Puts KEYHOOK in front of the input vector, unless it is there already: a shell command may have changed the vector
 * (COLS 80), so the one found is the one chained to.
 */
HOOK:
				lda		sys::KSW+1
				cmp		#>KEYHOOK
				bne		:hook
				lda		sys::KSW
				cmp		#<KEYHOOK
				beq		DONE
:hook
				lda		sys::KSW
				sta		CHAIN
				lda		sys::KSW+1
				sta		CHAIN+1
				lda		#<KEYHOOK
				sta		sys::KSW
				lda		#>KEYHOOK
				sta		sys::KSW+1
DONE:
				rts

/** Gives the input vector back to the routine KEYHOOK chains to. */
UNHOOK:
				lda		CHAIN
				sta		sys::KSW
				lda		CHAIN+1
				sta		sys::KSW+1
				rts

/**
 * The input vector while the monitor runs: reads the key through the chained routine. A Return ending a line of the
 * monitor's prompt that starts with "!" runs the line through the shell, and Q alone leaves; neither returns to GETLN.
 * @in X - GETLN's offset in IBUF: the line's length.
 * @out A - The key.
 */
KEYHOOK:
				jsr		:chain
				cmp		#sys::CR
				bne		DONE
				pha
				lda		sys::PROMPT
				cmp		#'*'			; the monitor's GETLN, not a program's
				bne		:key
				lda		sys::IBUF
				cmp		#'!'
				beq		SHELL
				cpx		#QUIT_LENGTH
				bne		:key
				ora		#LOWER_CASE_BIT
				cmp		#'q'
				beq		QUIT
:key
				pla
				rts
:chain
				jmp		(CHAIN)

/* Runs the line after the "!" through the shell, then gives a new prompt of the monitor. */
SHELL:
				lda		#sys::CR
				sta		sys::IBUF,x		; GETLN has not stored the Return yet, nor printed it
				jsr		sys::CROUT
				ldx		SAVESP			; the monitor's stack is dropped, as its own prompt does
				txs
				jsr		UNHOOK			; the shell's commands read keys as usual
				lda		#<(sys::IBUF+1)
				ldx		#>(sys::IBUF+1)
				dispatch	ShellService::Execute
				jsr		HOOK
				jmp		sys::MONZ

/* Q: the Return GETLN has not printed, then back to the shell. */
QUIT:
				jsr		sys::CROUT

/* Back to the shell: the vectors as they were (the input one as a shell command may have left it). */
LEAVE:
				ldx		SAVESP
				txs
				jsr		UNHOOK
				ldx		#JMP_SIZE-1
:restoreusr
				lda		OLDUSR,x
				sta		sys::USRADR,x
				dex
				bpl		:restoreusr
				cld
				lda		#0
				rts

MSGUSAGE:		.cstr	"MON"
SAVESP:			.db		0				; the shell's stack, with its return address
CHAIN:			.dw		0				; the input routine KEYHOOK reads through
OLDUSR:			.res	JMP_SIZE		; USRADR before MON

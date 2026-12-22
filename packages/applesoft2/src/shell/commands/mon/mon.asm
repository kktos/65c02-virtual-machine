/*
 * MON: the ROM monitor at a '*' prompt of its own. MON reads each line, then:
 * - "!" first: the rest goes to the shell ("!CATALOG");
 * - Q alone: back to the shell;
 * - a character the monitor should not see (Ctrl-B, Ctrl-C, "!", W, R, any unknown): a beep, the line dropped;
 * - otherwise: the monitor runs the line, its Return replaced by a Ctrl-Y, whose USR command ($3F8) leads back to
 *   MON: RESUME does the Return's work, then gives MON's prompt again.
 * A = argument length, X/Y = its address.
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
CTRL_E			.equ	$05				; the registers
CTRL_K			.equ	$0B				; IN#
CTRL_P			.equ	$10				; PR#
CTRL_Y			.equ	$19				; USR: JMP $3F8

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
				lda		#<RESUME
				sta		sys::USRADR+1
				lda		#>RESUME
				sta		sys::USRADR+2

				tsx
				stx		SAVESP
				jsr		sys::BELL		; as the monitor's entry does
				bra		PROMPT

/**
 * The monitor's USR command, at the Ctrl-Y that ends the line. It is entered as the Return's handler would be, so BL1
 * does the Return's work (shows "300.301"), without the Return's jump to the ROM's own prompt.
 * @in A - The monitor's MODE, as TOSUB gives it.
 * @in X - As GETNUM left it.
 */
RESUME:
				jsr		sys::BL1

/* The prompt: back here after each line, with the stack of MON's entry. */
PROMPT:
				ldx		SAVESP
				txs
				cld
				lda		#'*'
				sta		sys::PROMPT
				jsr		sys::GETLNZ		; X = the line's length
				lda		sys::IBUF
				cmp		#'!'
				beq		:shell
				ora		#LOWER_CASE_BIT
				cmp		#'q'
				bne		:monitor
				cpx		#QUIT_LENGTH
				beq		LEAVE
:monitor
				jsr		FILTER
				bcs		:reject
				lda		#CTRL_Y|HIGHBIT	; over the Return: the monitor comes back to RESUME once the line is done
				sta		sys::IBUF,y
				iny
				beq		:reject			; a full line: no room left for the Return
				lda		#sys::CR
				sta		sys::IBUF,y
				jmp		sys::MONLINE
:reject
				jsr		sys::BELL
				bra		PROMPT
:shell
				lda		#<(sys::IBUF+1)
				ldx		#>(sys::IBUF+1)
				dispatch	ShellService::Execute
				bra		PROMPT

/* Back to the shell: USRADR as it was. */
LEAVE:
				ldx		#JMP_SIZE-1
:restoreusr
				lda		OLDUSR,x
				sta		sys::USRADR,x
				dex
				bpl		:restoreusr
				lda		#0
				rts

/**
 * Upper-cases the line in IBUF and checks each character is one the monitor may run (ALLOWED).
 * @out C - Clear if the whole line is allowed; set at the first character that is not.
 * @out Y - With C clear, the offset of the line's Return.
 */
FILTER:
				ldy		#$FF
:next
				iny
				lda		sys::IBUF,y
				cmp		#sys::CR
				beq		:ok
				cmp		#'a'
				bcc		:check
				cmp		#'z'+1
				bcs		:check
				eor		#LOWER_CASE_BIT
				sta		sys::IBUF,y
:check
				ldx		#ALLOWED_END-ALLOWED-1
:scan
				cmp		ALLOWED,x
				beq		:next
				dex
				bpl		:scan
				sec
				rts
:ok
				clc
				rts

/* What the monitor may run: its numbers and the commands that return to it. Left out: Ctrl-B and Ctrl-C (the ROM's
   BASIC), "!" (the mini-assembler), W and R (the cassette). */
ALLOWED:		.db		CTRL_E|HIGHBIT, CTRL_K|HIGHBIT, CTRL_P|HIGHBIT, CTRL_Y|HIGHBIT
				.db		"0123456789ABCDEF .:+-<GILMNSV"
ALLOWED_END:

MSGUSAGE:		.cstr	"MON"
SAVESP:			.db		0				; the shell's stack, with its return address
OLDUSR:			.res	JMP_SIZE		; USRADR before MON

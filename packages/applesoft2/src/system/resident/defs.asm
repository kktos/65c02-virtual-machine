/* The resident layer's constants: shared by the shell and the BASIC command, which assembles on its own.
   Included inside `namespace resident`. */

/* Scratch memory: pending input in the stub workspace, file and directory buffers below the stub. */
DIRBUF			.equ	IOBUF-prodos::BLOCK_SIZE	; one directory block, 512 bytes
LIMIT			.equ	$8000			; a program ends below the variable banks

				.assert	.lobyte(LIMIT) == 0, "the program limit must be page-aligned"

BINFIRST		.equ	$0300			; BLOAD: above the zero page, the stack and the input line
SLOT_MAX		.equ	7
DIGIT_0			.equ	'0'
RADIX			.equ	10
NUL				.equ	0
SPACE			.equ	' '
QUOTE			.equ	'"'
COMMA			.equ	','
DOLLAR			.equ	'$'
HEX_DIGITS		.equ	6				; A-F
HEX_A			.equ	10
NIBBLE_BITS		.equ	4
LOWER_A			.equ	'a'
LOWER_Z			.equ	'z'
CTRL_D			.equ	$04				; PRINT CHR$(4);"BLOAD X": the DOS way to give a command from a program
STUBVARS_SIZE	.equ	$100

				.const	PENDMAX = prodos::PATHMAX	; a prefix is a pathname
				.const	PENDLEN = STUBVARS+STUBVARS_SIZE-PENDMAX-1	; the line a command left for the program's next INPUT (BASIC.SYSTEM's PREFIX): its length,
PENDBUF			.equ	PENDLEN+1		; and its characters (the runtime's READLINE takes them)
CMDMAX			.equ	$7F				; the longest command taken (what is left over is dropped)

/* the hook's states, chosen so that a LDA HSTATE tells them by its flags alone, no CMP: Z = IDLE, N = EXEC, else COLLECT */
HS_IDLE			.equ	0				; output goes through (Z)
HS_COLLECT		.equ	1				; after a CTRL-D: the command's characters are taken, not printed
HS_EXEC			.equ	$80				; the command runs: its own output goes through (N)

/* LOADMODE: what limits the memory a disk command may load into, tested with BIT (N = strict, V = bounded) */
LM_NONE			.equ	0				; no limit: the shell's own range
LM_BOUNDED		.equ	$40				; LOADBASE..LOADTOP is valid: a relocatable command goes inside (V)
LM_STRICT		.equ	$80				; a program calls: a fixed-address command must also lie inside (N)

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next
SP0				.equ	$71				; the runtime's (aux zero page, core/defs.asm): the hardware stack as START found it
CASE_MASK		.equ	$DF				; lower case to upper
ASCII_MASK		.equ	$7F
PROMPT_CH		.equ	$DD				; ']'
PTR				.equ	$06				; main zero page scratch pointer
HELPPTR			.equ	$08				; help offsets and argument suffixes
LS				.equ	$0A				; where the arguments start in IBUF

/* The immediate-mode name table of the BASIC command (it is in the shell's image, see EMPTY_NAMES) */
NAME_ENTRY		.equ	4				; class, 2 characters, slot
NAME_END		.equ	$FF
STANDALONE_SLOTS	.equ	24			; maximum distinct names before a program is loaded

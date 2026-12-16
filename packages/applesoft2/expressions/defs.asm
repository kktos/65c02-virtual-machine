				.once
; Workspace for string and numeric expressions.
ARGN			.equ	$5B				; the second argument of LEFT$, RIGHT$, MID$
ARGP			.equ	$5C				; MID$'s length
TOKF			.equ	$90				; the function being read (LEFT$, RIGHT$, MID$)
OFF				.equ	$91				; where a substring starts
RTMP			.equ	$9D00			; a real kept aside (5 bytes)
RV				.equ	$9D05			; the right operand of an integer operation, kept in case it turns into a real (2 bytes)

ESTK_FULL		.equ	248				; the last entry that fits is at 240

; String and system functions.
STR_MAX			.equ	255				; a string's longest, MID$'s default length
CHR_LEN			.equ	1				; CHR$'s string
FIRST_CHAR		.equ	1				; MID$'s first position
USRVEC			.equ	$0A				; the USR jump (JMP addr)

; Check after saving BASE. The stack pointer is the offset of the next push slot,
; so SP+1 counts the remaining bytes before the hardware stack wraps.
EVAL_STACK_RESERVE	.equ	177			; keep this many bytes available for calls and temporaries

; Special operator codes on the expression stack. Comparisons combine Compare with one or more mask bits.
				.enum	ExprOp
					Negate = $01
					Not
					Paren
					Compare = $10
					CompareFirst
					CompareEnd = $18
				.end

; Comparison results double as the bits in a comparison operator.
				.enum	CompareMask
					Less = $01
					Equal
					Greater = $04
				.end

				.enum	Precedence
					None = 0
					Or
					And
					Not
					Compare
					Add
					Multiply
					Power = 8
				.end

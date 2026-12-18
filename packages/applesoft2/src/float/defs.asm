				.once
; Constants for the floating-point format and arithmetic.

REAL_SIZE		.equ	5				; a packed real's size in bytes
SIGN_BIT		.equ	$80				; the sign bit of a byte; HIDDEN: the mantissa's top bit (implied in the packed form)
HIDDEN			.equ	$80
MAG_MASK		.equ	$7F				; a byte without its sign bit
EXP_BIAS		.equ	$80				; an exponent byte is 128 + the binary exponent (value = 0.1xxx * 2^(exp-128))
EXP_8			.equ	EXP_BIAS+8		; the exponents of a value of 8, 16, 32 bits (FLOAT, GIVAYF, QINT, INT)
EXP_16			.equ	EXP_BIAS+16
EXP_32			.equ	EXP_BIAS+32
SHIFT_MAX		.equ	$F9				; SHIFTR: a shift of -7 bits or less is done by bits, a bigger one by bytes first
QLAST			.equ	$40				; FDIV: the quotient's last bits, the marker of the byte's end

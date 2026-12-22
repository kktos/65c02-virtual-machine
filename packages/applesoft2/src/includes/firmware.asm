				.namespace	sys

/* Monitor workspace and character output */
WNDWDTH			.equ	$21
INVFLG			.equ	$32				; the monitor's output mask: $FF normal, $3F inverse, $7F flash
H2				.equ	$2C				; HLIN's right column
VBOT			.equ	$2D				; VLIN's bottom row
INV_NORMAL		.equ	$FF
INV_INVERSE		.equ	$3F
INV_FLASH		.equ	$7F
CR				.equ	$8D
ZP_FIRST		.equ	$20				; the monitor's zero page (window, cursor, CSW, KSW) shared with the caller: copied in and out
ZP_LEN			.equ	$1A				; $20-$39
CH				.equ	$24				; cursor column
PROMPT			.equ	$33				; character GETLN prints before reading a line
CSW				.equ	$36				; character output vector used by COUT
IBUF			.equ	$0200			; keyboard input buffer
USRADR			.equ	$03F8			; the monitor's Ctrl-Y command jumps here

/* Monitor ROM and machine identification */
IDMODEL			.equ	$FBB3			; the ROM's identity: $06 on a //e and a //c
IDMODEL_E		.equ	$06
IDLEVEL			.equ	$FBC0			; $E0 an enhanced //e, $00 a //c
IDLEVEL_EE		.equ	$E0
IDLEVEL_C		.equ	$00
MONITOR			.equ	$F800			; the ROM's monitor, copied under the runtime

/* Monitor entry points */
PLOTM			.equ	MONITOR			; PLOT: A = row, Y = column
HLINEM			.equ	$F819			; HLIN: A = row, Y = left column, H2 = right column
VLINEM			.equ	$F828			; VLIN: A = top row, Y = column, VBOT = bottom row
SETCOLM			.equ	$F864			; COLOR=: A = the color
SCRNM			.equ	$F871			; SCRN: A = row, Y = column; returns the color in A
PREAD			.equ	$FB1E			; paddle X: Y = its value
SETTXT			.equ	$FB39			; text mode, full window
SETGR			.equ	$FB40			; lo-res graphics, cleared
VTABZ			.equ	$FB5B			; the cursor's line, A = 0-23
HOME			.equ	$FC58			; clears the window, the cursor at its top left
RDKEY			.equ	$FD0C			; waits for a key with the cursor
GETLNZ			.equ	$FD67			; GETLN after a CR
GETLN			.equ	$FD6A			; a line in IBUF with the prompt character first; X = length
GETLN1			.equ	$FD6F			; GETLN without a prompt
CROUT			.equ	$FD8E
PRBYTE			.equ	$FDDA
COUT			.equ	$FDED			; character output through CSW
BL1				.equ	$FE00			; the monitor's Return: shows what the line asked; A = MODE, X and YSAV as GETNUM left them
INPORT			.equ	$FE8B			; IN#: A = the slot
OUTPORT			.equ	$FE95			; PR#: A = the slot
BELL			.equ	$FF3A			; a beep through COUT
MONLINE			.equ	$FF70			; the monitor runs the line in IBUF, from its start (after its prompt's GETLNZ)

/* Applesoft ROM entry points */
LOG				.equ	$E941
FOUT			.equ	$ED34			; the FAC as text at $0100, ended by 0
SQR				.equ	$EE8D
EXP				.equ	$EF09
RND				.equ	$EFAE
COS				.equ	$EFEA
SIN				.equ	$EFF1
TAN				.equ	$F03A
ATN				.equ	$F09E
HGR2			.equ	$F3D8
HGR1			.equ	$F3E2			; page 1, mixed, cleared
HPOSN			.equ	$F411
HPLOT0			.equ	$F457
HGLIN			.equ	$F53A
DRAW0			.equ	$F605
XDRAW0			.equ	$F661

/* Applesoft workspace and vectors */
TXTTAB			.equ	$67				; pointer to the start of the standard BASIC program
CURLIN			.equ	$75				; the line running, as programs read it (Level 2)
ONERRF			.equ	$D8				; ONERR GOTO is active (Level 2: programs POKE 216,0 to turn it off)
ONERR_ON		.equ	$80				; the value ONERR leaves in $D8 (the ROM sets the high bit; POKE 216,0 turns it off)
ERRLIN			.equ	$DA				; the line of the last error (2, Level 2: PEEK(218)+256*PEEK(219))
ERRNUM			.equ	$DE				; its code (Level 2: PEEK(222))
AMPVEC			.equ	$03F5			; the & jump
CHRGOT			.equ	$B7				; the ROM's, copied in the zero page: the character at TXTPTR
USRVEC			.equ	$0A				; the USR jump (JMP addr)
CHRGET			.equ	$B1				; the ROM's, in the zero page: FIN reads its text through it (TXTPTR $B8)
TXTPTR			.equ	$B8
RNDSEED			.equ	$C9				; RND's last value (a packed real)
RNDSEED_END		.equ	$CD				; last byte copied with CHRGET
				.const	RND_INITIAL_SEED = [$80, $4F, $C7, $52, $00]	; seed copied with CHRGET
				.const	RND_FALLBACK_SEED = [$80, $4F, $C7, $52, $58]	; seed used when RNDSEED is clear
FOUTBUF			.equ	$0100			; FOUT's null-terminated text in the stack page
PROGSTART		.equ	$0801			; default TXTTAB on the Apple IIe and IIc

/* Floating-point workspace */
FAC				.equ	$9D
FACS			.equ	$A2
ARG				.equ	$A5
ARGS			.equ	$AA
SGNCPR			.equ	$AB
FACEXT			.equ	$AC
SAVEXT			.equ	$92				; FACEXT kept by FADD
SHIFTIN			.equ	$A4				; the byte shifted in from the left by SHIFTB (the sign extension); QINT's overflow byte
TEMP2			.equ	$93				; MOV1F's, MOV2F's temporaries (the ROM's TEMP2, TEMP3)
TEMP3			.equ	$98
FORPNT			.equ	$85				; the variable FOR and MOVVF write
INTLO			.equ	$0D				; INT leaves the mantissa's low byte here
DPNT			.equ	$99				; FIN: the digits after the point; FOUT: the decimal exponent counter
EXPON			.equ	$9A				; FIN: the exponent read; FOUT: the exponent to print
DPFLG			.equ	$9B				; FIN: the point was seen
EXPSGN			.equ	$9C				; FIN: the exponent's sign
SGNFLG			.equ	$A3				; FIN: the number's sign
OUTLEN			.equ	$AD				; FOUT: the text's length so far
POWIDX			.equ	$83				; FOUT: the index in POWTAB
INDEX			.equ	$5E				; the pointer MOVFM, MOVMF, CONUPK read through
INDEX2			.equ	$60				; FCOMP's
RES				.equ	$62				; FMULT's product ($62-$65)

/* Text and graphics limits and hi-res workspace */
LORES_COLS		.equ	40
LORES_ROWS		.equ	48
TEXT_ROWS		.equ	24
TEXT_COLS		.equ	40				; HTAB's wrap, 80 with an 80-column window
HCOLORZ			.equ	$E4				; the ROM's: the colour,
HSCALE			.equ	$E7				; the scale,
HSHAPE			.equ	$E8				; the shape table's address,
HROT			.equ	$F9				; the rotation
SHPTR			.equ	$1A				; the ROM's pointer to the shape being drawn
				.const	HCOLOR_BYTES = [$00, $2A, $55, $7F, $80, $AA, $D5, $FF]	; the ROM's palette at $F6F6
HGR_XHI			.equ	1				; x is below 280 ($118),
HGR_XLO			.equ	$18
HGR_ROWS		.equ	192				; y below 192

/* Applesoft error message table and offsets */
ROMMSGS			.equ	$D260			; the ROM's error messages (7-bit text, the last character with its high bit set)
MSG_CANT		.equ	210				; its offset for CAN'T CONTINUE
ERR_NEXT		.equ	0
ERR_SYNTAX		.equ	16
ERR_RETURN		.equ	22
ERR_DATA		.equ	42
ERR_QUANT		.equ	53
ERR_OVER		.equ	69
ERR_MEM			.equ	77
ERR_UNDEF		.equ	90
ERR_SUBSCRIPT	.equ	107
ERR_REDIM		.equ	120
ERR_DIV			.equ	133
ERR_TYPE		.equ	163
ERR_LONG		.equ	176
ERR_FORMULA		.equ	191
ERR_UNDEFFN		.equ	224

				.end	namespace

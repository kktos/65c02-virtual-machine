				.namespace	sys

/* Monitor workspace */
CH				.equ	$24				; cursor column
PROMPT			.equ	$33				; character GETLN prints before reading a line
CSW				.equ	$36				; character output vector used by COUT
IBUF			.equ	$0200			; keyboard input buffer

/* Monitor entry points */
PLOTM			.equ	$F800			; PLOT: A = row, Y = column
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
GETLN			.equ	$FD6A			; a line in IBUF with the prompt character first; X = length
GETLN1			.equ	$FD6F			; GETLN without a prompt
CROUT			.equ	$FD8E
PRBYTE			.equ	$FDDA
COUT			.equ	$FDED			; character output through CSW
INPORT			.equ	$FE8B			; IN#: A = the slot
OUTPORT			.equ	$FE95			; PR#: A = the slot

/* Applesoft ROM entry points */
CRUNCH			.equ	$D559			; tokenizer: TXTPTR low = first character in IBUF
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

				.end	namespace

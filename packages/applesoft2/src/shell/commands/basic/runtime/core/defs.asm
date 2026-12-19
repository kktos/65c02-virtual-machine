				.once
; Applesoft2's runtime constants: the zero page, workspace and tokens.
;
; THE ZERO PAGE, as of step 8 (keep it up to date: a new byte is taken from "free" and moved here).
;   $00-$05            the ROM's, not ours (the USR jump is $0A-$0C: Level 2, keep); float reaches $01-$04 with an X offset
;   $06                NOCR (PRINT)
;   $0D                INTLO (float: INT)
;   $20-$4F            the monitor's (CH $24 is the cursor's column), DOS's CSW/KSW $36-$39: never touch
;   $50-$5D            ours: FRETOP STREND SA DA OD GN ARGN ARGP RC
;   $5E-$65            float: INDEX INDEX2 RES (RES is also MUL16's product, MULR)
;   $66                float: MULTIPLY's fifth product byte (RES+4)
;   $67-$6E            the ROM's TXTTAB VARTAB ARYTAB STREND: DOS reads and writes them (Level 2). TXTTAB is read by LIST
;   $6F-$70            INTB (the ROM's FRETOP: not read by DOS); $71 SP0 (the hardware stack as START found it), $72 FREE
;   $73-$76            the ROM's HIMEM ($73), CURLIN ($75): Level 2, keep
;   $77-$82            ours since step 8: ARRB FNB ACELL ACC AMUL AMK ADIM (see below)
;   $83                float: POWIDX
;   $84                FREE
;   $85                float: FORPNT (MOVVF only: unused; its high byte $86 is also GP's low one)
;   $86-$91            ours: GP DT NW ND GF ALN TOKF OFF (the collector, ALLOC, MID$...)
; $93-$98 (TEMP2, TEMP3) are reached through X or Y, not by name: they are not free
;   $92-$AD            float: SAVEXT TEMP2 TEMP3 DPNT EXPON DPFLG EXPSGN FAC FACS SGNFLG SHIFTIN ARG ARGS SGNCPR FACEXT OUTLEN
;   $AE                float's (the ROM's FACEXT neighbours: referenced in float.asm)
;   $AF-$B0            MEMP (PEEK, POKE, CALL, WAIT: an address)
;   $B1-$C8            the ROM's CHRGET, copied there (FIN reads its text through it), TXTPTR $B8/$B9
;   $C9-$CD            RNDSEED (RND's last value, 5 bytes, the ROM's place)
;   $CE-$D6            ours: TYPE V0-V2 PTR DST DCLS (transient: dead during a ROM graphics call, which uses $D0-$D5 as scratch); $D7 FREE
;   $D8,$DA/$DB,$DE    Level 2: ONERR flag, ERRLIN, ERRNUM (step 11)
;   $D9,$DC/$DD,$DF    FREE (ONERR's ERRPOS, ERRSTK... the ROM keeps its own there)
;   $E0-$EA            the ROM's graphics state (HGR position, HCOLOR, page, SCALE, shape table pointer, collisions), $F9 its ROT: not ours, programs poke them
;   $EB-$F8,$FA-$FF    ours: STRB HDR BASE TMP L ES CS OP PRI MSK LP TP VEC
; Shared by name, not by use: LIST works with LSTART = ACC, LEND = AMUL (the line range), LPT = SA (its pointer in the
; standard program) and QF = GF (the quote flag); MUL16's product is RES.

DIRECT_LINE_HI	.equ	$FF				; above the highest numbered line
NOCR			.equ	$06				; PRINT: a ';' ended it, no carriage return
LP				.equ	$FA				; the line running (its address in the fast form)
TP				.equ	$FC				; the statement pointer
VEC				.equ	$FE				; the handler a token dispatches to
TYPE			.equ	$CE				; the value just evaluated: 0 integer (V0/V1), 1 string (V0-V2), 3 real (the FAC)
V0				.equ	$CF				; integer low, or string length
V1				.equ	$D0				; integer high, or string address low
V2				.equ	$D1				; string address high
PTR				.equ	$D2				; a variable's address (VARADR)
DST				.equ	$D4				; the variable LET assigns
DCLS			.equ	$D6				; its scalar variable marker
INTB			.equ	$6F				; the integer bank
STRB			.equ	$EB				; the string bank (length, address: 3 bytes a slot)
HDR				.equ	$ED				; the fast program's header
BASE			.equ	$EF				; where this EVAL's entries start in ESTK (a function's argument is an EVAL inside one)
TMP				.equ	$F0

ARRB			.equ	$77				; the arrays' cells: 2 bytes a slot, the address of its block (0 = not dimensioned yet)
FNB				.equ	$79				; the FN slots: 3 bytes a slot (body address, parameter's slot), 0 = not defined yet
ACELL			.equ	$7B				; the array being used: its cell,
ACC				.equ	$7D				; an accumulator, 16 bits (the element count, the offset; LIST's first line),
AMUL			.equ	$7F				; its multiplier (LIST's last line),
AMK				.equ	$81				; the array's marker (its class, so the element's size),
ADIM			.equ	$82				; and its number of subscripts

FRETOP			.equ	$50				; the string heap's lowest block (it grows down from HIMEM)
STREND			.equ	$52				; the end of the variable banks: the heap's floor
SA				.equ	$54				; a source / a block (strings)
DA				.equ	$56				; a destination / an owner
OD				.equ	$58				; a block's bytes
GN				.equ	$5A				; a block's length (the collector)
RC				.equ	$5D				; the collector's roots, 2 bytes each
GP				.equ	$86				; the collector: the end of the block looked at,
DT				.equ	$88				; where the live ones end,
NW				.equ	$8A				; the new start of a block,
ND				.equ	$8C				; and its bytes
GF				.equ	$8E				; the block has an owner
ALN				.equ	$8F				; ALLOC's length

BASIC_ORG		.equ	$9E00			; where the disk-loaded BASIC CLI is linked and begins; its buffers are the two pages below the shell
LISTER_ORG		.equ	$D000			; the lister and the runtime, in the aux language card (banks 2 and 1)
RUNTIME_ORG		.equ	$D000
MAPNAMES_ORG	.equ	$DF00			; the VM memory map's region names, the last page of bank 2 (the system file's)
SHELL_ORG		.equ	$AD00			; resident kernel and shell above the BASIC CLI
SBUF			.equ	resident::DIRBUF	; VAL's text and the collector's roots are dead when a shell command loads
BANKS			.equ	$8000			; where the variable banks sit by default (LOMEM: moves them; the spec puts them after the fast form)
L				.equ	$F2				; an operand (the left one), 16 bits
ES				.equ	$F4				; the expression stack's top (an index in ESTK)
CS				.equ	$F5				; the control stack's top (an index in CSTK)
OP				.equ	$F6				; the operator being read
PRI				.equ	$F7				; its priority
MSK				.equ	$F8				; comparison bits; a sign
SP0				.equ	$71				; the hardware stack as START found it: an error unwinds to it

MAX_DIMS		.equ	16
/* BASIC's buffers, held by the BASIC command: the two pages below the shell, above the image, which grows up to them.
   Their size is fixed, the image's is not. */
CSTK			.equ	SHELL_ORG-PAGE_SIZE	; FOR and GOSUB frames
ESTK			.equ	CSTK-PAGE_SIZE	; the expression stack (ExprEntry records)
PROMPT_Q		.equ	$BF				; '?'

; Fast-form program header (see docs/APPLESOFT2.md).
				.define	fastFormat as JSON from "fast-format.json"
MAGIC0			.equ	$A2				; a fast form's first bytes (tools/applesoft-compiler.ts MAGIC)
MAGIC1			.equ	fastFormat.version

				.struct	FastHeader {
					Magic			.byte	MAGIC0
					Version			.byte	MAGIC1
					FirstLine		.word	0
					DataTable		.word
					NameTable		.word
					RealSlots		.byte
					IntSlots		.byte
					StrSlots		.byte
					RealArraySlots	.byte
					IntArraySlots	.byte
					StrArraySlots	.byte
					FnSlots			.byte
					End				.word	sys::PROGSTART
				}

; Fast-form DATA record tags shared by READ and LIST.
				.enum	DataItemKind
					Empty = 1
					Overflow = 3
					Invalid
					Byte = $EB
					Real = $ED
					String = $F5
				.end

; Tags at the end of each control-stack frame (see statements/cstack.asm).
				.enum	FrameTag
					ForInt = $81
					ForReal
					Gosub = $B0
				.end

; Fast-form operands. The direct ATOM range ends at StringVar.
; Keep the slot markers from RealVar through FnName in declaration class order.
				.enum	FastMarker
					Int8 = $EC
					Hex8
					Int16
					Hex16
					RealLiteral
					StringLiteral
					RealVar
					IntVar
					StringVar
					RealArray
					IntArray
					StringArray
					FnName
					ExtendedVar
				.end

; Value tags stored in TYPE and on the expression stack.
				.enum	ValueType
					Integer = 0
					String
					Real = 3
				.end

; Each entry holds the operator, its priority, and the left operand.
				.struct	ExprEntry {
					Operator		.byte
					Priority		.byte
					Type			.byte
					Value			.res	REAL_SIZE
				}
				.const	ENTRY = .size(ExprEntry)

D_ADDR			.equ	1				; a string descriptor: the length at 0, the address from 1
BLOCK_HEAD		.equ	3				; a heap block: owner (2), length, then the bytes
BLOCK_OVERHEAD	.equ	4				; and the length again after them
B_OWNER			.equ	0
B_LEN			.equ	2
Y_WRAP			.equ	$FF				; Y after a count down past 0

MEMP			.equ	$AF


; Names for what another one holds (defined after it: a forward name would make the code absolute)
LSTART			.equ	ACC				; LIST: the first line, the last
LEND			.equ	AMUL
LIST_END_FILL	.equ	$FF				; both bytes of the last line when the range has no upper bound
LPT				.equ	SA				; LIST: the line being printed, in the standard program
QF				.equ	GF				; LIST: inside quotes

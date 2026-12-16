/*
 * Applesoft2's command line (docs/APPLESOFT2.md, stage 4 step 2): the `]` prompt ASOFT2.SYSTEM jumps to once the
 * runtime is installed. Main RAM, the ROM mapped, ProDOS through the MLI; the runtime is entered through the stub.
 *
 *   LOAD "path"     loads a fast-form file (bas2tok --fast: ProDOS type $06, aux type = its load address)
 *   BLOAD "path"[,A addr]  a binary file (ProDOS type $06) at its own address, or at addr ($hex or decimal)
 *   BRUN "path"[,A addr]   the same, then JSR to it
 *   RUN ["path"]    runs the program: loaded from the path, or the one LOAD (or an earlier RUN) left
 *   LIST [n[-|,][m]] the lines of the loaded program, listed back from the fast form by the aux bank 2 lister
 *   PR# slot        the output goes to the card in that slot (0: the screen)
 *   CATALOG [path]  the names in a directory (the prefix by default; a directory ends with /)
 *   PREFIX [path]   shows, or sets, the prefix
 *   HELP            the list
 *   QUIT            back to ProDOS
 *
 * It sits at CMDLINE ($A000, above what a program can take, below the buffers and the stub): the system file's own place, $2000, is
 * the hi-res page 1 and the first `HGR` would wipe it. The CLI segment of asoft2.asm.
 */

				.define	fastFormat as JSON from "../fast-format.json"
				.include	"macros.asm"

/* Scratch memory: path and pending input in the stub workspace, file and directory buffers below the stub. */
WORD_SIZE		.equ	2
				.const	PATHBUF = DIRECT_LAST+WORD_SIZE	; length followed by up to PATHMAX characters
IOBUF			.equ	STUB-prodos::IOBUF_SIZE	; ProDOS' buffer for the open file: 1K, on a page boundary
DIRBUF			.equ	IOBUF-prodos::BLOCK_SIZE	; one directory block, 512 bytes
LIMIT			.equ	$8000			; a program ends below the variable banks
FIRSTADDR		.equ	$0801			; and starts above the standard program's start
BINFIRST		.equ	$0300			; BLOAD: above the zero page, the stack and the input line
MAGIC0			.equ	$A2				; a fast form's first bytes (tools/applesoft-compiler.ts MAGIC)
MAGIC1			.equ	fastFormat.version
SLOT_MAX		.equ	7
DIGIT_0			.equ	'0'
RADIX			.equ	10
NUL				.equ	0
CR				.equ	$0D
SPACE			.equ	$20
QUOTE			.equ	$22
COMMA			.equ	','
DOLLAR			.equ	'$'
HEX_DIGITS		.equ	6				; A-F
HEX_A			.equ	10
NIBBLE_BITS		.equ	4
HIGHBIT			.equ	$80
LOWER_A			.equ	'a'
LOWER_Z			.equ	'z'
CTRL_D			.equ	$04				; PRINT CHR$(4);"BLOAD X": the DOS way to give a command from a program
STUBVARS_SIZE	.equ	$100
				.const	PENDMAX = prodos::PATHMAX	; a prefix is a pathname
				.const	PENDLEN = STUBVARS+STUBVARS_SIZE-PENDMAX-1	; the line a command left for the program's next INPUT (BASIC.SYSTEM's PREFIX): its length,
PENDBUF			.equ	PENDLEN+1		; and its characters (the runtime's READLINE takes them)
				.assert	PATHBUF+prodos::PATHMAX < PENDLEN, "the pathname runs into pending input"
CMDMAX			.equ	$7F				; the longest command taken (what is left over is dropped)

/* the hook's states, chosen so that a LDA HSTATE tells them by its flags alone, no CMP: Z = IDLE, N = EXEC, else COLLECT */
HS_IDLE			.equ	0				; output goes through (Z)
HS_COLLECT		.equ	1				; after a CTRL-D: the command's characters are taken, not printed
HS_EXEC			.equ	$80				; the command runs: its own output goes through (N)

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next
SP0				.equ	$71				; the runtime's (aux zero page, core/defs.asm): the hardware stack as START found it
CASE_MASK		.equ	$5F				; lower case to upper
ASCII_MASK		.equ	$7F
PROMPT_CH		.equ	$DD				; ']'
PTR				.equ	$06				; free in the main zero page: a string, a directory entry
VEC				.equ	$08				; the command's handler
LS				.equ	$0A				; where the arguments start in IBUF

START:
				cld
				ldx		#STACKTOP
				txs
				bit		io::ROMON
				jsr		sys::HOME		; a clean screen under the banner
				say		MSGBANNER
LOOP:
				lda		#PROMPT_CH
				sta		sys::PROMPT
				jsr		sys::GETLN
				jsr		EXEC
				jmp		LOOP

/* The line in IBUF (ended by CR) as a command: from the prompt, or from a program (HOOK, through CALLMAIN) */
EXEC:
    /* Strip the high bit for both dispatch paths. Keep the case for BASIC string literals. */
				ldx		#0
:norm
				lda		sys::IBUF,x
				and		#ASCII_MASK
				sta		sys::IBUF,x
				inx
				cmp		#CR
				bne		:norm
				ldx		#0
:blank
				lda		sys::IBUF,x
				cmp		#SPACE
				bne		:word
				inx
				bra		:blank
:word
				cmp		#CR
				bne		:lookup
				rts
:lookup
    /* the command: each name of the table against the line, ended by a space, a quote or the end */
				lda		#<COMMANDS
				sta		PTR
				lda		#>COMMANDS
				sta		PTR+1
				stx		LS
:next
				lda		(PTR)
				bne		:entry
				jmp		:unknown
:entry
				ldx		LS
				ldy		#0
:cmp
				lda		(PTR),y
				beq		:named
				sta		MATCH
				lda		sys::IBUF,x
				jsr		UPPER
				cmp		MATCH
				bne		:skip
				inx
				iny
				bra		:cmp
:named
				lda		sys::IBUF,x
				cmp		#CR
				beq		:hit
				cmp		#SPACE
				beq		:hit
				cmp		#QUOTE
				beq		:hit
				dey						; a name ending with # (PR#) takes its argument right after
				lda		(PTR),y
				iny
				cmp		#'#'
				beq		:hit
:skip
				ldy		#-1				; to this entry's end: the name, its 0, then the handler's 2 bytes (Y pre-incremented: LDA's Z is the test)
:end
				iny
				lda		(PTR),y
				bne		:end
				iny						; past the 0
				iny
				iny
				tya
				clc
				adc		PTR
				sta		PTR
				bcc		:next
				inc		PTR+1
				bra		:next
:hit
				stx		LS
				lda		HSTATE			; from a program, only the commands before RESTRICTED: the others would pull the program from under it
				bpl		:allowed		; (N: EXEC)
				lda		PTR+1
				cmp		#>RESTRICTED
				bcc		:allowed
				bne		:refuse
				lda		PTR
				cmp		#<RESTRICTED
				bcc		:allowed

:refuse
				sayandleave	MSGNOTHERE

:allowed
				iny						; past the name's 0
				lda		(PTR),y
				sta		VEC
				iny
				lda		(PTR),y
				sta		VEC+1
:args
				lda		sys::IBUF,x
				cmp		#CR
				beq		:dispatch
				jsr		UPPER
				sta		sys::IBUF,x
				inx
				bra		:args
:dispatch
				jmp		(VEC)			; (it returns to EXEC's caller)
:unknown
				lda		HSTATE
				bmi		:syntax			; a DOS command cannot reenter the BASIC runtime
				jmp		BASIC
:syntax
				say		MSGSYNTAX

DONE:									; (a global label: the branches of the routines below use this RTS, as PRINT does)
				rts

UPPER:
				cmp		#LOWER_A
				bcc		DONE
				cmp		#LOWER_Z+1
				bcs		DONE
				and		#CASE_MASK
				rts

/* A/X = a message, ended by 0, printed through COUT */
PRINT:
				sta		PTR
				stx		PTR+1
				ldy		#0
:char
				lda		(PTR),y
				beq		DONE
				ora		#HIGHBIT
				jsr		sys::COUT
				iny
				bra		:char			; (a message is shorter than 256: no fall-through, so no RTS of its own)

HELP:
				ldx		#0
:next
				ldy		MSGHELP,x
				lda		HELP_NAME_BASE,y
				beq		DONE			; the last offset points at the command table's zero
:name
				ora		#HIGHBIT
				jsr		sys::COUT
				iny
				lda		HELP_NAME_BASE,y
				bne		:name
:suffix
				inx
				lda		MSGHELP,x
				bmi		:eol			; the next name offset ends the ASCII suffix
				ora		#HIGHBIT
				jsr		sys::COUT
				bra		:suffix
:eol
				jsr		sys::CROUT
				bra		:next

/* the argument of a command (after LS) as a pathname in PATHBUF, its length first: A = the length (0: none) */
GETPATH:
				ldx		LS
:space
				lda		sys::IBUF,x
				cmp		#SPACE
				bne		:quote
				inx
				bra		:space

:quote
				cmp		#QUOTE
				bne		:start
				inx
:start
				ldy		#0
:copy
				lda		sys::IBUF,x
				cmp		#CR
				beq		:done
				cmp		#QUOTE
				beq		:done
				cmp		#COMMA			; (a pathname has none: BLOAD's ,A follows)
				beq		:done
				cpy		#prodos::PATHMAX
				bcs		:done
				iny
				sta		PATHBUF,y
				inx
				bra		:copy

:done
				stx		AFTER
				tya						; the trailing spaces off: an empty name first (the loop below ends on DEY's Z)
				beq		:end
:trim
				lda		PATHBUF,y
				cmp		#SPACE
				bne		:end
				dey
				bne		:trim
:end
				sty		PATHBUF
				tya
				rts

/* A = a ProDOS error: its message, or its code */
FAIL:
				cmp		#prodos::ERR_BADPATH
				bne		:nopath
				sayandleave	MSGBADPATH

:nopath
				cmp		#prodos::ERR_NOPATH
				beq		:notfound

				cmp		#prodos::ERR_NODIR
				bne		:nofile
:notfound
				sayandleave	MSGNOPATH

:nofile
				cmp		#prodos::ERR_NOFILE
				bne		:code
				sayandleave	MSGNOFILE

:code
				pha
				say		MSGERROR
				pla
				jsr		sys::PRBYTE
				jmp		sys::CROUT

QUITCMD:
				prodos::QUIT	QUITPARMS
				brk						; (QUIT does not return)

/* LOAD "path": a fast-form program into memory, at its own address (the one RUN and LIST use after it) */
LOAD:
				jsr		GETPATH
				bne		LOADNAMED
				sayandleave	MSGSYNTAX

LOADNAMED:								; PATHBUF is set, C set on failure
				stz		ADDRSET
				stz		BINMODE
				lda		#>FIRSTADDR
				sta		LOWPAGE
				lda		#<LIMIT
				sta		LIMITW
				lda		#>LIMIT
				sta		LIMITW+1
				jsr		LOADFILE
				bcs		:out

				lda		(PTR)
				cmp		#MAGIC0
				bne		:notprog

				ldy		#FastHeader::Version
				lda		(PTR),y
				cmp		#MAGIC1
				bne		:notprog

				lda		DEST			; the program's address, for RUN and LIST
				sta		LOADAT
				lda		DEST+1
				sta		LOADAT+1
				inc		LOADED
				clc
:out
				rts
:notprog
				say		MSGNOTPROG
				sec
				rts

/* BLOAD "path"[,A addr]: a binary file into memory, at its own address or at addr (DEST); C set if it failed */
BLOAD:
				jsr		GETPATH
				bne		:named
				say		MSGSYNTAX
				sec
				rts
:named
				jsr		GETADDR
				bcs		:out
				lda		#1
				sta		BINMODE
				lda		#>BINFIRST
				sta		LOWPAGE
				stz		LIMITW			; up to the command line
				lda		#>CMDLINE
				sta		LIMITW+1
				jmp		LOADFILE
:out
				rts

/* BRUN "path"[,A addr]: BLOAD, then a JSR to where it went; what returns finds the ROM mapped again */
BRUN:
				jsr		BLOAD
				bcs		:out
				jsr		:call
				bit		io::ROMON
:out
				rts
:call
				jmp		(DEST)

/* The ,A addr after a path (X from GETPATH: AFTER): ADDRSET and USERADDR; C set (after the message) if it is not that */
GETADDR:
				stz		ADDRSET
				ldx		AFTER
				lda		sys::IBUF,x
				cmp		#QUOTE
				bne		:tail
				inx
:tail
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#CR
				beq		:ok				; none
				cmp		#COMMA
				bne		:bad
				inx
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#'A'
				bne		:bad
				inx
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#'='
				bne		:value
				inx
				jsr		SPACES
:value
				jsr		ADDRNUM
				bcc		:bad
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#CR
				bne		:bad
				lda		NUM
				sta		USERADDR
				lda		NUM+1
				sta		USERADDR+1
				lda		#1
				sta		ADDRSET
:ok
				clc
				rts
:bad
				say		MSGSYNTAX
				sec
				rts

/* X = in IBUF: $hex or decimal into NUM, C set; C clear if there is none */
ADDRNUM:
				lda		sys::IBUF,x
				cmp		#DOLLAR
				beq		:hex
				jmp		NUMBER
:hex
				inx
				stz		NUM
				stz		NUM+1
				stz		DIGITS			; the digits seen
:digit
				lda		sys::IBUF,x
				sec
				sbc		#DIGIT_0
				cmp		#RADIX
				bcc		:got
				sbc		#'A'-DIGIT_0	; (C is set)
				bcc		:end
				cmp		#HEX_DIGITS
				bcs		:end
				clc
				adc		#HEX_A
:got
				pha
				ldy		#NIBBLE_BITS
:shift
				asl		NUM
				rol		NUM+1
				dey
				bne		:shift
				pla
				ora		NUM
				sta		NUM
				inc		DIGITS
				inx
				bra		:digit
:end
				lda		DIGITS
				beq		:none
				sec
				rts
:none
				clc
				rts

/* The output hook while a program runs (CSW points here): what is printed goes to ORIGCSW, except a CTRL-D and what follows it up
   to the CR: that is a command, run by EXEC in the main world (CALLMAIN). Called from the runtime's world, so: absolute
   variables only (the zero page is the aux one), X and Y kept. */
HOOK:
				sta		HOOKA
				lda		HSTATE
				bne		:busy
				lda		HOOKA
				and		#ASCII_MASK
				cmp		#CTRL_D
				beq		:begin
:pass
				lda		HOOKA
				jsr		:out
				pha
				lda		sys::CSW		; the output routine may point CSW elsewhere: PR#n's first character goes to $Cn00, which sets CSW to $Cn07
				cmp		#<HOOK			; (as DOS does, it is taken as the new output and the hook comes back)
				bne		:moved
				lda		sys::CSW+1
				cmp		#>HOOK
				beq		:same
:moved
				lda		sys::CSW
				sta		ORIGCSW
				lda		sys::CSW+1
				sta		ORIGCSW+1
				lda		#<HOOK
				sta		sys::CSW
				lda		#>HOOK
				sta		sys::CSW+1
:same
				pla
				rts

:out
				jmp		(ORIGCSW)		; (returns to :pass)

:begin
				lda		#HS_COLLECT
				sta		HSTATE
				stz		CMDLEN
				lda		HOOKA
				rts

:busy									; (the flags are still HSTATE's)
				bmi		:pass
				lda		HOOKA
				and		#ASCII_MASK
				cmp		#CR
				beq		:run
				ldx		CMDLEN
				cpx		#CMDMAX
				bcs		:taken
				cmp		#LOWER_A
				bcc		:store
				cmp		#LOWER_Z+1
				bcs		:store
				and		#CASE_MASK
:store
				sta		sys::IBUF,x
				inc		CMDLEN
:taken
				lda		HOOKA
				rts

:run
				phx
				phy
				ldx		CMDLEN
				lda		#CR
				sta		sys::IBUF,x
				lda		#HS_EXEC
				sta		HSTATE
				lda		#<EXEC
				ldx		#>EXEC
				jsr		CALLMAIN
				stz		HSTATE
				lda		CHAIN
				beq		:resume
				ldx		SP0				; a RUN: the program is gone, the runtime's stack too (as an error does): back to RUN's loop
				txs
				rts

:resume
				ply
				plx
				lda		HOOKA
				rts

/* A/X = a routine of this file, called in the main world (the main zero page and stack, the ROM) from the runtime's, and back:
   LCENTER's way out and in again (stub/stub.asm). The monitor's zero page goes both ways ($20-$39: a PR# changes CSW). */
CALLMAIN:
				sta		CALLVEC
				stx		CALLVEC+1
				tsx
				stx		stub::AUXS
				ldx		#ZP_LEN-1
:save
				lda		ZP_FIRST,x
				sta		stub::ZBUF,x
				dex
				bpl		:save
				bit		io::ROMON
				sta		io::CLRALTZP
				ldx		#ZP_LEN-1
:main
				lda		stub::ZBUF,x
				sta		ZP_FIRST,x
				dex
				bpl		:main
				ldx		stub::MAINS
				txs
				jsr		:call
				ldx		#ZP_LEN-1
:back
				lda		ZP_FIRST,x
				sta		stub::ZBUF,x
				dex
				bpl		:back
				sta		io::SETALTZP
				ldx		#ZP_LEN-1
:aux
				lda		stub::ZBUF,x
				sta		ZP_FIRST,x
				dex
				bpl		:aux
				ldx		stub::AUXS
				txs
				bit		io::LCON
				bit		io::LCON
				rts
:call
				jmp		(CALLVEC)

/* the output through HOOK (what it passes on: the output as it is now) */
HOOKON:
				stz		PENDLEN			; (nothing left over from an earlier run)
				lda		sys::CSW
				sta		ORIGCSW
				lda		sys::CSW+1
				sta		ORIGCSW+1
				lda		#<HOOK
				sta		sys::CSW
				lda		#>HOOK
				sta		sys::CSW+1
				rts

/* the output as it was, unless the program changed it */
HOOKOFF:
				lda		sys::CSW
				cmp		#<HOOK
				bne		:out
				lda		sys::CSW+1
				cmp		#>HOOK
				bne		:out
				lda		ORIGCSW
				sta		sys::CSW
				lda		ORIGCSW+1
				sta		sys::CSW+1
:out
				rts

/* RUN ["path"]: the program (loaded now from the path, else the one LOAD left) through the runtime.
   Given by a program (a chain), it only loads and flags: HOOK leaves the runtime, and the loop here starts the next one,
   so the runtimes do not nest. */
RUN:
				jsr		GETPATH
				beq		:loaded
				jsr		LOADNAMED
				bcc		:run
				rts						; (LOAD said why)
:loaded
				lda		LOADED
				bne		:run
				sayandleave	MSGNOPROG
:run
				lda		HSTATE
				bpl		RUNLOADED
				lda		#CH_RUN
				sta		CHAIN
				rts

RUNLOADED:
				jsr		RUNLOOP
				jsr		sys::SETTXT		; a program may leave the hi-res on
				lda		sys::CH
				beq		:out
				jsr		sys::CROUT
:out
				rts

RUNLOOP:
				stz		DIRECT
				lda		#1
				sta		READY
				jsr		ENTERBASIC
				lda		CHAIN
				bne		RUNLOOP
				rts

ENTERBASIC:
				stz		HSTATE
				stz		CHAIN
				jsr		HOOKON
				lda		LOADAT
				ldx		LOADAT+1
				ldy		LOADED
				bne		:enter
				lda		#<EMPTY_PROGRAM
				ldx		#>EMPTY_PROGRAM
:enter
				callstub
				jmp		HOOKOFF

/* The binary file named in PATHBUF, read at its own load address (or USERADDR if ADDRSET) between LOWPAGE and
   LIMITW: C clear, PTR = DEST = its first byte; or the message is printed and C is set */
LOADFILE:
				prodos::GET_FILE_INFO	INFOPARMS
				bcc		:info
				jmp		:fail
:info
				lda		INFOPARMS.fileType
				cmp		#prodos::FT_BIN
				beq		:isbin
				jmp		:notprog
:isbin
				lda		ADDRSET
				bne		:given
				ldx		INFOPARMS.auxType	; its own address: the aux type
				lda		INFOPARMS.auxType+1
				bra		:placed
:given
				ldx		USERADDR
				lda		USERADDR+1
:placed
				stx		DEST
				sta		DEST+1
				stx		READPARMS.buffer
				sta		READPARMS.buffer+1
				cmp		LOWPAGE
				bcc		:badaddr
				cmp		LIMITW+1
				bcs		:badaddr
				sec						; what the file may take: up to LIMIT
				lda		LIMITW
				sbc		DEST
				sta		READPARMS.request
				lda		LIMITW+1
				sbc		DEST+1
				sta		READPARMS.request+1
				prodos::OPEN	OPENPARMS
				bcs		:fail
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		BINMODE
				bne		:readfile
				stz		LOADED			; the read can now overwrite the current program
				stz		READY
:readfile
				prodos::READ	READPARMS
				stz		READERR
				bcc		:read
				sta		READERR
:read
				prodos::CLOSE	CLOSEPARMS
				lda		READERR
				beq		:short
				cmp		#prodos::EOF_ERROR
				bne		:fail
				bra		:loaded			; nothing left to read
:short
    /* ProDOS reports a short read with no error: the end of the file is in what fits when fewer bytes came than asked */
				lda		READPARMS.transferred+1
				cmp		READPARMS.request+1
				bcc		:loaded
				bne		:toobig
				lda		READPARMS.transferred
				cmp		READPARMS.request
				bcc		:loaded
				bra		:toobig			; the whole request came back: the file goes on
:loaded
				lda		DEST
				sta		PTR
				lda		DEST+1
				sta		PTR+1
				clc
				rts
:fail
				jsr		FAIL
				sec
				rts
:badaddr
				lda		#<MSGBADADDR
				ldx		#>MSGBADADDR
				bra		:message
:notprog
				lda		BINMODE
				bne		:notbin
				lda		#<MSGNOTPROG
				ldx		#>MSGNOTPROG
				bra		:message
:notbin
				lda		#<MSGNOTBIN
				ldx		#>MSGNOTBIN
				bra		:message
:toobig
				lda		#<MSGTOOBIG
				ldx		#>MSGTOOBIG
:message
				jsr		PRINT
				sec
				rts

/* LIST [first][-|,][last]: the loaded program's lines (the runtime's LIST, through the stub, with the range in DIRECT) */
LIST:
				lda		LOADED
				bne		:loaded
				sayandleave	MSGNOPROG
:loaded
				ldx		LS
				stz		DIRECT_FIRST	; from the first line, to the last one
				stz		DIRECT_FIRST+1
				lda		#LIST_END_FILL
				sta		DIRECT_LAST
				sta		DIRECT_LAST+1
				jsr		NUMBER			; a number alone is that line
				bcc		:nofirst
				jsr		:first
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#'-'
				beq		:range
				cmp		#','
				beq		:range
				jmp		:go
:nofirst
				lda		sys::IBUF,x
				cmp		#'-'
				beq		:range
				cmp		#','
				beq		:range
				jmp		:go
:first
				lda		NUM
				sta		DIRECT_FIRST
				sta		DIRECT_LAST
				lda		NUM+1
				sta		DIRECT_FIRST+1
				sta		DIRECT_LAST+1
				rts
:range
				inx						; to the end, or to the number that follows
				lda		#LIST_END_FILL
				sta		DIRECT_LAST
				sta		DIRECT_LAST+1
				jsr		NUMBER
				bcc		:go
				lda		NUM
				sta		DIRECT_LAST
				lda		NUM+1
				sta		DIRECT_LAST+1
:go
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#CR
				beq		:list
				sayandleave	MSGSYNTAX	; (something else after the range)
:list
				lda		#MODE_LIST
				sta		DIRECT
				callstub	LOADAT
				stz		DIRECT
				jmp		sys::SETTXT

/* X = in IBUF: skips the spaces */
SPACES:
				lda		sys::IBUF,x
				cmp		#SPACE
				bne		:done
				inx
				bra		SPACES
:done
				rts

/* X = in IBUF: a decimal number (spaces first) into NUM, C set; C clear and X where it was if there is none. A line number
   above LINE_MAX is a syntax error: the lister would print it as it is (a 16 bits one), but no line has it. */
NUMBER:
				jsr		SPACES
				lda		sys::IBUF,x
				cmp		#DIGIT_0
				bcc		:none
				cmp		#DIGIT_0+RADIX
				bcs		:none
				stz		NUM
				stz		NUM+1
:digit
				lda		sys::IBUF,x
				sec
				sbc		#DIGIT_0
				cmp		#RADIX
				bcs		:end
				pha
    /* NUM * 10 + digit: (NUM*4 + NUM)*2 */
				lda		NUM+1
				sta		TEN+1
				lda		NUM
				sta		TEN
				asl		NUM
				rol		NUM+1
				asl		NUM
				rol		NUM+1
				clc
				lda		NUM
				adc		TEN
				sta		NUM
				lda		NUM+1
				adc		TEN+1
				sta		NUM+1
				asl		NUM
				rol		NUM+1
				pla
				clc
				adc		NUM
				sta		NUM
				bcc		:next
				inc		NUM+1
:next
				inx
				bra		:digit
:end
				sec
				rts
:none
				clc
				rts

/* PR# slot: the output to the card in that slot (0 is the screen) */
PRNUM:
				ldx		LS
:space
				lda		sys::IBUF,x
				cmp		#SPACE
				bne		:digits
				inx
				bra		:space
:digits
				lda		sys::IBUF,x
				sec
				sbc		#DIGIT_0
				cmp		#SLOT_MAX+1
				bcs		:bad			; one digit, 0 to 7, and nothing after it
				pha
				inx
				lda		sys::IBUF,x
				cmp		#CR
				beq		:ok
				cmp		#SPACE
				beq		:ok
				pla
:bad
				sayandleave	MSGSYNTAX
:ok
				pla
				jsr		sys::OUTPORT
				lda		HSTATE
				bpl		:end
				jmp		HOOKON			; from a program: the hook stays, what it passes on is the new output
:end
				rts

/* PREFIX [path] */
PREFIX:
				jsr		GETPATH
				beq		:show
				prodos::SET_PREFIX	PATHPARMS
				bcc		:ok
				jmp		FAIL
:ok
				rts
:show
				prodos::GET_PREFIX	PREFIXPARMS
				bcc		:got
				jmp		FAIL
:got
				lda		HSTATE
				bmi		:pend			; from a program: not shown, the next INPUT gets it (as BASIC.SYSTEM does)
				ldy		#0
:char
				cpy		PATHBUF
				beq		:end
				iny
				lda		PATHBUF,y
				ora		#HIGHBIT
				jsr		sys::COUT
				bra		:char
:end
				jmp		sys::CROUT
:pend
				ldy		#0
:keep
				cpy		PATHBUF
				beq		:kept
				iny
				lda		PATHBUF,y
				sta		PENDBUF-1,y
				bra		:keep
:kept
				sty		PENDLEN
				rts

/* CATALOG [path]: the names in a directory file, a block (512 bytes) at a time */
CATALOG:
				jsr		GETPATH
				bne		:open
				prodos::GET_PREFIX	PREFIXPARMS
				bcc		:prefix
				jmp		FAIL
:prefix
				ldy		PATHBUF			; the prefix ends with a /, which a path to open does not
				beq		:open
				lda		PATHBUF,y
				cmp		#'/'
				bne		:open
				dec		PATHBUF
:open
				prodos::OPEN	OPENPARMS
				bcc		:opened
				jmp		FAIL
:opened
				lda		OPENPARMS.refNum
				sta		CLOSEPARMS.refNum
				sta		DIRPARMS.refNum
				lda		#1
				sta		HEADER
:block
				prodos::READ	DIRPARMS
				bcs		:done
				lda		DIRPARMS.transferred
				ora		DIRPARMS.transferred+1
				beq		:done
				lda		#<(DIRBUF+prodos::FIRST_ENTRY)
				sta		PTR
				lda		#>(DIRBUF+prodos::FIRST_ENTRY)
				sta		PTR+1
				ldx		#prodos::ENTRIES
:entry
				lda		HEADER			; the first entry of the first block is the directory's own header
				beq		:used
				stz		HEADER
				bra		:step
:used
				lda		(PTR)
				and		#prodos::TYPE_MASK
				beq		:step			; deleted
				lda		(PTR)
				and		#prodos::NAME_LEN
				sta		NAMELEN
				ldy		#prodos::NAME_OFFSET
:name
				cpy		NAMELEN
				beq		:last
				bcs		:named
:last
				lda		(PTR),y
				ora		#HIGHBIT
				jsr		sys::COUT
				iny
				bra		:name
:named
				lda		(PTR)
				and		#prodos::TYPE_MASK
				cmp		#prodos::STORAGE_DIR
				bne		:eol
				lda		#'/'+HIGHBIT
				jsr		sys::COUT
:eol
				jsr		sys::CROUT
:step
				clc
				lda		PTR
				adc		#prodos::ENTRY_SIZE
				sta		PTR
				bcc		:more
				inc		PTR+1
:more
				dex
				bne		:entry
				bra		:block
:done
				prodos::CLOSE	CLOSEPARMS
				rts

/* the first ones can be given from a program (PRINT CHR$(4);"..."), the ones after RESTRICTED only at the prompt */
COMMANDS:
CMD_BLOAD:		command	"BLOAD", BLOAD
CMD_BRUN:		command	"BRUN", BRUN
CMD_PRNUM:		command	"PR#", PRNUM
CMD_CATALOG:	command	"CATALOG", CATALOG
				command	"CAT", CATALOG
CMD_PREFIX:		command	"PREFIX", PREFIX
CMD_RUN:		command	"RUN", RUN
RESTRICTED:
CMD_LOAD:		command	"LOAD", LOAD
CMD_LIST:		command	"LIST", LIST
CMD_HELP:		command	"HELP", HELP
CMD_QUIT:		command	"QUIT", QUITCMD
COMMANDS_END:
				.db		NUL

/* Help offsets have the high bit set, leaving the following ASCII suffix unambiguous. */
				.const	HELP_NAME_BASE = COMMANDS-HIGHBIT
				.assert	COMMANDS_END-COMMANDS < HIGHBIT, "command names exceed the help offset range"

MSGBANNER:		line	"APPLESOFT2 ${MAGIC1}.${BUILD_SUBVERSION}"
				line	"HELP FOR THE COMMANDS"
				.db		0

MSGHELP:		helpentry	CMD_LOAD, ' "PATH"'
				helpentry	CMD_RUN, ' ["PATH"]'
				helpentry	CMD_LIST, " [FIRST-LAST]"
				helpentry	CMD_BLOAD, ' "PATH"[,A ADDR]'
				helpentry	CMD_BRUN, ' "PATH"[,A ADDR]'
				helpentry	CMD_PRNUM, " SLOT"
				helpentry	CMD_CATALOG, " [PATH]"
				helpentry	CMD_PREFIX, " [PATH]"
				helpentry	CMD_HELP, ""
				helpentry	CMD_QUIT, ""
				helpentry	COMMANDS_END, ""
				.assert	*-MSGHELP <= HIGHBIT*2, "help table exceeds its index range"

MSGSYNTAX:		cline	"?SYNTAX ERROR"
MSGBADPATH:		cline	"?BAD PATHNAME"
MSGNOPATH:		cline	"?PATH NOT FOUND"
MSGNOFILE:		cline	"?FILE NOT FOUND"
MSGERROR:		.cstr	"?ERROR $"
MSGNOPROG:		cline	"?NO PROGRAM"
MSGNOTPROG:		cline	"?NOT AN APPLESOFT2 PROGRAM"
MSGNOTHERE:		cline	"?NOT FROM A PROGRAM"
MSGNOTBIN:		cline	"?NOT A BINARY FILE"
MSGBADADDR:		cline	"?LOADS OUTSIDE ${.hex(FIRSTADDR)}-${.hex(LIMIT-1)}"
MSGTOOBIG:		cline	"?PROGRAM TOO BIG"

QUITPARMS:		.res	prodos::QuitParams { count: prodos::QUIT_COUNT }
INFOPARMS:		.res	prodos::FileInfoParams { count: prodos::INFO_COUNT, path: PATHBUF }
OPENPARMS:		.res	prodos::OpenParams { count: prodos::OPEN_COUNT, path: PATHBUF, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams { count: prodos::READ_COUNT }
DIRPARMS:		.res	prodos::ReadParams { count: prodos::READ_COUNT, buffer: DIRBUF, request: prodos::BLOCK_SIZE }
CLOSEPARMS:		.res	prodos::CloseParams { count: prodos::CLOSE_COUNT }
PATHPARMS:		.res	prodos::PathParams { count: prodos::PATH_COUNT, path: PATHBUF }
PREFIXPARMS:	.res	prodos::PathParams { count: prodos::PATH_COUNT, path: PATHBUF }

CHAIN:			.db		CH_NONE			; a program's RUN, seen by HOOK and RUN
HSTATE:			.db		HS_IDLE			; the hook's
CMDLEN:			.db		0				; the command taken so far (in IBUF)
HOOKA:			.db		0				; the character being printed
ORIGCSW:		.dw		0				; the output the hook passes to
CALLVEC:		.dw		0				; the routine CALLMAIN calls
LOADAT:			.dw		0				; the program's address (LOAD)
DEST:			.dw		0				; where the last file went (LOAD, BLOAD)
USERADDR:		.dw		0				; the ,A addr
ADDRSET:		.db		0
BINMODE:		.db		0				; BLOAD's messages
LOWPAGE:		.db		0				; the first page a file may take
DIGITS:			.db		0				; hex digits read
LIMITW:			.dw		0				; and the end of what it may take
AFTER:			.db		0				; where GETPATH stopped in IBUF
READERR:		.db		0
HEADER:			.db		0
LOADED:			.db		0				; a program is loaded (at LOADAT)
NUM:			.dw		0				; a number read from the line
TEN:			.dw		0
QUOTED:			.db		0
NAMELEN:		.db		0
MATCH:			.db		0
READY:			.db		0				; variable banks initialized for the current program
				.include	"direct.asm"

/* Bank switches run in main RAM with the aux zero page and stack still active. LCBACK preserves LIST's carry. */
LISTBANK:
				bit		io::LC2ON
				bit		io::LC2ON
				jsr		lister::LISTSTMT
				jmp		LCBACK

LISTSYNTAX:
				jsr		LCBACK
				jmp		runtime::E_SYNTAX	; unwinds the stack from the parser

/* CSW can invoke CALLMAIN, which returns with bank 1 selected. Restore bank 2 after output or ROM formatting. */
LISTCOUT:
				jsr		sys::COUT
				bra		LISTBACK
LISTFOUT:
				bit		io::ROMON
				jsr		sys::FOUT
LISTBACK:
				bit		io::LC2ON
				bit		io::LC2ON
				rts
CLIEND:
				.assert	CLIEND <= DIRBUF, "the command line runs into the directory buffer"

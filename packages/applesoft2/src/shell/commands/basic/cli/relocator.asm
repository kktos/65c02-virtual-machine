/*
 * The BASIC command's own relocator: the runtime and the lister are segments of this command, assembled at the addresses
 * they run at in the aux language card (the LISTER and RUNTIME segments), and written to their own file, BASIC.LC, next
 * to BIN/BASIC (basic.linker.asm). ProDOS cannot read into the aux card and the command's own memory is too small for
 * them, so the relocator reads that file a page at a time through a buffer in main RAM and copies each page to the card:
 *   - the lister to bank 2 at LISTER_ORG
 *   - the runtime to bank 1 at RUNTIME_ORG
 *   - the aux zero page gets what the runtime reads and no ProDOS start leaves there: the ROM's CHRGET and its seed
 *     (BASIC.SYSTEM's cold start does it for the ROM's Applesoft), TXTTAB
 * It runs once: the card keeps them from a BASIC to the next one (resident::LCREADY).
 *
 */

				.namespace	relocator

IMAGE_NAME		.equ	"BASIC.LC"
BANK_LC2		.equ	0
BANK_LC1		.equ	1

RELOCATE:
				/* Keep the command entry arguments across runtime installation. */
				sta		ENTRY_ARG_LEN
				stx		ENTRY_ARG_PTR
				sty		ENTRY_ARG_PTR+1
				bit		resident::LOADMODE
				bpl		:bounds
				lda		#<resident::MSGNOTHERE
				ldx		#>resident::MSGNOTHERE
				jmp		resident::ERRMSG
:bounds
				/* Leave room for BASIC's default variable banks below the workspace. */
				lda		resident::HIMEMPAGE
				cmp		#(>resident::LIMIT)+WORKSPACE_PAGES+1
				bcs		:start
				jsr		resident::TOOBIG
				lda		#0
				rts
:start
				lda		CMD_SCRATCH
				sta		READPARMS.buffer
				ldx		CMD_SCRATCH+1
				stx		READPARMS.buffer+1
				php
				sei
				io::useAuxZPLC
				sta		SBUF
				stx		SBUF+1
				io::useMainZPLC
				plp
				jsr		INSTALL
				bcc		:installed
				lda		#0
				rts
:installed
				sec
				lda		resident::HIMEMPAGE
				sbc		#WORKSPACE_PAGES
				sta		resident::HIMEMPAGE
				jsr		BINDWORKSPACE
				.if		VM_MEMORY_MAP
					lda		resident::HIMEMPAGE
					sta		:workspace+ADD_REGION_ADDR+1
					inc		a
					sta		:expr+ADD_REGION_ADDR+1
					inc		a
					sta		:ctrl+ADD_REGION_ADDR+1
:workspace
					addMemRegion	basic::MAP_WORKSPACE, 0, WORKSPACE_SIZE, VM_MAIN_BANK
:expr
					addMemRegion	basic::MAP_EXPR_STACK, 0, PAGE_SIZE, VM_MAIN_BANK
:ctrl
					addMemRegion	basic::MAP_CTRL_STACK, 0, PAGE_SIZE, VM_MAIN_BANK
					jsr		shell::MARKHIMEM
				.end
				jmp		basic::BASICENTRY

/* BASICEND points at the shell's zero-terminated fixups. The runtime patch addresses follow them. */
BINDWORKSPACE:
				php
				sei
				io::useAuxZPLC
				io::useLCBank1
				stz		WORKPTR
				lda		resident::HIMEMPAGE
				sta		WORKPTR+1
				sec
				sbc		runtime::WORKPAGE	; rebase the already-patched runtime if this launch moved
				beq		:done
				sta		L				; temporary page delta in the aux zero page
				lda		#<basic::BASICEND
				sta		TP
				lda		#>basic::BASICEND
				sta		TP+1
:skip
				lda		(TP)
				jsr		:next
				cmp		#0
				bne		:skip
:patch
				lda		(TP)
				sta		TMP
				jsr		:next
				lda		(TP)
				beq		:bound			; patch addresses are all in the language card
				sta		TMP+1
				jsr		:next
				lda		(TMP)
				clc
				adc		L
				sta		(TMP)
				bra		:patch
:bound
				lda		WORKPTR+1
				sta		runtime::WORKPAGE
:done
				io::useROM
				io::useMainZPLC
				plp
				rts
:next
				inc		TP
				bne		:advanced
				inc		TP+1
:advanced
				rts

/* C clear: the runtime and the lister are in the card. C set: they are not, and the reason is shown. */
INSTALL:
				lda		resident::LCREADY
				beq		:install
				clc
				rts
:install
    /* BASIC.LC is next to the command: BIN's path, then the file's name */
				ldy		shell::BINPATH
:path
				lda		shell::BINPATH,y
				sta		resident::PATHBUF,y
				dey
				bpl		:path
				ldy		shell::BINPATH
				ldx		#0
:name
				iny
				lda		IMAGENAME,x
				sta		resident::PATHBUF,y
				inx
				cpx		#.len(IMAGE_NAME)
				bcc		:name
				sty		resident::PATHBUF
				prodos::OPEN	OPENPARMS
				bcs		:failed
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum

				lda		#BANK_LC2
				ldx		#>LISTER_ORG
				ldy		#>(.sizeof(LISTER)+PAGE_SIZE-1)
				jsr		COPYIMAGE
				bcs		:closed
				lda		#BANK_LC1
				ldx		#>RUNTIME_ORG
				ldy		#>(.sizeof(RUNTIME)+PAGE_SIZE-1)
				jsr		COPYIMAGE
:closed
				php						; the status of the copy (C set: failed), kept past the CLOSE
				pha
				prodos::CLOSE	CLOSEPARMS
				pla
				plp
				bcs		:report

				jsr		INITAUXZP
				.if		VM_MEMORY_MAP
					jsr		ADDREGIONS
				.end
				inc		resident::LCREADY
				clc
				rts
:report
				cmp		#CARD_ERROR
				bne		:failed

				lda		#<MSGCARD
				ldx		#>MSGCARD
				jsr		resident::ERRMSG
				sec
				rts
:failed
				jmp		resident::LOADFAIL

/* A = the bank, X = the first page's address, Y = the number of pages: the file's next pages to the card.
   C set on failure: A = the ProDOS error, or CARD_ERROR when the card does not keep what it is given. */
COPYIMAGE:
				sta		BANK
				stx		DESTPAGE
				sty		PAGES
:page
				prodos::READ	READPARMS
				bcs		:done
				lda		READPARMS.transferred+1
				cmp		#>PAGE_SIZE
				bcs		:whole

				lda		#prodos::EOF_ERROR	; the file ends inside the image
				sec
				rts
:whole
				jsr		PUTPAGE
				bcs		:card
				dec		PAGES
				bne		:page
				clc
:done
				rts
:card
				lda		#CARD_ERROR
				rts

CARD_ERROR		.equ	$FF				; (no ProDOS error is)

/* The scratch buffer to the card's next page, with ProDOS' own state back after: the aux zero page and stack, and the card's bank, are
   in the way of the MLI. The card is read back, a page's first byte: C set when it is not what was written. */
PUTPAGE:
				lda		DESTPAGE
				sta		:write+2
				sta		:check+2
				php
				sei
				io::useAuxZPLC
				lda		BANK
				bne		:bank1
				io::useLCBank2
				bra		:copy
:bank1
				io::useLCBank1
:copy
				ldy		#0
:loop
				lda		(SBUF),y
:write
				sta		$FF00,y
				iny
				bne		:loop
:check
				lda		$FF00			; (the operand is the page, set above)
				ldx		#0
				cmp		(SBUF)
				beq		:same
				inx
:same
				io::useLCBank1
				io::useROM
				io::useMainZPLC
				plp
				txa
				bne		:bad
				inc		DESTPAGE
				clc
				rts
:bad
				sec
				rts

/* The aux zero page: what the runtime reads. */
INITAUXZP:
				php
				sei
				io::useAuxZPLC
				ldx		#sys::RNDSEED_END-sys::CHRGET
:zp
				lda		CHRGETIMG,x
				sta		sys::CHRGET,x
				dex
				bpl		:zp
				lda		#<sys::PROGSTART
				sta		sys::TXTTAB
				lda		#>sys::PROGSTART
				sta		sys::TXTTAB+1
				io::useMainZPLC
				plp
				rts

				.if		VM_MEMORY_MAP
/* The region names are in aux bank 2 (the system file's MAPNAMES). */
ADDREGIONS:
					php
					sei
					io::useAuxZPLC
					io::useLCBank2
					addMemRegion	regions::MAP_RUNTIME, RUNTIME_ORG, .sizeof(RUNTIME), VM_AUX_BANK
					addMemRegion	regions::MAP_LISTER, LISTER_ORG, .sizeof(LISTER), VM_AUX_BANK
					io::useLCBank1
					io::useROM
					io::useMainZPLC
					plp
					rts

				.end


OPENPARMS:		.res	prodos::OpenParams { path: resident::PATHBUF, buffer: resident::IOBUF }
READPARMS:		.res	prodos::ReadParams { request: PAGE_SIZE }
CLOSEPARMS:		.res	prodos::CloseParams
BANK:			.db		BANK_LC2
DESTPAGE:		.db		0
PAGES:			.db		0
ENTRY_ARG_LEN:	.db		0
ENTRY_ARG_PTR:	.dw		0

IMAGENAME		.db		... encodeAscii(IMAGE_NAME)
MSGCARD:		cline	"THE AUX LANGUAGE CARD IS NOT THERE"

/* the ROM's CHRGET in the zero page ($B1-$C8, TXTPTR inside it) and the random seed after it */
CHRGETIMG:
				.db		$E6, $B8, $D0, $02, $E6, $B9, $AD, $00, $08, $C9, $3A, $B0, $0A, $C9, $20, $F0
				.db		$EF, $38, $E9, $30, $38, $E9, $D0, $60
				.db		...sys::RND_INITIAL_SEED
				.assert	.pc-CHRGETIMG == sys::RNDSEED_END-sys::CHRGET+1, "the CHRGET image's length"

				.end	namespace

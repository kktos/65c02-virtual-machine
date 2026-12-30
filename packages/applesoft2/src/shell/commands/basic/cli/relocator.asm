/*
 * The BASIC command's own relocator: the runtime and the lister are segments of this command, assembled at the addresses
 * they run at in the aux language card (the LISTER and RUNTIME segments), and written to their own file, BASIC.LC, next
 * to BIN/BASIC (basic.linker.asm). ProDOS cannot read into the aux card and the command's own memory is too small for
 * them, so the relocator reads that file a page at a time through a buffer in main RAM and copies each page to the card:
 *   - the lister to bank 2 at LISTER_ORG
 *   - the runtime to bank 1 at RUNTIME_ORG
 *   - the runtime API dispatcher to bank 2 after the alias cache
 *   - the aux zero page gets what the runtime reads and no ProDOS start leaves there: the ROM's CHRGET and its seed
 *     (BASIC.SYSTEM's cold start does it for the ROM's Applesoft), TXTTAB
 * The card keeps the installed images across BASIC invocations. The kernel records their ABI version.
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
				lda		#BasicError::Restricted
				ldx		#errors::BASIC_SOURCE
				bra		:report
:bounds
				ldx		#WORKSPACE_PAGES
				ldy		#MemorySpace::Main
				memoryService	MemoryOp::AllocMem
				bcs		:tooBig
				sty		basic::WORKSPACE_PAGE
				cpy		#(>resident::LIMIT)+1	; leave room for the default variable banks
				bcs		:start
:tooBig
				lda		#LoadError::TooLarge
				ldx		#LoadErrorSource::Kernel
:report
				jsr		errors::REPORT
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
				bcs		:report
				jsr		BINDWORKSPACE
				.if		VM_MEMORY_MAP
					lda		basic::WORKSPACE_PAGE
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

/* BASICEND points at the shell's zero-terminated fixups. CLI offsets and runtime addresses follow, each terminated by a zero word. */
BINDWORKSPACE:
				php
				sei
				io::useAuxZPLC
				io::useLCBank1
				stz		WORKPTR
				lda		basic::WORKSPACE_PAGE
				sta		WORKPTR+1
				ldy		#RuntimeWorkspace.SESSION+.size(BasicSession)-1
				lda		#0
:clear
				sta		(WORKPTR),y
				dey
				cpy		#RuntimeWorkspace.SESSION-1
				bne		:clear
				lda		#<BASICEND
				sta		TP
				lda		#>BASICEND
				sta		TP+1
:skip
				lda		(TP)
				jsr		:next
				cmp		#0
				bne		:skip
:cli
				lda		(TP)
				sta		TMP
				jsr		:next
				lda		(TP)
				sta		TMP+1
				jsr		:next
				ora		TMP
				beq		:runtime
				lda		TMP+1
				clc
				adc		#>RELOCATE		; file offsets relative to the page-aligned command
				sta		TMP+1
				lda		WORKPTR+1
				sta		(TMP)
				bra		:cli
:runtime
				lda		WORKPTR+1
				sec
				sbc		runtime::WORKPAGE	; only the cached runtime needs a delta
				beq		:done
				sta		L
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

/* C clear: the runtime and lister are installed. C set: A/X hold the error code and source. */
INSTALL:
				ldx		#KernelComponent::BasicRuntime
				dispatch	KernelService::GetComponent
				bcs		:unsupported
				cmp		#BASIC_RUNTIME_VERSION
				bne		:install
				clc
				rts
:install
				lda		#COMPONENT_ABSENT	; a failed replacement can leave a partial image
				dispatch	KernelService::SetComponent
				bcs		:unsupported
				/* BASIC.LC is next to the command: BIN's path, then the file's name. */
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
				bcs		INSTALL_PRODOS_ERROR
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
				bcs		:closed
				lda		#BANK_LC2
				ldx		#>RUNTIME_API_ORG
				ldy		#>(.sizeof(RUNTIMEAPI)+PAGE_SIZE-1)
				jsr		COPYIMAGE
:closed
				php						; the copy result must survive CLOSE
				pha
				phx
				prodos::CLOSE	CLOSEPARMS
				plx
				pla
				plp
				bcs		:done

				jsr		INITAUXZP
				.if		VM_MEMORY_MAP
					jsr		ADDREGIONS
				.end
				lda		#BASIC_RUNTIME_VERSION
				ldx		#KernelComponent::BasicRuntime
				dispatch	KernelService::SetComponent
				bcs		:unsupported
:done
				rts
:unsupported
				lda		#BasicError::KernelTooOld
				ldx		#errors::BASIC_SOURCE
				sec
				rts

INSTALL_PRODOS_ERROR:
				ldx		#LoadErrorSource::ProDOS
				sec
				rts

/* A = the bank, X = the first page's address, Y = the number of pages: the file's next pages to the card.
   C set on failure: A/X hold the error code and source. */
COPYIMAGE:
				sta		BANK
				stx		DESTPAGE
				sty		PAGES
:page
				prodos::READ	READPARMS
				bcs		INSTALL_PRODOS_ERROR
				lda		READPARMS.transferred+1
				cmp		#>PAGE_SIZE
				bcs		:whole

				lda		#prodos::EOF_ERROR	; the file ends inside the image
				bra		INSTALL_PRODOS_ERROR
:whole
				lda		BANK
				bne		:copy
				lda		DESTPAGE
				cmp		#>LISTER_ORG
				bne		:copy
				lda		(CMD_SCRATCH)
				cmp		#BASIC_RUNTIME_VERSION
				bne		:version
:copy
				jsr		PUTPAGE
				bcs		:card
				dec		PAGES
				bne		:page
				clc
				rts
:card
				lda		#BasicError::NoAuxCard
				ldx		#errors::BASIC_SOURCE
				rts
:version
				lda		#BasicError::RuntimeImageVersion
				ldx		#errors::BASIC_SOURCE
				sec
				rts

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

/* the ROM's CHRGET in the zero page ($B1-$C8, TXTPTR inside it) and the random seed after it */
CHRGETIMG:
				.db		$E6, $B8, $D0, $02, $E6, $B9, $AD, $00, $08, $C9, $3A, $B0, $0A, $C9, $20, $F0
				.db		$EF, $38, $E9, $30, $38, $E9, $D0, $60
				.db		...sys::RND_INITIAL_SEED
				.assert	.pc-CHRGETIMG == sys::RNDSEED_END-sys::CHRGET+1, "the CHRGET image's length"

				.end	namespace

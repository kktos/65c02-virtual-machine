/*
 * ASOFT2.SYSTEM, step 1 of stage 4 (docs/APPLESOFT2.md): a ProDOS system program (file type $FF, loaded at $2000)
 * that installs Applesoft2's runtime and its stub, then opens the ProDOS shell.
 *
 *   - the machine: an enhanced //e or a //c, with the aux 64K
 *   - the stub (the STUB segment) goes to STUB, just under ProDOS' global page: the pages are checked free in the
 *     BITMAP, then marked taken
 *   - the runtime (the RUNTIME segment) goes to the AUX language card, bank 1 at $D000, with the monitor's ROM copied
 *     under it ($F800-$FFFF): ProDOS keeps its kernel, interrupt handlers and drivers in the whole main card
 *   - the lister (the LISTER segment) goes to AUX language card bank 2 at $D000
 *   - the aux zero page gets what the runtime reads and no ProDOS start leaves there: the ROM's CHRGET and its seed
 *     (BASIC.SYSTEM's cold start does it for the ROM's Applesoft), TXTTAB
 *
 * Then it moves the resident kernel and shell (the RESIDENT and SHELL segments) to SHELL_ORG and jumps to it.
 *
 * The relocator is the RELOCATOR segment. With `pnpm build`, asoft2.asm assembles every part in its segment, asoft2.linker.asm
 * writes the file (this one first, then the images, each on a page boundary) and their addresses in t_* below.
 */

				.namespace	system

				.function	segmentPages(name) = (.segment(name).size+255)>>8
/* srcPage is the LDA operand for the source address's high byte. */
				.macro	copypages srcPage, dst, pageCount
					lda		srcPage
					ldy		#>dst
					ldx		#pageCount
					jsr		COPY
				.end

				.macro	printmsg msg
					lda		#<msg
					ldx		#>msg
					jsr		PRINT
				.end

				.macro	printAndQuit msg
					lda		#<msg
					ldx		#>msg
					jmp		FAIL
				.end

PROBE			.equ	$FC				; a zero page byte for the aux test
PTR				.equ	$FE				; the message being printed

PROBE_MAIN		.equ	$A5
PROBE_AUX		.equ	$5A

STUBBYTE		.equ	prodos::BITMAP+(STUBBASE>>11)	; the BITMAP byte of the stub's first page
STUBBIT			.equ	(STUBBASE>>8)&7		; and the first page's bit in it (from the high end)
STUBMASK		.equ	((($FF00>>STUBPAGES)&$FF)>>STUBBIT)	; the bits of the stub's pages
				.assert	STUBBIT+STUBPAGES <= 8, "the stub's pages cross a BITMAP byte"
STUBCODELEN		.equ	$200			; the stub's table and code: two pages (the next one holds its variables)
				.assert	stub::STUBEND-STUB <= $100, "the stub's code is one page"
MONITORPAGES	.equ	($10000-sys::MONITOR)>>8

RUNTIMEPAGES	.equ	segmentPages("RUNTIME")
RESIDENTPAGES	.equ	(shell::SHELLEND-SHELL_ORG+255)>>8	; the kernel and the shell, side by side
LISTERPAGES		.equ	segmentPages("LISTER")

/* VM memory map banks are 64K banks. Both aux language card banks are in aux RAM. */
VM_AUX_BANK		.equ	1

SYSTEM:
				cld
				io::useROM
				printmsg	MSGHELLO
    /* the machine */
				lda		sys::IDMODEL
				cmp		#sys::IDMODEL_E
				bne		:wrong
				lda		sys::IDLEVEL
				cmp		#sys::IDLEVEL_EE
				beq		:aux
				cmp		#sys::IDLEVEL_C
				bne		:wrong
:aux
				lda		PROBE
				tax
				lda		#PROBE_MAIN
				sta		PROBE
				io::useAuxZPLC
				lda		#PROBE_AUX
				sta		PROBE
				io::useMainZPLC
				lda		PROBE
				stx		PROBE
				cmp		#PROBE_MAIN		; still the main one: the write went to the aux page, which exists
				beq		:stub
:wrong
				printAndQuit	MSGMACHINE
    /* the stub's pages */
:stub
				lda		STUBBYTE
				and		#STUBMASK
				beq		:free
				printAndQuit	MSGBUSY
:free
				lda		STUBBYTE
				ora		#STUBMASK
				sta		STUBBYTE
				copypages	t_stub+1, STUBBASE, STUBCODELEN>>8

    /* the monitor, lister and runtime, in the aux card */
				php						; save status on the main stack before switching stacks
				sei
				io::useAuxZPLC
				io::useROMWithLCWrites

				copypages	{#>sys::MONITOR}, sys::MONITOR, MONITORPAGES

				io::useLCBank2

				copypages	t_lister+1, LISTER, LISTERPAGES

				io::useLCBank1

				copypages	t_runtime+1, LC_ORG, RUNTIMEPAGES

    /* the aux zero page */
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

    /* the card as it was written? (a card absent or write protected reads back what is not ours) */
				ldx		#1
				lda		t_runtime+1
				sta		:first+2
				clc
				adc		#RUNTIMEPAGES-1
				sta		:last+2
				lda		LC_ORG
:first
				cmp		$FF00			; (the operand is the image's first byte, set above)
				bne		:checked
				lda		LC_ORG+RUNTIMEPAGES*256-1
:last
				cmp		$FFFF			; and its last
				bne		:checked
				dex
:checked
				io::useROM
				io::useMainZPLC
				plp						; restore status from the main stack
				txa
				beq		:done
				printAndQuit	MSGCARD
:done
				printmsg	MSGDONE

    /* the resident shell, moved out of the way: $2000 is the hi-res page 1 */
				copypages	t_resident+1, .segment("RESIDENT").start, RESIDENTPAGES
				.if		VM_MEMORY_MAP
					addMemRegion	MAP_SHELL, SHELL_ORG, RESIDENTPAGES<<8, VM_MAIN_BANK
					addMemRegion	MAP_STUB, STUBBASE, STUBCODELEN, VM_MAIN_BANK
					addMemRegion	MAP_STUBDATA, STUBVARS, (STUBPAGES<<8)-STUBCODELEN, VM_MAIN_BANK
					addMemRegion	MAP_EXPR_STACK, ESTK, PAGE_SIZE, VM_MAIN_BANK
					addMemRegion	MAP_CTRL_STACK, CSTK, PAGE_SIZE, VM_MAIN_BANK
					addMemRegion	MAP_DIRBUF, resident::DIRBUF, prodos::BLOCK_SIZE, VM_MAIN_BANK
					addMemRegion	MAP_IOBUF, resident::IOBUF, prodos::IOBUF_SIZE, VM_MAIN_BANK
					addMemRegion	MAP_RUNTIME, LC_ORG, RUNTIMEPAGES<<8, VM_AUX_BANK
					addMemRegion	MAP_LISTER, LISTER, LISTERPAGES<<8, VM_AUX_BANK
					addMemRegion	MAP_MONITOR, sys::MONITOR, MONITORPAGES<<8, VM_AUX_BANK
				.end
				cld
				ldx		#STACKTOP
				txs
				jsr		sys::HOME
				printmsg	MSGBANNER
				jmp		shell::SHELL

/* Copy X pages from page A (main RAM or ROM) to page Y (the aux card for card addresses when ALTZP is on). */
COPY:
				sta		:read+2
				sty		:write+2
				ldy		#0
:read
				lda		$FF00,y
:write
				sta		$FF00,y
				iny
				bne		:read
				inc		:read+2
				inc		:write+2
				dex
				bne		:read
				rts

/* A/X = a message: shown, then back to ProDOS */
FAIL:
				jsr		PRINT
EXIT:
				prodos::QUIT	QUITPARMS
				brk						; (QUIT does not return)

/* A/X = a COUT message, ended by 0 */
PRINT:
				sta		PTR
				stx		PTR+1
				ldy		#0
:char
				lda		(PTR),y
				beq		:end
				jsr		sys::COUT
				iny
				bne		:char
:end
				rts

QUITPARMS:		.res	prodos::QuitParams

MSGBANNER:		line	"APPLESOFT2 ${MAGIC1}.${BUILD_SUBVERSION}"
				cline	"HELP FOR THE COMMANDS"
MSGHELLO:		cline	"ASOFT2.SYSTEM"
MSGDONE:		cline	"RUNTIME INSTALLED"
MSGMACHINE:		cline	"NEEDS AN ENHANCED //E OR //C, 128K"
MSGBUSY:		cline	"NO ROOM UNDER PRODOS"
MSGCARD:		cline	"THE AUX LANGUAGE CARD IS NOT THERE"

				.if		VM_MEMORY_MAP
MAP_SHELL:			.cstr	"Asoft2 Shell"
MAP_STUB:			.cstr	"Asoft2 Stub"
MAP_STUBDATA:		.cstr	"Asoft2 Stub Data"
MAP_EXPR_STACK:		.cstr	"Asoft2 Expression Stack"
MAP_CTRL_STACK:		.cstr	"Asoft2 Control Stack"
MAP_DIRBUF:			.cstr	"Asoft2 Directory and String Scratch Buf"
MAP_IOBUF:			.cstr	"Asoft2 ProDOS I/O Buf"
MAP_RUNTIME:		.cstr	"Asoft2 Runtime (LC Bank 1)"
MAP_LISTER:			.cstr	"Asoft2 Lister (LC Bank 2)"
MAP_MONITOR:		.cstr	"Asoft2 Aux Monitor"
				.end

/* the ROM's CHRGET in the zero page ($B1-$C8, TXTPTR inside it) and the random seed after it */
CHRGETIMG:
				.db		$E6, $B8, $D0, $02, $E6, $B9, $AD, $00, $08, $C9, $3A, $B0, $0A, $C9, $20, $F0
				.db		$EF, $38, $E9, $30, $38, $E9, $D0, $60
				.db		...sys::RND_INITIAL_SEED
				.assert	.pc-CHRGETIMG == sys::RNDSEED_END-sys::CHRGET+1, "the CHRGET image's length"

/*
 * Where the images are in the file, once it is loaded: the linker script writes each one's address here (the images are
 * aligned on a page, only the high byte is read). The relocator's own size and the images' lengths are the assembler's.
 */
t_stub:			.dw		0
t_runtime:		.dw		0
t_resident:			.dw		0
t_lister:		.dw		0

				.end	namespace

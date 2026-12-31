/*
 * ASOFT2.SYSTEM, step 1 of stage 4 (docs/APPLESOFT2.md): a ProDOS system program (file type $FF, loaded at $2000)
 * that installs Applesoft2's stub and its aux language card, then opens the ProDOS shell.
 *
 *   - the machine: an enhanced //e or a //c, with the aux 64K
 *   - the stub (the STUB segment) goes to STUB, just under ProDOS' global page: the pages are checked free in the
 *     BITMAP, then marked taken. The same pages are copied to aux RAM, where the stub owns them too
 *   - /RAM is disconnected: its volume is the aux 64K, where BASIC and EDIT keep their code and data
 *   - the aux language card gets the monitor's ROM copied in it ($F800-$FFFF; ProDOS keeps its kernel, interrupt
 *     handlers and drivers in the whole main card) and, for the VM's memory map, the names of the regions (the MAPNAMES
 *     segment, bank 2). The runtime and the lister are the BASIC command's: its own relocator installs them.
 *
 * Then it moves the resident kernel and shell (the SHELL and RESIDENT segments) to the SHELL segment's start and jumps to it.
 *
 * The relocator is the RELOCATOR segment. With `pnpm build`, asoft2.asm assembles every part in its segment, asoft2.linker.asm
 * writes the file (this one first, then the images, each on a page boundary) and their addresses in t_* below.
 */

				.segment	RELOCATOR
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

STACK			.equ	$0100
PTR				.equ	$FE				; the message being printed

; helpers, entry code, then data (ASOFT2.SYSTEM marks the pages in the BITMAP)
STUBPAGES		.equ	3

STUBBYTE		.equ	prodos::BITMAP+(.segment("STUBHELPERS").start>>11)	; the BITMAP byte of the stub's first page
STUBBIT			.equ	(.segment("STUBHELPERS").start>>8)&7	; and the first page's bit in it (from the high end)
STUBMASK		.equ	((($FF00>>STUBPAGES)&$FF)>>STUBBIT)	; the bits of the stub's pages

				.assert	.segment("STUBHELPERS").start == STUB_FIRST_PAGE, "STUB_FIRST_PAGE is the stub's first page"
				.assert	STUBBIT+STUBPAGES <= 8, "the stub's pages cross a BITMAP byte"

				.assert	stub::STUBEND-.segment("STUB").start <= $100, "the stub's code is one page"

MONITOR_LAST	.equ	$FFFF			; the last byte of the ROM, in the monitor image

MONITORPAGES	.equ	(MONITOR_LAST + 1 - sys::MONITOR) >>8
; the shell and the kernel above it, side by side
RESIDENTPAGES	.equ	(resident::RESIDENTEND - .segment("SHELL").start + 255)>>8
; the shell alone, below its arguments page
SHELLPAGES		.equ	(shell::SHELLARGS - .segment("SHELL").start)>>8
; the kernel alone, above the arguments page
KERNELPAGES		.equ	RESIDENTPAGES - SHELLPAGES - 1


SYSTEM:
				cld
				io::useROM
				printmsg	MSGHELLO

				jsr		CHECKMACHINE

:stub
				lda		STUBBYTE
				and		#STUBMASK
				beq		:free
				printAndQuit	MSGBUSY
:free
				lda		STUBBYTE
				ora		#STUBMASK
				sta		STUBBYTE
				jsr		DISCONNECTRAM
				copypages	t_stub+1, .segment("STUBHELPERS").start, STUBPAGES

    /* the stub's pages in aux RAM too: the crossing between main and aux runs from both copies (stub.asm, AUXENTER) */
				php
				sei
				sta		io::RAMWRTON	; read main, write aux
				ldy		#0
:aux
				.repeat	STUBPAGES AS page FROM 0
					lda		.segment("STUBHELPERS").start+page*PAGE_SIZE,y
					sta		.segment("STUBHELPERS").start+page*PAGE_SIZE,y
				.end
				iny
				bne		:aux
				sta		io::RAMWRTOFF
				plp

    /* the monitor, in the aux card */
				php						; save status on the main stack before switching stacks
				sei
				io::useAuxZPLC
				io::useROMWithLCWrites

				lda		sys::MONITOR	; the ROM's first and last bytes: the card must read them back
				sta		:first+1
				lda		MONITOR_LAST
				sta		:last+1
				copypages	{#>sys::MONITOR}, sys::MONITOR, MONITORPAGES

				io::useLCBank2
				copypages	t_aliasoverlay+1, aliasfile::OVERLAY, aliasfile::OVERLAY_PAGES

				.if		VM_MEMORY_MAP
					copypages	t_mapnames+1, .segment("MAPNAMES").start, segmentPages("MAPNAMES")
				.end

    /* the card as it was written? (a card absent or write protected reads back what is not ours) */
				ldx		#1
				io::useLCBank1
				lda		sys::MONITOR
:first
				cmp		#0				; (the operand is the ROM's byte, set above)
				bne		:checked
				lda		MONITOR_LAST
:last
				cmp		#0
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

    /* the resident shell, moved out of the way: $2000 is the hi-res page 1 */
				copypages	t_resident+1, .segment("SHELL").start, RESIDENTPAGES
				jsr		INIT_REGIONS

				.if		VM_MEMORY_MAP
					php
					sei
					io::useAuxZPLC
					io::useLCBank2
					addMemRegion	regions::MAP_REGIONS, memory::REGIONS, memory::REGION_BYTES, VM_MAIN_BANK
					addMemRegion	regions::MAP_SHELL, .segment("SHELL").start, SHELLPAGES<<8, VM_MAIN_BANK
					addMemRegion	regions::MAP_KERNEL, .segment("RESIDENT").start, KERNELPAGES<<8, VM_MAIN_BANK
					addMemRegion	regions::MAP_STUBHELPERS, .segment("STUBHELPERS").start, .segment("STUBHELPERS").size, VM_MAIN_BANK
					addMemRegion	regions::MAP_STUB, .segment("STUB").start, .segment("STUB").size, VM_MAIN_BANK
					addMemRegion	regions::MAP_STUBDATA, .segment("STUBDATA").start, .segment("STUBDATA").size, VM_MAIN_BANK
					addMemRegion	regions::MAP_SHELLARGS, shell::SHELLARGS, PAGE_SIZE, VM_MAIN_BANK
					addMemRegion	regions::MAP_DIRBUF, resident::DIRBUF, prodos::BLOCK_SIZE, VM_MAIN_BANK
					addMemRegion	regions::MAP_IOBUF, resident::IOBUF, prodos::IOBUF_SIZE, VM_MAIN_BANK
					addMemRegion	regions::MAP_MONITOR, sys::MONITOR, MONITORPAGES<<8, VM_AUX_BANK
					io::useROM
					io::useMainZPLC
					plp
				.end

				cld
				ldx		#STACK-1
				txs
				jsr		sys::HOME
				printmsg	MSGBANNER
				jsr		PROBERAM
				lda		resident::RAM_INFO.TotalKiB
				ldx		resident::RAM_INFO.TotalKiB+1
				stz		PATH_DEST		; no padding for PRINT_NUMBER
				ldy		#0
				jsr		shell::PRINT_NUMBER
				printmsg	MSGRAM
				jmp		shell::SHELL


/**
 * Seed the kernel table before the first allocation. The fixed MAIN range
 * includes the table itself. Clear all unused records even on a warm boot.
 * @out A,X - Clobbered.
 */
INIT_REGIONS:
				ldx		#0
:copy
				lda		FIXED_REGIONS,x
				sta		memory::REGIONS,x
				inx
				cpx		#FIXED_BYTES
				bne		:copy
:clear
				stz		memory::REGIONS,x
				inx
				bne		:clear
				rts

/* Protect these ranges from future general allocation. The language-card windows are
   split physically; the common upper eight KiB is counted once per bank.
   The rest of MAIN/AUX0 is unclassified, not necessarily available. */
TEXT_FIRST		.equ	$04
TEXT_END		.equ	$08
IO_FIRST		.equ	$C0
LC_FIRST		.equ	$D0
LC_SHARED		.equ	$E0
ADDRESS_END		.equ	$100

/**
 * Emits a fixed reservation in physical pages (exclusive end).
 * @param space - MemorySpace.
 * @param first - First page.
 * @param end - Exclusive end page.
 */
				.macro	fixedRegion space, first, end
					.res	MemoryRegion { Space: space, FirstPage: first, PageCount: end-first, Flags: MemoryRegionFlag::Fixed }
				.end

FIXED_REGIONS:
				fixedRegion	MemorySpace::Main, 0, >resident::BINFIRST
				fixedRegion	MemorySpace::Main, TEXT_FIRST, TEXT_END
				fixedRegion	MemorySpace::Main, >memory::REGIONS, IO_FIRST
				fixedRegion	MemorySpace::Aux, 0, >sys::IBUF
				fixedRegion	MemorySpace::Aux, TEXT_FIRST, TEXT_END
				fixedRegion	MemorySpace::Aux, >STUB_FIRST_PAGE, >STUB_FIRST_PAGE+system::STUBPAGES
				fixedRegion	MemorySpace::MainLC1, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::MainLC2, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::MainLCShared, LC_SHARED, ADDRESS_END
				fixedRegion	MemorySpace::AuxLC1, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::AuxLC2, LC_FIRST, LC_SHARED
				fixedRegion	MemorySpace::AuxLCShared, LC_SHARED, ADDRESS_END
FIXED_BYTES		.equ	.pc-FIXED_REGIONS
				.assert	FIXED_BYTES < memory::REGION_BYTES, "keep at least one free slot"
				.assert	<memory::REGIONS == 0, "the table must start on a page boundary"

/**
 * Checks the machine: an enhanced //e or a //c, with the aux 64K. Any other one is told so and back to ProDOS.
 * @out A,X,Y - Clobbered, when the machine is the right one.
 */
				.proc	CHECKMACHINE {
PROBE				.equ	$FC			; a zero page byte for the aux test
PROBE_MAIN			.equ	$A5
PROBE_AUX			.equ	$5A

					lda		sys::IDMODEL
					cmp		#sys::IDMODEL_E
					bne		wrong

					lda		sys::IDLEVEL
					cmp		#sys::IDLEVEL_EE
					beq		aux

					cmp		#sys::IDLEVEL_C
					bne		wrong
aux
					stz		io::BANKSEL	; install in auxiliary bank 0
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
					cmp		#PROBE_MAIN	; still the main one: the write went to the aux page, which exists
					beq		ok
wrong
					printAndQuit	MSG
ok
					rts

MSG:				cline	"NEEDS AN ENHANCED //E OR //C, 128K"
				}


/**
 * Fills the kernel's RAM inventory through all $C073 selectors and reselects bank 0.
 */
				.proc	PROBERAM {
PROBE				.equ	$FD
BANK_KIB			.equ	64
BYTE_MASK			.equ	$FF

					php
					sei					; use the main stack only, with ALTZP off
					lda		#BANK_KIB	; start with main RAM
					sta		resident::RAM_INFO.TotalKiB
					stz		resident::RAM_INFO.TotalKiB+1

					/* Tag each bank with its selector. The lowest selector wins when banks mirror. */
					ldx		#0
tag
					dex
					stx		io::BANKSEL
					io::useAuxZPLC
					lda		PROBE
					stx		PROBE
					io::useMainZPLC
					sta		SAVED,x
					cpx		#0
					bne		tag

					/* The copied kernel image starts with a clear bitmap. */
					ldy		#0
					lda		#1
					sta		BANK_BIT
count
					stx		io::BANKSEL
					io::useAuxZPLC
					cpx		PROBE
					bne		checked
					/* A missing bank can read back the tag by chance. Check its inverse too. */
					txa
					eor		#BYTE_MASK
					sta		PROBE
					cmp		PROBE
					stx		PROBE
checked
					io::useMainZPLC
					bne		next
					lda		resident::RAM_INFO.AuxBanks,y
					ora		BANK_BIT
					sta		resident::RAM_INFO.AuxBanks,y
					lda		resident::RAM_INFO.TotalKiB
					clc
					adc		#BANK_KIB
					sta		resident::RAM_INFO.TotalKiB
					bcc		next
					inc		resident::RAM_INFO.TotalKiB+1
next
					asl		BANK_BIT
					bne		advance
					inc		BANK_BIT
					iny
advance
					inx
					bne		count

					/* Undo the writes in reverse order so even mirrored bytes get their original value. */
restore
					lda		SAVED,x
					stx		io::BANKSEL
					io::useAuxZPLC
					sta		PROBE
					io::useMainZPLC
					inx
					bne		restore
					stz		io::BANKSEL
					plp
					rts

BANK_BIT:			.db		0
SAVED:				.res	RAM_AUX_SELECTORS
				}


/**
 * Disconnects /RAM, as ProDOS 8 Technical Note #10 does: its volume is the aux 64K, which Applesoft2 uses. The slot 3,
 * drive 2 unit leaves the device list and its driver address becomes NODEV's. Nothing to do when it is not connected.
 * @out A,X - Clobbered.
 */
				.proc	DISCONNECTRAM {
					lda		prodos::DEVADR32
					cmp		prodos::NODEV
					bne		connected
					lda		prodos::DEVADR32+1
					cmp		prodos::NODEV+1
					beq		done
connected
					ldx		prodos::DEVCNT
find
					lda		prodos::DEVLST,x
					and		#prodos::UNIT_MASK
					cmp		#prodos::UNIT_S3D2
					beq		shift
					dex
					bpl		find
					bra		unplug		; not in the list: the driver address alone
shift
					cpx		prodos::DEVCNT
					beq		last
					lda		prodos::DEVLST+1,x
					sta		prodos::DEVLST,x
					inx
					bra		shift
last
					stz		prodos::DEVLST,x
					dec		prodos::DEVCNT
unplug
					lda		prodos::NODEV
					sta		prodos::DEVADR32
					lda		prodos::NODEV+1
					sta		prodos::DEVADR32+1
done
					rts
				}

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

MSGBANNER:		cline	"APPLESOFT2 ${MAGIC1}.${BUILD_SUBVERSION}"
MSGRAM:			line	"K RAM"
				cline	"HELP FOR THE COMMANDS"
MSGHELLO:		cline	"ASOFT2.SYSTEM"
MSGBUSY:		cline	"NO ROOM UNDER PRODOS"
MSGCARD:		cline	"THE AUX LANGUAGE CARD IS NOT THERE"

/*
 * Where the images are in the file, once it is loaded: the linker script writes each one's address here (the images are
 * aligned on a page, only the high byte is read). The relocator's own size and the images' lengths are the assembler's.
 */
t_stub:			.dw		0
t_resident:		.dw		0
t_aliasoverlay:	.dw		0
t_mapnames:		.dw		0

				.end	namespace

				.segment	STUBHELPERS

STACK			.equ	$0100

READFILEDATA:
				stz		resident::READPARMS.transferred
				stz		resident::READPARMS.transferred+1
				prodos::READ	resident::READPARMS
				stz		resident::READERR
				bcc		:done
				sta		resident::READERR
:done
				rts

/* Check a relocatable command header and compute the table start and file end for the shell. */
RELOCBOUNDS:
				lda		resident::READPARMS.transferred+1
				bne		:header
				lda		resident::READPARMS.transferred
				cmp		#RELOC_HEADER+2	; at least one code byte and the table terminator
				bcc		:bad
:header
				lda		(resident::PTR)
				cmp		#RELOC_TRAP
				bne		:bad

				ldy		#RELOC_VERSION_AT
				lda		(resident::PTR),y
				cmp		#RELOC_VERSION
				bne		:bad

				ldy		#RELOC_TABLE_AT
				lda		(resident::PTR),y
				sta		resident::NUM
				cmp		#RELOC_HEADER+1
				iny
				lda		(resident::PTR),y
				bne		:table
				bcc		:bad
:table
				clc
				adc		resident::DEST+1
				sta		resident::NUM+1	; absolute start of the table
				bcs		:bad

				lda		resident::DEST+1
				adc		resident::READPARMS.transferred+1
				sta		resident::READPARMS.request+1	; page of EOF, using transferred as its low byte
				rts						; EOF is in main RAM, so ADC leaves carry clear
:bad
				sec
				rts

/* A child can call its parent's services. Release just the child's slots when it returns. */
CALLCOMMAND:
				lda		shell::SHELLARGLEN
				ldx		#<shell::SHELLARGS
				ldy		#>shell::SHELLARGS
				jmp		resident::BINCALL

/**
 * Drop this invocation's claims and services and restore its parent.
 * @in A - Command status.
 * @out A - Preserved.
 */
ENDCOMMAND:
				cld
				pha
				jsr		memory::RELEASE_OWNER
				ldx		#(MAX_SERVICE_COUNT-1)*.size(ServiceEntry)	; a slot's row
				ldy		#MAX_SERVICE_COUNT-1	; and its index in IDS
:scan
				lda		CURRENT_OWNER
				cmp		DISPATCHTABLE+ServiceEntry.Owner,x
				bne		:next
				stz		DISPATCHTABLE+ServiceEntry.Target,x
				stz		DISPATCHTABLE+ServiceEntry.Target+1,x
				stz		DISPATCHTABLE+ServiceEntry.Flags,x
				stz		DISPATCHTABLE+ServiceEntry.Owner,x
				lda		#FREE_ID
				sta		IDS,y
:next
				dex
				dex
				dex
				dex
				dey
				bpl		:scan
				dec		CURRENT_OWNER
				pla
				rts

/* Finish BLOAD and BRUN outside the command image, which the binary can overwrite. */
BINRUN:
				jsr		READ_BINARY
				bcs		BINDONE
				jsr		resident::BINCALL
				bra		BINDONE
BINLOAD:
				jsr		READ_BINARY
BINDONE:
				lda		#0
				rts

/**
 * Hand off the command pages before loading a binary over them. READIMAGE
 * holds the destination through BRUN's call until normal command cleanup.
 * @out C - Set on failure.
 */
READ_BINARY:
				jsr		memory::RETIRE_IMAGE
				bcs		:invalid
				lda		CMD_HIMEM
				sta		resident::HIMEMPAGE
				jmp		shell::READIMAGE
:invalid
				jmp		resident::BADADDR

/* Copy the length-prefixed pathname from shell scratch to the caller's buffer.
   Keep the scanner's length, stopping character and offset in X, A and Y. */
COPY_PATH:
				pha
				phy
				txa
				tay
:copy
				lda		resident::PATHBUF,y
				sta		(PATH_DEST),y
				dey
				bpl		:copy
				ply
				pla
				clc
				rts

				.if		VM_MEMORY_MAP
/* The region names are in aux bank 2. The VM deletes by name prefix: one name takes all of Applesoft2's regions, BASIC's included. Restore the main stack and ROM before entering ProDOS. */
QUITCMD:
					php
					sei
					io::useAuxZPLC
					io::useLCBank2
					delRegions	regions::MAP_PREFIX, shell::MAP_HIMEM
					io::useROM
					io::useMainZPLC
					plp
					jmp		shell::QUITCMD
				.end

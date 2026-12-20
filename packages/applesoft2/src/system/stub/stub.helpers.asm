				.segment	STUBHELPERS

STACK			.equ	$0100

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

/* Claim slot Y with the descriptor at A/X (low/high), in main RAM. Keeps Y, uses resident::PTR.
 * C is clear on success, set if the slot is occupied or out of range, or the handler is zero.
 */
SET_SERVICE:
				cpy		#SERVICE_COUNT
				bcs		:invalid
				sta		resident::PTR
				stx		resident::PTR+1
				tya
				asl
				asl
				tax
				lda		DISPATCHTABLE+ServiceEntry.Target,x
				ora		DISPATCHTABLE+ServiceEntry.Target+1,x
				bne		:invalid

				phy
				ldy		#ServiceDescriptor.Target+1
				lda		(resident::PTR),y
				ora		(resident::PTR)
				beq		:empty
				lda		CURRENT_OWNER
				sta		DISPATCHTABLE+ServiceEntry.Owner,x
				ldy		#ServiceDescriptor.Flags
				lda		(resident::PTR),y
				sta		DISPATCHTABLE+ServiceEntry.Flags,x
				dey
				lda		(resident::PTR),y
				sta		DISPATCHTABLE+ServiceEntry.Target+1,x
				lda		(resident::PTR)
				sta		DISPATCHTABLE+ServiceEntry.Target,x
				ply
				clc
				rts
:empty
				ply
:invalid
				sec
				rts

/* A child can call its parent's services. Release just the child's slots when it returns. */
CALLCOMMAND:
				inc		CURRENT_OWNER
				lda		shell::SHELLARGLEN
				ldx		#<shell::SHELLARGS
				ldy		#>shell::SHELLARGS
				jsr		resident::BINCALL
				tay
				lda		CURRENT_OWNER
				ldx		#0
:scan
				cmp		DISPATCHTABLE+ServiceEntry.Owner,x
				bne		:next
				stz		DISPATCHTABLE+ServiceEntry.Target,x
				stz		DISPATCHTABLE+ServiceEntry.Target+1,x
				stz		DISPATCHTABLE+ServiceEntry.Flags,x
				stz		DISPATCHTABLE+ServiceEntry.Owner,x
:next
				inx
				inx
				inx
				inx
				cpx		#SERVICE_COUNT*.size(ServiceEntry)
				bcc		:scan
				dec		CURRENT_OWNER
				tya
				rts

/* Finish BLOAD and BRUN outside the command image, which the binary can overwrite. */
BINRUN:
				jsr		resident::LOADFILE
				bcs		BINDONE
				jsr		resident::BINCALL
				bra		BINDONE
BINLOAD:
				jsr		resident::LOADFILE
BINDONE:
				lda		#0
				rts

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

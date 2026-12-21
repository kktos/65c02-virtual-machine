/**
 * Registers a service for the lifetime of the running command: the first free slot takes the descriptor.
 * The id must be in the commands' range ($01-$7F) and not already offered.
 * @in A - Descriptor address, low byte (a ServiceDescriptor in main RAM).
 * @in X - Descriptor address, high byte.
 * @out C - Clear on success; set if the id is invalid or taken, the handler is zero, or no slot is free.
 */
				.proc	REGISTER_SERVICE
ENTRY:
					sta		PTR
					stx		PTR+1
					lda		(PTR)		; the id
					beq		:fail
					bmi		:fail		; $80 and above are the system's

					ldx		#stub::MAX_SERVICE_COUNT-1
:taken
					cmp		stub::IDS,x
					beq		:fail
					dex
					bpl		:taken

					ldy		#ServiceDescriptor.Target
					lda		(PTR),y
					iny
					ora		(PTR),y
					beq		:fail		; no handler
					ldx		#stub::MAX_SERVICE_COUNT-1
:free
					lda		stub::IDS,x
					beq		:claim
					dex
					cpx		#stub::SHELL_SERVICES-1
					bne		:free
:fail
					sec
					rts
:claim
					lda		(PTR)
					sta		stub::IDS,x
					txa
					asl
					asl
					tax
					lda		stub::CURRENT_OWNER
					sta		stub::DISPATCHTABLE+ServiceEntry.Owner,x
					ldy		#ServiceDescriptor.Flags
					lda		(PTR),y
					sta		stub::DISPATCHTABLE+ServiceEntry.Flags,x
					dey
					lda		(PTR),y
					sta		stub::DISPATCHTABLE+ServiceEntry.Target+1,x
					dey
					lda		(PTR),y
					sta		stub::DISPATCHTABLE+ServiceEntry.Target,x
					clc
					rts
				.end

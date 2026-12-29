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

					jsr		FIND_SERVICE
					bcc		:fail		; already registered

					ldy		#ServiceDescriptor.Target
					lda		(PTR),y
					iny
					ora		(PTR),y
					beq		:fail		; no handler
					lda		#0
					jsr		FIND_SERVICE
					bcs		:fail
					cmp		#stub::SHELL_SERVICES
					bcs		:claim
:fail
					sec
					rts
:claim
					tay
					lda		(PTR)
					sta		stub::IDS,y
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

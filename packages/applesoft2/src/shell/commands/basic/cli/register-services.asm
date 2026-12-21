/**
 * Registers BASIC's services, one descriptor after the other.
 * @out C - Clear on success; set if a service could not be registered (its id is taken, or no slot is free).
 */
				.proc	RegisterBasicServices {
					cld
					lda		#<BASIC_SERVICES
					ldx		#>BASIC_SERVICES
:register
					pha
					phx
					jsr		StubRegisterService	; clobbers Y: the table's end is the loop's bound
					plx
					pla
					bcs		:done
					clc
					adc		#.size(ServiceDescriptor)
					bcc		:next
					inx
:next
					cmp		#<BASIC_SERVICES_END
					bne		:register
					cpx		#>BASIC_SERVICES_END
					bne		:register
					clc
:done
					rts
				}

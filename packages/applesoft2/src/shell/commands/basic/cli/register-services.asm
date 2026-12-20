				.proc	REGISTERBASICSERVICES {
					cld
					lda		#<BASIC_SERVICES
					ldx		#>BASIC_SERVICES
					ldy		#0
:register
					pha
					phx
					jsr		REGISTERSERVICEADDR
					plx
					pla
					bcs		:done
					clc
					adc		#.size(ServiceDescriptor)
					bcc		:next
					inx
:next
					iny
					cpy		#.size(Service)
					bcc		:register
					clc
:done
					rts
				}

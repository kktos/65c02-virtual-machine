				.proc	REGISTERBASICSERVICES {
					cld
					lda		#<BASIC_SERVICES
					sta		resident::NUM
					lda		#>BASIC_SERVICES
					sta		resident::NUM+1
					ldy		#0
:next
					lda		resident::NUM
					ldx		resident::NUM+1
					jsr		REGISTERSERVICEADDR
					bcs		:done
					iny
					cpy		#.size(Service)
					beq		:success
					clc
					lda		resident::NUM
					adc		#.size(ServiceDescriptor)
					sta		resident::NUM
					bcc		:next
					inc		resident::NUM+1
					bra		:next
:success
					clc
:done
					rts
				}

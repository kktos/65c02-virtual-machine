; HCOLOR=n (0-7): the ROM's colour byte.

S_HCOLOR:
				jsr		EVBYTE
				cpx		#.len(sys::HCOLOR_BYTES)
				bcc		:ok
				jmp		E_QUANT
:ok
				lda		HCOLORTAB,x
				sta		sys::HCOLORZ
				jmp		ENDSTMT

HCOLORTAB:		.db		...sys::HCOLOR_BYTES

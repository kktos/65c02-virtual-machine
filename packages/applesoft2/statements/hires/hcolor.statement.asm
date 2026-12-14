; HCOLOR=n (0-7): the ROM's colour byte.

S_HCOLOR:
				jsr		EVBYTE
				cpx		#HCOLORS
				bcc		:ok
				jmp		E_QUANT
:ok
				lda		HCOLORTAB,x
				sta		HCOLORZ
				jmp		ENDSTMT

HCOLORTAB:								; the ROM's eight colour bytes ($F6F6): black, green, violet, white, black, orange, blue, white
				.db		$00, $2A, $55, $7F, $80, $AA, $D5, $FF

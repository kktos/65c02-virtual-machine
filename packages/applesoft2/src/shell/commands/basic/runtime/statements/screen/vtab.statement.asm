; VTAB n.

S_VTAB:
				jsr		EVBYTE
				dex						; 0 gives $FF: ?ILLEGAL QUANTITY
				txa
				cmp		#sys::TEXT_ROWS
				bcc		:ok
				jmp		E_QUANT
:ok
				jsr		sys::VTABZ
				jmp		ENDSTMT

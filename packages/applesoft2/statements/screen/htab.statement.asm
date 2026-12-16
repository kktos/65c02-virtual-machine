; HTAB n.

S_HTAB:									; column n-1, wrapped by the window's width: each wrap is a new line
				jsr		EVBYTE
				dex
				lda		#TEXT_COLS
				cmp		WNDWDTH
				bcs		:wrap
				lda		WNDWDTH
:wrap
				sta		TMP
:loop
				stx		sys::CH
				txa
				sec
				sbc		TMP
				bcc		:done
				tax
				lda		#CR
				jsr		sys::COUT
				bra		:loop
:done
				jmp		ENDSTMT

; HTAB n.

S_HTAB:									; column n-1, wrapped by the window's width: each wrap is a new line
				jsr		EVBYTE
				dex
				lda		#sys::TEXT_COLS
				cmp		sys::WNDWDTH
				bcs		:wrap
				lda		sys::WNDWDTH
:wrap
				sta		TMP
:loop
				stx		sys::CH
				txa
				sec
				sbc		TMP
				bcc		:done
				tax
				lda		#sys::CR
				jsr		sys::COUT
				bra		:loop
:done
				jmp		ENDSTMT

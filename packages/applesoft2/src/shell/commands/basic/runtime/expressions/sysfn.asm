; The functions that touch the machine: PEEK, USR, PDL, POS, SCRN(. A function's argument is already evaluated
; (FUNC), except SCRN(, which reads its own.

F_PEEK:
				jsr		TOADDR
				lda		V0
				sta		MEMP
				lda		V1
				sta		MEMP+1
				lda		(MEMP)
				sta		V0
				stz		V1
				stz		TYPE
				rts

F_USR:									; the argument in the FAC, the user's routine at the USR jump, the result in the FAC
				jsr		TOFAC
				jsr		sys::USRVEC
				jsr		RESTOREWORKPTR
				lda		#ValueType::Real
				sta		TYPE
				rts

F_PDL:
				jsr		INTCHK
				lda		V1
				beq		:ok
				jmp		E_QUANT
:ok
				ldx		V0
				jsr		sys::PREAD
				sty		V0
				stz		V1
				stz		TYPE
				rts

F_POS:									; the argument is evaluated and ignored
				jsr		NUMCHK
				lda		sys::CH
				sta		V0
				stz		V1
				stz		TYPE
				rts

F_SCRN:									; SCRN( x, y ): the color of a lo-res block (both below 48, as the ROM's: no more check)
				jsr		INCTP			; past the token
				jsr		GETXY			; Y = x, X = y
				lda		#')'
				jsr		EXPECT
				txa
				jsr		sys::SCRNM
				sta		V0
				stz		V1
				stz		TYPE
				rts

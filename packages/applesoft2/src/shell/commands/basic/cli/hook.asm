

/* The output hook while a program runs (CSW points here): what is printed goes to ORIGCSW, except a CTRL-D and what follows it up
   to the CR. The command runs in the main world through CALLMAIN. Called from the runtime's world, so: absolute
   variables only (the zero page is the aux one), X and Y kept. */
HOOK:
				sta		session::HOOKA
				lda		resident::HOOKSTATE
				bne		:busy

				lda		session::HOOKA
				and		#resident::ASCII_MASK
				cmp		#resident::CTRL_D
				beq		:begin
:pass
				lda		session::HOOKA
				jsr		:out
				pha
				lda		sys::CSW		; the output routine may point CSW elsewhere: PR#n's first character goes to $Cn00, which sets CSW to $Cn07
				cmp		#<HOOK			; (as DOS does, it is taken as the new output and the hook comes back)
				bne		:moved

				lda		sys::CSW+1
				cmp		#>HOOK
				beq		:same
:moved
				lda		sys::CSW
				sta		resident::ORIGCSW
				lda		sys::CSW+1
				sta		resident::ORIGCSW+1
				lda		#<HOOK
				sta		sys::CSW
				lda		#>HOOK
				sta		sys::CSW+1
:same
				pla
				rts

:out
				jmp		(resident::ORIGCSW)		; (returns to :pass)

:begin
				lda		#resident::HOOK_COLLECT
				sta		resident::HOOKSTATE
				stz		session::CMDLEN
				stz		session::SHELLLINE
				lda		session::HOOKA
				rts

:busy									; (the flags are still HOOKSTATE's)
				bmi		:pass
				lda		session::HOOKA
				ora		#HIGHBIT
				cmp		#sys::CR
				beq		:run

				ldx		session::CMDLEN
				cpx		#resident::CMDMAX
				bcs		:taken

				cmp		#resident::LOWER_A
				bcc		:store

				cmp		#resident::LOWER_Z+1
				bcs		:store

				and		#resident::CASE_MASK
:store
				sta		sys::IBUF,x
				inc		session::CMDLEN
:taken
				lda		session::HOOKA
				rts

:run
				phx
				phy
				ldx		session::CMDLEN
				lda		#sys::CR
				sta		sys::IBUF,x
				lda		#resident::HOOK_EXEC
				sta		resident::HOOKSTATE
				lda		#resident::LM_STRICT|resident::LM_BOUNDED
				tsb		resident::LOADMODE

				ldx		#0
				jsr		LOADBOUNDS
				lda		session::SHELLLINE
				beq		:legacy
				stz		session::SHELLLINE
				lda		#<FORWARD_LINE
				ldx		#>FORWARD_LINE
				bra		:execute
:legacy
				lda		#<EXEC
				ldx		#>EXEC
:execute
				jsr		CALLMAIN
				stz		resident::HOOKSTATE
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				lda		session::CHAIN
				beq		:resume

				ldx		resident::SP0				; a RUN: the program is gone, the runtime's stack too (as an error does): back to RUN's loop
				txs
				rts

:resume
				ply
				plx
				lda		session::HOOKA
				rts

/* A/X = a native routine to call from the aux runtime. It must return with RTS.
   Carry set rejects a call from main memory. The routine's registers are not returned. */
CALLMAIN_SERVICE:
				bit		io::RDALTZP
				bpl		:invalid
				jsr		CALLMAIN
				clc
				rts
:invalid
				sec
				rts

/* Switch to the main zero page, stack and ROM, then restore the aux runtime on return.
   The monitor's zero page goes both ways ($20-$39: a PR# changes CSW). */
CALLMAIN:
				sta		session::CALLVEC
				stx		session::CALLVEC+1
				tsx
				stx		stub::AUXS
				ldx		#sys::ZP_LEN-1
:save
				lda		sys::ZP_FIRST,x
				sta		stub::ZBUF,x
				dex
				bpl		:save
				io::useROM
				io::useMainZPLC
				ldx		#sys::ZP_LEN-1
:main
				lda		stub::ZBUF,x
				sta		sys::ZP_FIRST,x
				dex
				bpl		:main
				ldx		stub::MAINS
				txs
				jsr		:call
				sei					; a native main-world callback may have enabled IRQs
				ldx		#sys::ZP_LEN-1
:back
				lda		sys::ZP_FIRST,x
				sta		stub::ZBUF,x
				dex
				bpl		:back
				io::useAuxZPLC
				ldx		#sys::ZP_LEN-1
:aux
				lda		stub::ZBUF,x
				sta		sys::ZP_FIRST,x
				dex
				bpl		:aux
				ldx		stub::AUXS
				txs
				io::useLCBank1
				rts
:call
				jmp		(session::CALLVEC)

/* the output as it was, unless the program changed it */
HOOKOFF:
				lda		sys::CSW
				cmp		#<HOOK
				bne		:out

				lda		sys::CSW+1
				cmp		#>HOOK
				bne		:out

				lda		resident::ORIGCSW
				sta		sys::CSW
				lda		resident::ORIGCSW+1
				sta		sys::CSW+1
:out
				rts


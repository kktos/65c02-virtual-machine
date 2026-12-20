

/* The output hook while a program runs (CSW points here): what is printed goes to ORIGCSW, except a CTRL-D and what follows it up
   to the CR. The command runs in the main world through CALLMAIN. Called from the runtime's world, so: absolute
   variables only (the zero page is the aux one), X and Y kept. */
HOOK:
				sta		resident::HOOKA
				lda		resident::HSTATE
				bne		:busy

				lda		resident::HOOKA
				and		#resident::ASCII_MASK
				cmp		#resident::CTRL_D
				beq		:begin
:pass
				lda		resident::HOOKA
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
				lda		#resident::HS_COLLECT
				sta		resident::HSTATE
				stz		resident::CMDLEN
				stz		resident::SHELLLINE
				lda		resident::HOOKA
				rts

:busy									; (the flags are still HSTATE's)
				bmi		:pass
				lda		resident::HOOKA
				ora		#HIGHBIT
				cmp		#sys::CR
				beq		:run

				ldx		resident::CMDLEN
				cpx		#resident::CMDMAX
				bcs		:taken

				cmp		#resident::LOWER_A
				bcc		:store

				cmp		#resident::LOWER_Z+1
				bcs		:store

				and		#resident::CASE_MASK
:store
				sta		sys::IBUF,x
				inc		resident::CMDLEN
:taken
				lda		resident::HOOKA
				rts

:run
				phx
				phy
				ldx		resident::CMDLEN
				lda		#sys::CR
				sta		sys::IBUF,x
				lda		#resident::HS_EXEC
				sta		resident::HSTATE
				lda		#resident::LM_STRICT|resident::LM_BOUNDED
				tsb		resident::LOADMODE

				ldx		#0
				jsr		LOADBOUNDS
				lda		resident::SHELLLINE
				beq		:legacy
				stz		resident::SHELLLINE
				lda		#<FORWARD_LINE
				ldx		#>FORWARD_LINE
				bra		:execute
:legacy
				lda		#<EXEC
				ldx		#>EXEC
:execute
				jsr		CALLMAIN
				stz		resident::HSTATE
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				lda		resident::CHAIN
				beq		:resume

				ldx		resident::SP0				; a RUN: the program is gone, the runtime's stack too (as an error does): back to RUN's loop
				txs
				rts

:resume
				ply
				plx
				lda		resident::HOOKA
				rts

/* A/X = a routine of this file, called in the main world (the main zero page and stack, the ROM) from the runtime's, and back:
   LCENTER's way out and in again (stub/stub.asm). The monitor's zero page goes both ways ($20-$39: a PR# changes CSW). */
CALLMAIN:
				sta		resident::CALLVEC
				stx		resident::CALLVEC+1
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
				jmp		(resident::CALLVEC)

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


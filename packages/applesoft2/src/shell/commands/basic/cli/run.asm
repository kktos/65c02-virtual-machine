

/* RUN ["path"]: the program (loaded now from the path, else the one LOAD left) through the runtime.
   Given by a program (a chain), it only loads and flags: HOOK leaves the runtime, and the loop here starts the next one,
   so the runtimes do not nest. */
				.proc	RUN {
					jsr		READ_PROGRAM_PATH
					beq		haveProgram

					jsr		LOADNAMED
					bcc		start

					jmp		REPORT_LOAD_ERROR
haveProgram:
					lda		resident::LOADED
					bne		start

					lda		#NO_LOADED_PROGRAM
					ldx		#LoadErrorSource::Kernel
					jmp		REPORT_LOAD_ERROR
start:
					lda		resident::HSTATE
					bpl		RUNLOADED

					lda		#resident::CH_RUN
					sta		resident::CHAIN
					rts
				}

				.proc	CONT {
					ldx		parser::ARG_OFFSET
					jsr		parser::SKIP_SPACES
					cmp		#sys::CR
					beq		check
					errorout	resident::MSGSYNTAX
check:
					lda		resident::READY
					bne		resume
					errorout	MSGCANTCONT
resume:
					lda		#MODE_CONT
					sta		resident::DIRECT
					bra		RUNMODE
				}

RUNLOADED:
				stz		resident::DIRECT
RUNMODE:
				jsr		RUNLOOP
				jsr		sys::SETTXT		; a program may leave the hi-res on
				lda		sys::CH
				beq		:out
				jsr		sys::CROUT
:out
				rts

RUNLOOP:
				lda		#1
				sta		resident::READY
				jsr		ENTERBASIC
				stz		resident::DIRECT
				lda		resident::CHAIN
				beq		:done
				bra		RUNLOOP
:done
				rts

ENTERBASIC:
				stz		resident::HSTATE
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				stz		resident::CHAIN
				jsr		resident::HOOKON
				lda		resident::LOADAT
				ldx		resident::LOADAT+1

				callstub
				jmp		HOOKOFF



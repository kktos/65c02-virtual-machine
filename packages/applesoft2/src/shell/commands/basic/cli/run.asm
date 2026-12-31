

/* RUN ["path"]: the program (loaded now from the path, else the one LOAD left) through the runtime.
   Given by a program (a chain), it only loads and flags: HOOK leaves the runtime, and the loop here starts the next one,
   so the runtimes do not nest. */
				.proc	RUN {
					jsr		READ_PROGRAM_PATH
					beq		haveProgram

					jsr		LOADNAMED
					bcc		start

					jmp		errors::REPORT
haveProgram:
					lda		session::LOADED
					bne		start

					lda		#BasicError::NoProgram
					jmp		errors::REPORT_BASIC
start:
					lda		session::HOOK_STATE
					bpl		RUNLOADED

					lda		#session::CH_RUN
					sta		session::CHAIN
					rts
				}

				.proc	CONT {
					ldx		parser::ARG_OFFSET
					jsr		parser::SKIP_SPACES
					cmp		#sys::CR
					beq		check
					lda		#BasicError::Syntax
					jmp		errors::REPORT_BASIC
check:
					lda		session::READY
					bne		resume
					lda		#BasicError::CannotContinue
					jmp		errors::REPORT_BASIC
resume:
					lda		#MODE_CONT
					sta		session::DIRECT
					bra		RUNMODE
				}

RUNLOADED:
				stz		session::DIRECT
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
				sta		session::READY
				jsr		ENTERBASIC
				stz		session::DIRECT
				lda		session::CHAIN
				beq		:done
				bra		RUNLOOP
:done
				rts

ENTERBASIC:
				stz		session::HOOK_STATE
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				stz		session::CHAIN
				stz		resident::PENDLEN	; discard pending input from the previous run
				lda		#<RUN_RUNTIME
				sta		CMD_PTR
				lda		#>RUN_RUNTIME
				sta		CMD_PTR+1
				lda		#<HOOK
				ldx		#>HOOK
				jmp		shell::WITH_OUTPUT_HOOK

/** Enters the BASIC runtime with the loaded program address. */
RUN_RUNTIME:
				lda		#<runtime::START
				sta		LCVECTORADDR
				lda		#>runtime::START
				sta		LCVECTORADDR+1
				lda		session::LOADAT
				ldx		session::LOADAT+1
				jmp		LCENTERADDR



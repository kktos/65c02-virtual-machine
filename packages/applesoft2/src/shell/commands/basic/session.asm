/* BASIC's session state. It outlives the command image (BIN/BASIC is loaded again and again), so it lives in the room the
   resident reserves (resident::SESSION, resident::SESSION_SIZE bytes): the resident knows its size, this file knows its layout. */
				.once
				.namespace	session

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next

				.struct	BasicSession
					CMDLEN			.res	1	; the command taken so far (in IBUF)
					HOOKA			.res	1	; the character being printed
					DIRECT			.res	1	; the mode the caller sets before LCENTERADDR (zero for RUN)
					DIRECT_FIRST	.res	2	; the first line number in the LIST range
					DIRECT_LAST		.res	2	; the last line number in the LIST range
					CALLVEC			.res	2	; the routine CALLMAIN calls
					LOADAT			.res	2	; the program's address (LOAD)
					CHAIN			.res	1	; a program's RUN, seen by HOOK and RUN
					LCREADY			.res	1	; the runtime and the lister are in the aux card (the relocator put them)
					SHELLLINE		.res	1	; an explicit SHELL statement is sending the line
					LOADED			.res	1	; a program is loaded (at LOADAT)
					READY			.res	1	; variable banks initialized for the current program
				.end

				.assert	.size(BasicSession) == resident::SESSION_SIZE, "BASIC's session state must fill exactly the room the resident reserves (SESSION_SIZE)"

CMDLEN			.equ	resident::SESSION+BasicSession.CMDLEN
HOOKA			.equ	resident::SESSION+BasicSession.HOOKA
DIRECT			.equ	resident::SESSION+BasicSession.DIRECT
DIRECT_FIRST	.equ	resident::SESSION+BasicSession.DIRECT_FIRST
DIRECT_LAST		.equ	resident::SESSION+BasicSession.DIRECT_LAST
CALLVEC			.equ	resident::SESSION+BasicSession.CALLVEC
LOADAT			.equ	resident::SESSION+BasicSession.LOADAT
CHAIN			.equ	resident::SESSION+BasicSession.CHAIN
LCREADY			.equ	resident::SESSION+BasicSession.LCREADY
SHELLLINE		.equ	resident::SESSION+BasicSession.SHELLLINE
LOADED			.equ	resident::SESSION+BasicSession.LOADED
READY			.equ	resident::SESSION+BasicSession.READY

				.end	namespace

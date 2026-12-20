/* BASIC's session state. It outlives the command image (BIN/BASIC is loaded again and again), so it lives in the room the
   resident reserves (resident::SESSION, SESSION_SIZE bytes): the resident knows its size, this file knows its layout. */
				.once
				.namespace	resident

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next

/* The immediate-mode name table */
NAME_ENTRY		.equ	4				; class, 2 characters, slot
NAME_END		.equ	$FF
STANDALONE_SLOTS	.equ	24			; maximum distinct names before a program is loaded

				.struct	BasicSession
					CMDLEN			.res	1	; the command taken so far (in IBUF)
					HOOKA			.res	1	; the character being printed
					EXECBASICVEC	.res	2	; the immediate compiler in that image
					DIRECTBODY		.res	2	; bounds of the immediate line's token buffer
					DIRECTEND		.res	2
					DIRECT			.res	1	; the mode the caller sets before LCENTERADDR (zero for RUN)
					DIRECT_FIRST	.res	2	; the first line number in the LIST range
					DIRECT_LAST		.res	2	; the last line number in the LIST range
					CALLVEC			.res	2	; the routine CALLMAIN calls
					LOADAT			.res	2	; the program's address (LOAD)
					CHAIN			.res	1	; a program's RUN, seen by HOOK and RUN
					LCREADY			.res	1	; the runtime and the lister are in the aux card (the relocator put them)
					EMPTY_NAMES		.res	STANDALONE_SLOTS*NAME_ENTRY	; kept across reloads of BIN/BASIC, with the variable slots it names
					EMPTY_NAMES_END	.res	1
				.end

				.assert	.size(BasicSession) == SESSION_SIZE, "BASIC's session state must fill exactly the room the resident reserves (SESSION_SIZE)"

CMDLEN			.equ	SESSION+BasicSession.CMDLEN
HOOKA			.equ	SESSION+BasicSession.HOOKA
EXECBASICVEC	.equ	SESSION+BasicSession.EXECBASICVEC
DIRECTBODY		.equ	SESSION+BasicSession.DIRECTBODY
DIRECTEND		.equ	SESSION+BasicSession.DIRECTEND
DIRECT			.equ	SESSION+BasicSession.DIRECT
DIRECT_FIRST	.equ	SESSION+BasicSession.DIRECT_FIRST
DIRECT_LAST		.equ	SESSION+BasicSession.DIRECT_LAST
CALLVEC			.equ	SESSION+BasicSession.CALLVEC
LOADAT			.equ	SESSION+BasicSession.LOADAT
CHAIN			.equ	SESSION+BasicSession.CHAIN
LCREADY			.equ	SESSION+BasicSession.LCREADY
EMPTY_NAMES		.equ	SESSION+BasicSession.EMPTY_NAMES
EMPTY_NAMES_END	.equ	SESSION+BasicSession.EMPTY_NAMES_END

				.end	namespace

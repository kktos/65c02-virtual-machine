/* Shared by the command and cached runtime for one BASIC invocation. */
				.once
				.namespace	session

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next

BASE			.equ	BASIC_WORKSPACE+RuntimeWorkspace.SESSION
CMDLEN			.equ	BASE+BasicSession.CMDLEN
HOOKA			.equ	BASE+BasicSession.HOOKA
DIRECT			.equ	BASE+BasicSession.DIRECT
DIRECT_FIRST	.equ	BASE+BasicSession.DIRECT_FIRST
DIRECT_LAST		.equ	BASE+BasicSession.DIRECT_LAST
CALLVEC			.equ	BASE+BasicSession.CALLVEC
LOADAT			.equ	BASE+BasicSession.LOADAT
CHAIN			.equ	BASE+BasicSession.CHAIN
SHELLLINE		.equ	BASE+BasicSession.SHELLLINE
LOADED			.equ	BASE+BasicSession.LOADED
READY			.equ	BASE+BasicSession.READY

				.end	namespace

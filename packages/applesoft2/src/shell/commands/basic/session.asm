/* Shared by the command and cached runtime for one BASIC invocation. */
				.once
				.namespace	session

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next

CTRL_D			.equ	$04
CMDMAX			.equ	$7F				; maximum number of command characters collected
HOOK_COLLECT	.equ	1				; collect characters through the next CR
HOOK_EXEC		.equ	$80				; execute the command and pass its output through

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
HOOK_STATE		.equ	BASE+BasicSession.HOOK_STATE

				.end	namespace

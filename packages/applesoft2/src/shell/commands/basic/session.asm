/* Shared by the command and cached runtime for one BASIC invocation. */
				.once
				.namespace	session

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next

CTRL_D			.equ	$04
CMDMAX			.equ	$7F				; maximum number of command characters collected
HOOK_COLLECT	.equ	1				; collect characters through the next CR
HOOK_EXEC		.equ	$80				; execute the command and pass its output through

CMDLEN			.equ	BASIC_WORKSPACE.SESSION.CMDLEN
HOOKA			.equ	BASIC_WORKSPACE.SESSION.HOOKA
DIRECT			.equ	BASIC_WORKSPACE.SESSION.DIRECT
DIRECT_FIRST	.equ	BASIC_WORKSPACE.SESSION.DIRECT_FIRST
DIRECT_LAST		.equ	BASIC_WORKSPACE.SESSION.DIRECT_LAST
CALLVEC			.equ	BASIC_WORKSPACE.SESSION.CALLVEC
LOADAT			.equ	BASIC_WORKSPACE.SESSION.LOADAT
CHAIN			.equ	BASIC_WORKSPACE.SESSION.CHAIN
SHELLLINE		.equ	BASIC_WORKSPACE.SESSION.SHELLLINE
LOADED			.equ	BASIC_WORKSPACE.SESSION.LOADED
READY			.equ	BASIC_WORKSPACE.SESSION.READY
HOOK_STATE		.equ	BASIC_WORKSPACE.SESSION.HOOK_STATE

				.end	namespace

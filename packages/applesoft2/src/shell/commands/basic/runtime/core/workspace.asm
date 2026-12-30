/* BASIC reserves one page for the workspace and one for each stack below its command image. */
				.once
				.struct	BasicSession
					CMDLEN			.res	1	; the command taken so far (in IBUF)
					HOOKA			.res	1	; the character being printed
					DIRECT			.res	1	; the mode the caller sets before LCENTERADDR (zero for RUN)
					DIRECT_FIRST	.res	2	; the first line number in the LIST range
					DIRECT_LAST		.res	2	; the last line number in the LIST range
					CALLVEC			.res	2	; the routine CALLMAIN calls
					LOADAT			.res	2	; the program's address (LOAD)
					CHAIN			.res	1	; a program's RUN, seen by HOOK and RUN
					Reserved		.res	1	; former runtime-ready byte, kept for the session layout
					SHELLLINE		.res	1	; an explicit SHELL statement is sending the line
					LOADED			.res	1	; a program is loaded (at LOADAT)
					READY			.res	1	; variable banks initialized for the current program
				.end

				.struct	RuntimeWorkspace
					SUBB			.res	2*MAX_DIMS	; the subscripts of the element being found, 16 bits each
					DIMB			.res	2*MAX_DIMS	; the dimensions DIM gives

					RTMP			.res	REAL_SIZE	; a real kept aside
					RV				.res	2	; the right integer operand, kept in case it turns into a real

; DATA/READ and INPUT
					RDTAB			.res	2	; READ: the next entry of the DATA table
					RDREC			.res	2	; the next compiled item record
					RDLINE			.res	2	; the current DATA statement's line number
					RDMORE			.res	1	; 1 when its records are loaded
					PEND			.res	2	; PARSEITEM: the end of the text it reads
					IFIRST			.res	1	; its first character (INPUT: an empty number is ?REENTER)
					IPTR			.res	2	; INPUT: where the next item starts in the line
					IEND			.res	2	; the end of the line
					INMORE			.res	1	; 1 when an item remains in it
					ISTART			.res	2	; where the statement starts, for ?REENTER
					IPROMPT			.res	1	; 1 if it has a prompt string
					ILINES			.res	1	; the lines read so far

; ONERR, RESUME, STOP/CONT
					ONERRH			.res	2	; ONERR GOTO: the handler's line in the fast form
					ERRTP			.res	2	; the statement that failed, for RESUME
					ERRLP			.res	2	; its line (0 = no error yet)
					STMTP			.res	2	; the statement being run (the loop sets it, an error keeps it)
					CONTTP			.res	2	; where CONT goes on after STOP or Ctrl-C
					CONTLP			.res	2	; its line (0 = nothing to continue)
					HIMEMV			.res	2	; the heap's top, reset at each RUN
					BANKS_VARS_BASE	.res	2	; the variable banks' base, reset at each RUN
					COMMAND_PATH	.res	prodos::PATHMAX+1	; LOAD and RUN pathname, used at the CLI
					SESSION			.res	.size(BasicSession)
				.end

WORKSPACE_SIZE	.equ	.size(RuntimeWorkspace)

				.assert	WORKSPACE_SIZE <= PAGE_SIZE, "BASIC's workspace exceeds one page"

BANKS_VARS_BASE_OFFSET	.equ	RuntimeWorkspace.BANKS_VARS_BASE

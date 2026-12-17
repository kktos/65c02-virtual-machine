; Runtime scratch in main RAM, in address order.
RTMP:			.ds		REAL_SIZE		; a real kept aside
RV:				.ds		2				; the right integer operand, kept in case it turns into a real

				.align	$10				; start the array buffers on a 16-byte boundary
SUBB:			.ds		2*MAX_DIMS		; the subscripts of the element being found, 16 bits each
DIMB:			.ds		2*MAX_DIMS		; the dimensions DIM gives

; DATA/READ and INPUT
RDTAB:			.ds		2				; READ: the next entry of the DATA table
RDREC:			.ds		2				; the next compiled item record
RDLINE:			.ds		2				; the current DATA statement's line number
RDMORE:			.ds		1				; 1 when its records are loaded
PEND:			.ds		2				; PARSEITEM: the end of the text it reads
IFIRST:			.ds		1				; its first character (INPUT: an empty number is ?REENTER)
IPTR:			.ds		2				; INPUT: where the next item starts in the line
IEND:			.ds		2				; the end of the line
INMORE:			.ds		1				; 1 when an item remains in it
ISTART:			.ds		2				; where the statement starts, for ?REENTER
IPROMPT:		.ds		1				; 1 if it has a prompt string
ILINES:			.ds		1				; the lines read so far

; ONERR, RESUME, STOP/CONT
				.align	$10				; start the error and resume state on a 16-byte boundary
ONERRH:			.ds		2				; ONERR GOTO: the handler's line in the fast form
ERRTP:			.ds		2				; the statement that failed, for RESUME
ERRLP:			.ds		2				; its line (0 = no error yet)
STMTP:			.ds		2				; the statement being run (the loop sets it, an error keeps it)
CONTTP:			.ds		2				; where CONT goes on after STOP or Ctrl-C
CONTLP:			.ds		2				; its line (0 = nothing to continue)
HIMEMV:			.ds		2				; the heap's top, reset at each RUN
BANKSV:			.ds		2				; the variable banks' base, reset at each RUN

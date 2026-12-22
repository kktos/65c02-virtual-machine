; LIST [first][-|,][last]: parse the range and print the lines from the fast form in aux bank 2.
; LIST n is the line n alone, LIST n- (or n,) from n on, LIST -n up to n. The program goes on after it (the ROM does).
; The command line's LIST (START jumps here when DIRECT is set) lists the program it loaded, in the range it was given.

LINE_MAX		.equ	63999			; the highest line number (a bigger one is ?SYNTAX ERROR)

				.proc	LISTSTMT
					lda		session::DIRECT		; the command line's LIST: the range it was given, no arguments
					bmi		raw
					cmp		#MODE_LIST
					bne		args0

					lda		session::DIRECT_FIRST
					sta		LSTART
					lda		session::DIRECT_FIRST+1
					sta		LSTART+1
					lda		session::DIRECT_LAST
					sta		LEND
					lda		session::DIRECT_LAST+1
					sta		LEND+1
					bra		go
raw:
					stz		LSTART
					stz		LSTART+1
					lda		#LIST_END_FILL
					sta		LEND
					sta		LEND+1
					bra		go
args0:
					stz		LSTART
					stz		LSTART+1
					lda		#LIST_END_FILL
					sta		LEND
					sta		LEND+1
					jsr		number
					bcc		nofirst

					lda		V0			; a number alone: that line
					sta		LSTART
					sta		LEND
					lda		V1
					sta		LSTART+1
					sta		LEND+1
nofirst:
					lda		(TP)
					cmp		#TOK_MINUS
					beq		range
					cmp		#','
					bne		args
range:									; to the end, or to the number that follows
					jsr		runtime::INCTP
					lda		#LIST_END_FILL
					sta		LEND
					sta		LEND+1
					jsr		number
					bcc		args

					lda		V0
					sta		LEND
					lda		V1
					sta		LEND+1
args:
					lda		(TP)
					beq		go
					cmp		#':'
					bne		syntax
go:
					jmp		LISTSTART
syntax:
					callTo	runtime::E_SYNTAX, MAP_LC1 | RETURN_LC2
					rts
number:									; a line number constant at TP: C set and V0/V1 = it, TP past it
					lda		(TP)
					cmp		#FastMarker::Int8
					beq		byte

					cmp		#FastMarker::Int16
					beq		word

					clc
					rts
byte:
					jsr		runtime::NEXTTP
					sta		V0
					stz		V1
					bra		advance
word:
					jsr		runtime::NEXTTP
					sta		V0
					jsr		runtime::NEXTTP
					sta		V1
					cmp		#>(LINE_MAX+1)
					bcs		syntax
advance:
					jsr		runtime::INCTP
					sec
					rts
				.end

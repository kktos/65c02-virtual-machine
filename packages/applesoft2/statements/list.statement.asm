; LIST [first][-|,][last]: parse the range and call lister/lister.asm in main RAM to print the lines from the fast form.
; LIST n is the line n alone, LIST n- (or n,) from n on, LIST -n up to n. The program goes on after it (the ROM does).
; The command line's LIST (START jumps here when DIRECT is set) lists the program it loaded, in the range it was given.

LINE_MAX		.equ	63999			; the highest line number (a bigger one is ?SYNTAX ERROR)

				.proc	S_LIST
					lda		DIRECT		; the command line's LIST: the range it was given, no arguments
					beq		args0

					lda		DIRECT_FIRST
					sta		LSTART
					lda		DIRECT_FIRST+1
					sta		LSTART+1
					lda		DIRECT_LAST
					sta		LEND
					lda		DIRECT_LAST+1
					sta		LEND+1
					jsr		LISTER
					jmp		S_END
args0:
					stz		LSTART
					stz		LSTART+1
					dec		a			; DIRECT was 0, so A wraps to LIST_END_FILL ($FF)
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
					lda		(TP)
					cmp		#TOK_MINUS
					beq		range

					cmp		#','
					beq		range

					bra		args
nofirst:
					lda		(TP)
					cmp		#TOK_MINUS
					beq		range
					cmp		#','
					bne		args
range:									; to the end, or to the number that follows
					jsr		INCTP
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
					beq		go
syntax:
					jmp		E_SYNTAX
go:
					jsr		LISTER
					jmp		STMT
number:									; a line number constant at TP: C set and V0/V1 = it, TP past it
					lda		(TP)
					cmp		#M_K8
					beq		byte

					cmp		#M_K16
					beq		word

					clc
					rts
byte:
					jsr		NEXTTP
					sta		V0
					stz		V1
					jsr		INCTP
					sec
					rts
word:
					jsr		NEXTTP
					sta		V0
					jsr		NEXTTP
					sta		V1
					jsr		INCTP
					cmp		#>(LINE_MAX+1)
					bcs		syntax
					sec
					rts
				.end

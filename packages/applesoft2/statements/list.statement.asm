; LIST [first][-|,][last]: the lines of the program in the range, listed back from the fast form, as the ROM prints them
; (the lister, lister/lister.asm, in main RAM: this card is full). It holds no text: see the lister for what a listing loses.
; LIST n is the line n alone, LIST n- (or n,) from n on, LIST -n up to n. The program goes on after it (the ROM does).
; The command line's LIST (START jumps here when DIRECT is set) lists the program it loaded, in the range it was given.

LINE_MAX		.equ	63999			; the highest line number (a bigger one is ?SYNTAX ERROR)

				.proc	S_LIST
					lda		DIRECT		; the command line's LIST: the range it was given, no arguments
					beq		args0
					lda		DIRECT+1
					sta		LSTART
					lda		DIRECT+2
					sta		LSTART+1
					lda		DIRECT+3
					sta		LEND
					lda		DIRECT+4
					sta		LEND+1
					jsr		LISTER
					jmp		S_END
args0:
					stz		LSTART
					stz		LSTART+1
					lda		#$FF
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
					lda		#$FF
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
					jmp		E_SYNTAX
go:
					jsr		LISTER
					jmp		STMT
number:									; a line number constant at TP: C set and V0/V1 = it, TP past it
					lda		(TP)
					cmp		#$EB
					beq		byte
					cmp		#$EC
					beq		word
					clc
					rts
byte:
					jsr		INCTP
					lda		(TP)
					sta		V0
					stz		V1
					jsr		INCTP
					sec
					rts
word:
					jsr		INCTP
					lda		(TP)
					sta		V0
					jsr		INCTP
					lda		(TP)
					sta		V1
					jsr		INCTP
					lda		V1
					cmp		#>(LINE_MAX+1)
					bcc		fine
					jmp		E_SYNTAX
fine:
					sec
					rts
				.end

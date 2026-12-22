/*
 * Open-Apple S (PLAN.md, Compile): the text compiled into BASIC's program, in main RAM. The gap goes to the text's end
 * so that the text is all from BUF_START, a CR after it when its last row has none; then back where it was, or to the
 * error, with the cursor and its message there.
 */
				.segment	EDITAUX
				.namespace	editor

/* Open-Apple S: saves, when BIN/EDIT gave the editor a program to write (CANSAVE). */
SAVEKEY:
				bit		CANSAVE
				bmi		:save
				say		MSGNOSAVE
				rts
:save
				copyw	GAPLO, CURSORAT
				jsr		GAPTOEND
				jsr		ENDTEXT
				bcs		:full
				jsr		compiler::COMPILE
				bcs		:error
				jsr		:back
				stz		MODIFIED
				lda		#FLAG_ON
				sta		SAVED
				say		MSGSAVED
				rts
:full
				jsr		:back
				jmp		FULL
:back
				copyw	CURSORAT, NUM
				jmp		GAPTO
:error
				copyw	compiler::ERRPTR, NUM
				jsr		GAPTO
				jsr		LOCATE
				ldx		compiler::ERRCODE
				lda		ERRORTEXTS-1,x	; CompileError starts at 1
				sta		MESSAGE
				lda		#FLAG_ON
				sta		REFLOW
				rts

/**
 * Gives the compiler the text's end, the gap at it: the text's last CR, or a CR written in the gap after its last row.
 * @out C - Set when that row has no CR and the gap is empty.
 * @out compiler::TEXTEND - The CR.
 * @out A - Clobbered.
 */
ENDTEXT:
				copyw	GAPLO, PTR
				jsr		ATSTART
				bcs		:sentinel		; no text
				decw	PTR
				lda		(PTR)
				cmp		#CR
				beq		:done
				incw	PTR
:sentinel
				lda		GAPLO
				bne		:room
				lda		GAPLO+1
				cmp		#>BUF_END
				beq		:full			; C set by the equal compare
:room
				lda		#CR
				sta		(PTR)
:done
				copyw	PTR, compiler::TEXTEND
				clc
:full
				rts

/**
 * Sets the cursor's line and column from GAPLO, counting the lines from the text's start.
 * @out CURLINE, CURCOL - The cursor's place.
 * @out A,X,Y - Clobbered.
 */
LOCATE:
				stz		CURLINE
				stz		CURLINE+1
				lda		#<BUF_START
				sta		PTR
				lda		#>BUF_START
				sta		PTR+1
:char
				lda		PTR
				cmp		GAPLO
				bne		:read
				lda		PTR+1
				cmp		GAPLO+1
				beq		:column
:read
				lda		(PTR)
				cmp		#CR
				bne		:next
				incw	CURLINE
:next
				incw	PTR
				bra		:char
:column
				jsr		COLSCAN
				sta		CURCOL
				stx		CURCOL+1
				rts

/* A CompileError's message, from CompileError 1. */
ERRORTEXTS:		.db		MSGSYNTAX-TEXTS, MSGLONG-TEXTS, MSGLINENUM-TEXTS, MSGTARGET-TEXTS, MSGHEX-TEXTS
				.db		MSGDEFINT-TEXTS, MSGNAMES-TEXTS, MSGLINES-TEXTS, MSGMEMORY-TEXTS, MSGOVERFLOW-TEXTS
				.assert	.pc-ERRORTEXTS == .size(CompileError), "a message for each CompileError"

CANSAVE:		.db		0				; FLAG_ON: BIN/EDIT set the compiler's BASE and LIMIT
SAVED:			.db		0				; FLAG_ON once a save wrote the program: BIN/EDIT tells BASIC
CURSORAT:		.dw		0				; GAPLO before the save

				.end	namespace

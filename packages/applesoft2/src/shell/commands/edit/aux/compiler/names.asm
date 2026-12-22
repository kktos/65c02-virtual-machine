/*
 * The compiler's names (PLAN.md, Compile): a variable, array or FN name per class and two first characters, from NAMES
 * to NAMETOP in order of first appearance. Pass 1 counts their uses; RANK gives the slots, the most used first, a tie
 * in order of first appearance (the host's rule), and writes the name table; pass 2 reads the slots.
 */
				.segment	EDITAUX
				.namespace	compiler

/**
 * A name's item: pass 1 counts a use (its two bytes), pass 2 writes its slot's marker and its slot.
 * @in NCLASS, CHAR1, CHAR2 - The name.
 * @out A,Y - Clobbered.
 * Fails with CompileError::TooManyNames.
 */
NAMEITEM:
				jsr		FINDNAME
				bit		MODE
				bmi		:write
				bcs		:count
				jsr		ADDNAME
:count
				ldy		#NameEntry::Uses
				lda		(NAME),y
				clc
				adc		#1
				sta		(NAME),y
				iny
				lda		(NAME),y
				adc		#0
				sta		(NAME),y
				jsr		EMITFAST
				jmp		EMITFAST
:write
				lda		NCLASS
				clc
				adc		#FastMarker::RealVar
				jsr		EMITFAST
				ldy		#NameEntry::Slot
				lda		(NAME),y
				jmp		EMITFAST

/**
 * Finds a name in the table.
 * @in NCLASS, CHAR1, CHAR2 - The name.
 * @out C - Set when found.
 * @out NAME - Its entry, or NAMETOP.
 * @out A,Y - Clobbered.
 */
FINDNAME:
				lda		#<NAMES
				sta		NAME
				lda		#>NAMES
				sta		NAME+1
:entry
				lda		NAME
				cmp		NAMETOP
				bne		:compare
				lda		NAME+1
				cmp		NAMETOP+1
				bne		:compare
				clc
				rts
:compare
				lda		(NAME)
				and		#CLASS_MASK
				cmp		NCLASS
				bne		:next
				ldy		#NameEntry::Char1
				lda		(NAME),y
				cmp		CHAR1
				bne		:next
				iny
				lda		(NAME),y
				cmp		CHAR2
				bne		:next
				sec
				rts
:next
				clc
				lda		NAME
				adc		#NAME_ENTRY
				sta		NAME
				bcc		:entry
				inc		NAME+1
				bra		:entry

/**
 * Adds a name at NAMETOP, no use yet.
 * @in NCLASS, CHAR1, CHAR2 - The name.
 * @in NAME - NAMETOP.
 * @out A,Y - Clobbered.
 * Fails with CompileError::TooManyNames when the table is full or the class has 255 names already.
 */
ADDNAME:
				clc
				lda		NAME
				adc		#NAME_ENTRY
				sta		NAMETOP
				lda		NAME+1
				adc		#0
				sta		NAMETOP+1
				lda		#<NAMES_END
				cmp		NAMETOP
				lda		#>NAMES_END
				sbc		NAMETOP+1
				bcc		:full
				ldy		NCLASS
				lda		CLASSCOUNT,y
				inc
				beq		:full			; a slot is a byte, and so is the header's count
				sta		CLASSCOUNT,y
				incw	NAMECOUNT
				lda		NCLASS
				sta		(NAME)
				ldy		#NameEntry::Char1
				lda		CHAR1
				sta		(NAME),y
				iny
				lda		CHAR2
				sta		(NAME),y
				iny
				lda		#0
				sta		(NAME),y		; uses
				iny
				sta		(NAME),y
				rts
:full
				lda		#CompileError::TooManyNames
				jmp		FAIL

/**
 * Gives the names their slots, class by class, the most used first, and writes the name table to main RAM at OUT:
 * class, two characters, slot per name, then TABLE_END.
 * @out OUT - After the table.
 * @out A,X,Y - Clobbered.
 */
RANK:
				stz		NCLASS
:class
				stz		SLOT
:pick
				stz		CURSOR+1		; no best yet
				lda		#<NAMES
				sta		NAME
				lda		#>NAMES
				sta		NAME+1
:entry
				lda		NAME
				cmp		NAMETOP
				bne		:compare
				lda		NAME+1
				cmp		NAMETOP+1
				beq		:chosen
:compare
				lda		(NAME)			; the class, not ranked yet
				cmp		NCLASS
				bne		:next
				lda		CURSOR+1
				beq		:take
				ldy		#NameEntry::Uses	; more uses than the best: the best; a tie keeps the first
				lda		BESTUSES
				cmp		(NAME),y
				iny
				lda		BESTUSES+1
				sbc		(NAME),y
				bcs		:next
:take
				copyw	NAME, CURSOR
				ldy		#NameEntry::Uses
				lda		(NAME),y
				sta		BESTUSES
				iny
				lda		(NAME),y
				sta		BESTUSES+1
:next
				clc
				lda		NAME
				adc		#NAME_ENTRY
				sta		NAME
				bcc		:entry
				inc		NAME+1
				bra		:entry
:chosen
				lda		CURSOR+1
				beq		:nextclass
				lda		NCLASS
				ora		#RANKED
				sta		(CURSOR)
				ldy		#NameEntry::Slot
				lda		SLOT
				sta		(CURSOR),y
				ldx		#OUT
				lda		NCLASS
				jsr		PUTMAIN
				ldy		#NameEntry::Char1
				lda		(CURSOR),y
				jsr		PUTMAIN
				iny
				lda		(CURSOR),y
				jsr		PUTMAIN
				lda		SLOT
				jsr		PUTMAIN
				inc		SLOT
				jmp		:pick
:nextclass
				inc		NCLASS
				lda		NCLASS
				cmp		#VarClass::Count
				beq		:end
				jmp		:class
:end
				lda		#TABLE_END
				ldx		#OUT
				jmp		PUTMAIN

				.end	namespace

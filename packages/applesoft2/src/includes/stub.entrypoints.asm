STUB_FIRST_PAGE	.equ	$BC00			; the stub's pages, $BC00-$BEFF, in main RAM and aux RAM

OPCODE_JMP		.equ	$4C				; JMP abs

/* A JMP abs, as data. */
				.struct	JmpVector {
					Opcode			.byte	OPCODE_JMP
					Target			.word
				}

/* The stub's fixed entries, from STUB. */
				.struct	StubEntrypoints {
					Dispatch		.res	JmpVector	; JSR followed by a one-byte selector
					LCEnter			.res	JmpVector	; JSR with A/X holding client arguments
					RegisterService	.res	JmpVector	; JSR with the descriptor pointer in A/X
					AuxEnter		.res	JmpVector	; JSR with A/X holding aux RAM code's address
					AuxLeave		.res	JmpVector	; JMP from the aux code: returns from AuxEnter's JSR
					LCVector		.word			; client-supplied bank 1 entry address
				}

STUB			.equ	$BD00 as StubEntrypoints

STUB			.equ	$BD00

OPCODE_JMP		.equ	$4C				; JMP abs

/* A JMP abs, as data. */
				.struct	JmpVector {
					Opcode			.byte	OPCODE_JMP
					Target			.word
				}

/* The stub's fixed entries, from STUB. */
				.struct	StubEntrypoints {
					Dispatch		.res	JmpVector	; JSR followed by a one-byte selector
					LCEnter			.res	JmpVector	; JSR with A/X holding the fast program address
					RegisterService	.res	JmpVector	; JSR with the descriptor pointer in A/X
				}

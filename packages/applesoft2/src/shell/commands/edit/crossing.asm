/*
 * The crossing between main and aux RAM (PLAN.md, The trampoline): code at the same address in both, CROSSING_PAGE.
 * After a `sta RAMRDON` the CPU fetches its next opcode from aux, at the next address, and after `sta RAMRDOFF` from
 * main: each half holds the bytes the other side lands on. ALTZP stays off, so both sides share the main stack, and the
 * `rts` that ends a crossing back to main returns from the `jsr ENTER` that started it.
 *
 *            main bytes                      aux bytes
 *   ENTER:   sta RAMRDON          ─────▶     AUX_IN:  sta RAMWRTON
 *                                                     jmp editor::EDITOR
 *                                            LEAVE:   sta RAMRDOFF
 *   MAIN_IN: sta RAMWRTOFF        ◀─────
 *            rts
 *
 * BIN/EDIT copies both halves to their page before each run, with the interrupts masked: they stay so until the
 * editor is back in main.
 */
				.segment	EDIT
				.namespace	crossing

STA_SIZE		.equ	3				; a `sta abs`
JMP_SIZE		.equ	3
RTS_SIZE		.equ	1

ENTER_AT		.equ	0
AUX_IN_AT		.equ	ENTER_AT+STA_SIZE
LEAVE_AT		.equ	AUX_IN_AT+STA_SIZE+JMP_SIZE
MAIN_IN_AT		.equ	LEAVE_AT+STA_SIZE
SIZE			.equ	MAIN_IN_AT+STA_SIZE+RTS_SIZE

/* From main: `jsr ENTER` runs the editor in aux; it returns when the editor does `jmp LEAVE`. */
ENTER			.equ	CROSSING_PAGE+ENTER_AT
LEAVE			.equ	CROSSING_PAGE+LEAVE_AT

/* The main half: the unused bytes are BRK. */
MAINHALF:
				sta		io::RAMRDON		; ENTER: the next opcode is aux's
				.ds		MAIN_IN_AT-(.pc-MAINHALF)
				.assert	.pc-MAINHALF == MAIN_IN_AT
				sta		io::RAMWRTOFF	; MAIN_IN: from LEAVE
				rts
				.assert	.pc-MAINHALF == SIZE

/* The aux half. */
AUXHALF:
				.ds		AUX_IN_AT
				sta		io::RAMWRTON	; AUX_IN: from ENTER
				jmp		editor::EDITOR
				.assert	.pc-AUXHALF == LEAVE_AT
				sta		io::RAMRDOFF	; LEAVE: the next opcode is main's
				.ds		SIZE-(.pc-AUXHALF)
				.assert	.pc-AUXHALF == SIZE

/**
 * Copies both halves to the crossing page, in main and in aux RAM.
 * @in I - Set: aux RAM takes the writes for a moment.
 * @out A,X - Clobbered.
 */
INSTALL:
				ldx		#SIZE-1
:main
				lda		MAINHALF,x
				sta		CROSSING_PAGE,x
				dex
				bpl		:main
				ldx		#SIZE-1
				sta		io::RAMWRTON
:aux
				lda		AUXHALF,x
				sta		CROSSING_PAGE,x
				dex
				bpl		:aux
				sta		io::RAMWRTOFF
				rts

				.end	namespace

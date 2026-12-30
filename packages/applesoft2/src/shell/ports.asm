				.segment	RESIDENT
				.namespace	shell

/* A = slot. These entry points use the caller's monitor zero page. */
SET_INPUT_PORT:
				jmp		sys::INPORT

SET_OUTPUT_PORT:
				jsr		sys::OUTPORT

/* Keep the hook at the head of CSW if the monitor, a slot ROM or a command changed the sink. */
SYNC_OUTPUT:
				lda		OUTPUT_HOOK+1
				beq		:done
				lda		sys::CSW
				cmp		OUTPUT_HOOK
				bne		:adopt

				lda		sys::CSW+1
				cmp		OUTPUT_HOOK+1
				beq		:done
:adopt
				lda		sys::CSW
				sta		OUTPUT_SINK
				lda		sys::CSW+1
				sta		OUTPUT_SINK+1
				lda		OUTPUT_HOOK
				sta		sys::CSW
				lda		OUTPUT_HOOK+1
				sta		sys::CSW+1
:done
				rts

/* Forward a character from the active hook in either zero page. */
FORWARD_OUTPUT:
				jsr		:sink
				php
				pha
				jsr		SYNC_OUTPUT
				pla
				plp
				rts
:sink
				jmp		(OUTPUT_SINK)

/* A/X = hook address. Run the routine at CMD_PTR in main zero page and restore its current output sink
   on return. A hook can call FORWARD_OUTPUT for unhandled characters. This scope cannot be nested. */
WITH_OUTPUT_HOOK:
				sta		OUTPUT_HOOK
				stx		OUTPUT_HOOK+1
				jsr		SYNC_OUTPUT
				jsr		:run
				jsr		SYNC_OUTPUT
				lda		OUTPUT_SINK
				sta		sys::CSW
				lda		OUTPUT_SINK+1
				sta		sys::CSW+1
				stz		OUTPUT_HOOK+1
				stz		OUTPUT_HOOK
				rts
:run
				jmp		(CMD_PTR)

OUTPUT_HOOK:	.dw		0
OUTPUT_SINK:	.dw		0

				.end	namespace

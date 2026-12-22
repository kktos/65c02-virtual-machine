/* The shared entry has already selected bank 2. */
				.segment	RUNTIMEAPI
				.namespace	runtimeapi
				.assert	RUNTIME_API_ORG >= aliasfile::INPUT_SAVE+PAGE_SIZE, "the API overlaps the alias input save page"

/** Dispatches the call with the original LC bank indicated by Y's high bit. */
				.proc	DISPATCHAPI
STACK				.equ	$0100
SELECTOR_OFFSET		.equ	1			; offsets from the JSR return address
OPERAND_SIZE		.equ	3			; selector byte and parameter pointer

ENTRY:
					tsx
					phy
					lda		STACK+1,x
					sta		TMP
					lda		STACK+2,x
					sta		TMP+1
					cld
					clc
					lda		TMP
					adc		#OPERAND_SIZE
					sta		STACK+1,x
					bcc		:selector
					inc		STACK+2,x
:selector
					ldy		#SELECTOR_OFFSET
					lda		(TMP),y
					cmp		#(FUNCTIONS_END-FUNCTIONS)/2
					bcs		:invalid
					asl		a
					tax
					iny
					lda		(TMP),y
					sta		TP
					iny
					lda		(TMP),y
					sta		TP+1
					jsr		:invoke
:return
					ply
					bmi		:done
					jmp		runtime::MLIRETURNBANK1
:done
					rts
:invalid
					lda		#BasicRuntimeError::BadCall
					sec
					bra		:return
:invoke
					jmp		(FUNCTIONS,x)
FUNCTIONS:
					.dw		LISTTEXT
FUNCTIONS_END:
				.end	proc

/**
 * Lists a main-RAM program to a main-RAM sink.
 * @in TP - Pointer to BasicListTextParams in the caller's RAM mapping.
 * @out C,A - Clear and zero on success, or set and a BasicRuntimeError on failure.
 */
LISTTEXT:
				lda		(TP)
				cmp		#BASIC_LIST_TEXT_PARAM_COUNT
				bne		:badcount
				ldy		#BasicListTextParams.Program
				lda		(TP),y
				sta		HDR
				iny
				lda		(TP),y
				sta		HDR+1
				lda		sys::CSW
				pha
				lda		sys::CSW+1
				pha
				ldy		#BasicListTextParams.Sink
				lda		(TP),y
				sta		sys::CSW
				iny
				lda		(TP),y
				sta		sys::CSW+1
				lda		io::RDRAMRD
				pha
				lda		io::RDRAMWRT
				pha
				sta		io::RAMRDOFF
				sta		io::RAMWRTOFF
				jsr		lister::LISTRAW
				pla
				bpl		:read
				sta		io::RAMWRTON
:read
				pla
				bpl		:restore
				sta		io::RAMRDON
:restore
				pla
				sta		sys::CSW+1
				pla
				sta		sys::CSW
				lda		#0
				bcc		:done
				lda		#BasicRuntimeError::OutputFull
:done
				rts
:badcount
				lda		#BasicRuntimeError::BadParamCount
				sec
				rts

				.assert	.pc <= aliasfile::OVERLAY, "the API overlaps the alias overlay"
				.end	namespace

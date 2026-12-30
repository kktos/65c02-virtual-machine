				.namespace	errors

				.enum	BasicError {
					InvalidProgram = .size(LoadError), NoProgram, Syntax, Restricted, CannotContinue, ServiceBusy, NoAuxCard, KernelTooOld
					RuntimeImageVersion
				}
				.enum	PathMessage {
					BadPath = BasicError::RuntimeImageVersion+1, NoPath, NoFile
				}

BASIC_SOURCE	.equ	.size(LoadErrorSource)

/* A = BASIC error code, or A/X = error code and its source. */
REPORT_BASIC:
				ldx		#BASIC_SOURCE
REPORT:
				dispatch	KernelService::MarkCommandFailed
				pha
				lda		#'?'
				jsr		sys::COUT
				pla
				cpx		#LoadErrorSource::ProDOS
				bne		:command
				cmp		#prodos::ERR_BADPATH
				beq		:badpath
				cmp		#prodos::ERR_NOPATH
				beq		:nopath
				cmp		#prodos::ERR_NODIR
				beq		:nopath
				cmp		#prodos::ERR_NOFILE
				beq		:nofile
				bra		:code
:command
				cmp		#BasicError::RuntimeImageVersion+1
				bcs		:code
				bra		:print
:badpath
				lda		#PathMessage::BadPath
				bra		:print
:nopath
				lda		#PathMessage::NoPath
				bra		:print
:nofile
				lda		#PathMessage::NoFile
:print
				asl
				tax
				lda		MESSAGES,x
				ldy		MESSAGES+1,x
				jsr		PRINT
				sec
				rts
:code
				pha
				lda		#<MSG_ERROR_CODE
				ldy		#>MSG_ERROR_CODE
				jsr		PRINT
				pla
				jsr		sys::PRBYTE
				jsr		sys::CROUT
				sec
				rts

PRINT:
				sta		CMD_PTR
				sty		CMD_PTR+1
				ldy		#0
:char
				lda		(CMD_PTR),y
				beq		:done
				jsr		sys::COUT
				iny
				bra		:char
:done
				rts

MESSAGES:
				.dw		MSG_SYNTAX, MSG_INVALID_PROGRAM, MSG_LOAD_ADDRESS, MSG_TOO_LARGE, MSG_INVALID_CLAIM
				.dw		MSG_INVALID_PROGRAM, MSG_NO_PROGRAM, MSG_SYNTAX, MSG_RESTRICTED
				.dw		MSG_CANNOT_CONTINUE, MSG_SERVICE_BUSY, MSG_NO_AUX_CARD, MSG_KERNEL_TOO_OLD
				.dw		MSG_RUNTIME_IMAGE_VERSION, MSG_BAD_PATH, MSG_NO_PATH, MSG_NO_FILE

				.assert	.pc-MESSAGES == (PathMessage::NoFile+1)*2, "one message pointer is required for each error"

MSG_SYNTAX:		cline	"SYNTAX ERROR"
MSG_INVALID_PROGRAM:	cline	"NOT AN APPLESOFT2 PROGRAM"
MSG_LOAD_ADDRESS:	cline	"LOADS OUTSIDE ${.hex(AS2_FIRST)}-${.hex(AS2_LIMIT-1)}"
MSG_TOO_LARGE:	cline	"PROGRAM TOO BIG"
MSG_INVALID_CLAIM:	cline	"INVALID IMAGE CLAIM"
MSG_NO_PROGRAM:	cline	"NO PROGRAM"
MSG_RESTRICTED:	cline	"NOT FROM A PROGRAM"
MSG_CANNOT_CONTINUE:	cline	"CAN'T CONTINUE ERROR"
MSG_SERVICE_BUSY:	cline	"SERVICE SLOT ALREADY IN USE"
MSG_NO_AUX_CARD:	cline	"THE AUX LANGUAGE CARD IS NOT THERE"
MSG_KERNEL_TOO_OLD:	cline	"UPDATE ASOFT2.SYSTEM"
MSG_RUNTIME_IMAGE_VERSION:	cline	"BASIC.LC DOES NOT MATCH BASIC"
MSG_BAD_PATH:	cline	"BAD PATHNAME"
MSG_NO_PATH:	cline	"PATH NOT FOUND"
MSG_NO_FILE:	cline	"FILE NOT FOUND"
MSG_ERROR_CODE:	.cstr	"ERROR $"

				.end	namespace

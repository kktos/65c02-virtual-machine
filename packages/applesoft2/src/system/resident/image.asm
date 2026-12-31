				.segment	RESIDENT
				.namespace	resident

/* PATH_DEST holds the caller’s request while PTR is available to the loader and ProDOS. */
LOADIMAGE:
				cpy		#.size(ImageOp)
				bcs		:invalid
				sta		PATH_DEST
				stx		PATH_DEST+1
				sty		IMAGE_OP
				cpy		#ImageOp::Temporary
				beq		:load
				jsr		FIND_IMAGE_CLAIM
				bcs		:invalid
				lda		IMAGE_OP
				cmp		#ImageOp::Resize
				bne		:select
				cpy		#memory::NO_SLOT
				beq		:invalid
				tya
				tax
				ldy		#ImageRequest.Start+1
				lda		(PATH_DEST),y
				cmp		memory::REGIONS.FirstPage,x
				bne		:invalid
				txa
				tay
				sty		memory::REPLACE
				jsr		RESERVE_IMAGE_REQUEST
				bra		:result
:select
				sty		memory::REPLACE
				cmp		#ImageOp::Claim
				beq		:claim
				cmp		#ImageOp::Release
				beq		:release
:load
				jsr		READ_IMAGE_REQUEST
				jmp		memory::CLEAR_REPLACE
:claim
				jsr		RESERVE_IMAGE_REQUEST
				bcs		:result
				jsr		PUBLISH_IMAGE
				bra		:result
:release
				cpy		#memory::NO_SLOT
				beq		:result
				jsr		memory::END_TRANSFER
				jsr		CLEAR_IMAGE_HANDLE
:result
				clv
				jmp		memory::CLEAR_REPLACE
:invalid
				lda		#LoadError::InvalidClaim
:error
				clv
				jmp		KERNEL_LOAD_ERROR

/* Resolve only this invocation's retained MAIN images. A zero handle requests a fresh slot. */
FIND_IMAGE_CLAIM:
				ldy		#ImageRequest.Handle
				lda		(PATH_DEST),y
				pha
				iny
				lda		(PATH_DEST),y
				tax
				pla
				bne		:lookup
				cpx		#0
				bne		:lookup
				ldy		#memory::NO_SLOT
				clc
				rts
:lookup
				ldy		#MemorySpace::Main
				jsr		memory::FIND_OWNED_HANDLE
				bcs		:done
				lda		memory::REGIONS.Flags,y
				and		#MemoryRegionFlag::Image
				bne		:done
				sec
:done
				rts

READ_IMAGE_REQUEST:
				ldy		#ImageRequest.Path+1
				jsr		IMAGE_FIELD_POINTER
				lda		(PTR)
				tay
				beq		:path
				cpy		#prodos::PATHMAX+1
				bcs		:path
:copy
				lda		(PTR),y
				sta		PATHBUF,y
				dey
				bpl		:copy
				prodos::GET_FILE_INFO	INFOPARMS
				bcs		:info
				ldy		#ImageRequest.Types+1
				jsr		IMAGE_FIELD_POINTER
				lda		(PTR)
				tay
				beq		:type
				lda		INFOPARMS.fileType
:match
				cmp		(PTR),y
				beq		:open
				dey
				bne		:match
:type
				lda		#LoadError::NotBinary
				bra		:error
:path
				lda		#LoadError::InvalidPath
:error
				jsr		KERNEL_LOAD_ERROR
				bra		:preflight
:info
				jsr		PRODOS_LOAD_ERROR
				bra		:preflight
:open
				jsr		CHECK_IMAGE_START
				bcs		:address
				jsr		shell::OPEN_IMAGE
				bcs		:preflight
				ldy		#ImageRequest.Start
				lda		INFOPARMS.auxType
				sta		(PATH_DEST),y
				iny
				lda		INFOPARMS.auxType+1
				sta		(PATH_DEST),y
				iny
				lda		READPARMS.request
				sta		(PATH_DEST),y
				iny
				lda		READPARMS.request+1
				sta		(PATH_DEST),y
				jsr		RESERVE_IMAGE_REQUEST
				bcs		:close
				phy
				jsr		TRANSFER_IMAGE
				ply
				bcs		:dirty
				lda		IMAGE_OP
				beq		:temporary
				jmp		PUBLISH_IMAGE
:temporary
				jmp		memory::END_TRANSFER
:dirty
				jsr		memory::END_TRANSFER
				pha
				lda		IMAGE_OP
				beq		:changed
				jsr		CLEAR_IMAGE_HANDLE
:changed
				pla
				bit		:done			; RTS ($60) sets V without touching carry or A/X
:done
				rts
:close
				jsr		shell::REJECT_IMAGE
:preflight
				clv
				rts
:address
				lda		#LoadError::AddressOutOfRange
				bra		:error

/* A fixed image may start at any byte in its caller's window and in allocatable MAIN. */
CHECK_IMAGE_START:
				ldy		#ImageRequest.First
				lda		INFOPARMS.auxType
				cmp		(PATH_DEST),y
				iny
				lda		INFOPARMS.auxType+1
				sbc		(PATH_DEST),y
				bcc		:bad
				ldy		#ImageRequest.Limit
				lda		INFOPARMS.auxType
				cmp		(PATH_DEST),y
				iny
				lda		INFOPARMS.auxType+1
				sbc		(PATH_DEST),y
				bcs		:bad
				lda		INFOPARMS.auxType+1
				cmp		#>BINFIRST
				bcc		:bad
				clc
				rts
:bad
				sec
				rts

/* Check the byte extent, then reserve every page it touches. No previous record is
   replaced until ALLOC_MAIN has checked the complete rounded range. */
RESERVE_IMAGE_REQUEST:
				ldy		#ImageRequest.Start
				lda		(PATH_DEST),y
				sta		INFOPARMS.auxType
				iny
				lda		(PATH_DEST),y
				sta		INFOPARMS.auxType+1
				jsr		CHECK_IMAGE_START
				bcs		:address
				ldy		#ImageRequest.Length
				lda		(PATH_DEST),y
				iny
				ora		(PATH_DEST),y
				beq		:large
				dey
				lda		(PATH_DEST),y
				clc
				adc		INFOPARMS.auxType
				sta		NUM
				iny
				lda		(PATH_DEST),y
				adc		INFOPARMS.auxType+1
				bcs		:large
				ldy		#ImageRequest.Limit+1
				cmp		(PATH_DEST),y
				bcc		:round
				bne		:large
				dey
				tax
				lda		(PATH_DEST),y
				cmp		NUM
				bcc		:large
				txa
:round
				ldx		NUM
				cpx		#1
				adc		#0
				bcs		:large
				sta		LIMITPAGE
				ldx		INFOPARMS.auxType+1
				stx		LOWPAGE
				sec
				sbc		LOWPAGE
				jsr		memory::ALLOC_MAIN
				bcs		:large
				rts
:address
				lda		#LoadError::AddressOutOfRange
				bra		:error
:large
				lda		#LoadError::TooLarge
:error
				jmp		KERNEL_LOAD_ERROR

/* Y is the reserved region, after I/O has finished or for a no-I/O Claim. */
PUBLISH_IMAGE:
				tya
				tax
				ldy		#ImageRequest.Flags
				lda		(PATH_DEST),y
				and		#MemoryRegionFlag::Program
				ora		#MemoryRegionFlag::Image
				sta		memory::REGIONS.Flags,x
				ldy		#ImageRequest.Handle
				lda		memory::REGIONS.Handle,x
				sta		(PATH_DEST),y
				iny
				lda		memory::REGIONS.Handle+1,x
				sta		(PATH_DEST),y
				clc
				rts

CLEAR_IMAGE_HANDLE:
				ldy		#ImageRequest.Handle
				lda		#0
				sta		(PATH_DEST),y
				iny
				sta		(PATH_DEST),y
				rts

IMAGE_FIELD_POINTER:
				lda		(PATH_DEST),y
				sta		PTR+1
				dey
				lda		(PATH_DEST),y
				sta		PTR
				rts

IMAGE_OP:		.db		0

				.end	namespace

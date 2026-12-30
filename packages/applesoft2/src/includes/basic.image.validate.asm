/* Validate the header against the available bytes and reduce Length to its declared extent.
   On success C is clear and CMD_PTR points to the image. A, X and Y are scratch. */
VALIDATE_AS2:
				lda		IMAGE.Length+1
				bne		:signature
				lda		IMAGE.Length
				cmp		#.size(FastHeader)
				bcc		:bad
:signature
				lda		IMAGE.Start
				sta		CMD_PTR
				lda		IMAGE.Start+1
				sta		CMD_PTR+1
				lda		(CMD_PTR)
				cmp		#MAGIC0
				bne		:bad
				ldy		#FastHeader.Version
				lda		(CMD_PTR),y
				cmp		#MAGIC1
				bne		:bad
				ldy		#FastHeader.End
				lda		(CMD_PTR),y
				sec
				sbc		CMD_PTR
				tax
				iny
				lda		(CMD_PTR),y
				sbc		CMD_PTR+1
				bcc		:bad
				bne		:extent
				cpx		#.size(FastHeader)
				bcc		:bad
:extent
				cmp		IMAGE.Length+1
				bcc		:valid
				bne		:bad
				cpx		IMAGE.Length
				bcc		:valid
				bne		:bad
:valid
				stx		IMAGE.Length
				sta		IMAGE.Length+1
				clc
				rts
:bad
				sec
				rts

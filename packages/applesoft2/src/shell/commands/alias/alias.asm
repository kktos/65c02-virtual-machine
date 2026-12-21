/* ALIAS, ALIAS NAME, ALIAS NAME=COMMAND, and ALIAS -D NAME. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../includes/aliases.defs.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../../build/alias.imports.asm"

WORKPTR			.equ	$06
LIST			.equ	0
SHOW			.equ	1
SET				.equ	2
DELETE			.equ	3
BAD_ARGS		.equ	$53
FLAG_LEN		.equ	2				; -D
SHORT_WRITE		.equ	$27
NOT_FOUND		.equ	prodos::ERR_NOFILE

				.segment	ALIAS { reloc: true }
				.segment	ALIAS
ALIAS:
				stx		WORKPTR
				sty		WORKPTR+1
				ldy		#0
:copy
				lda		(WORKPTR),y
				and		#aliasfile::MASK
				sta		INPUT,y
				iny
				cmp		#aliasfile::CR
				bne		:copy
				jsr		PARSE
				bcs		:done
				jsr		shell::ALIASPATH
				jsr		READFILE
				bcs		:done
				jsr		SCAN
				bcs		:done
				lda		MODE
				cmp		#SET
				beq		:append
				cmp		#DELETE
				bne		:success
				jmp		SAVE
:success
				lda		#0
:done
				rts
:append
				ldy		#0
:entry
				lda		INPUT,y
				jsr		PUTBYTE
				bcs		:done
				iny
				cmp		#aliasfile::CR
				bne		:entry
				jmp		SAVE

PARSE:
				ldy		#0
				atEnd
				beq		:list
				readWord	KEY
				bcs		:bad
				lda		KEY+1
				cmp		#'-'
				bne		:name
				lda		KEY
				cmp		#FLAG_LEN
				bne		:bad
				lda		KEY+2
				cmp		#'D'
				bne		:bad
				lda		(WORKPTR),y
				and		#aliasfile::MASK
				cmp		#' '
				bne		:bad
				lda		#DELETE
				sta		MODE
				readWord	KEY			; the name to delete
				bcs		:bad
:name
				ldx		KEY
				cpx		#prodos::NAME_LEN+1
				bcs		:bad
:check
				lda		KEY,x
				jsr		LETTER
				bcs		:next
				cpx		#1
				beq		:bad			; a name starts with a letter
				cmp		#'.'
				beq		:next
				cmp		#'0'
				bcc		:bad
				cmp		#'9'+1
				bcs		:bad
:next
				dex
				bne		:check
				lda		(WORKPTR),y
				and		#aliasfile::MASK
				cmp		#'='
				beq		:set
				atEnd					; nothing after the name
				bne		:bad
				lda		MODE
				bne		:list
				inc		MODE			; LIST to SHOW
:list
				clc
				rts
:bad
				lda		#BAD_ARGS
				sec
				rts
:set
				lda		MODE
				bne		:bad
				iny
				atEnd
				beq		:bad
				lda		#SET
				sta		MODE
				clc
				rts

/**
 * Reads a length-prefixed word into the KEY buffer.
 * @in Y - Starting offset.
 * @out C - Clear on success; set if there is no word or it exceeds NAME_LEN.
 * @out X - Length of the word.
 * @out A - First character of the word.
 * @out Y - Offset after the last character.
 */
LETTER:
				cmp		#'Z'+1
				bcc		:low
				clc
				rts
:low
				cmp		#'A'
				rts

UPPER:
				cmp		#'a'
				bcc		:done
				cmp		#'z'+1
				bcs		:done
				eor		#'a' ^ 'A'
:done
				rts

READFILE:
				prodos::OPEN	OPENPARMS
				bcc		:open
				cmp		#prodos::ERR_NOFILE
				beq		:finish
				sec
				rts
:open
				inc		EXISTS
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				prodos::READ	READPARMS
				bcc		:close
				cmp		#prodos::EOF_ERROR
				bne		:error
:close
				lda		#0
:error
				jsr		CLOSE
				bcs		:done
:finish
				lda		READPARMS.transferred+1
				cmp		#>aliasfile::CACHE_SIZE
				bcc		:length
				bne		:tooBig
				lda		READPARMS.transferred
				bne		:tooBig
:length
				clc
				lda		READPARMS.transferred
				adc		#<DATA
				sta		ENDAT
				sta		WORKPTR
				lda		READPARMS.transferred+1
				adc		#>DATA
				sta		ENDAT+1
				sta		WORKPTR+1
				lda		#0
				sta		(WORKPTR)		; a sentinel for the name comparison
				clc
:done
				rts
:tooBig
				lda		#prodos::ERR_STORAGE
				sec
				rts

/* Use one CR per nonempty record on edits. For CRLF input the LF is an empty
   record, so it disappears without changing the text of any definition. */
SCAN:
				lda		MODE
				beq		:record
				lda		#NOT_FOUND
				sta		RESULT
:record
				jsr		PEEK
				bcs		:end
				cmp		#aliasfile::CR
				beq		:empty
				cmp		#aliasfile::LF
				beq		:empty
				jsr		MATCH
				bcc		:other
				stz		RESULT
				lda		MODE
				cmp		#SET
				bcs		:skip
				bra		:print
:other
				lda		MODE
				beq		:print
				cmp		#SHOW
				beq		:skip
				bra		:keep
:empty
				jsr		ADVANCE
				bra		:record
:print
				jsr		LINEBYTE
				bcs		:printed
				ora		#aliasfile::HIGH
				jsr		sys::COUT
				bra		:print
:printed
				jsr		sys::CROUT
				bra		:record
:skip
				jsr		LINEBYTE
				bcc		:skip
				bra		:record
:keep
				jsr		LINEBYTE
				bcs		:retained
				jsr		PUTBYTE
				bcc		:keep
				rts
:retained
				lda		#aliasfile::CR
				jsr		PUTBYTE
				bcc		:record
				rts
:end
				lda		MODE
				cmp		#SET
				beq		:ok
				lda		RESULT
				bne		:missing
:ok
				clc
				rts
:missing
				sec
				rts

MATCH:
				ldy		#0
:char
				lda		(WORKPTR),y
				and		#aliasfile::MASK
				cpy		KEY
				beq		:separator
				jsr		UPPER
				cmp		KEY+1,y
				bne		:miss
				iny
				bra		:char
:separator
				cmp		#'='
				beq		:hit
:miss
				clc
				rts
:hit
				sec
				rts

LINEBYTE:
				jsr		PEEK
				bcs		:end
				pha
				jsr		ADVANCE
				pla
				cmp		#aliasfile::LF
				beq		:end
				cmp		#aliasfile::CR
				beq		:end
				clc
				rts
:end
				sec
				rts

PEEK:
				lda		READAT+1
				cmp		ENDAT+1
				bne		:byte
				lda		READAT
				cmp		ENDAT
				beq		:done
:byte
				lda		READAT
				sta		WORKPTR
				lda		READAT+1
				sta		WORKPTR+1
				lda		(WORKPTR)
				and		#aliasfile::MASK
				clc
:done
				rts

ADVANCE:
				inc		READAT
				bne		:done
				inc		READAT+1
:done
				rts

PUTBYTE:
				pha
				lda		WRITEPARMS.request+1
				cmp		#>aliasfile::CACHE_SIZE
				bcs		:full
				lda		WRITEAT
				sta		WORKPTR
				lda		WRITEAT+1
				sta		WORKPTR+1
				pla
				sta		(WORKPTR)
				inc		WRITEAT
				bne		:length
				inc		WRITEAT+1
:length
				inc		WRITEPARMS.request
				bne		:done
				inc		WRITEPARMS.request+1
:done
				clc
				rts
:full
				pla
				lda		#prodos::ERR_STORAGE
				rts

/* Write and close a sibling file first. If installing it fails, restore the
   original name. Never remove an existing temp or backup owned by another edit. */
SAVE:
				jsr		SIDEPATHS
				prodos::CREATE	CREATEPARMS
				bcs		:done
				prodos::OPEN	TEMPOPEN
				bcs		:cleanup
				lda		TEMPOPEN.refNum
				sta		WRITEPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		WRITEPARMS.request
				ora		WRITEPARMS.request+1
				beq		:close
				prodos::WRITE	WRITEPARMS
				bcs		:close
				lda		WRITEPARMS.transferred
				cmp		WRITEPARMS.request
				bne		:short
				lda		WRITEPARMS.transferred+1
				cmp		WRITEPARMS.request+1
				beq		:success
:short
				lda		#SHORT_WRITE
				bra		:close
:success
				lda		#0
:close
				jsr		CLOSE
				bcs		:cleanup
				lda		EXISTS
				beq		:install
				prodos::RENAME	BACKUP
				bcs		:cleanup
:install
				prodos::RENAME	INSTALL
				bcs		:rollback
				lda		EXISTS
				beq		:done
				prodos::DESTROY	DROPBACKUP
:done
				rts
:rollback
				ldx		EXISTS
				beq		:cleanup
				pha
				prodos::RENAME	RESTORE
				tax
				pla
				cpx		#0
				bne		:restoreFailed
:cleanup
				pha
				prodos::DESTROY	DROPTEMP
				pla
				rts
:restoreFailed
				txa
				rts

CLOSE:
				pha
				prodos::CLOSE	CLOSEPARMS
				tax
				pla
				bne		:error
				txa
				bne		:error
				clc
				rts
:error
				sec
				rts

SIDEPATHS:
				ldy		resident::PATHBUF
:base
				lda		resident::PATHBUF,y
				sta		TEMPPATH,y
				sta		BACKPATH,y
				dey
				bne		:base
				ldy		resident::PATHBUF
				ldx		#0
:suffix
				iny
				lda		TEMPSUFFIX,x
				sta		TEMPPATH,y
				lda		BACKSUFFIX,x
				sta		BACKPATH,y
				inx
				cpx		#.len(".TMP")
				bne		:suffix
				sty		TEMPPATH
				sty		BACKPATH
				rts

OPENPARMS:		.res	prodos::OpenParams { path: resident::PATHBUF, buffer: resident::IOBUF }
READPARMS:		.res	prodos::ReadParams { buffer: DATA, request: aliasfile::CACHE_SIZE+1 }
CLOSEPARMS:		.res	prodos::CloseParams
CREATEPARMS:	.res	prodos::CreateParams { path: TEMPPATH, fileType: prodos::FT_TXT, storageType: prodos::STORAGE_SEEDLING }
TEMPOPEN:		.res	prodos::OpenParams { path: TEMPPATH, buffer: resident::IOBUF }
WRITEPARMS:		.res	prodos::ReadParams { buffer: OUTPUT }
BACKUP:			.res	prodos::RenameParams { oldPath: resident::PATHBUF, newPath: BACKPATH }
INSTALL:		.res	prodos::RenameParams { oldPath: TEMPPATH, newPath: resident::PATHBUF }
RESTORE:		.res	prodos::RenameParams { oldPath: BACKPATH, newPath: resident::PATHBUF }
DROPBACKUP:		.res	prodos::PathParams { path: BACKPATH }
DROPTEMP:		.res	prodos::PathParams { path: TEMPPATH }
TEMPSUFFIX:		.text	".TMP"
BACKSUFFIX:		.text	".BAK"
TEMPPATH:		.res	prodos::PATHMAX+1
BACKPATH:		.res	prodos::PATHMAX+1
KEY				.equ	BACKPATH		; ReadWord's length-prefixed name: free until SAVE builds the backup path
MODE:			.db		LIST
EXISTS:			.db		0
RESULT:			.db		0
READAT:			.dw		DATA
ENDAT:			.dw		0
WRITEAT:		.dw		OUTPUT
INPUT:			.res	$100
DATA:			.res	aliasfile::CACHE_SIZE+1
OUTPUT:			.res	aliasfile::CACHE_SIZE

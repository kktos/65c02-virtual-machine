				.namespace	io

KBD				.equ	$C000			; bit 7 is set while the key is pending
KBDSTRB			.equ	$C010			; clears the keyboard strobe

MIXSW			.equ	$C053			; mixed graphics and text
PAGE1SW			.equ	$C054			; display page 1
LORESSW			.equ	$C056			; low-resolution graphics

CLRALTZP		.equ	$C008			; main zero page, stack and language card
SETALTZP		.equ	$C009			; aux zero page, stack and language card
RDALTZP			.equ	$C016			; bit 7 set with aux zero page selected
ROMRD_RAMWR		.equ	$C081			; read ROM, write bank 2 RAM after two reads
ROMON			.equ	$C082			; read ROM, write-protect language card RAM
LC2ON			.equ	$C083			; read bank 2 RAM, enable writes after two reads
LCON			.equ	$C08B			; read bank 1 RAM, enable writes after two reads

/* ALTZP selects the zero page, stack and language card together. */
				.macro	::useAuxZPLC
					sta		SETALTZP
				.end

				.macro	::useMainZPLC
					sta		CLRALTZP
				.end

/* Two reads of a write-enable switch unlock language-card RAM. */
				.macro	::useROMWithLCWrites
					bit		ROMRD_RAMWR
					bit		ROMRD_RAMWR
				.end

				.macro	::useLCBank2
					bit		LC2ON
					bit		LC2ON
				.end

				.macro	::useLCBank1
					bit		LCON
					bit		LCON
				.end

				.macro	::useROM
					bit		ROMON		; also write-protects language-card RAM
				.end

				.end	namespace

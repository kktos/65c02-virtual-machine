				.namespace	io

KBD				.equ	$C000			; bit 7 is set while the key is pending
KBDSTRB			.equ	$C010			; clears the keyboard strobe
BUTN0			.equ	$C061			; bit 7 is set while Open-Apple is down
BANKSEL			.equ	$C073			; RamWorks auxiliary bank selector (write only)

/* The //e's memory and display switches: a write sets them, the RD* reads give their state in bit 7. */
STORE80OFF		.equ	$C000			; PAGE2 flips the display page
STORE80ON		.equ	$C001			; PAGE2 selects main or aux text page memory instead, whatever RAMRD/RAMWRT say
RAMRDOFF		.equ	$C002			; read main RAM ($0200-$BFFF)
RAMRDON			.equ	$C003			; read aux RAM
RAMWRTOFF		.equ	$C004			; write main RAM
RAMWRTON		.equ	$C005			; write aux RAM
ALTCHAROFF		.equ	$C00E			; primary character set (flashing)
ALTCHARON		.equ	$C00F			; alternate character set (inverse lower case, MouseText)
RD80STORE		.equ	$C018
RDALTCHAR		.equ	$C01E
RD80VID			.equ	$C01F			; the 80-column display
PAGE2OFF		.equ	$C054			; with 80STORE: the main text page
PAGE2ON			.equ	$C055			; with 80STORE: the aux text page

MIXSW			.equ	$C053			; mixed graphics and text
PAGE1SW			.equ	$C054			; display page 1
LORESSW			.equ	$C056			; low-resolution graphics

CLRALTZP		.equ	$C008			; main zero page, stack and language card
SETALTZP		.equ	$C009			; aux zero page, stack and language card
RDALTZP			.equ	$C016			; bit 7 set with aux zero page selected
RDLCBANK2		.equ	$C011			; bit 7 set with language-card bank 2 selected
RDRAMRD			.equ	$C013			; bit 7 set with aux RAM reads
RDRAMWRT		.equ	$C014			; bit 7 set with aux RAM writes
LC2READ			.equ	$C080			; read bank 2 RAM, disable LC writes
ROMRD_RAMWR		.equ	$C081			; read ROM, write bank 2 RAM after two reads
ROMON			.equ	$C082			; read ROM, write-protect language card RAM
LC2ON			.equ	$C083			; read bank 2 RAM, enable writes after two reads
LC1READ			.equ	$C088			; read bank 1 RAM, disable LC writes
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

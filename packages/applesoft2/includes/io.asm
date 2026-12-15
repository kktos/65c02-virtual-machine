				.namespace	io

KBD				.equ	$C000			; bit 7 is set while the key is pending
KBDSTRB			.equ	$C010			; clears the keyboard strobe

MIXSW			.equ	$C053			; mixed graphics and text
PAGE1SW			.equ	$C054			; display page 1
LORESSW			.equ	$C056			; low-resolution graphics

CLRALTZP		.equ	$C008			; main zero page, stack and language card
SETALTZP		.equ	$C009			; aux zero page, stack and language card
ROMRD_RAMWR		.equ	$C081			; read ROM, write bank 2 RAM after two reads
ROMON			.equ	$C082			; read ROM, write-protect language card RAM
LC2ON			.equ	$C083			; read bank 2 RAM, enable writes after two reads
LCON			.equ	$C08B			; read bank 1 RAM, enable writes after two reads

				.end	namespace

				.once
MODE_LIST		.equ	1
MODE_CONT		.equ	2

; BASIC's service ids (the commands' range, $01-$7F): the handlers that live in its relocatable image. The ROM and
; runtime routines are reached by callTo instead. Machine-code extensions call Workspace for workspace lookup.
				.enum	Service {
						Workspace = 1, RomGet, CallMain
				}

; Y selectors for the BASIC workspace handler.
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }

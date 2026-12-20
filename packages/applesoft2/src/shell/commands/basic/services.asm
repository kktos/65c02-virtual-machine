				.once
MODE_LIST		.equ	1
MODE_DIRECT		.equ	2

; BASIC's service slots. Machine-code extensions use $12 for workspace lookup.
				.enum	Service {
					HGR1 = 0, HGR2, HPOSN, HPLOT0, HGLIN, DRAW0, XDRAW0,
					LOG, SQR, EXP, RND, COS, SIN, TAN, ATN, FOUT,
					ListFout, List, Workspace = $12, RomGet, ListCout, ListSyntax
				}

; Y selectors for the BASIC workspace handler.
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }

				.once
MODE_LIST		.equ	1
MODE_DIRECT		.equ	2

; Machine-code extensions use $12 for workspace lookup.
				.enum	Service {
					HGR1 = 0, HGR2, HPOSN, HPLOT0, HGLIN, DRAW0, XDRAW0,
					LOG, SQR, EXP, RND, COS, SIN, TAN, ATN, FOUT,
					ListFout, List, Workspace = $12, RomGet
				}

; Y selectors for Service::Workspace. Keep their order in the address table in resident/resident.asm.
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }

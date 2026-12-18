; XDRAW n [AT x,y]: DRAW's, exclusive-or.

S_XDRAW:
				ldx		#<XDRAW0
				ldy		#>XDRAW0
				jmp		DRAWSHAPE

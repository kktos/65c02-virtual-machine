				.once
; The fast form's markers and DATA record tags (docs/APPLESOFT2.md, The fast form): shared by the runtime, the lister
; and EDIT's compiler, which includes this file without the runtime's other definitions.

; Fast-form operands. The direct ATOM range ends at StringVar.
; Keep the slot markers from RealVar through FnName in declaration class order.
				.enum	FastMarker
					Int8 = $EC
					Hex8
					Int16
					Hex16
					RealLiteral
					StringLiteral
					RealVar
					IntVar
					StringVar
					RealArray
					IntArray
					StringArray
					FnName
					ExtendedVar
				.end

; Fast-form DATA record tags shared by READ and LIST.
				.enum	DataItemKind
					End = 0
					Empty
					Text
					Overflow
					Invalid
					Byte = $EB
					Real = $ED
					String = $F5
				.end

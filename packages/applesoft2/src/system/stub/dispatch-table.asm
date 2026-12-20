/* Global slots, initially empty. Each occupied slot belongs to a command invocation or the shell (owner zero). */
				.struct	ServiceEntry {
					Target			.word
					Flags			.byte
					Owner			.byte
				}

				.assert	.size(ServiceEntry) == 4, "the dispatcher scales selectors by four"
CURRENT_OWNER:	.db		0
DISPATCHTABLE:	.ds		SERVICE_COUNT*.size(ServiceEntry)
				.assert	SERVICE_COUNT*.size(ServiceEntry) < $100, "service offsets and table size must fit in X"

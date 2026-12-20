/* The installer copies the table with the shell's services owned by zero.
   Commands can claim the empty slots for the lifetime of their invocation. */
				.struct	ServiceEntry {
					Target			.word
					Flags			.byte
					Owner			.byte
				}

				.assert	.size(ServiceEntry) == 4, "the dispatcher scales selectors by four"

CURRENT_OWNER:	.db		0

				.assert	ShellService::ReadPath == ShellService::Usage+3, "the shell services are adjacent in the table"

DISPATCHTABLE:	.ds		ShellService::Usage*.size(ServiceEntry)
				.res	ServiceEntry { Target: shell::USAGE, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::AT_END, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::READ_INT, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::READ_PATH, Flags: MAP_KEEP }

				.ds		(SERVICE_COUNT-ShellService::ReadPath-1)*.size(ServiceEntry)

				.assert	SERVICE_COUNT*.size(ServiceEntry) < $100, "service offsets and table size must fit in X"

/* The installer copies the table with the shell's services owned by zero.
   Commands can claim the empty slots for the lifetime of their invocation. */
				.struct	ServiceEntry {
					Target			.word
					Flags			.byte
					Owner			.byte
				}

CURRENT_OWNER:	.db		0

DISPATCHTABLE:	.ds		ShellService::Usage*.size(ServiceEntry)
				.res	ServiceEntry { Target: shell::USAGE, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::AT_END, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::READ_INT, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::READ_PATH, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: shell::READ_WORD, Flags: MAP_KEEP }
				.assert	.pc-DISPATCHTABLE == KernelService::LoadProgram*.size(ServiceEntry)
				.res	ServiceEntry { Target: resident::LOADPROGRAM, Flags: MAP_KEEP }
				.res	ServiceEntry { Target: resident::MARK_COMMAND_FAILED, Flags: MAP_KEEP }

				.assert	.pc-DISPATCHTABLE == ShellService::Execute*.size(ServiceEntry)
				.res	ServiceEntry { Target: shell::EXECUTE_LINE, Flags: MAP_KEEP }

				.ds		(SERVICE_COUNT-ShellService::Execute-1)*.size(ServiceEntry)

				.assert	SERVICE_COUNT*.size(ServiceEntry) < $100, "service offsets and table size must fit in X"

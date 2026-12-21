/* The installer copies the table with the shell's services owned by zero.
   Commands can claim the empty slots for the lifetime of their invocation. The types are in stub.intf.asm. */
CURRENT_OWNER:	.db		0

/* The id of each slot, in the order of the table below, and 0 for a free one: the dispatcher looks for the id here and
   takes the row at the same index. */
IDS:			.db		ShellService::Usage, ShellService::AtEnd, ShellService::ReadInt, ShellService::ReadPath
				.db		ShellService::ReadWord, KernelService::LoadProgram, KernelService::MarkCommandFailed
				.db		ShellService::Execute, ShellService::PrintNumber, ShellService::Call
				.assert	.pc-IDS == SHELL_SERVICES
				.ds		COMMAND_SERVICES
				.assert	.pc-IDS == SERVICE_COUNT
				.assert	ServiceTable.Free == SHELL_SERVICES*.size(ServiceEntry)
				.assert	.size(ServiceTable) == SERVICE_COUNT*.size(ServiceEntry), "SERVICE_COUNT must match the table"

DISPATCHTABLE:	.res	ServiceTable {
					Usage:			{ Target: shell::USAGE, Flags: MAP_KEEP },
					AtEnd:			{ Target: shell::AT_END, Flags: MAP_KEEP },
					ReadInt:		{ Target: shell::READ_INT, Flags: MAP_KEEP },
					ReadPath:		{ Target: shell::READ_PATH, Flags: MAP_KEEP },
					ReadWord:		{ Target: shell::READ_WORD, Flags: MAP_KEEP },
					LoadProgram:	{ Target: resident::LOADPROGRAM, Flags: MAP_KEEP },
					MarkFailed:		{ Target: resident::MARK_COMMAND_FAILED, Flags: MAP_KEEP },
					Execute:		{ Target: shell::EXECUTE_LINE, Flags: MAP_KEEP },
					PrintNumber:	{ Target: shell::PRINT_NUMBER, Flags: MAP_KEEP }
				}

				.assert	SERVICE_COUNT*.size(ServiceEntry) < $100, "service offsets and table size must fit in X"

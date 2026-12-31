/* The installer copies the table with the shell's services owned by zero.
   Commands can claim the free slots for the lifetime of their invocation. The types are in stub.intf.asm. */
CURRENT_OWNER:	.db		0

/* The table and IDS share the stub's data page with its variables and, at the page's end, the pending input or the
   command name (see stub.data.asm): the slots that fit are 5 bytes each, a row and an id. */
MAX_SERVICE_COUNT	.equ	28

/* The id of each slot is in IDS and its row in DISPATCHTABLE, at the same index: the dispatcher looks for the id and takes
   the row. A service is declared once with the service macro, which emits the row and records the id, so the two
   cannot drift. IDS follows the rows. The slots left come last, free, with a zero id: serviceCount counts them down. */
SERVICE_IDS		=		[]
serviceCount	=		MAX_SERVICE_COUNT

/**
 * Declares a service of the shell or the kernel: appends its row to the table and its id to IDS.
 * @param id - The service's id (a ShellService or KernelService member).
 * @param handler - Its handler, or 0 when the dispatcher fills it in (ShellService::Call).
 * @param mapping - The MAP_* bank it runs in.
 */
				.macro	service id, handler, mapping
					.res	ServiceEntry { Target: handler, Flags: mapping }
					.let	SERVICE_IDS = .push(SERVICE_IDS, id)
					.let	serviceCount = serviceCount-1
				.end

DISPATCHTABLE:
DISPATCH_ROW	.equ	DISPATCHTABLE as ServiceEntry
				service	ShellService::Usage, shell::USAGE, MAP_KEEP
				service	ShellService::AtEnd, shell::AT_END, MAP_KEEP
				service	ShellService::ReadInt, shell::READ_INT, MAP_KEEP
				service	ShellService::ReadPath, shell::READ_PATH, MAP_KEEP
				service	ShellService::ReadWord, shell::READ_WORD, MAP_KEEP
				service	ShellService::Execute, shell::EXECUTE_LINE, MAP_KEEP
				service	ShellService::PrintNumber, shell::PRINT_NUMBER, MAP_KEEP
				service	ShellService::BinDir, shell::BIN_DIR, MAP_KEEP
				service	KernelService::LoadImage, resident::LOADIMAGE, MAP_KEEP
				service	KernelService::MarkCommandFailed, resident::MARK_COMMAND_FAILED, MAP_KEEP
				service	KernelService::GetComponent, resident::GET_COMPONENT, MAP_KEEP
				service	KernelService::SetComponent, resident::SET_COMPONENT, MAP_KEEP
				service	KernelService::GetRamInfo, resident::GET_RAM_INFO, MAP_KEEP
				service	KernelService::Memory, memory::SERVICE, MAP_KEEP

/* The dispatcher fills this row from the inline operands of ShellService::Call. */
CALL_ENTRY:
				service	ShellService::Call, 0, MAP_KEEP

				; The shell's and the kernel's services
				; the slots left are for the services the commands register.
				.const	SHELL_SERVICES = .len(SERVICE_IDS)

				.assert	serviceCount >= 0, "more services than MAX_SERVICE_COUNT slots"

				.ds		serviceCount*.size(ServiceEntry)

IDS:			.db		... SERVICE_IDS
				.ds		serviceCount

				.assert	.pc-IDS == MAX_SERVICE_COUNT
				.assert	IDS-DISPATCHTABLE == MAX_SERVICE_COUNT*.size(ServiceEntry)
				.assert	MAX_SERVICE_COUNT*.size(ServiceEntry) < $100, "service offsets and table size must fit in X"


MSGSERVICEBUSY:	cline	"SERVICE SLOT ALREADY IN USE"

/* RUN is also available to the program's DOS hook for chaining. PR# is the shell's own routine (the hook finds the shell's entry first). */
COMMANDS:
CMD_RUN:		command	"RUN", RUN
CMD_PRNUM:		command	"PR#", shell::PRNUM
BASICONLY:
CMD_LOAD:		command	"LOAD", LOAD
CMD_LIST:		command	"LIST", LIST
CMD_HELP:		command	"HELP", HELP
CMD_SHELL:		command	"SHELL", SHELLCOMMAND
CMD_CONT:		command	"CONT", CONT
CMD_EXIT:		command	"EXIT", LEAVEBASIC
CMD_QUIT:		command	"QUIT", LEAVEBASIC
COMMANDS_END:
				.db		resident::NUL

MSGHELP:		helpentry	CMD_LOAD-COMMANDS, ' "PATH"'
				helpentry	CMD_RUN-COMMANDS, ' ["PATH"]'
				helpentry	CMD_CONT-COMMANDS, ""
				helpentry	CMD_LIST-COMMANDS, " [FIRST-LAST]"
				helpentry	CMD_PRNUM-COMMANDS, " SLOT"
				helpentry	CMD_SHELL-COMMANDS, " COMMAND"
				helpentry	CMD_HELP-COMMANDS, ""
				helpentry	CMD_EXIT-COMMANDS, ""
				helpentry	CMD_QUIT-COMMANDS, ""
				helpentry	COMMANDS_END-COMMANDS, ""

BASICEXIT:		.db		0
ALIASTRIED:		.db		0
MSGCANTCONT:	cline	"CAN'T CONTINUE ERROR"
				.if		VM_MEMORY_MAP {
MAP_WORKSPACE:		.cstr	"BASIC Workspace"
MAP_EXPR_STACK:		.cstr	"BASIC Expr Stack"
MAP_CTRL_STACK:		.cstr	"BASIC Ctrl Stack"
				}

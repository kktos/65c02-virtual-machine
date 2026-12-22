
/* RUN is also available to the legacy Ctrl-D hook for chaining. */
COMMANDS:
CMD_RUN:		command	"RUN", RUN
CMD_PRNUM:		command	"PR#", FORWARD_LINE
BASICONLY:
CMD_LOAD:		command	"LOAD", LOAD
CMD_LIST:		command	"LIST", LIST
CMD_EDIT:		command	"EDIT", EDITCOMMAND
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
				helpentry	CMD_EDIT-COMMANDS, ""
				helpentry	CMD_PRNUM-COMMANDS, " SLOT"
				helpentry	CMD_SHELL-COMMANDS, " COMMAND"
				helpentry	CMD_HELP-COMMANDS, ""
				helpentry	CMD_EXIT-COMMANDS, ""
				helpentry	CMD_QUIT-COMMANDS, ""
				helpentry	COMMANDS_END-COMMANDS, ""

BASICEXIT:		.db		0
				.if		VM_MEMORY_MAP {
MAP_WORKSPACE:		.cstr	"BASIC Workspace"
MAP_EXPR_STACK:		.cstr	"BASIC Expr Stack"
MAP_CTRL_STACK:		.cstr	"BASIC Ctrl Stack"
				}

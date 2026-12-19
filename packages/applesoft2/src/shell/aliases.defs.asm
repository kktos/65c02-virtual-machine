				.namespace	aliasfile
NAME			.equ	"ALIASES"
CACHE			.equ	$D700
CACHE_SIZE		.equ	$400
				.const	INPUT_SAVE = CACHE+CACHE_SIZE
OVERLAY			.equ	$DD00
OVERLAY_PAGES	.equ	2
COLD			.equ	0
EMPTY			.equ	1
READY			.equ	$80
MASK			.equ	$7F
HIGH			.equ	$80
LF				.equ	$0A
CR				.equ	$0D
				.end	namespace

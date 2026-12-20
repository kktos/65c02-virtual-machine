/* The disk-loaded command prompt for compiled BASIC programs.
   The runtime calls into this image while the BASIC command is active. */

				.namespace	cli

				.include	"cli.segments.asm"

				.segment	BASIC
				.include	"relocator.asm"
				.include	"basic.asm"
				.include	"errors.asm"

BASICEND:

				.end	namespace

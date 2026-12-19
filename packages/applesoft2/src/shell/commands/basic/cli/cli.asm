/* The disk-loaded BASIC prompt, immediate compiler, and program commands.
   The runtime calls into this image while the BASIC command is active. */

				.namespace	cli

				.include	"cli.segments.asm"
				.include	"basic.asm"
				.include	"relocator.asm"

				.end	namespace

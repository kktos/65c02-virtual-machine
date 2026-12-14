// The mini-assembler's listings (examples/**/*.asm): console input, its first command `ASM <address>`, then the lines
// it assembles and its terminator, maybe followed by other commands (300G). A file dropped on the app runs as one.

/** A file named as a listing: .asm, whatever its case */
export const isAsmFileName = (name: string) => /\.asm$/i.test(name);

/** Its first command, blank lines and comments (`;`) skipped, is ASM with an address */
export function isAsmListing(text: string) {
	const first = text
		.split(/\r?\n/)
		.map((line) => line.trim())
		.find((line) => line && !line.startsWith(";"));
	return !!first && /^asm\s+\S/i.test(first);
}

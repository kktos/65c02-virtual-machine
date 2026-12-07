// The disk editor's viewers an Apple II file fits, by its ProDOS type (the common ground of the Apple file
// systems: DOS 3.3 and Pascal types map to it). Best first; undefined: a type that says nothing, all of them.

/** A hi-res page: 8K ($1FF8 when the screen holes at the end aren't saved), loaded at page 1 or 2 */
const isHgrPicture = (address: number, length: number) =>
	(address === 0x2000 || address === 0x4000) && length >= 0x1ff8 && length <= 0x2000;

export function appleFileViewers(fileType: number, auxType: number, length: number): string[] | undefined {
	switch (fileType) {
		case 0xfc: // BAS
			return ["applesoft"];
		case 0x06: // BIN
			return isHgrPicture(auxType, length) ? ["hgr", "disasm"] : ["disasm", "hgr"];
		case 0x08: // FOT: a picture
			return ["hgr"];
		case 0xff: // SYS
		case 0xfe: // REL
			return ["disasm"];
		case 0x03: // PTX: Pascal text
		case 0x04: // TXT
		case 0xfa: // INT: Integer BASIC
		case 0xfd: // VAR: Applesoft variables
			return [];
		default:
			return undefined;
	}
}

/** A DOS 3.3 type as ProDOS has it (`toProdosFile`) */
export const DOS33_TO_PRODOS: Record<string, number> = { B: 0x06, A: 0xfc, I: 0xfa, T: 0x04, R: 0xfe };

export const formatAddress = (addr: number, sep = ":") => {
	const bank = ((addr >> 16) & 0xff).toString(16).toUpperCase().padStart(2, "0");
	const offset = (addr & 0xffff).toString(16).toUpperCase().padStart(4, "0");
	return `$${bank}${sep}${offset}`;
};

export function toHex(v: number | undefined, pad = 2) {
	return (v ?? 0).toString(16).toUpperCase().padStart(pad, "0");
}

const HEX_PREFIX = new RegExp("^(0x|\\$)");
/** `bank:offset` ($1:D000): the bank, the 16-bit offset */
const BANKED_ADDRESS = /^([0-9a-f]{1,2}):([0-9a-f]{1,4})$/i;
const BANK_SHIFT = 16;

/** A hex address, with or without `$` / `0x`: linear (`1D000`) or with its bank (`1:D000`); NaN when it is neither */
export function parseHexValue(value: string) {
	const hexVal = value.replace(HEX_PREFIX, "");
	const banked = BANKED_ADDRESS.exec(hexVal);
	if (banked) return (parseInt(banked[1] as string, 16) << BANK_SHIFT) | parseInt(banked[2] as string, 16);
	return parseInt(hexVal, 16);
}

export function hexDump(
	addr: number,
	bytes: Uint8Array,
	options?: {
		bytesPerLine?: number;
		formatAddr?: (addr: number) => string;
		highlight?: { start: number; length: number };
	},
) {
	const output: string[] = [];

	const formatAddrFn = options?.formatAddr ?? formatAddress;
	const bytesPerLine = options?.bytesPerLine ?? 16;
	const len = bytes.length;
	const highlight = options?.highlight;
	const highlightEnd = highlight ? highlight.start + highlight.length : -1;

	for (let i = 0; i < len; i += bytesPerLine) {
		const chunk = bytes.subarray(i, i + bytesPerLine);
		const hexParts: string[] = [];
		const asciiParts: string[] = [];

		for (let j = 0; j < chunk.length; j++) {
			let byte = chunk[j];
			const currentAddr = addr + i + j;
			const isHighlighted = highlight && currentAddr >= highlight.start && currentAddr < highlightEnd;

			const hex = toHex(byte, 2);
			hexParts.push(isHighlighted ? `**${hex}**` : hex);

			byte = byte & 0x7f;
			const char = byte >= 32 && byte <= 126 ? String.fromCharCode(byte) : ".";
			asciiParts.push(isHighlighted ? `**${char}**` : char.replace(/(\*|~|#|>|-|`|_)/g, "\\$1"));
		}

		const hexString = hexParts.join(" ").replaceAll("** **", " ");
		const asciiString = asciiParts.join("").replaceAll("****", "");
		const padding = "".padStart((bytesPerLine - hexParts.length) * 3, "\u00a0\u00a0\u00a0");
		output.push(`${formatAddrFn(addr + i)}:&nbsp;${hexString}&nbsp;&nbsp;${padding}${asciiString}`);
	}
	return output.join("<br/>");
}

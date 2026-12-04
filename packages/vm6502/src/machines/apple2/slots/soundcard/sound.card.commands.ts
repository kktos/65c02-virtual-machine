// The sound card's command list (docs/apple2/SOUNDCARD.md): commands in the //e's memory, read by DMA from CMD when
// the 6502 writes GO, run one after the other until END, as the video card's. UPLOAD copies the //e's memory to the
// sample RAM.

import { SAMPLE_RAM_SIZE } from "./sound.card.regs";

// oxfmt-ignore
export const SoundCardCmd = {
	/** The end of the list */
	END:    0x00,
	/** The //e's memory to the sample RAM: the sample RAM's address (3 bytes, 20 bits), the //e's address, the length (0: 64K) */
	UPLOAD: 0x01,
} as const;

/** STATUS' error code (bits 0-3): the bad command's own, $E and $F the list's */
// oxfmt-ignore
export const SoundCardError = {
	NONE:   0x0,
	/** No END in 64K bytes (CMD: the list's start, where it came back to) */
	NO_END: 0xe,
	/** An unknown opcode */
	OPCODE: 0xf,
} as const;

/** Each command's parameters' size, in bytes (the opcode not counted) */
const PARAMS_SIZE: Record<number, number> = {
	[SoundCardCmd.UPLOAD]: 7,
};

/** What the commands act on */
export interface SoundCommandTarget {
	readonly sampleRam: Uint8Array;
}

type ListResult = { bytesRead: number; error: number; at: number };
type Dma = (address: number) => number;

/** Runs the list at `address`; the bytes read by DMA (the 6502's halted cycles), the error and the bad command's address */
export function runSoundCommandList(
	card: SoundCommandTarget,
	read: (address: number) => number,
	address: number,
): ListResult {
	let bytesRead = 0;
	const dma: Dma = (at) => {
		bytesRead++;
		return read(at & 0xffff);
	};
	let listRead = 0;
	const next = () => dma(address + listRead++);
	// A list is no longer than the 6502's memory
	while (listRead < 0x10000) {
		const at = (address + listRead) & 0xffff;
		const opcode = next();
		if (opcode === SoundCardCmd.END) return { bytesRead, error: SoundCardError.NONE, at };
		const size = PARAMS_SIZE[opcode];
		if (size === undefined) return { bytesRead, error: SoundCardError.OPCODE, at };
		const params = Array.from({ length: size }, next);
		const error = runCommand(card, dma, opcode, params);
		if (error) return { bytesRead, error, at };
	}
	return { bytesRead, error: SoundCardError.NO_END, at: address & 0xffff };
}

const word = (params: number[], at: number) => params[at]! | (params[at + 1]! << 8);
/** A sample RAM address: 3 bytes, low first, 20 bits */
const ramAddress = (params: number[], at: number) =>
	(word(params, at) | (params[at + 2]! << 16)) & (SAMPLE_RAM_SIZE - 1);

/** A bad parameter's SoundCardError, the command's own; NONE: the command ran */
function runCommand(card: SoundCommandTarget, dma: Dma, opcode: number, params: number[]): number {
	switch (opcode) {
		case SoundCardCmd.UPLOAD: {
			const to = ramAddress(params, 0);
			const from = word(params, 3);
			const length = word(params, 5) || 0x10000;
			for (let index = 0; index < length; index++)
				card.sampleRam[(to + index) & (SAMPLE_RAM_SIZE - 1)] = dma(from + index);
			return SoundCardError.NONE;
		}
	}
	return SoundCardError.OPCODE;
}

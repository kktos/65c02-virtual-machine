// The sound card's command list (docs/apple2/SOUNDCARD.md): commands in the //e's memory, read by DMA from CMD when
// the 6502 writes GO, run one after the other until END, as the video card's. UPLOAD copies the //e's memory to the
// sample RAM. SAMPLE defines a sample, PLAY starts a voice on one, SET changes a playing voice, STOP stops voices
// (sound.card.voices.ts). MIXER sets the output's levels and the AYs' channels' pans.

import { SAMPLE_RAM_SIZE } from "./sound.card.regs";
import {
	MAX_VOLUME,
	PlayFlag,
	SampleFormat,
	SetField,
	toRate,
	type Voice,
	VOICE_COUNT,
	type Voices,
} from "./sound.card.voices";

// oxfmt-ignore
export const SoundCardCmd = {
	/** The end of the list */
	END:    0x00,
	/** The //e's memory to the sample RAM: the sample RAM's address (3 bytes, 20 bits), the //e's address, the length (0: 64K) */
	UPLOAD: 0x01,
	/**
	 * A sample: its number (0-255); its address (3 bytes), length, loop start, loop length (3 bytes each, in frames;
	 * the loop's length 0, no loop), format (SampleFormat)
	 */
	SAMPLE: 0x02,
	/**
	 * A voice plays a sample: the voice (0-31), the sample; the rate (16 bits), volume (0-64), pan, flags (PlayFlag);
	 * the frame it starts at (3 bytes: a MOD's 9xx; past its end, it ends at once)
	 */
	PLAY:   0x03,
	/** A voice's rate, volume or pan, without restarting it: the voice, which (SetField); the rate (16 bits), volume, pan */
	SET:    0x04,
	/** Voices stopped: 32 bits, bit n voice n */
	STOP:   0x05,
	/** The output: the master, AYs' and voices' levels (0-255); each AY channel's pan (A, B, C of the first, then the second's) */
	MIXER:  0x06,
} as const;

/** The card's output: the levels, 255 full (MIXER_FULL); the AYs' channels' pans */
export type Mixer = { master: number; ays: number; voices: number; pans: number[] };

/** MIXER's level at full */
export const MIXER_FULL = 255;

/** STATUS' error code (bits 0-3): the bad command's own, $E and $F the list's */
// oxfmt-ignore
export const SoundCardError = {
	NONE:   0x0,
	/** No END in 64K bytes (CMD: the list's start, where it came back to) */
	NO_END: 0xe,
	/** An unknown opcode */
	OPCODE: 0xf,
	SAMPLE: {
		/** The format's bits other than 0-1 and 7 set, or bits 0-1 3 */
		FORMAT: 0x1,
		/** The loop past the sample's end */
		LOOP:   0x2,
	},
	PLAY: {
		/** The voice 32 or more */
		VOICE:  0x1,
		/** The volume over 64 */
		VOLUME: 0x2,
		/** The flags' bits other than 0 (PERIOD) set */
		FLAGS:  0x3,
		/** The rate (or the period) 0 */
		RATE:   0x4,
	},
	SET: {
		VOICE:  0x1,
		VOLUME: 0x2,
		/** Which's bits other than 0-3 set */
		FIELDS: 0x3,
		/** With RATE, the rate (or the period) 0 */
		RATE:   0x4,
	},
} as const;

/** Each command's parameters' size, in bytes (the opcode not counted) */
const PARAMS_SIZE: Record<number, number> = {
	[SoundCardCmd.UPLOAD]: 7,
	[SoundCardCmd.SAMPLE]: 14,
	[SoundCardCmd.PLAY]: 10,
	[SoundCardCmd.SET]: 6,
	[SoundCardCmd.STOP]: 4,
	[SoundCardCmd.MIXER]: 9,
};

/** What the commands act on */
export interface SoundCommandTarget {
	readonly sampleRam: Uint8Array;
	readonly voices: Voices;
	readonly mixer: Mixer;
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
/** 3 bytes, low first */
const triple = (params: number[], at: number) => word(params, at) | (params[at + 2]! << 16);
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
		case SoundCardCmd.SAMPLE: {
			const format = params[13]!;
			if (format & ~(SampleFormat.FORMAT | SampleFormat.PING_PONG) || (format & SampleFormat.FORMAT) === 3)
				return SoundCardError.SAMPLE.FORMAT;
			const length = triple(params, 4);
			const loopStart = triple(params, 7);
			const loopLength = triple(params, 10);
			if (loopLength && loopStart + loopLength > length) return SoundCardError.SAMPLE.LOOP;
			card.voices.define(params[0]!, { address: ramAddress(params, 1), length, loopStart, loopLength, format });
			return SoundCardError.NONE;
		}
		case SoundCardCmd.PLAY: {
			const [voice, sample] = params as [number, number];
			const rate = word(params, 2);
			const [volume, pan, flags] = params.slice(4) as [number, number, number];
			if (voice >= VOICE_COUNT) return SoundCardError.PLAY.VOICE;
			if (volume > MAX_VOLUME) return SoundCardError.PLAY.VOLUME;
			if (flags & ~PlayFlag.PERIOD) return SoundCardError.PLAY.FLAGS;
			if (rate === 0) return SoundCardError.PLAY.RATE;
			const rateHz = toRate(rate, (flags & PlayFlag.PERIOD) !== 0);
			card.voices.play(voice, sample, rateHz, volume, pan, triple(params, 7));
			return SoundCardError.NONE;
		}
		case SoundCardCmd.SET: {
			const [voice, which] = params as [number, number];
			const rate = word(params, 2);
			const [volume, pan] = params.slice(4) as [number, number];
			if (voice >= VOICE_COUNT) return SoundCardError.SET.VOICE;
			if (which & ~(SetField.RATE | SetField.VOLUME | SetField.PAN | SetField.PERIOD))
				return SoundCardError.SET.FIELDS;
			if (which & SetField.VOLUME && volume > MAX_VOLUME) return SoundCardError.SET.VOLUME;
			if (which & SetField.RATE && rate === 0) return SoundCardError.SET.RATE;
			const fields: Partial<Pick<Voice, "rate" | "volume" | "pan">> = {};
			if (which & SetField.RATE) fields.rate = toRate(rate, (which & SetField.PERIOD) !== 0);
			if (which & SetField.VOLUME) fields.volume = volume;
			if (which & SetField.PAN) fields.pan = pan;
			card.voices.set(voice, fields);
			return SoundCardError.NONE;
		}
		case SoundCardCmd.STOP:
			card.voices.stop(word(params, 0) | (word(params, 2) << 16));
			return SoundCardError.NONE;
		case SoundCardCmd.MIXER:
			[card.mixer.master, card.mixer.ays, card.mixer.voices] = params as [number, number, number];
			card.mixer.pans.splice(0, 6, ...params.slice(3));
			return SoundCardError.NONE;
	}
	return SoundCardError.OPCODE;
}

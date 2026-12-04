// What the sound card's panel shows (SoundCard.info, soundcard.panel.vue): its registers and mixer, its voices, its
// samples (each a waveform's outline), its sample RAM's use (by blocks: 1M a byte at a time is too much to send).

import type { Mixer } from "./sound.card.commands";
import { SAMPLE_RAM_SIZE } from "./sound.card.regs";
import { readFrame, type SampleDef, SampleFormat, type Voice, type Voices } from "./sound.card.voices";

/** The sample RAM by blocks of this many bytes: 4096 of them */
export const RAM_BLOCK = 256;
export const RAM_BLOCKS = SAMPLE_RAM_SIZE / RAM_BLOCK;
/** A waveform's outline: its frames in at most this many slices, each its lowest and highest */
export const OUTLINE_POINTS = 256;

export type SampleInfo = {
	index: number;
	def: SampleDef;
	/** A min and a max a slice (-128..127), slice n at 2n and 2n + 1; as many slices as frames when fewer than OUTLINE_POINTS */
	outline: Int8Array;
};

export interface SoundCardInfo {
	version: number;
	/** ADDR: where the next DATA access goes */
	address: number;
	cmdPtr: number;
	status: number;
	irq: { enabled: boolean; pending: boolean; causes: number };
	/** The voices ended, not read yet (ENDED), a bit each */
	ended: number;
	mixer: Mixer;
	voices: Voice[];
	/** The voices muted by the panel, a bit each (Voices.muted) */
	muted: number;
	/** The samples defined (a length not 0), by number */
	samples: SampleInfo[];
	/** The bytes not 0, a count a RAM_BLOCK */
	blocks: Uint16Array;
}

/** The bytes not 0 of each block */
export function ramBlocks(ram: Uint8Array) {
	const blocks = new Uint16Array(RAM_BLOCKS);
	for (let block = 0; block < RAM_BLOCKS; block++) {
		let used = 0;
		for (let at = block * RAM_BLOCK, end = at + RAM_BLOCK; at < end; at++) if (ram[at]) used++;
		blocks[block] = used;
	}
	return blocks;
}

/** A sample's frames in slices, each its lowest and highest */
export function sampleOutline(ram: Uint8Array, sample: SampleDef) {
	const points = Math.min(sample.length, OUTLINE_POINTS);
	const outline = new Int8Array(points * 2);
	for (let point = 0; point < points; point++) {
		const from = Math.floor((point * sample.length) / points);
		const to = Math.max(from + 1, Math.floor(((point + 1) * sample.length) / points));
		let min = 1;
		let max = -1;
		for (let frame = from; frame < to; frame++) {
			const value = readFrame(ram, sample, frame);
			if (value < min) min = value;
			if (value > max) max = value;
		}
		outline[point * 2] = Math.max(-128, Math.round(min * 128));
		outline[point * 2 + 1] = Math.min(127, Math.round(max * 128));
	}
	return outline;
}

/** A sample's bytes in the sample RAM (a 16-bit one's 2 a frame) */
export const sampleBytes = (sample: SampleDef) =>
	(sample.format & SampleFormat.FORMAT) === SampleFormat.S16 ? sample.length * 2 : sample.length;

/** The samples defined, each with its outline */
export function samplesInfo(ram: Uint8Array, voices: Voices): SampleInfo[] {
	return voices.samples.flatMap((def, index) =>
		def.length ? [{ index, def: { ...def }, outline: sampleOutline(ram, def) }] : [],
	);
}

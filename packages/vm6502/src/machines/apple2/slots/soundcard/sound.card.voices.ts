// The sound card's voices (docs/apple2/SOUNDCARD.md): 32, each playing a sample from the sample RAM at its rate,
// resampled with a linear interpolation at the output's sample rate, at its volume and pan. The samples are
// numbered (SAMPLE: 256 of them), a voice taking a copy of its sample's definition when it starts (PLAY): a
// sample redefined doesn't change the voices playing it. A sample without a loop ends: its voice stops, its bit
// set in `ended`, `onEnded` called (the card's IRQ).

import { PAN_CENTRE, panGains } from "../../speaker";
import { SAMPLE_RAM_SIZE } from "./sound.card.regs";

export { PAN_CENTRE };

export const VOICE_COUNT = 32;
export const SAMPLE_COUNT = 256;
/** The volume's top (a MOD's) */
export const MAX_VOLUME = 64;
/** PERIOD: the rate is the Amiga's clock over the period (PAL) */
export const AMIGA_CLOCK = 3_546_895;
/** A voice at full volume in the middle: the level of the speaker's square wave (±0.25) */
const VOICE_LEVEL = 0.25;

/** SAMPLE's format byte */
// oxfmt-ignore
export const SampleFormat = {
	/** Bits 0-1: the frames' format */
	FORMAT:    0x03,
	/** 8-bit signed (a MOD's) */
	S8:        0x00,
	/** 8-bit unsigned (the Apple II's digitizers') */
	U8:        0x01,
	/** 16-bit signed, low byte first */
	S16:       0x02,
	/** The loop back and forth (ping-pong) instead of from its start */
	PING_PONG: 0x80,
} as const;

/** PLAY's flags */
export const PlayFlag = {
	/** The rate is an Amiga period (AMIGA_CLOCK / period), not Hz */
	PERIOD: 0x01,
} as const;

/** SET's which: the fields it changes */
// oxfmt-ignore
export const SetField = {
	RATE:   0x01,
	VOLUME: 0x02,
	PAN:    0x04,
	/** With RATE: the rate is an Amiga period */
	PERIOD: 0x08,
} as const;

/** A sample: in the sample RAM, its length and loop in frames (a 16-bit one's 2 bytes); loopLength 0, no loop */
export type SampleDef = { address: number; length: number; loopStart: number; loopLength: number; format: number };

export type Voice = {
	playing: boolean;
	/** The sample's number at PLAY (its definition copied in `sample`) */
	sampleIndex: number;
	sample: SampleDef;
	/** The frame it's at, and its fraction */
	position: number;
	/** 1 forward, -1 back (a ping-pong loop's) */
	direction: 1 | -1;
	/** In Hz */
	rate: number;
	volume: number;
	pan: number;
};

export type VoicesSnapshot = { samples: SampleDef[]; voices: Voice[]; ended: number };

const emptySample = (): SampleDef => ({ address: 0, length: 0, loopStart: 0, loopLength: 0, format: 0 });
const idleVoice = (): Voice => ({
	playing: false,
	sampleIndex: 0,
	sample: emptySample(),
	position: 0,
	direction: 1,
	rate: 0,
	volume: MAX_VOLUME,
	pan: PAN_CENTRE,
});

/** A rate (Hz) or, `period` set, an Amiga period's */
export const toRate = (value: number, period: boolean) => (period ? AMIGA_CLOCK / value : value);

/** A sample's frame in the sample RAM, -1..1 */
export function readFrame(ram: Uint8Array, sample: SampleDef, frame: number) {
	const mask = SAMPLE_RAM_SIZE - 1;
	switch (sample.format & SampleFormat.FORMAT) {
		case SampleFormat.U8:
			return (ram[(sample.address + frame) & mask]! - 128) / 128;
		case SampleFormat.S16: {
			const at = sample.address + frame * 2;
			const word = ram[at & mask]! | (ram[(at + 1) & mask]! << 8);
			return ((word << 16) >> 16) / 32768;
		}
		default:
			return ((ram[(sample.address + frame) & mask]! << 24) >> 24) / 128;
	}
}

export class Voices {
	public samples: SampleDef[] = Array.from({ length: SAMPLE_COUNT }, emptySample);
	public voices: Voice[] = Array.from({ length: VOICE_COUNT }, idleVoice);
	/** The voices whose sample ended, a bit each (bit n: voice n), not read yet (ENDED) */
	public ended = 0;
	/**
	 * The debugger's (its panel's mute and solo), not the card's: the voices of its bits play unheard, moving on as
	 * the others. Neither RESET nor a save state touch it.
	 */
	public muted = 0;

	constructor(
		private ram: Uint8Array,
		private onEnded: () => void,
	) {}

	/** RESET: the voices stopped and back to their power-on values; the samples' definitions kept, as the RAM */
	reset() {
		this.voices = Array.from({ length: VOICE_COUNT }, idleVoice);
		this.ended = 0;
	}

	/** Some voice is playing (else the render adds nothing) */
	get active() {
		return this.voices.some((voice) => voice.playing);
	}

	define(index: number, sample: SampleDef) {
		this.samples[index] = { ...sample };
	}

	/** The voice from frame `offset` of its sample (past its end: it ends at once, at the next render) */
	play(index: number, sampleIndex: number, rate: number, volume: number, pan: number, offset = 0) {
		const voice = this.voices[index]!;
		Object.assign(voice, {
			playing: true,
			sampleIndex,
			sample: { ...this.samples[sampleIndex]! },
			position: offset,
			direction: 1,
		});
		Object.assign(voice, { rate, volume, pan });
		this.ended &= ~(1 << index);
	}

	set(index: number, fields: Partial<Pick<Voice, "rate" | "volume" | "pan">>) {
		Object.assign(this.voices[index]!, fields);
	}

	/** The voices of `mask` (bit n: voice n) stopped; not ended (no IRQ) */
	stop(mask: number) {
		for (let index = 0; index < VOICE_COUNT; index++) if (mask & (1 << index)) this.voices[index]!.playing = false;
	}

	/** ENDED read: the lowest voice ended, its bit cleared; undefined none. `peek`, not cleared. */
	takeEnded(peek = false) {
		if (!this.ended) return undefined;
		const index = 31 - Math.clz32(this.ended & -this.ended);
		if (!peek) this.ended &= ~(1 << index);
		return index;
	}

	/** Adds `count` samples of the voices, from `start`, to the left and right channels, times `level` (the mixer's) */
	render(left: Float32Array, right: Float32Array, start: number, count: number, sampleRate: number, level = 1) {
		for (let index = 0; index < VOICE_COUNT; index++) {
			const voice = this.voices[index]!;
			if (voice.playing) this.renderVoice(index, voice, start, count, sampleRate, level, left, right);
		}
	}

	/** The voices moved on by `count` samples, unheard (the sound off): they end when they would */
	advance(count: number, sampleRate: number) {
		for (let index = 0; index < VOICE_COUNT; index++) {
			const voice = this.voices[index]!;
			if (voice.playing) this.renderVoice(index, voice, 0, count, sampleRate, 0);
		}
	}

	private renderVoice(
		index: number,
		voice: Voice,
		start: number,
		count: number,
		sampleRate: number,
		level: number,
		left?: Float32Array,
		right?: Float32Array,
	) {
		const { sample } = voice;
		const step = voice.rate / sampleRate;
		const gain = this.muted & (1 << index) ? 0 : (level * VOICE_LEVEL * voice.volume) / MAX_VOLUME;
		const [leftPan, rightPan] = panGains(voice.pan);
		const leftGain = gain * leftPan;
		const rightGain = gain * rightPan;
		const loopEnd = sample.loopStart + sample.loopLength;
		const pingPong = (sample.format & SampleFormat.PING_PONG) !== 0;

		for (let at = start; at < start + count; at++) {
			if (voice.position >= sample.length || voice.position < 0) {
				voice.playing = false;
				this.ended |= 1 << index;
				this.onEnded();
				return;
			}
			if (left && right) {
				const frame = Math.floor(voice.position);
				const next = Math.min(frame + 1, (sample.loopLength ? loopEnd : sample.length) - 1);
				const a = readFrame(this.ram, sample, frame);
				const value = a + (readFrame(this.ram, sample, next) - a) * (voice.position - frame);
				left[at]! += value * leftGain;
				right[at]! += value * rightGain;
			}
			voice.position += step * voice.direction;
			if (sample.loopLength) this.loop(voice, sample.loopStart, loopEnd, pingPong);
		}
	}

	/** Back into its loop, from its start (or turned, ping-pong) */
	private loop(voice: Voice, loopStart: number, loopEnd: number, pingPong: boolean) {
		const length = loopEnd - loopStart;
		if (!pingPong) {
			if (voice.position >= loopEnd) voice.position = loopStart + ((voice.position - loopStart) % length);
			return;
		}
		if (length <= 1) {
			if (voice.position >= loopEnd) voice.position = loopStart;
			return;
		}
		// Reflected at its last frame and its first, as often as the step needs
		const last = loopEnd - 1;
		while (voice.position > last || (voice.direction < 0 && voice.position < loopStart)) {
			if (voice.position > last) {
				voice.position = 2 * last - voice.position;
				voice.direction = -1;
			} else {
				voice.position = 2 * loopStart - voice.position;
				voice.direction = 1;
			}
		}
	}

	snapshot(): VoicesSnapshot {
		return {
			samples: this.samples.map((sample) => ({ ...sample })),
			voices: this.voices.map((voice) => ({ ...voice, sample: { ...voice.sample } })),
			ended: this.ended,
		};
	}

	restoreSnapshot({ samples, voices, ended }: VoicesSnapshot) {
		this.samples = samples.map((sample) => ({ ...sample }));
		// A state saved before sampleIndex: 0
		this.voices = voices.map((voice) => ({
			...voice,
			sampleIndex: voice.sampleIndex ?? 0,
			sample: { ...voice.sample },
		}));
		this.ended = ended;
	}
}

import type { IBus } from "@/types/bus.interface";

const HIGH_LEVEL = 0.25; // Lower volume to avoid clipping
const LOW_LEVEL = -0.25;
const CHUNK_SIZE = 512;
// The clock used when the machine runs at "Max" speed (no fixed rate): the main thread drops what it can't play.
const DEFAULT_CLOCK_HZ = 1_023_000;

/** A sound source the speaker mixes in: adds `count` samples, from `start`, to the left and right channels. */
export interface AudioSource {
	render(left: Float32Array, right: Float32Array, start: number, count: number, sampleRate: number): void;
	/**
	 * The sound off: `count` samples gone by, unheard. For a source whose state the program sees moving on with the
	 * sound (a sound card's voices ending): the speaker keeps ticking for it.
	 */
	advance?(count: number, sampleRate: number): void;
}

/** The pan in the middle: 0 left, 255 right */
export const PAN_CENTRE = 128;

/** A pan's balance: the middle at full on both sides, a side fading out as the pan goes to the other; [left, right] */
export const panGains = (pan: number): [number, number] => [
	pan <= PAN_CENTRE ? 1 : (255 - pan) / (255 - PAN_CENTRE),
	pan >= PAN_CENTRE ? 1 : pan / PAN_CENTRE,
];

export class Speaker {
	private sampleRate = 22050;
	private clockHz = DEFAULT_CLOCK_HZ;
	private cyclesPerSample = DEFAULT_CLOCK_HZ / 22050;
	private speakerOn = false;
	private accumulatedCycles = 0;

	/** What it registers as the bus's tick handler (the bus brings it up to date before a toggle). */
	public readonly tickHandler = this.tick.bind(this);
	private isEnabled = false;
	/** Its tick handler registered: the sound on, or a source to advance with it off */
	private registered = false;

	/** The chunk being filled: stereo, the speaker's own sound in both (it's in the middle) */
	private left = new Float32Array(CHUNK_SIZE);
	private right = new Float32Array(CHUNK_SIZE);
	private bufferIndex = 0;

	private sources: AudioSource[] = [];

	constructor(private bus: IBus) {
		this.setEnabled(true);
	}

	public setEnabled(enabled: boolean) {
		this.isEnabled = enabled;
		this.updateRegistration();
	}

	private updateRegistration() {
		const needed = this.isEnabled || this.sources.some((source) => source.advance);
		if (needed === this.registered) return;
		this.registered = needed;
		if (needed) this.bus.registerTickHandler(this.tickHandler);
		else this.bus.unregisterTickHandler(this.tickHandler);
	}

	public init(sampleRate: number) {
		this.sampleRate = sampleRate;
		this.updateCyclesPerSample();
		console.log(`Speaker: Initialized with SR ${sampleRate}Hz, ${this.cyclesPerSample.toFixed(2)} cycles/sample.`);
	}

	/**
	 * The CPU clock, in MHz (0: "Max", no fixed rate). The samples are produced at the pace of the emulated
	 * cycles: with the clock the CPU really runs at, one second of emulation is one second of sound. Otherwise
	 * (e.g. 1.023 MHz assumed at 2.8 MHz) the sound is produced faster than it plays and lags further and further.
	 */
	public setClockSpeed(mhz: number) {
		this.clockHz = mhz > 0 ? mhz * 1_000_000 : DEFAULT_CLOCK_HZ;
		this.updateCyclesPerSample();
	}

	private updateCyclesPerSample() {
		this.cyclesPerSample = this.clockHz / this.sampleRate;
	}

	public toggle() {
		this.speakerOn = !this.speakerOn;
	}

	/** A sound source mixed into the output (a sound card): it adds its samples to the speaker's. */
	public addSource(source: AudioSource) {
		this.sources.push(source);
		this.updateRegistration();
	}

	public tick(cycles: number) {
		this.accumulatedCycles += cycles;

		let samplesToGenerate = Math.floor(this.accumulatedCycles / this.cyclesPerSample);
		if (samplesToGenerate === 0) return;

		this.accumulatedCycles -= samplesToGenerate * this.cyclesPerSample;

		if (!this.isEnabled) {
			for (let index = 0; index < this.sources.length; index++)
				this.sources[index]!.advance?.(samplesToGenerate, this.sampleRate);
			return;
		}

		const value = this.speakerOn ? HIGH_LEVEL : LOW_LEVEL;

		// Fills the buffer, sending each chunk as it's full
		while (samplesToGenerate > 0) {
			const count = Math.min(samplesToGenerate, CHUNK_SIZE - this.bufferIndex);
			this.left.fill(value, this.bufferIndex, this.bufferIndex + count);
			this.right.fill(value, this.bufferIndex, this.bufferIndex + count);
			for (let index = 0; index < this.sources.length; index++)
				this.sources[index]!.render(this.left, this.right, this.bufferIndex, count, this.sampleRate);
			this.bufferIndex += count;
			samplesToGenerate -= count;

			if (this.bufferIndex === CHUNK_SIZE) {
				const left = this.left.slice();
				const right = this.right.slice();
				self.postMessage({ type: "audio", left, right }, { transfer: [left.buffer, right.buffer] });
				this.bufferIndex = 0;
			}
		}
	}
}

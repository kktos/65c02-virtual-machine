import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { AudioSink } from "../audioSink.class";

/** Stands for the browser's AudioContext: keeps the sources started, at what time. */
class FakeAudioContext {
	state = "running";
	sampleRate = 22050;
	currentTime = 1;
	destination = {};
	static sources: { start: number; stopped: boolean }[] = [];
	/** Each buffer created: its channels' samples */
	static buffers: Float32Array[][] = [];
	createBuffer(channels: number, length: number, rate: number) {
		const data: Float32Array[] = Array.from({ length: channels }, () => new Float32Array(length));
		FakeAudioContext.buffers.push(data);
		return {
			duration: length / rate,
			copyToChannel: (samples: Float32Array, channel: number) => data[channel]!.set(samples),
		};
	}
	createBufferSource() {
		const record = { start: -1, stopped: false };
		FakeAudioContext.sources.push(record);
		return {
			buffer: null,
			onended: null,
			connect() {},
			start: (time: number) => (record.start = time),
			stop: () => (record.stopped = true),
		};
	}
	resume() {}
}

beforeEach(() => {
	FakeAudioContext.sources = [];
	FakeAudioContext.buffers = [];
	vi.stubGlobal("AudioContext", FakeAudioContext);
});

afterEach(() => vi.unstubAllGlobals());

const chunk = () => [new Float32Array(441), new Float32Array(441)] as const; // 20 ms, stereo

describe("AudioSink", () => {
	it("plays the chunks one after the other, from a little ahead of now", async () => {
		const sink = new AudioSink();
		await sink.open();
		sink.queue(...chunk());
		sink.queue(...chunk());
		const [first, second] = FakeAudioContext.sources;
		expect(first.start).toBeCloseTo(1.03);
		expect(second.start).toBeCloseTo(1.05);
	});

	it("plays a chunk in stereo: its left channel, its right", async () => {
		const sink = new AudioSink();
		await sink.open();
		sink.queue(new Float32Array([0.1, 0.2]), new Float32Array([-0.1, -0.2]));
		const [left, right] = FakeAudioContext.buffers[0]!;
		expect([...left!]).toEqual([Math.fround(0.1), Math.fround(0.2)]);
		expect([...right!]).toEqual([Math.fround(-0.1), Math.fround(-0.2)]);
	});

	it("plays nothing before it is opened", () => {
		new AudioSink().queue(...chunk());
		expect(FakeAudioContext.sources).toEqual([]);
	});

	it("closed: stops what it queued and plays nothing more", async () => {
		const sink = new AudioSink();
		await sink.open();
		sink.queue(...chunk());
		sink.close();
		sink.queue(...chunk());
		expect(FakeAudioContext.sources).toEqual([{ start: expect.any(Number), stopped: true }]);
	});

	it("each sink keeps its own schedule", async () => {
		const first = new AudioSink();
		await first.open();
		first.queue(...chunk());
		first.queue(...chunk());
		first.close();
		const second = new AudioSink();
		await second.open();
		second.queue(...chunk());
		expect(FakeAudioContext.sources[2].start).toBeCloseTo(1.03);
	});
});

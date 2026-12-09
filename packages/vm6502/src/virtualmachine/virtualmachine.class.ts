import { INSTRUCTION_TRACE_DEFAULT_SIZE, type TraceSnapshot } from "./cpu/instructionTrace";
import type { ProfileSnapshot } from "./cpu/profiler";
import type { SaveStateInfo, SaveStateMeta } from "./cpu/saveStates";
import type { Dict } from "@/types/dict.type";
import type {
	BusOptions,
	DebugGroup,
	MachineConfig,
	MachineInputDevice,
	MemoryChunk,
	SlotCardType,
	SlotLayout,
	VideoConfig,
} from "@/types/machine.interface";
import type { IBus, KeyboardState, MediaFile } from "@/types/bus.interface";
import type { ScreenLocation } from "@/types/video.interface";
import {
	INPUT_ANALOG_0_OFFSET,
	INPUT_DIGITAL_OFFSET,
	MAX_ANALOG_INPUTS,
	MEMORY_OFFSET,
	REG_CYCLES_OFFSET,
	REG_SPEED_OFFSET,
	REG_STATUS_OFFSET,
	readRegisters,
	STACK_METADATA_OFFSET,
	writeRegister,
} from "@/virtualmachine/cpu/shared-memory";
import {
	cropVideoBuffer,
	grayscalePalette,
	shrinkPixels,
	VideoOutput,
	type VideoAlign,
	type VideoScaling,
	type VideoPictureRect,
	type VideoViewRect,
} from "@/virtualmachine/video/video.output";
import { parseHexData } from "../lib/array.utils";
import type { Breakpoint } from "../types/breakpoint.interface";
import type { Hypercall } from "@/lib/hypercalls.lib";
import type { StepResult, StopInfo } from "@/types/stopinfo.interface";
import type { EmulatorRegisters } from "@/types/emulatorstate.interface";
import { installDevices } from "./cpu/loaders/device.loader";
import { logBus } from "./logbus.class";
import {
	type KeyboardJoystickConfig,
	loadKeyboardJoystickConfig,
	saveKeyboardJoystickConfig,
} from "./keyboardJoystick";
import { encodeIndexedPng } from "@/lib/png.lib";
import { resolveMonitor, slotContents, videoConfigFor, videoOutputs } from "@/lib/slots.lib";
import type { InterruptsState } from "@/types/interrupts.interface";
import type { PanelTarget } from "@/types/panel.interface";
import { WorkerClient } from "./workerClient.class";
import { AudioSink } from "./audioSink.class";
import { InputController } from "./inputController.class";

const MACHINES_BASE_PATH = "../machines";
const busModules = import.meta.glob("../machines/*/*.bus.ts");
const cssModules = import.meta.glob("../machines/**/*.css");

/** A memory chunk's bytes: its `data` (hex text parsed), or its `src` file fetched. */
async function chunkData(chunk: MemoryChunk): Promise<Uint8Array> {
	if (chunk.src === undefined)
		return typeof chunk.data === "string" ? parseHexData(chunk.data) : (chunk.data ?? new Uint8Array());
	const url = new URL(chunk.src, document.baseURI);
	const response = await fetch(url).catch(() => undefined);
	// The dev server answers a missing file with index.html
	if (!response?.ok || response.headers.get("content-type")?.includes("text/html"))
		throw new Error(`Missing ROM file ${chunk.src}`);
	const data = new Uint8Array(await response.arrayBuffer());
	if (chunk.size !== undefined && data.length !== chunk.size)
		throw new Error(`${chunk.src}: ${data.length} bytes, expected ${chunk.size}`);
	return data;
}

/** The screen as a PNG image of `width` x `height` pixels. */
/** A rectangle of the picture (`border: false` pixels). */
export type ScreenshotRegion = { x: number; y: number; width: number; height: number };
/** `width` x `height`: the PNG's size (after `region` and `scale`); `region`: the area really cut, clamped. */
export type Screenshot = {
	width: number;
	height: number;
	png: Uint8Array;
	region?: ScreenshotRegion;
	scale?: number;
};

/** `region` clamped to a `width` x `height` picture (at least 1x1, inside it). */
export function clampRegion(r: ScreenshotRegion, width: number, height: number): ScreenshotRegion {
	const x = Math.max(0, Math.min(width - 1, Math.floor(r.x)));
	const y = Math.max(0, Math.min(height - 1, Math.floor(r.y)));
	return {
		x,
		y,
		width: Math.max(1, Math.min(width - x, Math.floor(r.width))),
		height: Math.max(1, Math.min(height - y, Math.floor(r.height))),
	};
}

function cropPixels(pixels: Uint8Array, stride: number, r: ScreenshotRegion): Uint8Array {
	const out = new Uint8Array(r.width * r.height);
	for (let row = 0; row < r.height; row++) {
		const start = (r.y + row) * stride + r.x;
		out.set(pixels.subarray(start, start + r.width), row * r.width);
	}
	return out;
}

/** Nearest-neighbour: each pixel becomes `factor` x `factor`. */
function scalePixels(pixels: Uint8Array, width: number, height: number, factor: number): Uint8Array {
	const w = width * factor;
	const out = new Uint8Array(w * height * factor);
	for (let y = 0; y < height * factor; y++) {
		const src = Math.floor(y / factor) * width;
		for (let x = 0; x < w; x++) out[y * w + x] = pixels[src + Math.floor(x / factor)] as number;
	}
	return out;
}

/**
 * The machine, main-thread side: a façade over the CPU worker (`WorkerClient`), the sound (`AudioSink`) and the
 * host keyboard (`InputController`), plus the shared memory, the video, the trace and the bus on this thread.
 */
export class VirtualMachine {
	private readonly sharedBuffer: SharedArrayBuffer;
	private readonly sharedRegisters: DataView;
	public readonly sharedStackMetadata: Uint8Array;
	public readonly sharedMemory: Uint8Array;
	/** The cards in the slots, as the bus has them */
	private readonly slotLayout?: SlotLayout;
	/** The output the monitor is plugged into: 0 the machine's own, n the video card's in slot n */
	private _monitor: number;
	/** The machine's video, its buffer large enough for the pictures of its video cards (if any). */
	private readonly video?: VideoConfig;
	/** The machine's own canvas size (its video conf, widened for its video cards): the smallest it can have */
	private readonly baseVideoSize?: { width: number; height: number };
	private readonly videoBuffer?: SharedArrayBuffer;
	private readonly videoMemory?: Uint8Array;
	private videoOutput?: VideoOutput;
	// The palette and the visible part of the video buffer, as last sent by the machine's video.
	// They can arrive before the canvas is attached (applied in initVideo); screenshot uses them too.
	private palette: Uint8Array | null = null;
	private viewRect: VideoViewRect | null = null;
	/** The picture inside the view (the screen without its border), when the machine's video says where it is */
	private pictureRect: VideoPictureRect | null = null;
	// The video options can arrive before the canvas is attached; kept here and applied in initVideo
	private videoScaling: VideoScaling = "fit";
	private videoAlign: VideoAlign | null = null;
	public busState: Dict = {};
	private isRendering = false;
	private _isRunning = false;
	// `play()` was sent and the worker hasn't said it runs yet: the machine is about to run
	private _playPending = false;
	private _lastStop?: StopInfo;

	private readonly client: WorkerClient;
	private readonly audio = new AudioSink();
	private readonly input = new InputController(this, (message) => this.client.post(message));
	public readonly machineConfig: MachineConfig;
	public bus?: IBus;
	public readonly ready: Promise<void>;

	public onmessage?: (event: MessageEvent) => void;
	public onStateChange?: (state: Dict) => void;
	public onTraceReceived?: (history: { type: string; source: number; target: number }[]) => void;
	/** `traceOverflow` changed */
	public onTraceOverflow?: (overflow: boolean) => void;
	/** `videoAspect` changed */
	public onVideoAspect?: (aspect: number) => void;
	/** `monitor` changed (the output's own debug options with it, see `getDebugOptions`) */
	public onMonitor?: (output: number) => void;
	/** The worker ran `BRK <cmd>` (and stopped if the call asked to): the app applies its effect (`applyHypercall`). */
	public onHypercall?: (call: Hypercall) => void;

	public isTraceEnabled = false;
	private _traceOverflow = false;
	/** Width / height of the displayed frame (the view rect): the app layout sizes the video area from it */
	private _videoAspect = 4 / 3;
	/** Entries the jumps buffer had dropped at the last poll (null: none seen since the trace was cleared or restarted) */
	private lastTraceDropped: number | null = null;
	private tracePollInterval: number | undefined;

	private stateStack: EmulatorRegisters[] = [];

	/**
	 * `busOptions`: the machine as the user set it up (its slots…), for its bus on both threads. `options.monitor`: the
	 * output the monitor is plugged into, as the user left it (see `setMonitor`; not there any more: the default).
	 * `options.canvas`: the canvas size the user asked for (video options, Canvas Size: Custom), never smaller than the
	 * machine's own; the video buffer is allocated here, once.
	 */
	constructor(
		machineConfig: MachineConfig,
		public readonly busOptions: BusOptions = {},
		options: { monitor?: number; canvas?: { width: number; height: number } } = {},
	) {
		this.machineConfig = machineConfig;
		this.slotLayout = busOptions.slots ?? machineConfig.slots?.default; // before the inputs: its cards' are among them
		this.input.joystick.configure(this.joystickControls(), loadKeyboardJoystickConfig(machineConfig.name));
		this._monitor = resolveMonitor(machineConfig.slots, this.slotLayout, options.monitor);
		const video = machineConfig.video && videoConfigFor(machineConfig.video, machineConfig.slots, this.slotLayout);
		if (video) {
			this.baseVideoSize = { width: video.width, height: video.height };
			// Only for a machine that offers Canvas Size (the saved values of before, shared, may come from another)
			const offered = machineConfig.debug?.options?.some((group) =>
				group.rows.some((row) => row.some((opt) => opt.id === "canvasSize")),
			);
			if (!offered) options = { ...options, canvas: undefined };
			const width = Math.max(video.width, options.canvas?.width ?? 0);
			const height = Math.max(video.height, options.canvas?.height ?? 0);
			this.video = width === video.width && height === video.height ? video : { ...video, width, height };
		}
		if (this.video) this._videoAspect = this.video.width / this.video.height;

		this.client = new WorkerClient((event) => this.handleWorkerMessage(event));

		// 1. Initialize memory on the main thread
		const { size, banks = 1 } = this.machineConfig.memory;
		if (banks * 0x10000 > size)
			throw new Error(`${machineConfig.name}: ${banks} banks of 64K don't fit in ${size} bytes of memory`);
		const bufferSize = MEMORY_OFFSET + this.machineConfig.memory.size;

		this.sharedBuffer = new SharedArrayBuffer(bufferSize);
		this.sharedRegisters = new DataView(this.sharedBuffer, 0, MEMORY_OFFSET);
		this.sharedStackMetadata = new Uint8Array(this.sharedBuffer, STACK_METADATA_OFFSET, 256);
		this.sharedMemory = new Uint8Array(this.sharedBuffer, MEMORY_OFFSET, this.machineConfig.memory.size);

		if (this.video) {
			const videoSize = this.video.width * this.video.height;
			this.videoBuffer = new SharedArrayBuffer(videoSize);
			this.videoMemory = new Uint8Array(this.videoBuffer, 0, videoSize);
		}

		// 2. Load data into memory from the main thread
		this.sharedMemory.fill(0);
		this.sharedStackMetadata.fill(0);

		// The CSS (the @font-face of the fonts) must be in before the bus: it draws the text atlases,
		// and document.fonts.load() would resolve at once, with no face to load, on a fallback font.
		this.ready = this.loadCSS()
			.catch((e) => console.warn("VM: Failed to load CSS:", e))
			.then(() => this.loadBus())
			.catch((e) => {
				this.client.fail(e instanceof Error ? e : new Error(String(e)));
				throw e;
			});

		this.input.attach();
	}

	/** The worker's messages other than the start-up and the replies (`WorkerClient` takes those). */
	private handleWorkerMessage(event: MessageEvent) {
		const { type, history, total, left, right, channel, text, payload } = event.data;

		switch (type) {
			case "audio":
				this.audio.queue(left, right);
				break;
			case "trace":
				this.handleTraceReceived(history, total);
				break;
			case "log":
				logBus.emit(channel, text, payload);
				break;
			case "isRunning":
				this._isRunning = event.data.isRunning;
				if (this._isRunning) this._playPending = false;
				else this.recordStop(event.data.stop);
				this.onmessage?.(event);
				break;
			case "hypercall":
				this.onHypercall?.(event.data.call);
				break;
			case "setPalette":
				this.palette = event.data.colors;
				this.videoOutput?.setPalette(event.data.colors);
				break;
			case "setViewRect": {
				const { rect, picture } = event.data;
				this.viewRect = rect;
				this.pictureRect = picture ?? null;
				this.videoOutput?.setViewRect(rect);
				if (rect.width > 0 && rect.height > 0) this.setVideoAspect(rect.width / rect.height);
				break;
			}
			default:
				this.onmessage?.(event);
				break;
		}
	}

	private async loadCSS() {
		const cssFiles = this.machineConfig.css;
		if (!cssFiles) return;
		for (const file of cssFiles) {
			const key = `${MACHINES_BASE_PATH}/${file}`;
			const loader = cssModules[key];
			if (loader) {
				await loader();
				console.log(`VM: Loaded CSS ${key}`);
			} else {
				console.warn(`VM: CSS module not found: ${key}`);
			}
		}
	}

	private async loadBus() {
		const busConfig = this.machineConfig.bus;
		const busModuleKey = `${MACHINES_BASE_PATH}/${busConfig.path}.ts`;
		const busModuleLoader = busModules[busModuleKey];
		if (!busModuleLoader) throw new Error(`Could not find the bus module ${busModuleKey}`);
		const BusModule = (await busModuleLoader()) as Record<string, unknown>;
		const BusClass = BusModule[busConfig.class] as
			| (new (mem: Uint8Array, options?: BusOptions) => IBus)
			| undefined;
		if (!BusClass) throw new Error(`Could not find the class ${busConfig.class} in ${busModuleKey}`);
		this.bus = new BusClass(this.sharedMemory, this.busOptions);
		await installDevices(this.bus, this.machineConfig.devices);
		console.log(`VM: Bus ${busConfig.class} loaded on main thread.`);

		// 3. Prepare worker payloads (if any)
		let payloads: { video?: unknown; bus?: unknown } = {};
		if (this.bus.prepareWorkerPayloads) payloads = await this.bus.prepareWorkerPayloads();

		// 4. Initialize the worker with the prepared buffer, config, and payloads
		const chunks = await Promise.all(
			(this.machineConfig.memory.chunks ?? []).map(async (chunk) => ({ ...chunk, data: await chunkData(chunk) })),
		);

		this.client.post({
			command: "init",
			machine: {
				name: this.machineConfig.name,
				hypercalls: !!this.machineConfig.hypercalls,
				profileLine: this.machineConfig.profileLine,
				bus: {
					path: this.machineConfig.bus.path,
					class: this.machineConfig.bus.class,
					payload: payloads.bus,
					options: this.busOptions,
				},
				// Plain values (the config is reactive): the worker loads their classes itself
				devices: JSON.parse(JSON.stringify(this.machineConfig.devices ?? [])),
				nativeTraps: JSON.parse(JSON.stringify(this.machineConfig.nativeTraps ?? [])),
				video: {
					width: this.video?.width,
					height: this.video?.height,
					path: this.video?.path,
					class: this.video?.class,
					buffer: this.videoBuffer,
					payload: payloads.video,
					monitor: this._monitor,
				},
				memory: { buffer: this.sharedBuffer, size: this.machineConfig.memory.size, chunks },
				// Only plain values: the config is reactive (a proxy, which postMessage can't clone)
			},
		});

		this.setSpeed(this.machineConfig.speed ?? 1);
		await this.client.started;
	}

	/**
	 * Why the CPU last stopped. Set when `isRunning` turns false, before `onmessage` sees it,
	 * so a watcher on the running state can read it. A new object on every stop.
	 */
	public get lastStop() {
		return this._lastStop;
	}

	private recordStop(stop: StopInfo | undefined) {
		if (!stop) return;
		this._lastStop = stop;
	}

	public get isRunning() {
		return this._isRunning;
	}

	/** Running, or `play()` was sent and the worker hasn't answered yet: a stop seen now is about to end. */
	public get isRunningOrStarting() {
		return this._isRunning || (this._playPending && !this.client.failure);
	}

	/** The jumps trace lost entries between two polls (its buffer wrapped). */
	public get traceOverflow() {
		return this._traceOverflow;
	}

	private setTraceOverflow(overflow: boolean) {
		if (overflow === this._traceOverflow) return;
		this._traceOverflow = overflow;
		this.onTraceOverflow?.(overflow);
	}

	/** Width / height of the displayed frame (the view rect): the app layout sizes the video area from it. */
	public get videoAspect() {
		return this._videoAspect;
	}

	private setVideoAspect(aspect: number) {
		if (aspect === this._videoAspect) return;
		this._videoAspect = aspect;
		this.onVideoAspect?.(aspect);
	}

	/** Host keys as the joystick (off unless the user turned it on) */
	public get keyboardJoystick() {
		return this.input.joystick;
	}

	public initVideo(canvas: HTMLCanvasElement) {
		if (!this.video || !this.videoMemory) {
			console.warn("This machine does not have video output.");
			return;
		}
		this.videoOutput?.destroy();
		this.videoOutput = new VideoOutput(canvas, this.videoMemory, this.video.width, this.video.height);

		if (this.palette) this.videoOutput.setPalette(this.palette);
		if (this.viewRect) this.videoOutput.setViewRect(this.viewRect);
		this.videoOutput.setScaling(this.videoScaling);
		if (this.videoAlign) this.videoOutput.setAlign(this.videoAlign);

		// Called again (another canvas): the frame loop already runs, on the new output
		if (this.isRendering) return;
		this.isRendering = true;
		this.renderFrame();
	}

	/** Starts the sound (after a user gesture): the worker sends its chunks from then on. */
	public async initAudio() {
		const sampleRate = await this.audio.open();
		this.client.post({ command: "initAudio", sampleRate });
	}

	/**
	 * Types `text` on the machine's keyboard: queued in the worker, and given to the program as it reads the keys
	 * (paused, they wait). Resolves with how many were queued and skipped (no key for them), and the keyboard state.
	 */
	public typeText(text: string) {
		return this.keyboardRequest("type", { text });
	}
	/** Holds a key down (a character, or a key code) until `holdKey(null)`. */
	public holdKey(key: string | number | null) {
		return this.keyboardRequest("hold", { key });
	}
	/** Empties the typed keys queue. */
	public clearKeys() {
		return this.keyboardRequest("clear");
	}
	/** Cycles after the program consumes a typed key before it gets the next one. */
	public setKeyDelay(cycles: number) {
		return this.keyboardRequest("delay", { cycles });
	}
	public getKeyboardState() {
		return this.keyboardRequest("state");
	}
	private keyboardRequest(action: string, data: object = {}) {
		return this.checkedRequest<{ state: KeyboardState; queued?: number; skipped?: number }>("keyboard", {
			action,
			...data,
		});
	}

	/** `total`: entries logged since the clear. The buffer dropped more since the last poll: an overflow. */
	private handleTraceReceived(history: { type: string; source: number; target: number }[], total: number) {
		const dropped = total - history.length;
		this.setTraceOverflow(this.lastTraceDropped !== null && dropped > this.lastTraceDropped);
		this.lastTraceDropped = dropped;
		this.onTraceReceived?.(history);
	}

	public syncBusState() {
		if (this.bus?.syncStateFromBuffer) {
			const state = this.bus.syncStateFromBuffer(this.sharedRegisters);
			this.busState = state;
			this.onStateChange?.(state);
		}
	}

	private renderFrame() {
		if (!this.isRendering) return;
		this.syncBusState();
		this.videoOutput?.render();
		requestAnimationFrame(() => this.renderFrame());
	}

	public setSpeed(speed: number) {
		this.client.post({ command: "setSpeed", speed });
	}
	public getSpeed() {
		return this.sharedRegisters.getFloat64(REG_SPEED_OFFSET, true);
	}
	/** Cycles run since power-on (the CPU writes them back as it does its registers: at a slice's end, a stop). */
	public getCycles() {
		return this.sharedRegisters.getFloat64(REG_CYCLES_OFFSET, true);
	}
	/** Paused only, as `updateRegister`. */
	public setCycles(value: number) {
		this.assertPaused("setCycles");
		this.sharedRegisters.setFloat64(REG_CYCLES_OFFSET, value, true);
	}
	public setBreakOnBrk(enabled: boolean) {
		this.client.post({ command: "setBreakOnBrk", enabled });
	}
	public play() {
		if (this.client.failure) return;
		this._playPending = true;
		this.client.post({ command: "run" });
	}
	public pause() {
		this._playPending = false;
		this.client.post({ command: "pause" });
	}
	/** Pauses; resolves once the worker has stopped (its registers are then in the shared buffer, see `updateRegister`). */
	public async pauseAndWait(): Promise<void> {
		this._playPending = false;
		await this.request("pause");
	}
	/**
	 * Resolves once the worker has reset (the machine is then stopped, PC on the reset vector). `cold`: a power-up
	 * (the ROM cold-starts: on the Apple, it boots the disk).
	 */
	public async reset(opts: { cold?: boolean } = {}): Promise<void> {
		await this.request("reset", { cold: opts.cold === true });
	}
	/** Steps `count` instructions (fewer if something stops it, see `StepResult`); resolves when done. */
	public async step(count = 1): Promise<StepResult> {
		const result = await this.request<StepResult>("step", { count });
		this.recordStop(result.stop ?? { reason: "step", address: result.address });
		return result;
	}

	private request<T>(command: string, data: object = {}): Promise<T> {
		return this.client.request<T>(command, data);
	}
	/** A request whose answer carries `error` when it fails: throws it, else resolves with the answer. */
	private async checkedRequest<T extends object>(command: string, data: object = {}): Promise<T> {
		const answer = await this.request<T & { error?: string }>(command, data);
		if (answer.error) throw new Error(answer.error);
		return answer;
	}
	/**
	 * Step over (a JSR: runs to the instruction after it; else one step) / step out (runs until the routine returns).
	 * `through`: the breakpoints on the way don't stop it (their hooks still run). Resolves with `running`, and
	 * `step` (its result) for a step over that isn't on a JSR: that one is a single step.
	 */
	public stepOver(through = false) {
		return this.stepRun("stepOver", through);
	}
	/** The step over / out under way stops going through the breakpoints (it stays armed). */
	public endStepThrough() {
		this.client.post({ command: "endStepThrough" });
	}
	public stepOut(through = false) {
		return this.stepRun("stepOut", through);
	}
	private async stepRun(command: "stepOver" | "stepOut", through: boolean) {
		const { running, step } = await this.request<{ running: boolean; step?: StepResult }>(command, { through });
		// A step over not on a JSR: a single step, done (as `step` records it)
		if (step?.executed) this.recordStop(step.stop ?? { reason: "step", address: step.address });
		return { running, step };
	}

	public addBP(type: Breakpoint["type"], address: number, endAddress?: number) {
		this.client.post({ command: "addBP", type, address, endAddress });
	}
	public removeBP(type: Breakpoint["type"], address: number, endAddress?: number) {
		this.client.post({ command: "removeBP", type, address, endAddress });
	}
	public clearBPs() {
		this.client.post({ command: "clearBPs" });
	}

	public insertDisk(data: Uint8Array, metadata: Dict = {}) {
		this.client.post({ command: "insertMedia", data, metadata });
	}
	public ejectDisk(metadata: Dict = {}) {
		this.client.post({ command: "ejectMedia", metadata });
	}
	/** The disk in the drive as it is now (its writes in): a copy. Null: no disk. */
	public async getDisk(metadata: Dict = {}): Promise<MediaFile | null> {
		return (await this.request<{ media: MediaFile | null }>("getMedia", { metadata })).media;
	}
	/** New bytes for the disk in the drive (`getDisk`'s, changed); saved to the library as its writes are. */
	public async setDisk(data: Uint8Array, metadata: Dict = {}): Promise<boolean> {
		return (await this.request<{ done: boolean }>("setMedia", { data, metadata })).done;
	}

	/** Instructions the trace switch keeps (the instruction trace's size, rounded up to a power of 2). */
	public instructionTraceSize = INSTRUCTION_TRACE_DEFAULT_SIZE;

	/** The trace switch: the JSR / JMP / interrupt log and the instruction trace (restarted, cleared). */
	public setTrace(enabled: boolean) {
		this.isTraceEnabled = enabled;
		this.client.post({ command: "setTrace", enabled });
		this.client.post({ command: "setInstructionTrace", enabled, size: this.instructionTraceSize });
		if (enabled) {
			this.startTracePolling();
		} else {
			this.stopTracePolling();
			this.setTraceOverflow(false);
			this.lastTraceDropped = null;
		}
	}

	private startTracePolling() {
		if (this.tracePollInterval) return;
		this.tracePollInterval = window.setInterval(() => this.getTrace(), 1000);
	}

	private stopTracePolling() {
		if (this.tracePollInterval) {
			clearInterval(this.tracePollInterval);
			this.tracePollInterval = undefined;
		}
	}

	/** Instruction trace (last instructions + registers): on (cleared, `size` entries) or off (kept). */
	public setInstructionTrace(enabled: boolean, size?: number) {
		return this.request<TraceSnapshot>("setInstructionTrace", { enabled, size });
	}
	/** The machine's interrupt controller (IMU), null when it has none. */
	public async getInterrupts() {
		return (await this.request<{ state: InterruptsState | null }>("getInterrupts")).state;
	}
	/** What the panel of a card or a device shows (its `info()`, `T` its shape), null when there is none there. */
	public async getPanelInfo<T>(target: PanelTarget) {
		// Only plain values: a panel's target may be reactive (a proxy, which postMessage can't clone)
		const plain = "slot" in target ? { slot: target.slot } : { device: target.device };
		return (await this.request<{ info: T | null }>("getPanelInfo", { target: plain })).info;
	}
	/** An action of a card's or a device's panel (its `action()`); false: none there, or no actions. */
	public async panelAction(target: PanelTarget, name: string, value?: unknown) {
		const plain = "slot" in target ? { slot: target.slot } : { device: target.device };
		return (await this.request<{ done: boolean }>("panelAction", { target: plain, name, value })).done;
	}
	/**
	 * Native traps (a ROM's routines run in JS): the set `name` on or off; without a name, only the sets. Rejects
	 * with the worker's error (an unknown set).
	 */
	public async setNativeTraps(name?: string, on = false) {
		const r = await this.request<{ sets?: { name: string; on: boolean }[]; error?: string }>("setNativeTraps", {
			name,
			on,
		});
		if (r.error) throw new Error(r.error);
		return r.sets ?? [];
	}
	/** The profiler (cycles by address and BASIC line): on (cleared unless `clear` is false) or off (kept). */
	public setProfiler(enabled: boolean, clear = true) {
		return this.request<{ enabled: boolean }>("setProfiler", { enabled, clear });
	}
	public clearProfile() {
		return this.request("clearProfile");
	}
	/** What the profiler recorded since it was enabled or cleared. */
	public getProfile() {
		return this.request<ProfileSnapshot>("getProfile");
	}
	/** The last `count` instructions recorded (all if omitted), oldest first. */
	public getInstructionTrace(count?: number) {
		return this.request<TraceSnapshot>("getInstructionTrace", { count });
	}
	public setTraceSize(size: number) {
		this.client.post({ command: "setTraceSize", size });
	}
	public getTrace() {
		this.client.post({ command: "getTrace" });
	}
	/** Clears both traces (the jumps log and the instruction trace). */
	public clearTrace() {
		this.client.post({ command: "clearTrace" });
		this.client.post({ command: "clearInstructionTrace" });
		this.setTraceOverflow(false);
		this.lastTraceDropped = null;
	}
	/** Redraws the frame from memory (the screen isn't redrawn while paused); resolves once it is drawn. */
	public async refreshVideo(): Promise<void> {
		await this.request("refreshVideo");
	}

	/** Save states (cpu/saveStates.ts), kept in the worker: lost when the VM is rebuilt. */
	private async stateRequest<T>(command: string, data: object = {}): Promise<T> {
		return (await this.checkedRequest<{ result: T }>(command, data)).result;
	}
	public saveMachineState(name: string, meta: SaveStateMeta = {}) {
		return this.stateRequest<SaveStateInfo>("saveState", { name, meta });
	}
	/** Stops the machine (as paused) and puts the state back; undefined when there is no state `name`. */
	public restoreMachineState(name: string) {
		return this.stateRequest<SaveStateInfo | undefined>("restoreState", { name });
	}
	public listMachineStates() {
		return this.stateRequest<SaveStateInfo[]>("listStates");
	}
	/** Without a name, deletes them all. Returns the names deleted. */
	public deleteMachineStates(name?: string) {
		return this.stateRequest<string[]>("deleteStates", { name });
	}

	/**
	 * The memory behind a point of the screen (a mouse event's clientX / clientY), as the machine's video
	 * drew it. Undefined outside the picture, or when the machine doesn't map its screen.
	 */
	public async locateOnScreen(clientX: number, clientY: number): Promise<ScreenLocation | undefined> {
		const point = this.videoOutput?.clientToBuffer(clientX, clientY);
		if (!point) return undefined;
		const { location } = await this.request<{ location?: ScreenLocation }>("screenToAddress", point);
		return location;
	}

	/**
	 * Where a point of the screen (a mouse event's clientX / clientY) falls on the picture, 0..1 on each axis,
	 * clamped: over the border, the nearest edge. Undefined outside the view (the canvas' empty margins) or
	 * without video.
	 */
	public clientToPicture(clientX: number, clientY: number): { u: number; v: number } | undefined {
		const point = this.videoOutput?.clientToBuffer(clientX, clientY);
		const picture = this.pictureRect ?? this.viewRect;
		if (!point || !picture || picture.width <= 0 || picture.height <= 0) return undefined;
		const unit = (value: number) => Math.min(1, Math.max(0, value));
		// The pixel's centre: the last pixel reaches 1 (minus half a pixel), the window's maximum once rounded
		return {
			u: unit((point.x - picture.x + 0.5) / picture.width),
			v: unit((point.y - picture.y + 0.5) / picture.height),
		};
	}

	/**
	 * The screen as a PNG, as displayed: the visible part of the video buffer (border included), at its
	 * resolution, built from the buffer and the palette (not the canvas: exact pixels, whatever the canvas
	 * size or scaling). When paused, the frame is redrawn from memory first.
	 * `border: false`: the picture alone, at its mode's own resolution (//e: 560x192, the video card's bitmap
	 * 320x200), when the machine's video says where it is and what it is; else the view as above.
	 * Used by the toolbar's Save Screenshot and the MCP `screenshot` tool. Undefined if the machine has no video.
	 */
	public async screenshot({
		border = true,
		region,
		scale = 1,
	}: {
		border?: boolean;
		region?: ScreenshotRegion;
		scale?: number;
	} = {}): Promise<Screenshot | undefined> {
		const video = this.video;
		if (!video || !this.videoMemory) return undefined;
		if (!this._isRunning) await this.refreshVideo();
		const fullView = { x: 0, y: 0, width: video.width, height: video.height };
		const view: VideoPictureRect = (!border && this.pictureRect) || this.viewRect || fullView;
		const { x, y, width, height } = view;
		const size = view.resolution ?? { width, height };
		const cropped = cropVideoBuffer(this.videoMemory, video.width, { x, y, width, height });
		let pixels: Uint8Array = shrinkPixels(cropped, width, height, size.width, size.height);
		let out: { width: number; height: number; region?: ScreenshotRegion } = {
			width: size.width,
			height: size.height,
		};
		if (region) {
			const area = clampRegion(region, size.width, size.height);
			pixels = cropPixels(pixels, size.width, area);
			out = { width: area.width, height: area.height, region: area };
		}
		const factor = Math.max(1, Math.min(8, Math.floor(scale)));
		if (factor > 1) {
			pixels = scalePixels(pixels, out.width, out.height, factor);
			out = { ...out, width: out.width * factor, height: out.height * factor };
		}
		const png = await encodeIndexedPng(out.width, out.height, pixels, this.palette ?? grayscalePalette());
		return { width: out.width, height: out.height, png, region: out.region, scale: factor };
	}
	public mute(enabled: boolean) {
		this.client.post({ command: "mute", enabled });
	}

	public getBank(address: number) {
		return this.bus?.getBank?.(address) ?? 0;
	}

	public getScope(address: number): string {
		return this.bus?.getScope?.(address) ?? "main";
	}

	public getScopes(): string[] {
		return this.bus?.getScopes?.() ?? ["main"];
	}

	public search(
		pattern: (number | null)[],
		startAddress: number,
		endAddress: number,
		is7Bit: boolean,
		candidates?: number[][],
	) {
		return this.bus?.search(pattern, startAddress, endAddress, is7Bit, candidates);
	}

	// No `read`: the bus here is a copy, its I/O reads ($C0xx on the Apple) would flip this copy's soft switches and
	// skew the reads after them (banking resynced at the next frame only). Look with `readPhysical` or `readAsCpu`.

	/** The byte at `address` without side effects; banked addresses (`$1:2000`) and `overrides` per the bus. */
	public readPhysical(address: number, overrides?: Dict | string): number {
		if (this.bus?.readPhysical) return this.bus.readPhysical(address, overrides);
		return this.bus ? this.bus.read(address) : (this.sharedMemory[address] ?? 0);
	}

	/** What the CPU would read at `address` (current banking), without I/O side effects. */
	public readAsCpu(address: number): number {
		return this.bus?.readAsCpu ? this.bus.readAsCpu(address) : this.readPhysical(address);
	}

	public readPhysicalRange(address: number, length: number, overrides?: Dict | string): Uint8Array {
		if (this.bus?.readPhysicalRange) return this.bus.readPhysicalRange(address, length, overrides);

		// Fallback if bus doesn't implement it
		const data = new Uint8Array(length);
		for (let i = 0; i < length; i++) {
			data[i] = this.readPhysical(address + i, overrides);
		}
		return data;
	}

	public writePhysical(address: number, value: number, overrides?: Dict) {
		if (this.bus?.writePhysical) this.bus.writePhysical(address, value, overrides);
		else this.updateMemory(address, value);
	}

	// write from the thread for I/O (only mem is shared)
	public writeIO(address: number, value: number) {
		this.bus?.ioWrite(address, value, this.client.worker);
	}

	public updateMemory(addr: number, value: number) {
		if (this.bus) this.bus.write(addr, value);
		else this.sharedMemory[addr] = value;
	}

	/** The CPU registers as they are now in the shared buffer (the worker writes them as it runs). */
	public getRegisters() {
		return readRegisters(this.sharedRegisters);
	}

	public saveRegisters() {
		this.stateStack.push(this.getRegisters());
	}

	/**
	 * Pops what saveRegisters pushed. `keepFlags`: the P bits that stay as they are now (the others are restored).
	 * Paused only, as `updateRegister`.
	 */
	public restoreRegisters(keepFlags = 0) {
		this.assertPaused("restoreRegisters");
		const state = this.stateStack.pop();
		if (!state) return;
		const status = this.sharedRegisters.getUint8(REG_STATUS_OFFSET);
		for (const reg of ["A", "X", "Y", "SP", "PC"] as const) writeRegister(this.sharedRegisters, reg, state[reg]);
		this.sharedRegisters.setUint8(REG_STATUS_OFFSET, (state.P & ~keepFlags) | (status & keepFlags));
	}

	/**
	 * Paused only (throws otherwise, `pauseAndWait` first): while the CPU runs, it holds its registers in locals and
	 * writes them back over the shared buffer at the end of each slice, so a write here would be lost.
	 */
	public updateRegister(reg: keyof EmulatorRegisters, value: number) {
		this.assertPaused("updateRegister");
		writeRegister(this.sharedRegisters, reg, value);
	}

	/** Running, or about to (`play()` sent): the registers can't be written. */
	private assertPaused(what: string) {
		if (this.isRunningOrStarting) throw new Error(`${what}: the machine is running, pause it first`);
	}

	/** Where the screen sits in its area when there is room around it (the layout's screen anchor) */
	public setVideoAlign(align: VideoAlign) {
		this.videoAlign = align;
		this.videoOutput?.setAlign(align);
	}

	public setDebugOverrides(category: string, overrides: Dict) {
		// Scaling is a display concern handled on the main thread, not by the machine's renderer.
		// Scale (on unless turned off) fits the window, by whole multiples with integer scaling;
		// off, the picture keeps its original size.
		if (category === "video") {
			this.videoScaling =
				overrides.wannaScale === false ? "native" : overrides.integerScaling ? "integer" : "fit";
			this.videoOutput?.setScaling(this.videoScaling);
		}
		this.client.post({
			command: "setDebugOverrides",
			category,
			overrides: { ...overrides },
		});
	}

	/** The card types in its slots (one per type, however many slots it is in). */
	private get slotCards(): SlotCardType[] {
		const cardIds = new Set(Object.values(this.slotLayout ?? {}));
		return this.machineConfig.slots?.cards.filter((card) => cardIds.has(card.id)) ?? [];
	}

	/** Its input devices: the machine's own, then those of the cards in its slots (the AppleMouse's mouse). */
	public get inputs(): MachineInputDevice[] {
		return [...(this.machineConfig.inputs ?? []), ...this.slotCards.flatMap((card) => card.inputs ?? [])];
	}

	/** The machine's joystick controls (none if it has no joystick) */
	public joystickControls() {
		return this.inputs.filter((d) => d.type === "joystick").flatMap((d) => d.controls);
	}

	/** Turns the keyboard joystick on / off, binds its keys, and remembers it for this machine. */
	public setKeyboardJoystick(config: KeyboardJoystickConfig) {
		saveKeyboardJoystickConfig(this.machineConfig.name, config);
		this.input.joystick.configure(this.joystickControls(), config);
	}

	public setAnalogInput(index: number, value: number) {
		if (index >= 0 && index < MAX_ANALOG_INPUTS)
			this.sharedRegisters.setFloat32(INPUT_ANALOG_0_OFFSET + index * 4, value, true);
	}

	public setDigitalInput(value: number) {
		this.sharedRegisters.setUint16(INPUT_DIGITAL_OFFSET, value, true);
	}

	public setInputButton(index: number, pressed: boolean) {
		const current = this.sharedRegisters.getUint16(INPUT_DIGITAL_OFFSET, true);
		const mask = 1 << index;
		const newValue = pressed ? current | mask : current & ~mask;
		this.sharedRegisters.setUint16(INPUT_DIGITAL_OFFSET, newValue, true);
	}

	/**
	 * The machine's debug options and its cards' (those in a slot). The options of an output only while the monitor is
	 * on it: a video card's "video" ones, the machine's own tests.
	 */
	public getDebugOptions(): DebugGroup[] {
		const cards = this.slotCards;
		const onMonitor = this.slotLayout?.[this._monitor];
		const cardOptions = cards.flatMap((card) =>
			(card.debug ?? []).filter((group) => !card.video || group.category !== "video" || card.id === onMonitor),
		);
		// Only the machine's own output has tests
		const tests = this._monitor === 0 ? (this.video?.tests ?? []) : [];
		return [...(this.machineConfig.debug?.options ?? []), ...cardOptions, ...tests].map((group) =>
			group.category === "video" ? this.withCanvasSize(group) : group,
		);
	}

	/**
	 * The Canvas Size options as this machine has them: Width / Height start at, and can't go below, its own canvas
	 * size; the border sliders reach the canvas' full border. The note warns when the values ask for another size than the one it runs with: applied at the next reboot
	 * (the video buffer is allocated once).
	 */
	private withCanvasSize(group: DebugGroup): DebugGroup {
		const base = this.baseVideoSize;
		const video = this.video;
		if (!base || !video) return group;
		const sizes: Record<string, number> = { customWidth: base.width, customHeight: base.height };
		// The border sliders' range is the machine's at its conf size: as much again as the canvas has more, each side
		const conf = this.machineConfig.video ?? video;
		const borderGrowth: Record<string, number> = {
			borderWidth: Math.floor((video.width - conf.width) / 2),
			borderHeight: Math.floor((video.height - conf.height) / 2),
		};
		// The size the next machine gets from these values: see the constructor and savedCanvasSize
		const message = (values: Record<string, unknown>) => {
			const custom = values.canvasSize === "CUSTOM";
			const size = (value: unknown, min: number) =>
				custom && typeof value === "number" && Number.isFinite(value) ? Math.max(min, Math.round(value)) : min;
			const width = size(values.customWidth, base.width);
			const height = size(values.customHeight, base.height);
			if (width === video.width && height === video.height) return undefined;
			return `Canvas ${width}×${height} after a machine reboot (now ${video.width}×${video.height}).`;
		};
		return {
			...group,
			rows: group.rows.map((row) =>
				row.map((opt) => {
					if (opt.id === "canvasSizeNote") return { ...opt, message, level: "warning" as const };
					const growth = borderGrowth[opt.id];
					if (growth !== undefined && opt.max !== undefined) {
						const max = Math.max(opt.min ?? 0, opt.max + growth);
						return { ...opt, max, defaultValue: max }; // the full border, by default
					}
					const size = sizes[opt.id];
					return size === undefined ? opt : { ...opt, min: size, defaultValue: size };
				}),
			),
		};
	}

	/** Its slots and their cards, as it was built (none: the machine has no slots) */
	public get slots() {
		return slotContents(this.machineConfig.slots, this.slotLayout);
	}

	/** The video cards plugged in (they have an output of their own), by slot */
	public get videoCards() {
		return videoOutputs(this.machineConfig.slots, this.slotLayout);
	}

	/** The outputs the monitor can be plugged into: the machine's own (0), then its video cards' (their slot). */
	public get monitors(): { output: number; label: string }[] {
		const cards = this.videoCards;
		if (!cards.length) return [];
		return [
			{ output: 0, label: "Motherboard" },
			...cards.map((card) => ({ output: card.slot, label: `Slot ${card.slot}: ${card.label}` })),
		];
	}

	public get monitor() {
		return this._monitor;
	}

	/** Plugs the monitor into an output (see `monitors`), live: the machine keeps running. */
	public setMonitor(output: number) {
		if (!this.monitors.some((monitor) => monitor.output === output))
			throw new Error(
				`monitor: no output ${output} (${this.monitors.map((m) => m.output).join(", ") || "none"})`,
			);
		this.client.post({ command: "setMonitor", output });
		if (output === this._monitor) return;
		this._monitor = output;
		this.onMonitor?.(output);
	}

	public getMachineStateSpecs() {
		return this.bus?.getMachineStateSpecs ? this.bus.getMachineStateSpecs() : [];
	}

	public terminate() {
		this.isRendering = false;
		this.videoOutput?.destroy();
		this.input.detach();
		this.audio.close();
		this.client.terminate();
		this.stopTracePolling();

		console.log("VM: Worker terminated.");
	}
}

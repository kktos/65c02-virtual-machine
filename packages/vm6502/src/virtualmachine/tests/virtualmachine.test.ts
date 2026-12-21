import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { MachineConfig } from "@/types/machine.interface";
import { DEFAULT_KEYBOARD_JOYSTICK } from "../keyboardJoystick";
import { useSettings } from "@/composables/useSettings";
import { conflictingDebuggerAction, type DebuggerShortcut } from "../debuggerShortcuts";

const outputs: { destroyed: boolean }[] = [];
vi.mock("@/virtualmachine/video/video.output", () => ({
	VideoOutput: class {
		destroyed = false;
		constructor() {
			outputs.push(this);
		}
		setPalette() {}
		setViewRect() {}
		setScaling() {}
		render() {}
		destroy() {
			this.destroyed = true;
		}
	},
	cropVideoBuffer: () => new Uint8Array(),
	grayscalePalette: () => new Uint8Array(),
}));

const { VirtualMachine } = await import("../virtualmachine.class");

/** Stands for the CPU worker: keeps what the VM posts, and answers as the worker would. */
class FakeWorker {
	static last: FakeWorker;
	posted: Record<string, unknown>[] = [];
	onmessage: ((event: MessageEvent) => void) | null = null;
	onerror: ((event: ErrorEvent) => void) | null = null;
	constructor() {
		FakeWorker.last = this;
	}
	postMessage(data: Record<string, unknown>) {
		this.posted.push(data);
	}
	terminate() {}
	emit(data: object) {
		this.onmessage?.({ data } as MessageEvent);
	}
	commands = () => this.posted.map((m) => m.command);
	waitFor = (command: string) => vi.waitFor(() => expect(this.commands()).toContain(command));
}

const listeners = new Map<string, (event: unknown) => void>();
let frames = 0;

const machine = (bus = "klaus-test-suite/klaus.bus"): MachineConfig =>
	({
		name: "test",
		bus: { path: bus, class: "Bus" },
		memory: { size: 0x10000 },
		video: { width: 8, height: 8 },
		inputs: [{ type: "joystick", controls: [{ id: "axis_x", label: "X", type: "axis", index: 0 }] }],
	}) as unknown as MachineConfig;

/** Settled within a few ticks? `undefined` while still pending. */
const settled = async (promise: Promise<unknown>) => {
	let state: "resolved" | "rejected" | undefined;
	promise.then(
		() => (state = "resolved"),
		() => (state = "rejected"),
	);
	for (let i = 0; i < 5; i++) await Promise.resolve();
	return state;
};

beforeEach(() => {
	listeners.clear();
	outputs.length = 0;
	frames = 0;
	vi.stubGlobal("Worker", FakeWorker);
	vi.stubGlobal("window", {
		addEventListener: (type: string, fn: (event: unknown) => void) => listeners.set(type, fn),
		removeEventListener: (type: string) => listeners.delete(type),
		setInterval,
	});
	vi.stubGlobal("requestAnimationFrame", () => ++frames);
	vi.spyOn(console, "log").mockImplementation(() => undefined);
	vi.spyOn(console, "error").mockImplementation(() => undefined);
});

afterEach(() => {
	vi.unstubAllGlobals();
	vi.restoreAllMocks();
});

describe("VirtualMachine start-up failures", () => {
	it("rejects ready and the requests when the bus module is missing", async () => {
		const vm = new VirtualMachine(machine("nowhere/none.bus"));
		const pending = vm.reset();
		await expect(vm.ready).rejects.toThrow("Could not find the bus module");
		await expect(pending).rejects.toThrow("Could not find the bus module");
		await expect(vm.step()).rejects.toThrow("Could not find the bus module");
		expect(FakeWorker.last.commands()).not.toContain("init");
	});

	it("rejects ready and the requests when the worker can't set the machine up", async () => {
		const vm = new VirtualMachine(machine());
		const worker = FakeWorker.last;
		const pending = vm.reset();
		await worker.waitFor("init");
		worker.emit({ type: "initFailed", error: "no ROM" });
		await expect(vm.ready).rejects.toThrow("no ROM");
		await expect(pending).rejects.toThrow("no ROM");
		await expect(vm.getInterrupts()).rejects.toThrow("no ROM");
	});

	it("rejects ready when the worker fails to load", async () => {
		const vm = new VirtualMachine(machine());
		FakeWorker.last.onerror?.({ message: "syntax error", preventDefault() {} } as ErrorEvent);
		await expect(vm.ready).rejects.toThrow("syntax error");
	});

	it("starts once the worker is ready, and answers the requests", async () => {
		const vm = new VirtualMachine(machine());
		const worker = FakeWorker.last;
		await worker.waitFor("init");
		worker.emit({ type: "ready" });
		await expect(vm.ready).resolves.toBeUndefined();

		const reset = vm.reset();
		const { id } = worker.posted.find((m) => m.command === "reset") as { id: number };
		worker.emit({ type: "reply", id });
		await expect(reset).resolves.toBeUndefined();
		// An error after start-up isn't a failed start
		worker.onerror?.({ message: "late", preventDefault() {} } as ErrorEvent);
		const step = vm.step();
		expect(await settled(step)).toBeUndefined();
	});
});

describe("VirtualMachine.terminate", () => {
	it("rejects the requests under way and the ones after, leaves ready pending", async () => {
		const vm = new VirtualMachine(machine());
		await FakeWorker.last.waitFor("init");
		const pending = vm.step();
		vm.terminate();
		await expect(pending).rejects.toThrow("shut down");
		await expect(vm.reset()).rejects.toThrow("shut down");
		expect(await settled(vm.ready)).toBeUndefined();
	});
});

describe("VirtualMachine keyboard", () => {
	const key = (
		type: "keydown" | "keyup",
		code: string,
		options: Partial<
			Pick<KeyboardEvent, "altKey" | "ctrlKey" | "metaKey" | "shiftKey" | "key" | "preventDefault">
		> = {},
	) =>
		listeners.get(type)?.({
			type,
			code,
			key: code,
			ctrlKey: false,
			metaKey: false,
			altKey: false,
			shiftKey: false,
			target: null,
			preventDefault() {},
			...options,
		});
	const keyMessages = () =>
		FakeWorker.last.posted.filter((m) => m.command === "keydown" || m.command === "keyup").map((m) => m.command);

	it("sends the keyup of a joystick key that went down with Ctrl", () => {
		const vm = new VirtualMachine(machine());
		vm.setKeyboardJoystick({ ...DEFAULT_KEYBOARD_JOYSTICK, enabled: true });
		key("keydown", "ArrowLeft", { ctrlKey: true });
		key("keyup", "ArrowLeft");
		expect(keyMessages()).toEqual(["keydown", "keyup"]);
	});

	it("keeps a plain joystick key away from the machine keyboard", () => {
		const vm = new VirtualMachine(machine());
		vm.setKeyboardJoystick({ ...DEFAULT_KEYBOARD_JOYSTICK, enabled: true });
		key("keydown", "ArrowLeft");
		key("keyup", "ArrowLeft");
		expect(keyMessages()).toEqual([]);
	});

	it("keeps a Cmd shortcut away from the machine keyboard: Cmd-V pastes, no v typed", () => {
		new VirtualMachine(machine());
		key("keydown", "v", { metaKey: true });
		expect(keyMessages().filter((m) => m === "keydown")).toEqual([]);
	});

	it.each(["MacIntel", "Win32"])("uses only the function-key defaults on %s", (platform) => {
		vi.stubGlobal("navigator", { platform });
		new VirtualMachine(machine());
		const worker = FakeWorker.last;
		key("keydown", "Backslash", { metaKey: true });
		key("keydown", "Quote", { metaKey: true });
		key("keydown", "Semicolon", { metaKey: true });
		key("keydown", "Semicolon", { metaKey: true, shiftKey: true });
		key("keydown", "F5");
		worker.emit({ type: "isRunning", isRunning: true });
		key("keydown", "F5");
		worker.emit({ type: "isRunning", isRunning: false });
		key("keydown", "F10", { altKey: true });
		key("keydown", "F11");
		key("keydown", "F11", { shiftKey: true, altKey: true });

		expect(worker.commands()).toEqual(["run", "pause", "stepOver", "step", "stepOut"]);
		expect(worker.posted[2]).toMatchObject({ through: true });
		expect(worker.posted[4]).toMatchObject({ through: true });
	});

	it("replaces the default with the recorded AZERTY shortcut and frees its old key", () => {
		vi.stubGlobal("navigator", { platform: "MacIntel" });
		new VirtualMachine(machine());
		const { settings } = useSettings();
		const shortcut: DebuggerShortcut = {
			code: "KeyQ",
			key: "a",
			metaKey: true,
			ctrlKey: false,
			shiftKey: false,
			altKey: false,
		};
		const overrides = { stepOver: shortcut };
		expect(conflictingDebuggerAction("runPause", { ...shortcut, altKey: true }, overrides)).toBe("stepOver");
		const f10 = { ...shortcut, code: "F10", key: "F10", metaKey: false };
		expect(conflictingDebuggerAction("runPause", f10, {})).toBe("stepOver");
		expect(conflictingDebuggerAction("runPause", f10, overrides)).toBeUndefined();

		try {
			settings.disassembly.shortcuts = overrides;
			key("keydown", "F10");
			key("keydown", "KeyQ", { metaKey: true, key: "a" });
			key("keydown", "KeyQ", { metaKey: true, altKey: true, key: "æ" });
			settings.disassembly.shortcuts.stepOver = null;
			key("keydown", "KeyQ", { metaKey: true, key: "a" });
			key("keydown", "F10");

			expect(FakeWorker.last.commands()).toEqual(["keydown", "stepOver", "stepOver", "stepOver"]);
			expect(FakeWorker.last.posted.slice(1).map((message) => message.through)).toEqual([false, true, false]);
		} finally {
			settings.disassembly.shortcuts = {};
		}
	});
});

describe("VirtualMachine.initVideo", () => {
	it("called twice: one frame loop, the first output destroyed", () => {
		const vm = new VirtualMachine(machine());
		const canvas = {} as HTMLCanvasElement;
		vm.initVideo(canvas);
		vm.initVideo(canvas);
		expect(frames).toBe(1);
		expect(outputs.map((o) => o.destroyed)).toEqual([true, false]);
	});
});

describe("VirtualMachine state callbacks", () => {
	it("reports the frame's aspect as the view rect changes", () => {
		const vm = new VirtualMachine(machine());
		const aspects: number[] = [];
		vm.onVideoAspect = (aspect) => aspects.push(aspect);
		expect(vm.videoAspect).toBe(1);
		const rect = (width: number, height: number) =>
			FakeWorker.last.emit({ type: "setViewRect", rect: { x: 0, y: 0, width, height } });
		rect(8, 4);
		rect(8, 4);
		rect(0, 0);
		expect(aspects).toEqual([2]);
		expect(vm.videoAspect).toBe(2);
	});

	it("reports a trace overflow, and its end when the trace is cleared", () => {
		const vm = new VirtualMachine(machine());
		const changes: boolean[] = [];
		vm.onTraceOverflow = (overflow) => changes.push(overflow);
		// A one-entry buffer: `total` entries logged, the same JSR each time (a tight loop)
		const trace = (total: number) =>
			FakeWorker.last.emit({ type: "trace", history: [{ type: "JSR", source: 1, target: 0 }], total });
		trace(1);
		trace(1);
		expect(vm.traceOverflow).toBe(false);
		trace(5);
		expect(vm.traceOverflow).toBe(true);
		trace(5);
		expect(vm.traceOverflow).toBe(false);
		trace(9);
		vm.clearTrace();
		trace(3); // the first poll after a clear sets the baseline
		expect(changes).toEqual([true, false, true, false]);
	});

	it("hands the hypercalls to onHypercall", () => {
		const vm = new VirtualMachine(machine());
		const onHypercall = vi.fn();
		vm.onHypercall = onHypercall;
		const call = { cmd: 0x01, address: 0x300, length: 2, stop: false, message: "hi" };
		FakeWorker.last.emit({ type: "hypercall", call });
		expect(onHypercall).toHaveBeenCalledWith(call);
	});
});

describe("VirtualMachine monitor", () => {
	const cardGroup = { label: "Card", category: "video", rows: [] };
	const withSlots = (slots: Record<number, string>): MachineConfig =>
		({
			...machine(),
			debug: { options: [{ label: "Own", category: "video", rows: [] }] },
			slots: {
				count: 7,
				cards: [
					{ id: "vc", label: "Video card", video: { width: 16, height: 8 }, debug: [cardGroup] },
					{ id: "other", label: "Other" },
				],
				default: slots,
			},
		}) as unknown as MachineConfig;

	it("no video card: no outputs, the card types' options not there", () => {
		const vm = new VirtualMachine(withSlots({ 2: "other" }));
		expect(vm.monitors).toEqual([]);
		expect(vm.monitor).toBe(0);
		expect(vm.getDebugOptions().map((g) => g.label)).toEqual(["Own"]);
	});

	it("a video card: the monitor on it, its options, the buffer sized for it", async () => {
		const vm = new VirtualMachine(withSlots({ 3: "vc", 5: "vc" }));
		expect(vm.monitors).toEqual([
			{ output: 0, label: "Motherboard" },
			{ output: 3, label: "Slot 3: Video card" },
			{ output: 5, label: "Slot 5: Video card" },
		]);
		expect(vm.monitor).toBe(3);
		// One set per card type
		expect(vm.getDebugOptions().map((g) => g.label)).toEqual(["Own", "Card"]);
		expect(vm.videoAspect).toBe(2);
		await FakeWorker.last.waitFor("init");
		const init = FakeWorker.last.posted.find((m) => m.command === "init") as { machine: { video: object } };
		expect(init.machine.video).toMatchObject({ width: 16, height: 8, monitor: 3 });
	});

	it("the saved output while there is a card there; setMonitor switches it live", () => {
		expect(new VirtualMachine(withSlots({ 3: "vc" }), {}, { monitor: 0 }).monitor).toBe(0);
		expect(new VirtualMachine(withSlots({ 3: "vc" }), {}, { monitor: 6 }).monitor).toBe(3);

		const vm = new VirtualMachine(withSlots({ 3: "vc" }));
		vm.setMonitor(0);
		expect(vm.monitor).toBe(0);
		expect(FakeWorker.last.posted).toContainEqual({ command: "setMonitor", output: 0 });
		expect(() => vm.setMonitor(4)).toThrow(/no output 4 \(0, 3\)/);
	});

	it("an output's options only while the monitor is on it: the card's video ones, the machine's tests", () => {
		const config = withSlots({ 3: "vc" });
		config.video = { ...config.video!, tests: [{ label: "Tests", category: "video", rows: [] }] };
		config.slots!.cards[0]!.debug!.push({ label: "Card memory", category: "memory", rows: [] });
		const vm = new VirtualMachine(config);
		const onMonitor = vi.fn();
		vm.onMonitor = onMonitor;
		expect(vm.getDebugOptions().map((g) => g.label)).toEqual(["Own", "Card", "Card memory"]);

		vm.setMonitor(0);
		expect(onMonitor).toHaveBeenCalledWith(0);
		// The card's other options stay
		expect(vm.getDebugOptions().map((g) => g.label)).toEqual(["Own", "Card memory", "Tests"]);

		vm.setMonitor(0);
		expect(onMonitor).toHaveBeenCalledTimes(1);
	});
});

describe("VirtualMachine inputs", () => {
	const mouse = { type: "mouse", label: "Mouse", controls: [{ id: "axis_x", label: "X", type: "axis", index: 2 }] };
	const withSlots = (slots: Record<number, string>): MachineConfig =>
		({
			...machine(),
			slots: { count: 7, cards: [{ id: "mouse", label: "Mouse card", inputs: [mouse] }], default: slots },
		}) as unknown as MachineConfig;

	it("the machine's own, then its cards' while they are in a slot (one set per card type)", () => {
		expect(new VirtualMachine(withSlots({})).inputs.map((d) => d.type)).toEqual(["joystick"]);
		expect(new VirtualMachine(withSlots({ 4: "mouse" })).inputs.map((d) => d.type)).toEqual(["joystick", "mouse"]);
		expect(
			new VirtualMachine(withSlots({ 2: "mouse", 4: "mouse" }), { slots: { 2: "mouse", 4: "mouse" } }).inputs,
		).toHaveLength(2);
		// The user's layout, not the default
		expect(new VirtualMachine(withSlots({ 4: "mouse" }), { slots: {} }).inputs.map((d) => d.type)).toEqual([
			"joystick",
		]);
	});
});

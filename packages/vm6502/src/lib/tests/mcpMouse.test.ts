import { beforeEach, describe, expect, it, vi } from "vitest";
import { ref, shallowRef } from "vue";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

const isRunning = ref(true);
const mouse = {
	type: "mouse",
	label: "Mouse",
	controls: [
		{ id: "axis_x", label: "X", type: "axis", index: 2 },
		{ id: "axis_y", label: "Y", type: "axis", index: 3 },
		{ id: "btn_0", label: "Left", type: "button", index: 4 },
		{ id: "btn_1", label: "Right", type: "button", index: 5 },
		{ id: "absolute", label: "Absolute", type: "button", index: 6 },
	],
};
const vm = {
	ready: Promise.resolve(),
	machineConfig: { name: "apple2e" },
	inputs: [mouse] as unknown[],
	setAnalogInput: vi.fn(),
	setInputButton: vi.fn(),
};

vi.mock("@/composables/useMachine", () => ({ useMachine: () => ({ vm: shallowRef(vm), isRunning }) }));
vi.mock("@/composables/useCommands", () => ({ useCommands: () => ({}) }));
vi.mock("@/composables/useSymbols", () => ({ useSymbols: () => ({ getAddressForLabel: () => undefined }) }));

const { findTool } = await import("@/lib/mcp/tools");
const call = (input: Record<string, unknown> = {}) =>
	findTool("mouse")!
		.execute(input, {})
		.then((r) => JSON.parse(r as string));

describe("mouse tool", () => {
	beforeEach(() => {
		vi.clearAllMocks();
		isRunning.value = true;
		vm.inputs = [mouse];
	});

	it("puts the pointer at a point of the picture: the axes, the absolute input on", async () => {
		expect(await call({ x: 0.25, y: 1 })).toEqual({ x: 0.25, y: 1 });
		expect(vm.setAnalogInput.mock.calls).toEqual([
			[2, 0.25],
			[3, 1],
		]);
		expect(vm.setInputButton).toHaveBeenCalledWith(6, true);
	});

	it("presses and releases a button, after the move", async () => {
		await call({ x: 0.5, y: 0.5, button: "down" });
		expect(vm.setInputButton.mock.calls).toEqual([
			[6, true],
			[4, true],
		]);
		await call({ button: "up", which: 1 });
		expect(vm.setInputButton).toHaveBeenLastCalledWith(5, false);
		expect(vm.setAnalogInput).toHaveBeenCalledTimes(2);
	});

	it("clicks: down, held, up", async () => {
		vi.useFakeTimers();
		const done = call({ button: "click", hold_ms: 50 });
		await vi.advanceTimersByTimeAsync(0);
		expect(vm.setInputButton.mock.calls).toEqual([[4, true]]);
		await vi.advanceTimersByTimeAsync(50);
		expect(await done).toEqual({ button: "click", which: 0 });
		expect(vm.setInputButton).toHaveBeenLastCalledWith(4, false);
		vi.useRealTimers();
	});

	it("paused: no click, a note for the rest", async () => {
		isRunning.value = false;
		await expect(call({ button: "click" })).rejects.toThrow(/running/);
		expect((await call({ button: "down" })).note).toMatch(/paused/);
	});

	it("rejects bad input, before touching the mouse", async () => {
		await expect(call()).rejects.toThrow("x, y or button expected");
		await expect(call({ x: 0.5 })).rejects.toThrow("both or neither");
		await expect(call({ x: 2, y: 0 })).rejects.toThrow("between 0 and 1");
		await expect(call({ button: "drag" })).rejects.toThrow("down, up or click");
		expect(vm.setAnalogInput).not.toHaveBeenCalled();
		expect(vm.setInputButton).not.toHaveBeenCalled();
	});

	it("no mouse: says so", async () => {
		vm.inputs = [];
		await expect(call({ x: 0, y: 0 })).rejects.toThrow("has no mouse");
	});
});

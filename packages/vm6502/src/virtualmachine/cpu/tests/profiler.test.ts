import { beforeEach, describe, expect, it, vi } from "vitest";
import { clearBreakpoints } from "../breakpoints";
import { initCPU, setBreakOnBrk, setClockSpeed, setHypercalls, setRunning, stepInstructions } from "../cpu.65c02";
import { readProfile, setProfileLine, setProfiler } from "../profiler";
import { REG_CYCLES_OFFSET, REG_PC_OFFSET, REG_SP_OFFSET, REG_STATUS_OFFSET } from "../shared-memory";
import { createMockBus, NoSliceChannel } from "./cpu-test-helpers";

/** The profile as { address: cycles } and { line: cycles }. */
const profile = () => {
	const p = readProfile();
	return {
		total: p.total,
		addresses: Object.fromEntries([...p.addresses].map((a, i) => [a, p.addressCycles[i]])),
		lines: Object.fromEntries([...p.lines].map((l, i) => [l, p.lineCycles[i]])),
	};
};

describe("cycles and the profiler", () => {
	let memory: Uint8Array;
	let registersView: DataView;

	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: vi.fn() });
		vi.stubGlobal("performance", { now: () => 0 });
		vi.stubGlobal(
			"requestAnimationFrame",
			vi.fn(() => 0),
		);
		vi.stubGlobal("setTimeout", vi.fn());
		vi.stubGlobal("MessageChannel", NoSliceChannel);

		memory = new Uint8Array(0x10000);
		registersView = new DataView(new ArrayBuffer(64));
		initCPU(createMockBus(memory), registersView, null, memory, new Uint8Array(256));
		setClockSpeed(0);
		clearBreakpoints();
		setRunning(false);
		setBreakOnBrk(true);
		setHypercalls(false);
		registersView.setUint8(REG_SP_OFFSET, 0xff);
		registersView.setUint8(REG_STATUS_OFFSET, 0x24);

		// $300: INX (2), LDA #$42 (2), STA $75 (3), JMP $0300 (3)
		memory.set([0xe8, 0xa9, 0x42, 0x85, 0x75, 0x4c, 0x00, 0x03], 0x300);
		registersView.setUint16(REG_PC_OFFSET, 0x300, true);
		setProfileLine(undefined);
		setProfiler(false);
	});

	it("counts the cycles run, from what the view holds", () => {
		registersView.setFloat64(REG_CYCLES_OFFSET, 100, true);
		stepInstructions(4);
		expect(registersView.getFloat64(REG_CYCLES_OFFSET, true)).toBe(110);
		stepInstructions(1);
		expect(registersView.getFloat64(REG_CYCLES_OFFSET, true)).toBe(112);
	});

	it("records nothing when off", () => {
		stepInstructions(4);
		expect(readProfile().total).toBe(0);
	});

	it("adds each instruction's cycles to its address", () => {
		setProfiler(true);
		stepInstructions(8); // the loop twice
		expect(profile()).toMatchObject({ total: 20, addresses: { 0x300: 4, 0x301: 4, 0x303: 6, 0x305: 6 } });
		expect(readProfile().lines).toHaveLength(0);
	});

	it("and to the line word as it was before the instruction", () => {
		setProfileLine(0x75);
		memory[0x75] = 10;
		setProfiler(true);
		stepInstructions(4); // STA $75 writes $42: its own cycles still go to line 10, the JMP's to $42
		expect(profile().lines).toEqual({ 10: 7, 0x42: 3 });
	});

	it("start clears, off keeps", () => {
		setProfiler(true);
		stepInstructions(2);
		setProfiler(false);
		stepInstructions(2);
		expect(readProfile()).toMatchObject({ enabled: false, total: 4 });
		setProfiler(true, false);
		stepInstructions(2);
		expect(readProfile().total).toBe(8);
		setProfiler(true);
		expect(readProfile().total).toBe(0);
	});
});

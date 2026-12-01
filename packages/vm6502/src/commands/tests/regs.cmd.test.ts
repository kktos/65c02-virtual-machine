import "fake-indexeddb/auto";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import {
	REG_A_OFFSET,
	REG_PC_OFFSET,
	REG_SP_OFFSET,
	REG_STATUS_OFFSET,
	REG_X_OFFSET,
	REG_Y_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import type { EmulatorRegisters } from "@/types/emulatorstate.interface";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
await import("@/commands");
const { useCommands } = await import("@/composables/useCommands");
const { useBreakpoints } = await import("@/composables/useBreakpoints");
const { VirtualMachine: VM } = await import("@/virtualmachine/virtualmachine.class");
const { useMachine } = await import("@/composables/useMachine");
const { useVirtualRegisters } = await import("@/composables/useVirtualRegisters");

const { runCommand } = useCommands();
const registers = new DataView(new ArrayBuffer(64));
const memory = new Uint8Array(0x10000);
const fake = {
	isRunningOrStarting: false,
	play: vi.fn(),
	// The worker's stop: the registers are written only after it (updateRegister throws before)
	pauseAndWait: vi.fn(async () => {
		fake.isRunningOrStarting = false;
	}),
	addBP: vi.fn(),
	removeBP: vi.fn(),
	sharedRegisters: registers,
	stateStack: [] as EmulatorRegisters[],
	getRegisters: VM.prototype.getRegisters,
	saveRegisters: VM.prototype.saveRegisters,
	restoreRegisters: VM.prototype.restoreRegisters,
	updateRegister: VM.prototype.updateRegister,
	assertPaused: (VM.prototype as unknown as { assertPaused: unknown }).assertPaused,
	writePhysical: (address: number, value: number) => (memory[address] = value),
};
const vm = fake as unknown as VirtualMachine;

const run = (line: string) => runCommand(line, vm, { standalone: true });
const P = () => registers.getUint8(REG_STATUS_OFFSET);

beforeEach(() => {
	vi.clearAllMocks();
	registers.setUint8(REG_A_OFFSET, 0x11);
	registers.setUint8(REG_SP_OFFSET, 0xec);
	registers.setUint8(REG_STATUS_OFFSET, 0x34); // I set
	registers.setUint16(REG_PC_OFFSET, 0xc27d, true);
});

describe("regs", () => {
	it("restore puts every register back, P included", async () => {
		await run("regs save");
		registers.setUint8(REG_A_OFFSET, 0x99);
		registers.setUint8(REG_STATUS_OFFSET, 0x30 | 0x80); // I clear, N set
		await run("regs restore");
		expect(registers.getUint8(REG_A_OFFSET)).toBe(0x11);
		expect(P()).toBe(0x34);
	});

	it("return puts them back but the I flag, which stays as it is", async () => {
		await run("regs save");
		registers.setUint8(REG_A_OFFSET, 0x99);
		registers.setUint8(REG_STATUS_OFFSET, 0x30 | 0x80); // I clear (a CLI), N set
		await run("regs return");
		expect(registers.getUint8(REG_A_OFFSET)).toBe(0x11);
		expect(registers.getUint16(REG_PC_OFFSET, true)).toBe(0xc27d);
		expect(P()).toBe(0x30); // N restored, I as the routine left it
	});

	it("restore refuses while the machine runs (the CPU would write its own registers over it)", async () => {
		await run("regs save");
		registers.setUint8(REG_A_OFFSET, 0x99);
		fake.isRunningOrStarting = true;
		try {
			expect(() => vm.restoreRegisters()).toThrow(/running/);
			expect(registers.getUint8(REG_A_OFFSET)).toBe(0x99);
		} finally {
			fake.isRunningOrStarting = false;
			vm.restoreRegisters();
		}
	});
});

describe("G", () => {
	it("calls the routine, then puts the registers back but the I flag", async () => {
		await run("300G");
		expect(registers.getUint16(REG_PC_OFFSET, true)).toBe(0x300);
		expect(vm.play).toHaveBeenCalled();
		const hook = useBreakpoints().getBreakpoint({ type: "pc", address: 0xffff });
		expect(hook?.isTemporary).toBe(true);
		expect(hook?.command).toBe('regs return;print "done"');
	});

	it("pauses a running machine first, and resumes it after the routine", async () => {
		fake.isRunningOrStarting = true;
		try {
			await run("300G");
			expect(fake.pauseAndWait).toHaveBeenCalled();
			expect(registers.getUint16(REG_PC_OFFSET, true)).toBe(0x300);
			expect(vm.play).toHaveBeenCalled();
			const hook = useBreakpoints().getBreakpoint({ type: "pc", address: 0xffff });
			expect(hook?.command).toBe('regs return;print "done";run');
		} finally {
			fake.isRunningOrStarting = false;
		}
	});
});

describe("regs, without argument", () => {
	const show = async (line: string) => {
		const report = await run(line);
		if (!report.ok) throw new Error(report.error);
		return report.output.map((o) => o.content).join("\n");
	};

	it("shows the CPU registers and the flags, a set one in capital", async () => {
		registers.setUint8(REG_X_OFFSET, 0x02);
		registers.setUint8(REG_Y_OFFSET, 0xa0);
		expect(await show("regs")).toBe("A=11 X=02 Y=A0 SP=EC PC=C27D P=34 nv-BdIzc");
	});
});

describe("virtual registers", () => {
	const output = async (line: string) => {
		const report = await run(line);
		if (!report.ok) throw new Error(report.error);
		return report.output.map((o) => o.content).join("\n");
	};

	beforeAll(async () => {
		// The VR command reads and writes the machine's memory: here the fake's
		Object.assign(fake, {
			readAsCpu: (addr: number) => memory[addr],
			readPhysical: (addr: number) => memory[addr],
			writeIO: (addr: number, value: number) => (memory[addr] = value),
		});
		useMachine().vm.value = vm;
		await output("vr kbd $c000 byte r");
		await output("vr ptr $06 word rw");
	});
	afterAll(() => useVirtualRegisters().clearVirtualRegisters());

	it("a word one reads and writes both its bytes, low first", async () => {
		await output("ptr = $1234");
		expect([memory[0x06], memory[0x07]]).toEqual([0x34, 0x12]);
		await output("x = ptr / 256"); // read in an expression
		expect(registers.getUint8(REG_X_OFFSET)).toBe(0x12);
	});

	it("is set by SET and by `name=`, its name in any case", async () => {
		expect(await output("set PTR $2000")).toBe("Register ptr set to $2000");
		expect(memory[0x07]).toBe(0x20);
		expect((await run("ptr = $10000")).ok).toBe(false);
	});

	it("refuses a write to a read-only one", async () => {
		expect((await run("kbd = 1")).error).toMatch(/read-only/);
	});

	it("can't take a CPU register's name", async () => {
		expect((await run("vr pc $300 byte rw")).error).toMatch(/CPU register/);
	});

	it("is shown by REGS after the CPU registers", async () => {
		memory[0xc000] = 0xc1;
		memory[0x06] = 0x00;
		memory[0x07] = 0x03;
		expect((await output("regs")).split("\n")[1]).toBe("kbd=C1 ptr=0300");
	});

	// Last: its register would show in REGS above
	it("tells the value it took, as the machine keeps it", async () => {
		const io = fake as unknown as { writeIO: (addr: number, value: number) => void };
		const writeIO = io.writeIO;
		io.writeIO = (addr, value) => (memory[addr] = Math.max(value, 1)); // as BANKSEL keeps aux off bank 0
		await output("vr br $c073 byte rw");
		expect(await output("br = 0")).toBe("Register br set to $01");
		io.writeIO = writeIO;
	});
});

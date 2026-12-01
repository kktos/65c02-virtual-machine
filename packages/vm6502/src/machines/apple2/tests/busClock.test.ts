// The bus clock (AppleBus BUS_MHZ): the cards and the devices count the //e's own 1.02 MHz, not the CPU's cycles, so
// that their frames and timers keep their real pace at any CPU speed; the //e's VBL ($C019) too.
import { describe, expect, it, vi } from "vitest";
import { MEMORY_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { AppleBus, BUS_MHZ, VIDEO_FRAME_CYCLES, VIDEO_VBL_START } from "../apple.bus";
import { apple2e } from "../apple.machine";

const newBus = () => {
	vi.stubGlobal("self", { postMessage: () => undefined });
	const buffer = new SharedArrayBuffer(MEMORY_OFFSET + apple2e.memory.size);
	const bus = new AppleBus(new Uint8Array(buffer, MEMORY_OFFSET, apple2e.memory.size));
	bus.setRegistersView(new DataView(buffer, 0, MEMORY_OFFSET)); // the joystick's inputs
	return bus;
};

/** A handler counting the cycles it was given. */
const counter = () => {
	const seen = { cycles: 0 };
	return { seen, tick: (cycles: number) => (seen.cycles += cycles) };
};

const RDVBLBAR = 0xc019;

describe("bus clock", () => {
	it("at the //e's speed, gives a bus handler the CPU's cycles one for one", () => {
		const bus = newBus();
		bus.setClockSpeed(1.02);
		const { seen, tick } = counter();
		bus.registerTickHandler(tick, undefined, true);
		bus.tick(12_345);
		bus.flushTicks();
		expect(seen.cycles).toBe(12_345);
	});

	it("with a faster CPU, gives a bus handler the bus clock's cycles, the others the CPU's", () => {
		const bus = newBus();
		bus.setClockSpeed(BUS_MHZ * 10);
		const busSide = counter();
		const cpuSide = counter();
		bus.registerTickHandler(busSide.tick, undefined, true);
		bus.registerTickHandler(cpuSide.tick);
		for (let index = 0; index < 10_000; index++) bus.tick(3);
		bus.flushTicks();
		expect(cpuSide.seen.cycles).toBe(30_000);
		expect(busSide.seen.cycles).toBe(3_000); // no cycle lost to the rounding
	});

	it("ticks a bus handler at its event, counted in the bus clock's cycles", () => {
		const bus = newBus();
		bus.setClockSpeed(BUS_MHZ * 4);
		const { seen, tick } = counter();
		const due = 100;
		bus.registerTickHandler(tick, () => due - seen.cycles, true);
		bus.tick(1); // its first schedule, at once
		for (let index = 0; index < 398; index++) bus.tick(1); // 399 CPU cycles: 99.75 of the bus clock
		expect(seen.cycles).toBeLessThan(due);
		bus.tick(1); // 400: due
		expect(seen.cycles).toBe(due);
	});

	it("at Max, keeps the bus clock at its pace from the CPU's speed measured", () => {
		const bus = newBus();
		bus.setClockSpeed(BUS_MHZ * 2);
		bus.setClockSpeed(0); // Max: the last ratio, until measured
		const { seen, tick } = counter();
		bus.registerTickHandler(tick, undefined, true);
		bus.tick(1000);
		bus.flushTicks();
		expect(seen.cycles).toBe(500);
		bus.setMeasuredClock(BUS_MHZ * 5);
		bus.tick(1000);
		bus.flushTicks();
		expect(seen.cycles).toBe(700);
	});

	it("$C019: bit 7 clear in the //e's VBL, its last 70 lines, at 60 Hz whatever the CPU's speed", () => {
		const bus = newBus();
		bus.setClockSpeed(BUS_MHZ * 20);
		expect(bus.read(RDVBLBAR) & 0x80).toBe(0x80);
		bus.tick(VIDEO_VBL_START * 20 - 20);
		expect(bus.read(RDVBLBAR) & 0x80).toBe(0x80);
		bus.tick(20);
		expect(bus.read(RDVBLBAR) & 0x80).toBe(0); // in the VBL
		bus.tick((VIDEO_FRAME_CYCLES - VIDEO_VBL_START) * 20);
		expect(bus.read(RDVBLBAR) & 0x80).toBe(0x80); // the next frame
	});
});

// ASOFT2.SYSTEM (applesoft2/system/): the system program run on the headless //e as ProDOS would start it (loaded at
// $2000, the MLI replaced by a trap at $BF00), then a program run through the stub it installed.
import { beforeAll, describe, expect, it } from "vitest";
import { REG_PC_OFFSET, REG_SP_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { compileApplesoft } from "../tools/applesoft-compiler";
import { tokenizeApplesoft } from "../tools/applesoft-tokenizer";
import {
	boot,
	buildRuntime,
	DRIVER,
	execFileSync,
	hasTsasm,
	KEYIN_LOOP,
	pc,
	PROGRAM,
	project,
	readFileSync,
	runUntil,
	screenOutput,
	SPIN,
	STUB,
} from "./applesoft2.helpers";

const SYSTEM = 0x2000;
const MLI = 0xbf00;
const BITMAP = 0xbf58;
const MLI_QUIT = 0x65;
const RTS = 0x60;
const LC_RAM_ON = 0xc08b;
const LC_ROM_ON = 0xc082;
const LC_ORG = 0xd000;
const STUB_PAGE_BITS = 0x06; // $BD and $BE in the BITMAP's byte $BF6F
const STUB_MAP_BYTE = BITMAP + 23;

let runtime: Uint8Array;
let system: Uint8Array;

/** The machine at the BASIC prompt with the system program loaded as ProDOS would; run until it calls the MLI. */
const start = (bitmapByte = 0) => {
	const m = boot();
	runUntil(m, () => pc(m) === KEYIN_LOOP);
	system.forEach((byte, i) => m.bus.write(SYSTEM + i, byte));
	m.bus.write(MLI, RTS);
	m.bus.write(STUB_MAP_BYTE, bitmapByte);
	m.regs.setUint16(REG_PC_OFFSET, SYSTEM, true);
	runUntil(m, () => pc(m) === MLI);
	return m;
};

describe.skipIf(!hasTsasm)("ASOFT2.SYSTEM", () => {
	beforeAll(() => {
		runtime = buildRuntime();
		execFileSync("tsasm", ["asoft2.yaml"], { cwd: project, stdio: "ignore" });
		system = new Uint8Array(readFileSync(`${project}build/ASOFT2.SYSTEM`));
	});

	it("installs the runtime in the aux card and the stub under ProDOS, then quits", () => {
		const m = start();
		const stack = 0x100 + m.regs.getUint8(REG_SP_OFFSET);
		expect(screenOutput(m).join("\n")).toContain("RUNTIME INSTALLED");
		// JSR MLI: the call number follows the return address
		const ret = m.bus.read(stack + 1) | (m.bus.read(stack + 2) << 8);
		expect(m.bus.read(ret + 1)).toBe(MLI_QUIT);
		expect(m.bus.read(STUB_MAP_BYTE) & STUB_PAGE_BITS).toBe(STUB_PAGE_BITS);
		m.bus.altZp = true;
		m.bus.read(LC_RAM_ON);
		const card = runtime.map((_, i) => m.bus.read(LC_ORG + i));
		m.bus.read(LC_ROM_ON);
		m.bus.altZp = false;
		expect(card).toEqual(runtime);
		expect(m.bus.read(STUB)).toBe(0x08); // PHP, the stub's first byte
	});

	it("refuses when the stub's pages are taken", () => {
		const m = start(0x02);
		expect(screenOutput(m).join("\n")).toContain("NO ROOM UNDER PRODOS");
		expect(m.bus.read(STUB)).not.toBe(0x08);
	});

	it("runs a program through the stub it installed", () => {
		const m = start();
		const std = tokenizeApplesoft('10 FOR I=1 TO 3: PRINT I;"A";: NEXT\n20 PRINT SQR(2);LEN("HI")');
		const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
		fast.bytes.forEach((byte, i) => m.bus.write(PROGRAM + i, byte));
		std.bytes.forEach((byte, i) => m.bus.write(std.address + i, byte));
		// oxfmt-ignore
		const driver = [0xa9, PROGRAM & 0xff, 0xa2, PROGRAM >> 8, 0x20, STUB & 0xff, STUB >> 8, 0x4c, SPIN & 0xff, SPIN >> 8];
		driver.forEach((byte, i) => m.bus.write(DRIVER + i, byte));
		m.regs.setUint16(REG_PC_OFFSET, DRIVER, true);
		runUntil(m, () => pc(m) === SPIN, 40_000_000);
		expect(screenOutput(m).join("\n")).toContain("1A2A3A1.414213562");
	});
});

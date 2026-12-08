import "fake-indexeddb/auto";
import { describe, expect, it, vi } from "vitest";
import type { CommandContext, MultiLineRequest } from "@/types/command";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
await import("@/commands");
const { asmCmd } = await import("@/commands/asm.cmd");

/** The listing assembled at `address`, as the console feeds it: the bytes written, or the error */
async function assembleListing(address: number, lines: string[]) {
	const memory = new Map<number, number>();
	const vm = { writePhysical: (at: number, byte: number) => memory.set(at, byte) } as unknown as VirtualMachine;
	const request = (await asmCmd.fn({ vm, params: [address] } as unknown as CommandContext)) as MultiLineRequest;
	lines.forEach((line, index) => request.onLine(line, index));
	const result = await request.onComplete();
	return { result, memory };
}

describe("ASM", () => {
	it("sizes a .DW / .DB naming a label defined later, so the labels after it are right", async () => {
		const { result, memory } = await assembleListing(0x300, [
			":START  LDA :AFTER",
			"        .DW :AFTER, 2",
			"        .DB :AFTER&$FF, 1",
			":AFTER  RTS",
		]);

		expect(result).toMatch(/^Assembled \$/);
		// LDA $0309 (3 bytes), .DW (4), .DB (2): AFTER at $0309
		const bytes = Array.from({ length: 10 }, (_, i) => memory.get(0x300 + i));
		expect(bytes).toEqual([0xad, 0x09, 0x03, 0x09, 0x03, 0x02, 0x00, 0x09, 0x01, 0x60]);
	});

	it("refuses a label defined twice: a global, a local in its scope, an EQU; case doesn't matter", async () => {
		for (const lines of [
			["DUPA:   RTS", "dupa:   RTS"],
			["G:", ":L      RTS", ":L      RTS"],
			[":X EQU 1", ":X EQU 2"],
			["Y EQU 1", "Y:      RTS"],
		]) {
			const { result } = await assembleListing(0x300, lines);
			expect(result).toEqual({ error: expect.stringContaining("Duplicate label") });
		}
	});

	it("takes the same local under two globals", async () => {
		const { result } = await assembleListing(0x300, ["A:", ":L      RTS", "B:", ":L      RTS"]);

		expect(result).toMatch(/^Assembled \$/);
	});

	it("refuses a .DW naming a label never defined", async () => {
		const { result } = await assembleListing(0x300, ["        .DW :NOWHERE"]);

		expect(result).toEqual({ error: expect.stringContaining("unknown symbol") });
	});

	it("reads binary numbers, % where a number is expected and the modulo after a value", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"        .DB %01111100, 0b10000001, %1",
			"        LDA #%00001111",
			"        .DB 7%%11, (9)%2, %11%2",
		]);

		expect(result).toMatch(/^Assembled \$/);
		const bytes = Array.from({ length: 8 }, (_, i) => memory.get(0x300 + i));
		expect(bytes).toEqual([0x7c, 0x81, 0x01, 0xa9, 0x0f, 0x01, 0x01, 0x01]);
	});

	it("takes the low, high and bank bytes with < > ^, a label defined later too", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"        LDA #<:AFTER",
			"        LDY #>:AFTER",
			"        .DB <$3F5C0, >$3F5C0, ^$3F5C0, >:AFTER+1, <-1",
			":AFTER  RTS",
		]);

		expect(result).toMatch(/^Assembled \$/);
		// AFTER at $0309; >AFTER+1 is (>AFTER)+1: the unary operators bind first
		const bytes = Array.from({ length: 10 }, (_, i) => memory.get(0x300 + i));
		expect(bytes).toEqual([0xa9, 0x09, 0xa0, 0x03, 0xc0, 0xf5, 0x03, 0x04, 0xff, 0x60]);
	});

	it("drops a comment after an instruction, not a ; in a string", async () => {
		const { result, memory } = await assembleListing(0x300, [
			":X EQU $12 ; a value",
			"        LDA :X ; zero page",
			`:L      .DB ";", ';', "a\\";" ; three strings`,
			"        BNE :L;no space",
		]);

		expect(result).toBe("Assembled $0300-$0308 (9 bytes)");
		const bytes = Array.from({ length: 9 }, (_, i) => memory.get(0x300 + i));
		expect(bytes).toEqual([0xa5, 0x12, 0x3b, 0x3b, 0x61, 0x22, 0x3b, 0xd0, 0xf9]);
	});

	it("keeps a string's spaces, collapses the line's", async () => {
		const { result, memory } = await assembleListing(0x300, [`:S    .STR   "A  B"`, `      .DB   "\t ",   1`]);

		expect(result).toBe("Assembled $0300-$0306 (7 bytes)");
		const bytes = Array.from({ length: 7 }, (_, i) => memory.get(0x300 + i));
		expect(bytes).toEqual([0x41, 0x20, 0x20, 0x42, 0x09, 0x20, 0x01]);
	});

	it("tells each range written, a .ORG starting another", async () => {
		const { result } = await assembleListing(0x300, [
			"        RTS",
			"        .ORG $2000",
			"        NOP",
			"        NOP",
		]);

		expect(result).toBe("Assembled $0300-$0300 (1 byte), $2000-$2001 (2 bytes)");
	});

	it("tells an error's line, the listing's (ASM its line 1, the comments counted), and its text", async () => {
		const { result } = await assembleListing(0x300, ["; a comment", "", "        NOP", "        LDA #$100"]);

		expect(result).toEqual({ error: "Line 5: Immediate value out of range: LDA #$100" });
	});

	it("takes a label defined later inside parentheses", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"        LDA #<(:END-:START)",
			":START  NOP",
			":END    RTS",
		]);

		expect(result).toMatch(/^Assembled/);
		expect(bytesAt(memory, 0x300, 2)).toEqual([0xa9, 0x01]);
	});

	it("writes a .PHASE's code where it is, its labels at the address it runs at", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"        JMP :AUX",
			"        .PHASE $0800",
			":AUX    JMP :AUX",
			"        .DEPHASE",
			":HERE   JMP :HERE",
		]);

		expect(result).toBe("Assembled $0300-$0308 (9 bytes)");
		expect(bytesAt(memory, 0x300, 9)).toEqual([0x4c, 0x00, 0x08, 0x4c, 0x00, 0x08, 0x4c, 0x06, 0x03]);
	});

	/** The bytes from `address`, `count` of them */
	const bytesAt = (memory: Map<number, number>, address: number, count: number) =>
		Array.from({ length: count }, (_, i) => memory.get(address + i));

	it("keeps absolute a zero page symbol defined later, so the labels after it don't move", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"        LDA :PTR",
			"        JMP :END",
			":END    RTS",
			":PTR    EQU $06",
		]);

		expect(result).toMatch(/^Assembled \$/);
		// LDA $0006 (absolute, as sized in pass 1), JMP $0306, RTS
		expect(bytesAt(memory, 0x300, 7)).toEqual([0xad, 0x06, 0x00, 0x4c, 0x06, 0x03, 0x60]);
	});

	it("keeps a .B forcing zero page on a symbol defined later", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"        LDA.B :PTR",
			"        JMP :END",
			":END    RTS",
			":PTR    EQU $06",
		]);

		expect(result).toMatch(/^Assembled \$/);
		// LDA $06 (zero page), JMP $0305, RTS
		expect(bytesAt(memory, 0x300, 6)).toEqual([0xa5, 0x06, 0x4c, 0x05, 0x03, 0x60]);
	});

	it("finds a local label defined later under a global one, each global its own locals", async () => {
		const { result, memory } = await assembleListing(0x300, [
			"ASMTEST1: BNE :DONE",
			"        NOP",
			":DONE   RTS",
			"ASMTEST2: BNE :DONE",
			":DONE   RTS",
		]);

		expect(result).toMatch(/^Assembled \$/);
		// BNE +1 (over the NOP), NOP, RTS, then BNE +0, RTS
		expect(bytesAt(memory, 0x300, 7)).toEqual([0xd0, 0x01, 0xea, 0x60, 0xd0, 0x00, 0x60]);
	});

	it("refuses an immediate value out of a byte's range", async () => {
		const { result } = await assembleListing(0x300, ["        LDA #$1234"]);

		expect(result).toEqual({ error: expect.stringContaining("Immediate value out of range") });
	});

	it("refuses a .ORG on a symbol never defined, or out of range", async () => {
		const unknown = await assembleListing(0x300, ["        .ORG :NOWHERE", "        NOP"]);
		const outOfRange = await assembleListing(0x300, ["        .ORG $10000", "        NOP"]);

		expect(unknown.result).toEqual({ error: expect.stringContaining(".ORG: unknown symbol") });
		expect(outOfRange.result).toEqual({ error: expect.stringContaining(".ORG: address $10000 out of range") });
	});

	it("takes spaces around an operand's , ( )", async () => {
		const { result, memory } = await assembleListing(0x300, ["        LDA $1234, X", "        LDA ( $10 ) , Y"]);

		expect(result).toMatch(/^Assembled \$/);
		expect(bytesAt(memory, 0x300, 5)).toEqual([0xbd, 0x34, 0x12, 0xb1, 0x10]);
	});

	it("refuses an operand of more than one value", async () => {
		const { result } = await assembleListing(0x300, ["        LDA #1,2"]);

		expect(result).toEqual({ error: expect.stringContaining("One value expected: 1,2") });
	});

	it("reads a register's name as a symbol, not the CPU's register", async () => {
		const { result } = await assembleListing(0x300, ["        LDA X"]);

		expect(result).toEqual({ error: expect.stringContaining("Invalid operand value or symbol: LDA X") });
	});
});

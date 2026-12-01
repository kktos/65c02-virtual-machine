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

		expect(result).toMatch(/^Assembly finished/);
		// LDA $0309 (3 bytes), .DW (4), .DB (2): AFTER at $0309
		const bytes = Array.from({ length: 10 }, (_, i) => memory.get(0x300 + i));
		expect(bytes).toEqual([0xad, 0x09, 0x03, 0x09, 0x03, 0x02, 0x00, 0x09, 0x01, 0x60]);
	});

	it("refuses a .DW naming a label never defined", async () => {
		const { result } = await assembleListing(0x300, ["        .DW :NOWHERE"]);

		expect(result).toEqual({ error: expect.stringContaining("unknown symbol") });
	});
});

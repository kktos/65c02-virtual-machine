// The //e on a monochrome monitor: HGR and GR drawn as the dots the //e sends (no colour, no fringe), each one a
// buffer pixel of the 560x384 picture.

import { describe, expect, it } from "vitest";
import { LowGrRenderer } from "../video/gr";
import { HGRRenderer, MONO_DOT_OFF, MONO_DOT_ON } from "../video/hgr";

const W = 560;
const H = 384;

/** The first line's dots, as 0/1 */
function firstLine(buffer: Uint8Array, count: number) {
	return Array.from(buffer.subarray(0, count), (v) => (v === MONO_DOT_ON ? 1 : v === MONO_DOT_OFF ? 0 : -1)).join("");
}

describe("HGR on a monochrome monitor", () => {
	it("draws each bit as 2 dots, half a dot later with bit 7 set", () => {
		const ram = new Uint8Array(0x20000);
		const buffer = new Uint8Array(W * H);
		ram[0x2000] = 0b0000_0101;
		ram[0x2001] = 0b1000_0001; // delayed: a dot later, the previous byte's last bit (0) held before it
		new HGRRenderer(ram, buffer, W, H).render(false, false, false, true);
		expect(firstLine(buffer, 28)).toBe("1100110000000001100000000000");
	});

	it("holds the previous byte's last bit before a delayed byte", () => {
		const ram = new Uint8Array(0x20000);
		const buffer = new Uint8Array(W * H);
		ram[0x2000] = 0b0100_0000;
		ram[0x2001] = 0b1000_0000;
		new HGRRenderer(ram, buffer, W, H).render(false, false, false, true);
		expect(firstLine(buffer, 16)).toBe("0000000000001110");
	});
});

describe("GR on a monochrome monitor", () => {
	it("repeats the colour's 4 bits, in phase with the dot's position", () => {
		const ram = new Uint8Array(0x20000);
		const buffer = new Uint8Array(W * H);
		ram[0x400] = 0x01;
		ram[0x401] = 0x01;
		new LowGrRenderer(ram, buffer, W, H).render(false, false, false, true);
		// Column 1 starts at dot 14: the pattern goes on, the colour is the same
		expect(firstLine(buffer, 28)).toBe("1000100010001000100010001000");
	});
});

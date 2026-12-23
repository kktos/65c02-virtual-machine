import { describe, expect, it } from "vitest";
import { freeSpot } from "../freeSpot";

const SCREEN = { width: 1000, height: 800 };
const BAR = { width: 120, height: 26 };

describe("freeSpot", () => {
	it("stays where it is when it hides nothing", () => {
		const others = [{ x: 500, y: 500, width: 200, height: 200 }];
		expect(freeSpot({ x: 10, y: 10 }, BAR, SCREEN, others)).toEqual({ x: 10, y: 10 });
	});

	it("moves to the nearest free spot beside the window it would hide", () => {
		const others = [{ x: 0, y: 0, width: 300, height: 300 }];
		// Right (x 300, 250 away) or below (y 300, 200 away): below is nearer
		expect(freeSpot({ x: 50, y: 100 }, BAR, SCREEN, others)).toEqual({ x: 50, y: 300 });
	});

	it("hides the least when no spot is free", () => {
		const others = [
			{ x: 0, y: 0, width: 1000, height: 400 },
			{ x: 0, y: 400, width: 1000, height: 390 },
		];
		// Only the strip 790-800 at the bottom is free: the bar hides 16px of its height there, at its own x
		expect(freeSpot({ x: 100, y: 100 }, BAR, SCREEN, others)).toEqual({ x: 100, y: 774 });
	});

	it("stays on screen", () => {
		const others = [{ x: 900, y: 0, width: 100, height: 800 }];
		const spot = freeSpot({ x: 950, y: 10 }, BAR, SCREEN, others);
		expect(spot).toEqual({ x: 780, y: 10 });
	});
});

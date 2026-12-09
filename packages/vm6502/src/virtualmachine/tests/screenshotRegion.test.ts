import { describe, expect, it } from "vitest";
import { clampRegion } from "@/virtualmachine/virtualmachine.class";

describe("clampRegion", () => {
	it("keeps a region inside the picture", () => {
		expect(clampRegion({ x: 10, y: 20, width: 30, height: 40 }, 560, 192)).toEqual({
			x: 10,
			y: 20,
			width: 30,
			height: 40,
		});
		expect(clampRegion({ x: 550, y: 180, width: 100, height: 100 }, 560, 192)).toEqual({
			x: 550,
			y: 180,
			width: 10,
			height: 12,
		});
		expect(clampRegion({ x: -5, y: 999, width: 0, height: 3 }, 560, 192)).toEqual({
			x: 0,
			y: 191,
			width: 1,
			height: 1,
		});
	});
});

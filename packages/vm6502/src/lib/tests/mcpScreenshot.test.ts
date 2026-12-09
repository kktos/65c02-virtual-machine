import { beforeEach, describe, expect, it, vi } from "vitest";
import { shallowRef } from "vue";
import type { Screenshot } from "@/virtualmachine/virtualmachine.class";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

const vm = {
	ready: Promise.resolve(),
	machineConfig: { name: "Apple //e" },
	isRunning: false,
	screenshot: vi.fn(async (): Promise<Screenshot | undefined> => ({
		width: 640,
		height: 480,
		png: Uint8Array.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
	})),
};
vi.mock("@/composables/useMachine", () => ({ useMachine: () => ({ vm: shallowRef(vm) }) }));
vi.mock("@/composables/useCommands", () => ({ useCommands: () => ({}) }));
vi.mock("@/composables/useSymbols", () => ({ useSymbols: () => ({ getAddressForLabel: () => undefined }) }));

const { findTool } = await import("@/lib/mcp/tools");
const screenshot = (input: Record<string, unknown> = {}) => findTool("screenshot")!.execute(input, {});

describe("screenshot", () => {
	beforeEach(() => vm.screenshot.mockClear());

	it("answers a PNG image block and its size", async () => {
		const result = await screenshot();
		if (typeof result === "string") throw new Error("content blocks expected");
		const [image, info] = result.content;

		expect(image).toMatchObject({ type: "image", mimeType: "image/png" });
		const png = Uint8Array.from(atob((image as { data: string }).data), (c) => c.charCodeAt(0));
		expect([...png]).toEqual([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]); // the PNG, in base64

		expect(info?.type).toBe("text");
		expect(JSON.parse((info as { text: string }).text)).toEqual({ width: 640, height: 480, running: false });
		expect(vm.screenshot).toHaveBeenCalledExactlyOnceWith({ border: true });
	});

	it("border: false asks for the picture alone", async () => {
		await screenshot({ border: false });
		expect(vm.screenshot).toHaveBeenCalledWith({ border: false });
		await screenshot({ border: "false" });
		expect(vm.screenshot).toHaveBeenLastCalledWith({ border: false });
	});

	it("region and scale: the picture alone, cropped and enlarged", async () => {
		vm.screenshot.mockResolvedValueOnce({
			width: 80,
			height: 40,
			png: Uint8Array.from([1]),
			region: { x: 10, y: 20, width: 10, height: 5 },
			scale: 4,
		});
		const result = await screenshot({ region: { x: 10, y: 20, width: 10, height: 5 }, scale: 4 });
		if (typeof result === "string") throw new Error("content blocks expected");
		expect(vm.screenshot).toHaveBeenCalledExactlyOnceWith({
			border: false,
			region: { x: 10, y: 20, width: 10, height: 5 },
			scale: 4,
		});
		expect(JSON.parse((result.content[1] as { text: string }).text)).toEqual({
			width: 80,
			height: 40,
			region: { x: 10, y: 20, width: 10, height: 5 },
			scale: 4,
			running: false,
		});
	});

	it("rejects a bad region or scale", async () => {
		await expect(screenshot({ region: { x: 0, y: 0, width: 0, height: 5 } })).rejects.toThrow("region");
		await expect(screenshot({ region: { x: 0, y: 0 } })).rejects.toThrow("region");
		await expect(screenshot({ scale: 9 })).rejects.toThrow("scale");
	});

	it("fails on a machine without video", async () => {
		vm.screenshot.mockResolvedValueOnce(undefined);
		await expect(screenshot()).rejects.toThrow("No video output for Apple //e");
	});
});

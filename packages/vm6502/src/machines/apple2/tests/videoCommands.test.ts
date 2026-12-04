import { beforeEach, describe, expect, it, vi } from "vitest";
import { ref } from "vue";
import type { CommandContext, CommandDef } from "@/types/command";
import { registerDebugOverrides } from "@/lib/debug-overrides.lib";
import * as SS from "../bus/softswitches.consts";
import { appleCommands } from "../commands/video.commands";

const vm = {
	busState: {} as Record<string, unknown>,
	isRunningOrStarting: false,
	videoCards: [] as { slot: number; cardId: string }[],
	monitor: 0,
	setMonitor: vi.fn((output: number) => (vm.monitor = output)),
	syncBusState: vi.fn(),
	writeIO: vi.fn(),
	refreshVideo: vi.fn(async () => undefined),
};

const id = (text: string) => ({ text, value: undefined });
const run = async (name: string, ...params: unknown[]) =>
	(appleCommands[name] as CommandDef).fn({ vm, params, opts: {} } as unknown as CommandContext);
const written = () => vm.writeIO.mock.calls.map(([address]) => address);

beforeEach(() => {
	vi.clearAllMocks();
	vm.busState = {};
	vm.isRunningOrStarting = false;
	vm.videoCards = [];
	vm.monitor = 0;
});

describe("the //e's display commands", () => {
	it("set the mode's and the page's switches, MIXED left as it is", async () => {
		expect(await run("HGR2")).toBe("HGR page 2");
		expect(written()).toEqual([SS.TEXTOFF, SS.HIRESON, SS.PAGE2ON]);
		await run("GR");
		expect(written().slice(3)).toEqual([SS.TEXTOFF, SS.HIRESOFF, SS.PAGE2OFF]);
		await run("TEXT2");
		expect(written().slice(6)).toEqual([SS.TEXTON, SS.PAGE2ON]);
	});

	it("redraw when paused; running, the next frame shows them", async () => {
		await run("TEXT");
		expect(vm.refreshVideo).toHaveBeenCalledOnce();
		vm.isRunningOrStarting = true;
		await run("TEXT");
		expect(vm.refreshVideo).toHaveBeenCalledOnce();
	});

	it("DHGR turns 80COL on, AN3 off only when it isn't (a Video-7 card counts the AN3 sequences)", async () => {
		await run("DHGR");
		expect(written()).toEqual([SS.TEXTOFF, SS.HIRESON, SS.COL80ON, SS.CLRAN3, SS.PAGE2OFF]);
		vm.writeIO.mockClear();
		vm.busState = { dblRes: true };
		await run("DHGR");
		expect(written()).toEqual([SS.TEXTOFF, SS.HIRESON, SS.COL80ON, SS.PAGE2OFF]);
	});

	it("DHGR has no page 2 (its page is main and aux memory's page 1)", async () => {
		expect(appleCommands.DHGR2).toBeUndefined();
	});

	it("leave double res for HGR and GR, not for TEXT", async () => {
		vm.busState = { dblRes: true };
		await run("HGR");
		expect(written()).toContain(SS.SETAN3);
		vm.writeIO.mockClear();
		await run("TEXT");
		expect(written()).not.toContain(SS.SETAN3);
	});

	it("with 80STORE, leave PAGE2 alone (main / aux memory), and refuse page 2", async () => {
		vm.busState = { store80: true };
		await run("HGR");
		expect(written()).toEqual([SS.TEXTOFF, SS.HIRESON]);
		vm.writeIO.mockClear();
		await expect(run("HGR2")).rejects.toThrow("80STORE");
		expect(vm.writeIO).not.toHaveBeenCalled();
	});

	it("MIXED: on by default, or off", async () => {
		expect(await run("MIXED")).toBe("Mixed");
		expect(await run("MIXED", id("off"))).toBe("Full screen");
		expect(written()).toEqual([SS.MIXEDON, SS.MIXEDOFF]);
		await expect(run("MIXED", id("maybe"))).rejects.toThrow("on");
	});
});

describe("MODE: the video card's mode", () => {
	const writes = () => vm.writeIO.mock.calls;

	it("needs a video card", async () => {
		vm.videoCards = [{ slot: 4, cardId: "mockingboard" }];
		await expect(run("MODE", 1)).rejects.toThrow("No video card in a slot");
		expect(vm.writeIO).not.toHaveBeenCalled();
	});

	it("sets the card's MODE register", async () => {
		vm.videoCards = [{ slot: 3, cardId: "videocard" }];
		vm.monitor = 3;
		expect(await run("MODE", 1)).toBe("Video card (slot 3): mode 1");
		expect(await run("MODE", 0)).toBe("Video card (slot 3): mode 0");
		expect(writes()).toEqual([
			[0xc0b0, 1],
			[0xc0b0, 0],
		]);
		expect(vm.refreshVideo).toHaveBeenCalledTimes(2);
	});

	it("says when the monitor isn't on the card, without plugging it", async () => {
		vm.videoCards = [{ slot: 1, cardId: "videocard" }];
		expect(await run("MODE", 1)).toBe("Video card (slot 1): mode 1 (the monitor is on another output)");
		expect(vm.setMonitor).not.toHaveBeenCalled();
	});

	it("refuses a mode the card hasn't, and several cards", async () => {
		vm.videoCards = [{ slot: 1, cardId: "videocard" }];
		await expect(run("MODE", 2)).rejects.toThrow("No video card mode 2: 0, 1.");
		vm.videoCards.push({ slot: 3, cardId: "videocard" });
		await expect(run("MODE", 1)).rejects.toThrow("slots 1, 3");
		expect(vm.writeIO).not.toHaveBeenCalled();
	});
});

describe("VIEW", () => {
	const panel = ref<Record<string, unknown>>({ videoMode: "AUTO", videoPage: "AUTO", videoMixed: "AUTO", other: 1 });
	let unregister = () => {};
	beforeEach(() => {
		panel.value = { videoMode: "AUTO", videoPage: "AUTO", videoMixed: "AUTO", other: 1 };
		unregister = registerDebugOverrides("video", panel);
	});

	it("sets the Video panel's Mode options, not the //e's switches", async () => {
		expect(await run("VIEW", id("hgr2"), id("full"))).toBe(
			"View: HGR, page 2, full screen (the //e's switches untouched)",
		);
		expect(panel.value).toEqual({ videoMode: "HGR", videoPage: "PAGE2", videoMixed: "FULL", other: 1 });
		expect(vm.writeIO).not.toHaveBeenCalled();

		await run("VIEW", id("TEXT"));
		expect(panel.value).toMatchObject({ videoMode: "TEXT", videoPage: "PAGE1", videoMixed: "AUTO" });
	});

	it("AUTO gives the display back to the //e; no argument says what is shown", async () => {
		await run("VIEW", id("DHGR"));
		expect(await run("VIEW")).toBe("View: DHGR, page 1 (the //e's switches untouched)");
		expect(await run("VIEW", id("auto"))).toBe("View: the //e's own display");
		expect(panel.value).toEqual({ videoMode: "AUTO", videoPage: "AUTO", videoMixed: "AUTO", other: 1 });
	});

	it("refuses an unknown mode, and works only with a Video panel", async () => {
		await expect(run("VIEW", id("HGR3"))).rejects.toThrow("Unknown mode 'HGR3'");
		await expect(run("VIEW", id("DHGR2"))).rejects.toThrow("Unknown mode 'DHGR2'");
		await expect(run("VIEW", id("HGR"), id("HALF"))).rejects.toThrow("MIXED or FULL");
		unregister();
		await expect(run("VIEW", id("HGR"))).rejects.toThrow("No Video panel");
	});
});

describe("MONITOR", () => {
	const panel = ref<Record<string, unknown>>({});
	let unregister = () => {};
	beforeEach(() => {
		panel.value = { monitor: "COLOR", other: 1 };
		unregister = registerDebugOverrides("video", panel);
	});

	it("sets the Video panel's Monitor option; no argument says which one", async () => {
		expect(await run("MONITOR")).toBe("Monitor: colour");
		expect(await run("MONITOR", id("green"))).toBe("Monitor: monochrome, green");
		expect(panel.value).toEqual({ monitor: "GREEN", other: 1 });
		await run("MONITOR", id("colour"));
		expect(panel.value.monitor).toBe("COLOR");
	});

	it("refuses an unknown monitor, and works only with a Video panel", async () => {
		await expect(run("MONITOR", id("BLUE"))).rejects.toThrow("Unknown monitor 'BLUE'");
		unregister();
		await expect(run("MONITOR", id("AMBER"))).rejects.toThrow("No Video panel");
	});
});

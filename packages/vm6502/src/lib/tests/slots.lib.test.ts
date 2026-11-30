import { describe, expect, it } from "vitest";
import {
	applySlotChanges,
	resolveMonitor,
	resolveSlotLayout,
	sameSlotLayout,
	sameVideoOutputs,
	slotError,
	videoConfigFor,
	videoOutputs,
} from "@/lib/slots.lib";
import type { SlotsConfig, VideoConfig } from "@/types/machine.interface";

const config: SlotsConfig = {
	count: 7,
	cards: [
		{ id: "disk", label: "Disk", slots: [5, 6] },
		{ id: "sound", label: "Sound" },
	],
	default: { 4: "sound", 5: "disk" },
};

describe("slots.lib", () => {
	it("slotError: the slot range, the card, the slots the card goes in", () => {
		expect(slotError(config, 4, "sound")).toBeUndefined();
		expect(slotError(config, 0, "sound")).toMatch(/1 to 7/);
		expect(slotError(config, 8, "sound")).toMatch(/1 to 7/);
		expect(slotError(config, 2, "nope")).toMatch(/no card "nope".*disk, sound/);
		expect(slotError(config, 4, "disk")).toMatch(/Disk goes in slot 5, 6 only/);
	});

	it("resolveSlotLayout: the default without a stored layout", () => {
		expect(resolveSlotLayout(config)).toEqual({ 4: "sound", 5: "disk" });
	});

	it("resolveSlotLayout: the stored layout, what the machine can't take dropped", () => {
		expect(resolveSlotLayout(config, { 1: "sound", 2: "disk", 3: "gone", 9: "sound" })).toEqual({ 1: "sound" });
		expect(resolveSlotLayout(config, {})).toEqual({}); // all slots emptied on purpose
	});

	it("applySlotChanges: sets, empties, keeps the others", () => {
		const base = { 4: "sound", 5: "disk" };
		expect(applySlotChanges(config, base, { "7": "sound", "4": null })).toEqual({ 5: "disk", 7: "sound" });
		expect(applySlotChanges(config, base, { 5: "" })).toEqual({ 4: "sound" });
		expect(base).toEqual({ 4: "sound", 5: "disk" }); // not modified
	});

	it("applySlotChanges: throws on what the machine doesn't have", () => {
		expect(() => applySlotChanges(config, {}, { 4: "disk" })).toThrow(/slot 5, 6 only/);
		expect(() => applySlotChanges(config, {}, { 8: null })).toThrow(/1 to 7/);
		expect(() => applySlotChanges(config, {}, { x: "sound" })).toThrow(/1 to 7/);
	});

	it("sameSlotLayout", () => {
		expect(sameSlotLayout({ 4: "a" }, { 4: "a" })).toBe(true);
		expect(sameSlotLayout({ 4: "a" }, { 4: "a", 5: "b" })).toBe(false);
		expect(sameSlotLayout({ 4: "a" }, { 4: "b" })).toBe(false);
	});

	describe("the video card", () => {
		const withVideo: SlotsConfig = {
			...config,
			cards: [
				...config.cards,
				{ id: "rgb", label: "RGB", video: { width: 560, height: 384 } },
				{ id: "vga", label: "VGA", video: { width: 800, height: 400 } },
			],
		};
		const video: VideoConfig = { width: 640, height: 480, class: "V", path: "v" };

		it("videoOutputs: the video cards, by slot", () => {
			expect(videoOutputs(withVideo, { 4: "sound", 5: "disk" })).toEqual([]);
			expect(videoOutputs(withVideo, { 7: "vga", 3: "rgb", 1: "sound" })).toEqual([
				{ slot: 3, cardId: "rgb", label: "RGB", width: 560, height: 384 },
				{ slot: 7, cardId: "vga", label: "VGA", width: 800, height: 400 },
			]);
			expect(videoOutputs(withVideo, undefined)).toEqual([]);
			expect(videoOutputs(undefined, { 3: "rgb" })).toEqual([]);
		});

		it("resolveMonitor: the saved output while it is there, else the first card's, else the motherboard", () => {
			const layout = { 3: "rgb", 7: "vga" };
			expect(resolveMonitor(withVideo, layout)).toBe(3);
			expect(resolveMonitor(withVideo, layout, 7)).toBe(7);
			expect(resolveMonitor(withVideo, layout, 0)).toBe(0);
			expect(resolveMonitor(withVideo, layout, 5)).toBe(3); // no video card there
			expect(resolveMonitor(withVideo, { 4: "sound" }, 3)).toBe(0);
		});

		it("sameVideoOutputs: the video cards only", () => {
			expect(sameVideoOutputs(withVideo, { 3: "rgb", 4: "sound" }, { 3: "rgb" })).toBe(true);
			expect(sameVideoOutputs(withVideo, { 3: "rgb" }, { 4: "rgb" })).toBe(false);
			expect(sameVideoOutputs(withVideo, { 3: "rgb" }, { 3: "vga" })).toBe(false);
			expect(sameVideoOutputs(withVideo, {}, { 3: "rgb" })).toBe(false);
		});

		it("videoConfigFor: the buffer large enough for every card's picture", () => {
			expect(videoConfigFor(video, withVideo, { 4: "sound" })).toBe(video);
			expect(videoConfigFor(video, withVideo, { 3: "rgb" })).toBe(video);
			expect(videoConfigFor(video, withVideo, { 2: "vga" })).toMatchObject({
				width: 800,
				height: 480,
				class: "V",
			});
			expect(videoConfigFor(video, withVideo, { 2: "rgb", 6: "vga" })).toMatchObject({ width: 800, height: 480 });
		});
	});
});

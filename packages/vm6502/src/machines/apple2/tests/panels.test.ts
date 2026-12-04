// The panels of the slot cards and the devices (SlotCardType.panel, DeviceConfig.panel): their components there,
// and what they show, the card's or the device's info() through the bus (AppleBus.getPanelInfo), what they do (panelAction).

import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import type { LoadedDevice } from "@/types/machine.interface";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { slotsConfig } from "../conf/slots.conf";
import { RAM_OFFSET } from "../shared-memory.consts";
import {
	BITMAP_WIDTH,
	FONT_ROM,
	FONT_SIZE,
	fontAddress,
	SpriteFlag,
	type VideoCard,
	type VideoCardInfo,
} from "../slots/videocard/video.card";

const MEMORY_128K = RAM_OFFSET + 2 * 0x10000;
/** The panels in src/machines, as useCardPanel finds them (not loaded) */
const panelFiles = import.meta.glob("/src/machines/**/*.panel.vue");

describe("The panels", () => {
	it("every one the config names is a *.panel.vue in src/machines", () => {
		const panels = [...slotsConfig.cards, ...(apple2e.devices ?? [])].flatMap((it) => (it.panel ? [it.panel] : []));
		expect(panels).toContain("apple2/slots/videocard/videocard.panel");
		for (const path of panels) {
			expect(path).toMatch(/\.panel$/);
			expect(Object.keys(panelFiles), path).toContain(`/src/machines/${path}.vue`);
		}
	});
});

describe("AppleBus.getPanelInfo", () => {
	let devices: LoadedDevice[] = [];
	beforeAll(async () => {
		devices = await loadDevices(apple2e.devices);
	});

	let bus: AppleBus;
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(MEMORY_128K), { slots: { 1: "videocard", 2: "mouse" } });
		bus.installDevices(devices);
	});

	it("gives the card's info(): the video card's VRAM, palette, display start and sprites, a copy", () => {
		const card = bus.slots[1] as VideoCard;
		card.vram[5 * BITMAP_WIDTH + 7] = 0x42;
		card.dispRow = 300;
		card.dispX = 12;
		card.sprites[3] = { x: 1, y: 2, imageX: 10, imageY: 250, w: 16, h: 8, key: 0, flags: SpriteFlag.VISIBLE };

		const info = bus.getPanelInfo({ slot: 1 }) as VideoCardInfo;
		expect(info.vram[5 * BITMAP_WIDTH + 7]).toBe(0x42);
		expect(info.palette).toEqual(card.palette);
		expect(info.display).toEqual({ row: 300, x: 12 });
		expect(info.sprites[3]).toMatchObject({ imageX: 10, imageY: 250, w: 16, h: 8 });

		card.vram[5 * BITMAP_WIDTH + 7] = 0;
		expect(info.vram[5 * BITMAP_WIDTH + 7]).toBe(0x42);
	});

	it("null: an empty slot, a card or a device without info(), a device it doesn't have", () => {
		expect(bus.getPanelInfo({ slot: 3 })).toBeNull();
		expect(bus.getPanelInfo({ slot: 2 })).toBeNull();
		expect(bus.getPanelInfo({ device: "timer" })).toBeNull();
		expect(bus.getPanelInfo({ device: "nope" })).toBeNull();
	});
});

describe("AppleBus.panelAction", () => {
	let devices: LoadedDevice[] = [];
	beforeAll(async () => {
		devices = await loadDevices(apple2e.devices);
	});

	let bus: AppleBus;
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(MEMORY_128K), { slots: { 1: "videocard", 2: "mouse" } });
		bus.installDevices(devices);
	});

	it("the video card's romFont: the ROM's font shown over a RAM one, the card's font kept; off at RESET", () => {
		const card = bus.slots[1] as VideoCard;
		const FONT = 0x3f5c0;
		card.fontAddress = FONT;
		expect(card.ramFont).toEqual(card.vram.subarray(FONT, FONT + FONT_SIZE));

		expect(bus.panelAction({ slot: 1 }, "romFont", true)).toBe(true);
		expect([card.fontAddress, card.ramFont]).toEqual([FONT, undefined]);
		expect(bus.getPanelInfo({ slot: 1 })).toMatchObject({ font: FONT, romFontShown: true });

		bus.panelAction({ slot: 1 }, "romFont", false);
		expect(card.ramFont).toEqual(card.vram.subarray(FONT, FONT + FONT_SIZE));

		bus.panelAction({ slot: 1 }, "romFont", true);
		card.reset();
		expect(card.romFontShown).toBe(false);
	});

	it("the video card's font: the font shown set at once, a RAM one by number or the ROM's; another number ignored", () => {
		const card = bus.slots[1] as VideoCard;
		bus.panelAction({ slot: 1 }, "font", 2);
		expect(card.fontAddress).toBe(fontAddress(2));
		card.tick(card.nextEvent());
		expect(card.fontAddress).toBe(fontAddress(2));
		bus.panelAction({ slot: 1 }, "font", 8);
		expect(card.fontAddress).toBe(fontAddress(2));
		bus.panelAction({ slot: 1 }, "font", FONT_ROM);
		expect(card.fontAddress).toBeUndefined();
		card.tick(card.nextEvent());
		expect(card.fontAddress).toBeUndefined();
	});

	it("false: an empty slot, a card or a device without action(), a device it doesn't have", () => {
		expect(bus.panelAction({ slot: 3 }, "romFont", true)).toBe(false);
		expect(bus.panelAction({ slot: 2 }, "romFont", true)).toBe(false);
		expect(bus.panelAction({ device: "timer" }, "romFont", true)).toBe(false);
		expect(bus.panelAction({ device: "nope" }, "romFont", true)).toBe(false);
	});
});

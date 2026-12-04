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
import { RAM_BLOCK, type SoundCard, type SoundCardInfo } from "../slots/soundcard/sound.card";

const MEMORY_128K = RAM_OFFSET + 2 * 0x10000;
/** The panels in src/machines, as useCardPanel finds them (not loaded) */
const panelFiles = import.meta.glob("/src/machines/**/*.panel.vue");

describe("The panels", () => {
	it("every one the config names is a *.panel.vue in src/machines", () => {
		const panels = [...slotsConfig.cards, ...(apple2e.devices ?? [])].flatMap((it) => (it.panel ? [it.panel] : []));
		expect(panels).toContain("apple2/slots/videocard/videocard.panel");
		expect(panels).toContain("apple2/slots/soundcard/soundcard.panel");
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

	it("gives the sound card's info(): its voices, the samples defined and their outlines, the RAM's use by blocks", () => {
		bus = new AppleBus(new Uint8Array(MEMORY_128K), { slots: { 4: "soundcard" } });
		const card = bus.slots[4] as SoundCard;
		// A square wave of 4 frames at $00200, 8-bit signed: 127, 127, -128, -128
		card.sampleRam.set([0x7f, 0x7f, 0x80, 0x80], 0x200);
		card.sampleRam[0x10000] = 1;
		card.voices.define(3, { address: 0x200, length: 4, loopStart: 0, loopLength: 4, format: 0 });
		card.voices.play(5, 3, 8000, 32, 0);

		const info = bus.getPanelInfo({ slot: 4 }) as SoundCardInfo;
		expect(info.version).toBe(4);
		expect(info.voices[5]).toMatchObject({ playing: true, sampleIndex: 3, rate: 8000, volume: 32, pan: 0 });
		expect(info.samples).toHaveLength(1);
		expect(info.samples[0]!.index).toBe(3);
		expect([...info.samples[0]!.outline]).toEqual([127, 127, 127, 127, -128, -128, -128, -128]);
		expect(info.blocks[0x200 / RAM_BLOCK]).toBe(4);
		expect(info.blocks[0x10000 / RAM_BLOCK]).toBe(1);
		expect(info.blocks.reduce((sum, used) => sum + used, 0)).toBe(5);

		card.voices.voices[5]!.volume = 64;
		expect(info.voices[5]!.volume).toBe(32);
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

	it("the video card's font: the font shown set at once, a RAM one by number or the ROM's; another number ignored", () => {
		const card = bus.slots[1] as VideoCard;
		expect(bus.panelAction({ slot: 1 }, "font", 2)).toBe(true);
		expect(card.fontAddress).toBe(fontAddress(2));
		expect(card.ramFont).toEqual(card.vram.subarray(fontAddress(2), fontAddress(2) + FONT_SIZE));
		expect(bus.getPanelInfo({ slot: 1 })).toMatchObject({ font: fontAddress(2) });
		card.tick(card.nextEvent());
		expect(card.fontAddress).toBe(fontAddress(2));
		bus.panelAction({ slot: 1 }, "font", 8);
		expect(card.fontAddress).toBe(fontAddress(2));
		bus.panelAction({ slot: 1 }, "font", FONT_ROM);
		expect(card.fontAddress).toBeUndefined();
		card.tick(card.nextEvent());
		expect(card.fontAddress).toBeUndefined();
	});

	it("the sound card's mute: its voices unheard, moving on; stop: as STOP", () => {
		bus = new AppleBus(new Uint8Array(MEMORY_128K), { slots: { 4: "soundcard" } });
		const card = bus.slots[4] as SoundCard;
		card.sampleRam.fill(0x40, 0, 100);
		card.voices.define(1, { address: 0, length: 100, loopStart: 0, loopLength: 0, format: 0 });
		card.voices.play(0, 1, 1000, 64, 128);
		card.voices.play(2, 1, 1000, 64, 128);

		expect(bus.panelAction({ slot: 4 }, "mute", 1)).toBe(true);
		expect(card.voices.muted).toBe(1);
		const left = new Float32Array(4);
		const right = new Float32Array(4);
		card.voices.render(left, right, 0, 4, 1000);
		// Voice 2 alone heard; voice 0 moved on all the same
		expect(left[0]).toBeCloseTo(0.25 * 0.5);
		expect(card.voices.voices[0]!.position).toBe(4);
		expect(bus.getPanelInfo({ slot: 4 })).toMatchObject({ muted: 1 });

		bus.panelAction({ slot: 4 }, "stop", 0b100);
		expect(card.voices.voices.map((voice) => voice.playing).slice(0, 3)).toEqual([true, false, false]);
		expect(card.voices.ended).toBe(0);
	});

	it("false: an empty slot, a card or a device without action(), a device it doesn't have", () => {
		expect(bus.panelAction({ slot: 3 }, "font", 0)).toBe(false);
		expect(bus.panelAction({ slot: 2 }, "font", 0)).toBe(false);
		expect(bus.panelAction({ device: "timer" }, "font", 0)).toBe(false);
		expect(bus.panelAction({ device: "nope" }, "font", 0)).toBe(false);
	});
});

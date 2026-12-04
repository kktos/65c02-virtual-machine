// The //e's console commands (MachineConfig.commands) for its display:
// - TEXT, GR, HGR (a 2 for page 2), DHGR and MIXED set the //e's soft switches, as a program would: the program sees
//   them, and may set them back. Only the switches: unlike Applesoft's, HGR doesn't clear the page, nor sets MIXED.
// - MODE sets the video card's mode (its MODE register), the card found in its slot; the //e's mode switches
//   (TEXT, GR, HGR…) put it back to the //e's modes.
// - VIEW shows a mode / page without touching them (the Video panel's Mode options): the program runs as it was.
// - MONITOR: a colour or a monochrome monitor (the Video panel's Display, Monitor).
// No import of the debugger's composables: the machine config is loaded by the tests and the benches too.

import type { CommandContext, CommandDef } from "@/types/command";
import { getDebugOverrides, updateDebugOverrides } from "@/lib/debug-overrides.lib";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import * as SoftSwitches from "../bus/softswitches.consts";
import { VideoCardMode } from "../slots/videocard/video.card.modes";
import { VideoCardReg } from "../slots/videocard/video.card.regs";

const GROUP = "Apple //e";

type Mode = "TEXT" | "GR" | "HGR" | "DHGR";
type Display = { mode: Mode; page2: boolean };

/** TEXT, GR2, HGR… : the mode and its page. DHGR has no page 2: its page is main and aux memory's page 1. */
function parseDisplay(word: string): Display | undefined {
	const m = /^(?:(TEXT|GR|HGR)(2?)|(DHGR))$/.exec(word.toUpperCase());
	if (!m) return undefined;
	return m[3] ? { mode: "DHGR", page2: false } : { mode: m[1] as Mode, page2: m[2] === "2" };
}

const describe = ({ mode, page2 }: Display) => `${mode} page ${page2 ? 2 : 1}`;

/** The param's word: an identifier (it may be a label too: TEXT, HGR are Applesoft's), or a string */
function wordOf(param: unknown): string | undefined {
	if (typeof param === "string") return param.toUpperCase();
	if (param && typeof param === "object" && "text" in param) return String(param.text).toUpperCase();
	return undefined;
}

/** The //e's switches as the worker last shared them (after each frame, or each switch written while paused) */
function switchesOf(vm: VirtualMachine) {
	vm.syncBusState();
	return vm.busState as { store80?: boolean; dblRes?: boolean; mixed?: boolean };
}

/** Writes the switches (or a card's register: `value`), then redraws when paused (running, the next frame shows them) */
async function writeSwitches(vm: VirtualMachine, addresses: number[], value = 0) {
	for (const address of addresses) vm.writeIO(address, value);
	if (!vm.isRunningOrStarting) await vm.refreshVideo();
}

/** The switches that show that mode and page; MIXED left as it is */
export function displaySwitches({ mode, page2 }: Display, state: { store80?: boolean; dblRes?: boolean }) {
	// With 80STORE, PAGE2 selects main / aux memory for the display pages, not the page shown (always page 1)
	if (page2 && state.store80)
		throw new Error("80STORE is on: PAGE2 would switch main / aux memory, not the page shown. VIEW shows page 2.");

	const addresses = [mode === "TEXT" ? SoftSwitches.TEXTON : SoftSwitches.TEXTOFF];
	if (mode !== "TEXT") addresses.push(mode === "GR" ? SoftSwitches.HIRESOFF : SoftSwitches.HIRESON);
	// AN3 only when it changes: each CLRAN3 then SETAN3 pushes a bit in a Video-7 card's mode register
	if (mode === "DHGR") {
		addresses.push(SoftSwitches.COL80ON);
		if (!state.dblRes) addresses.push(SoftSwitches.CLRAN3);
	} else if (mode !== "TEXT" && state.dblRes) addresses.push(SoftSwitches.SETAN3);
	if (!state.store80) addresses.push(page2 ? SoftSwitches.PAGE2ON : SoftSwitches.PAGE2OFF);
	return addresses;
}

const DISPLAY_HELP: Record<Mode, string> = {
	TEXT: "text",
	GR: "lo-res graphics",
	HGR: "hi-res graphics",
	DHGR: "double hi-res graphics (80COL on too)",
};

function displayCommand(display: Display): CommandDef {
	return {
		description:
			`The //e's switches to ${DISPLAY_HELP[display.mode]}, page ${display.page2 ? 2 : 1} (MIXED left as it is; ` +
			"the page not cleared). VIEW shows it without touching them.",
		group: GROUP,
		fn: async ({ vm }: CommandContext) => {
			await writeSwitches(vm, displaySwitches(display, switchesOf(vm)));
			return describe(display);
		},
	};
}

const mixedCmd: CommandDef = {
	description: "The //e's MIXED switch: 4 lines of text under the graphics (on, the default), or full screen (off).",
	paramDef: ["name?"],
	paramHelp: "[on|off]",
	group: GROUP,
	fn: async ({ vm, params }: CommandContext) => {
		const word = wordOf(params[0]) ?? "ON";
		if (word !== "ON" && word !== "OFF") throw new Error("Expected `on` or `off`.");
		await writeSwitches(vm, [word === "ON" ? SoftSwitches.MIXEDON : SoftSwitches.MIXEDOFF]);
		return word === "ON" ? "Mixed" : "Full screen";
	},
};

/** The video card's slot: an error without one, or with several */
export function videoCardSlot(vm: VirtualMachine): number {
	const slots = vm.videoCards.filter((card) => card.cardId === "videocard").map((card) => card.slot);
	if (!slots.length) throw new Error("No video card in a slot (the Slots panel plugs one in).");
	if (slots.length > 1) throw new Error(`Video cards in slots ${slots.join(", ")}: MODE sets one only.`);
	return slots[0]!;
}

const CARD_MODES = Object.values(VideoCardMode) as number[];

const modeCmd: CommandDef = {
	description:
		"The video card's mode (its MODE register): 0 the //e's modes, 1 320x200x8. The //e's TEXT, GR, HGR… " +
		"set it back to 0. An error without a video card.",
	paramDef: ["number"],
	paramHelp: "mode",
	group: GROUP,
	fn: async ({ vm, params }: CommandContext) => {
		const mode = params[0] as number;
		if (!CARD_MODES.includes(mode)) throw new Error(`No video card mode ${mode}: ${CARD_MODES.join(", ")}.`);
		const slot = videoCardSlot(vm);
		await writeSwitches(vm, [0xc080 + slot * 0x10 + VideoCardReg.MODE], mode);
		// The card's own modes show only on its output
		const elsewhere = vm.monitor !== slot ? " (the monitor is on another output)" : "";
		return `Video card (slot ${slot}): mode ${mode}${elsewhere}`;
	},
};

// The Video panel's Mode options (debug.video.mode.conf.ts)
const AUTO_VIEW = { videoMode: "AUTO", videoPage: "AUTO", videoMixed: "AUTO" };

function describeView(values: Record<string, unknown>) {
	const { videoMode = "AUTO", videoPage = "AUTO", videoMixed = "AUTO" } = values;
	if (videoMode === "AUTO" && videoPage === "AUTO" && videoMixed === "AUTO") return "View: the //e's own display";
	const parts = [
		videoMode === "AUTO" ? "the //e's mode" : videoMode,
		videoPage === "AUTO" ? "the //e's page" : `page ${videoPage === "PAGE2" ? 2 : 1}`,
	];
	if (videoMixed !== "AUTO") parts.push(videoMixed === "MIXED" ? "mixed" : "full screen");
	return `View: ${parts.join(", ")} (the //e's switches untouched)`;
}

const viewCmd: CommandDef = {
	description:
		"Shows a mode and page without touching the //e's switches (the Video panel's Mode): TEXT, GR, HGR (a 2 " +
		"for page 2), DHGR, then MIXED or FULL (else as the //e's). AUTO: the //e's own display. No argument: what " +
		"is shown.",
	paramDef: ["name?", "name?"],
	paramHelp: "[TEXT[2]|GR[2]|HGR[2]|DHGR [MIXED|FULL] | AUTO]",
	group: GROUP,
	fn: ({ params }: CommandContext) => {
		const current = getDebugOverrides("video");
		if (!current) throw new Error("No Video panel: its options can't be set.");

		const word = wordOf(params[0]);
		if (word === undefined) return describeView(current);

		let values: Record<string, unknown>;
		if (word === "AUTO") {
			if (params[1] !== undefined) throw new Error("AUTO takes nothing after it.");
			values = AUTO_VIEW;
		} else {
			const display = parseDisplay(word);
			if (!display) throw new Error(`Unknown mode '${word}': TEXT, GR, HGR (a 2 for page 2), DHGR, or AUTO.`);
			const mixed = wordOf(params[1]) ?? "AUTO";
			if (mixed !== "MIXED" && mixed !== "FULL" && mixed !== "AUTO") throw new Error("Expected MIXED or FULL.");
			values = { videoMode: display.mode, videoPage: display.page2 ? "PAGE2" : "PAGE1", videoMixed: mixed };
		}
		// The panel sends them to the machine and redraws
		updateDebugOverrides("video", values);
		return describeView({ ...current, ...values });
	},
};

// The Video panel's Display, Monitor (debug.video.display.conf.ts)
const MONITORS: Record<string, string> = {
	COLOR: "colour",
	WHITE: "monochrome, B&W",
	GREEN: "monochrome, green",
	AMBER: "monochrome, amber",
};

const monitorCmd: CommandDef = {
	description:
		"The //e's monitor (the Video panel's Display, Monitor): COLOR, or a monochrome one, WHITE, GREEN or AMBER " +
		"(the graphics as dots, everything in its phosphor). No argument: the one shown.",
	paramDef: ["name?"],
	paramHelp: "[COLOR|WHITE|GREEN|AMBER]",
	group: GROUP,
	fn: ({ params }: CommandContext) => {
		const current = getDebugOverrides("video");
		if (!current) throw new Error("No Video panel: its options can't be set.");

		const word = wordOf(params[0]);
		if (word === undefined) return `Monitor: ${MONITORS[String(current.monitor ?? "COLOR")] ?? current.monitor}`;
		const monitor = word === "COLOUR" ? "COLOR" : word;
		if (!(monitor in MONITORS)) throw new Error(`Unknown monitor '${word}': COLOR, WHITE, GREEN or AMBER.`);
		updateDebugOverrides("video", { monitor });
		return `Monitor: ${MONITORS[monitor]}`;
	},
};

export const appleCommands: Record<string, CommandDef> = {
	...Object.fromEntries(
		(["TEXT", "GR", "HGR"] as const).flatMap((mode) => [
			[mode, displayCommand({ mode, page2: false })],
			[`${mode}2`, displayCommand({ mode, page2: true })],
		]),
	),
	DHGR: displayCommand({ mode: "DHGR", page2: false }),
	MODE: modeCmd,
	MIXED: mixedCmd,
	VIEW: viewCmd,
	MONITOR: monitorCmd,
};

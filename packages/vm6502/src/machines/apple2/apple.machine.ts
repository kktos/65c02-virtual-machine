/** biome-ignore-all lint/complexity/useSimpleNumberKeys: Firmware addr in hex */
import type { MachineConfig } from "@/types/machine.interface";
import { devicesConfig } from "./conf/devices.conf";
import { debugOptionsConfig } from "./conf/debug.options.conf";
import { debugVideoTestsConf } from "./conf/debug.options/debug.video.tests.conf";
import { memoryConfig } from "./conf/memory.conf";
import { regionsConfig } from "./conf/regions.conf";
import { slotsConfig } from "./conf/slots.conf";
import { initRoutine } from "./scripts/init";
import { diskCommands } from "./commands/disk.commands";
import { appleCommands } from "./commands/video.commands";
import { applesoftCommands } from "./commands/applesoft.commands";

export const apple2e: MachineConfig = {
	name: "Apple //e enhanced",
	hypercalls: true,
	// Applesoft's CURLIN: the line being run ($FFxx in direct mode)
	profileLine: 0x75,
	clockMhz: 1.023,
	profileRegions: [
		{ name: "zero page (Applesoft's CHRGET), stack", start: 0x0000, end: 0x01ff },
		{ name: "RAM (the program, under HIMEM)", start: 0x0200, end: 0x95ff },
		{ name: "BASIC.SYSTEM (ProDOS), above HIMEM", start: 0x9600, end: 0xbfff },
		{ name: "I/O", start: 0xc000, end: 0xc0ff },
		{ name: "slots' and 80-column firmware", start: 0xc100, end: 0xcfff },
		{ name: "Applesoft ROM (or language card)", start: 0xd000, end: 0xf7ff },
		{ name: "Monitor ROM (or language card)", start: 0xf800, end: 0xffff },
	],
	memory: memoryConfig,
	css: ["apple2/fonts/fonts.css"],
	bus: { class: "AppleBus", path: "apple2/apple.bus" },
	slots: slotsConfig,
	devices: devicesConfig,
	// Applesoft's float routines in JS (FASTMATH), while the ROM is what $D000-$F7FF reads
	nativeTraps: [
		{ name: "applesoft", path: "apple2/native/applesoft.traps", export: "applesoftMathTraps", scope: "rom" },
	],
	video: {
		width: 640,
		height: 480,
		class: "AppleVideo",
		path: "apple2/video/apple.video",
		tests: [debugVideoTestsConf],
	},
	disk: {
		enabled: true,
		name: "SPDisk",
		formats: ["apple2"],
		viewers: ["hex", "applesoft", "hgr", "disasm"],
	},
	// A listing typed at the ] prompt (the enhanced //e's Applesoft takes its keywords in lower case too)
	files: [
		{
			extensions: ["bas"],
			label: "Applesoft BASIC program",
			action: { kind: "type", before: "NEW\n", after: "RUN\n" },
		},
	],
	debug: {
		options: debugOptionsConfig,
	},
	regions: regionsConfig,
	inputs: [
		{
			type: "joystick",
			label: "Joystick",
			controls: [
				{ id: "axis_x", label: "Horizontal (Paddle 0)", type: "axis", index: 0 },
				{ id: "axis_y", label: "Vertical (Paddle 1)", type: "axis", index: 1 },
				{ id: "btn_0", label: "Button 0 (Open Apple)", type: "button", index: 0 },
				{ id: "btn_1", label: "Button 1 (Solid Apple)", type: "button", index: 1 },
				{ id: "btn_2", label: "Button 2", type: "button", index: 2 },
				{ id: "btn_3", label: "Button 3", type: "button", index: 3 },
			],
		},
	],
	speeds: [
		{ label: "1.02 MHz", value: 1.02 },
		{ label: "2.8 MHz", value: 2.8 },
		{ label: "4 MHz", value: 4 },
		{ label: "8 MHz", value: 8 },
		{ label: "10 MHz", value: 10 },
		{ label: "20 MHz", value: 20 },
		{ label: "Max", value: 0 },
	],
	routines: {
		init: initRoutine,
	},
	commands: { ...appleCommands, ...diskCommands, ...applesoftCommands },
};

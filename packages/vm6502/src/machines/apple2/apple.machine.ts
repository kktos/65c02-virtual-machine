/** biome-ignore-all lint/complexity/useSimpleNumberKeys: Firmware addr in hex */
import type { MachineConfig } from "@/types/machine.interface";
import { devicesConfig } from "./conf/devices.conf";
import { debugOptionsConfig } from "./conf/debug.options.conf";
import { debugVideoTestsConf } from "./conf/debug.options/debug.video.tests.conf";
import { memoryConfig } from "./conf/memory.conf";
import { regionsConfig } from "./conf/regions.conf";
import { slotsConfig } from "./conf/slots.conf";
import { initRoutine } from "./scripts/init";
import { appleCommands } from "./commands/video.commands";

export const apple2e: MachineConfig = {
	name: "Apple //e",
	hypercalls: true,
	memory: memoryConfig,
	css: ["apple2/fonts/fonts.css"],
	bus: { class: "AppleBus", path: "apple2/apple.bus" },
	slots: slotsConfig,
	devices: devicesConfig,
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
		viewers: ["hex", "hgr", "disasm"],
	},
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
		{
			type: "mouse",
			label: "Mouse",
			controls: [
				{ id: "axis_x", label: "Mouse X", type: "axis", index: 2 },
				{ id: "axis_y", label: "Mouse Y", type: "axis", index: 3 },
				// Digital inputs 0-3 are the pushbuttons PB0-PB3 ($C061-$C063, $C060): the mouse buttons
				// must not share them, or a click reads as Open Apple / Shift (see MouseCard.tick)
				{ id: "btn_0", label: "Left Button", type: "button", index: 4 },
				{ id: "btn_1", label: "Right Button", type: "button", index: 5 },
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
	commands: appleCommands,
};

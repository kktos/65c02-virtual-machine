import type { SlotCardType, SlotsConfig } from "@/types/machine.interface";
import { videoCardDebugConf } from "../slots/videocard/videocard.debug.conf";

/**
 * Not slot 3: on a //e its $C300 space is the 80-column firmware (a ROM chunk loaded over the slot ROMs, see
 * memory.conf.ts), the slot's card seen only with SLOTC3ROM on.
 */
const CARD_SLOTS = [1, 2, 4, 5, 6, 7];

const cards = [
	{ id: "smartport", label: "SmartPort hard disk", slots: CARD_SLOTS },
	{
		id: "mouse",
		label: "AppleMouse",
		slots: CARD_SLOTS,
		inputs: [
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
					// On: the axes are a position on the picture (the hover mode), not a motion (see MouseCard)
					{ id: "absolute", label: "Absolute position", type: "button", index: 6 },
				],
			},
		],
	},
	{ id: "thunderclock", label: "ThunderClock (ProDOS clock)", slots: CARD_SLOTS },
	{ id: "mockingboard", label: "Mockingboard", slots: CARD_SLOTS },
	{
		id: "videocard",
		label: "Video card",
		slots: CARD_SLOTS,
		// The //e's 560x384, its own 320x200 doubled
		video: { width: 640, height: 400 },
		debug: [videoCardDebugConf],
		panel: "apple2/slots/videocard/videocard.panel",
	},
	// A Mockingboard, its sample RAM and voices beside (docs/apple2/SOUNDCARD.md)
	{
		id: "soundcard",
		label: "Sound card",
		slots: CARD_SLOTS,
		panel: "apple2/slots/soundcard/soundcard.panel",
	},
] as const satisfies readonly SlotCardType[];

/** The cards the bus builds (CARD_FACTORIES, apple.bus.ts, has one per id). */
export type AppleCardId = (typeof cards)[number]["id"];

export const slotsConfig: SlotsConfig = {
	count: 7,
	cards: [...cards],
	builtin: { 3: "80-column card" },
	default: { 2: "thunderclock", 4: "mouse", 5: "smartport", 7: "mockingboard" },
};

import type { DebugGroup } from "@/types/machine.interface";

/** The video card's options, in the video settings while the monitor is on its output (see VideoCardPicture.setDebugOverrides) */
export const videoCardDebugConf: DebugGroup = {
	label: "Video card",
	category: "video",
	rows: [
		[
			{
				id: "videoCardShowOutput",
				label: "Slot in the debug bar",
				type: "boolean",
				defaultValue: true,
				savable: true,
			},
		],
		[
			{
				id: "videoCardTest",
				label: "Video Tests",
				type: "select",
				options: [
					{ label: "None", value: "" },
					{ value: "BITMAP320", label: "320x200x8: 256 colours" },
					{ value: "DRAW", label: "FILL, TILE, PAT8: rects, tiles, patterns" },
					{ value: "COPY", label: "COPY: raster ops, a transparent colour" },
					{ value: "EXPAND", label: "EXPAND, UPLOAD: from the //e's memory" },
					{ value: "TEXT", label: "TEXT: strings in the card's fonts" },
					// The card's frame is timed in the bus clock's cycles: what changes at its VBL needs the machine running
					{ value: "CYCLE", label: "CYCLE: palette cycling", running: true },
					{ value: "SCROLL", label: "DISPLAY: hardware scrolling (animated)", running: true },
					{ value: "SPRITES", label: "Sprites: flips, layers, priority, key", running: true },
					{ value: "COLLISIONS", label: "Sprites: collisions (animated)", running: true },
					{ value: "TEXT320", label: "TEXT320x200: the //e's TEXT40 test" },
					{ value: "TEXT640", label: "TEXT640x200: the //e's TEXT80 test" },
					{ value: "FONT", label: "FONT: the TEXT40 test in a RAM font, bold", running: true },
					{ value: "COLOURS", label: "COLOURS: the TEXT40 test in a colour plane", running: true },
				],
			},
		],
	],
};

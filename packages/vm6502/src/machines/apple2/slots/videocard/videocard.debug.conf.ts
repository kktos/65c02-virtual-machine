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
					{ value: "CYCLE", label: "CYCLE: palette cycling" },
					{ value: "SCROLL", label: "DISPLAY: hardware scrolling (animated)" },
					{ value: "SPRITES", label: "Sprites: flips, layers, priority, key" },
					{ value: "COLLISIONS", label: "Sprites: collisions (animated)" },
					{ value: "TEXT320", label: "TEXT320x200: the //e's TEXT40 test" },
					{ value: "TEXT640", label: "TEXT640x200: the //e's TEXT80 test" },
				],
			},
		],
	],
};

import type { DebugGroup } from "@/types/machine.interface";

/** The video card's options, in the video settings while it is in a slot (see VideoCardPicture.setDebugOverrides) */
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
	],
};

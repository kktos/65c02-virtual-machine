import type { DebugGroup } from "@/types/machine.interface";

export const debugVideoModeConf: DebugGroup = {
	label: "Mode",
	category: "video",
	rows: [
		[
			{
				id: "videoMode",
				label: "Video Mode",
				type: "select",
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "Text", value: "TEXT" },
					{ label: "GR", value: "GR" },
					{ label: "HGR", value: "HGR" },
					{ label: "DHGR", value: "DHGR" },
				],
			},
		],
		[
			{
				id: "videoPage",
				label: "Video Page",
				type: "select",
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "Page 1", value: "PAGE1" },
					{ label: "Page 2", value: "PAGE2" },
				],
			},
		],
		[
			{
				id: "videoMixed",
				label: "Text Lines",
				type: "select",
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "Mixed (4 lines)", value: "MIXED" },
					{ label: "Full screen", value: "FULL" },
				],
			},
		],
	],
};

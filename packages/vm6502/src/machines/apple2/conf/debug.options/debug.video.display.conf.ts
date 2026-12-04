import type { DebugGroup } from "@/types/machine.interface";
import { IIgsColours } from "./colors.options";

export const debugVideoDisplayConf: DebugGroup = {
	label: "Display",
	category: "video",
	rows: [
		[
			{
				// A monochrome monitor shows the dots, not the colours they make on a colour one (HGR, GR), in
				// its phosphor's colour
				id: "monitor",
				label: "Monitor",
				type: "select",
				defaultValue: "COLOR",
				savable: true,
				options: [
					{ label: "Colour", value: "COLOR" },
					{ label: "B&W", value: "WHITE" },
					{ label: "Green", value: "GREEN" },
					{ label: "Amber", value: "AMBER" },
				],
			},
		],
		[
			{
				id: "borderLabel",
				label: "Border",
				type: "label",
			},
		],
		[
			{
				id: "borderColor",
				label: "Color",
				type: "color",
				defaultValue: -1,
				savable: true,
				options: IIgsColours,
			},
		],
		[
			{
				id: "borderWidth",
				label: "Width",
				type: "slider",
				defaultValue: 40,
				min: 0,
				max: 40,
				savable: true,
			},
		],
		[
			{
				id: "borderHeight",
				label: "Height",
				type: "slider",
				defaultValue: 48,
				min: 0,
				max: 48,
				savable: true,
			},
		],
		[
			{
				id: "debugInfoLabel",
				label: "Debug Info",
				type: "label",
			},
		],
		[
			{
				id: "wannaShowDebug",
				label: "Show",
				type: "boolean",
				savable: true,
			},
			{
				id: "dbgFontSize",
				label: "Size",
				type: "select",
				defaultValue: "X2",
				savable: true,
				options: [
					{ label: "x1", value: "X1" },
					{ label: "x2", value: "X2" },
				],
			},
		],
		[
			{
				id: "dbgTextFgColor",
				label: "FG",
				type: "color",
				defaultValue: -1,
				savable: true,
				options: IIgsColours,
			},
			{
				id: "dbgTextBgColor",
				label: "BG",
				type: "color",
				defaultValue: -1,
				savable: true,
				options: IIgsColours,
			},
		],
		[
			{
				id: "dbgBgOpacity",
				label: "BG Opacity %",
				type: "number",
				defaultValue: 100,
				min: 0,
				max: 100,
				savable: true,
				disableIf: { optionId: "dbgTextBgColor", value: -1 },
			},
		],
	],
};

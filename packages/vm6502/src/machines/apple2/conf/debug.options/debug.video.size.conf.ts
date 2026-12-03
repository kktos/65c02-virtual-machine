import type { DebugGroup } from "@/types/machine.interface";

/**
 * Canvas Size: Auto is the machine's own size (its video conf, widened for its video cards), Custom a bigger one,
 * applied at the next machine reboot (the video buffer is allocated once).
 */
export const debugVideoSizeConf: DebugGroup = {
	label: "Dimensions",
	category: "video",
	rows: [
		[
			{
				id: "wannaScale",
				label: "Scale",
				type: "boolean",
				defaultValue: true,
				savable: true,
			},
		],
		[
			{
				id: "integerScaling",
				label: "Integer Scaling",
				type: "boolean",
				savable: true,
				disableIf: { optionId: "wannaScale", value: false },
			},
		],
		[
			{
				id: "canvasSize",
				label: "Canvas Size",
				type: "select",
				savable: true,
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "Custom", value: "CUSTOM" },
				],
			},
		],
		[
			{
				id: "customWidth",
				label: "Width",
				type: "number",
				savable: true,
				disableIf: { optionId: "canvasSize", value: "AUTO" },
			},
			{
				id: "customHeight",
				label: "Height",
				type: "number",
				savable: true,
				disableIf: { optionId: "canvasSize", value: "AUTO" },
			},
		],
		// Their min and default (the machine's own canvas size) and this note (shown when the size changes): see
		// VirtualMachine.withCanvasSize
		[{ id: "canvasSizeNote", label: "", type: "note" }],
	],
};

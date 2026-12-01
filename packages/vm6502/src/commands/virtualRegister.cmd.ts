import { defineCommand } from "@/composables/useCommands";
import { useMachine } from "@/composables/useMachine";
import { useVirtualRegisters } from "@/composables/useVirtualRegisters";
import type { CommandContext, ParamListItemIdentifier } from "@/types/command";
import type { RegisterDescriptor } from "@/types/registers";

export const virtualRegisterCmd = defineCommand({
	description:
		"Add a virtual register to the machine\nVR name address byte|word r|w|rw\n" +
		"Shown by REGS and in the registers panel, read in expressions (PRINT name), set by SET or `name=`.",
	paramDef: ["name", "address", "name", "name"],
	group: "Monitor",
	fn: ({ params }: CommandContext) => {
		const name = params[0] as ParamListItemIdentifier;
		const address = params[1] as number;
		const sizeDef = params[2] as ParamListItemIdentifier;
		const mode = params[3] as ParamListItemIdentifier;

		const { vm } = useMachine();
		const { addVirtualRegister } = useVirtualRegisters();

		const am = mode.text.toLowerCase();
		if (!["r", "w", "rw"].includes(am)) throw new Error("Invalid access mode; must be 'r', 'w', or 'rw'");

		let size: number;
		switch (sizeDef.text.toLowerCase()) {
			case "byte":
				size = 1;
				break;
			case "word":
				size = 2;
				break;
			default:
				throw new Error("Invalid size definition; must be 'byte' or 'word'");
		}

		// A word is little-endian: its low byte at `address`, its high byte at `address`+1
		const readWith = (read: (addr: number) => number) => () =>
			size === 2 ? read(address) | (read(address + 1) << 8) : read(address);

		const vr: RegisterDescriptor = {
			key: name.text,
			label: name.text,
			size,
			read: readWith((addr) => vm.value?.readPhysical(addr) ?? 0),
			isVirtual: true,
		};

		if (am === "r" || am === "rw") vr.read = readWith((addr) => vm.value?.readAsCpu(addr) ?? 0);
		if (am === "w" || am === "rw")
			vr.write = (value: number) => {
				vm.value?.writeIO(address, value & 0xff);
				if (size === 2) vm.value?.writeIO(address + 1, value >> 8);
			};

		addVirtualRegister(vr);

		return `New virtual register added:${name.text}`;
	},
});

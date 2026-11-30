import { defineCommand } from "@/composables/useCommands";
import { registerValue, useVirtualRegisters } from "@/composables/useVirtualRegisters";
import { toHex } from "@/lib/hex.utils";
import type { CommandContext, ParamListItemIdentifier } from "@/types/command";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

/** P's I flag (interrupts disabled). */
export const FLAG_I = 0x04;

/** P's flags, bit 7 to 0: the bit 5 has none. */
const FLAG_NAMES = "NV-BDIZC";

/** `A=11 X=00 … P=34 nv-BdIzc`: a flag in capital when set. Then the virtual registers, if any. */
function showRegisters(vm: VirtualMachine) {
	const { A, X, Y, SP, PC, P } = vm.getRegisters();
	const flags = [...FLAG_NAMES]
		.map((name, i) => (name === "-" || P & (0x80 >> i) ? name : name.toLowerCase()))
		.join("");
	const lines = [
		`A=${toHex(A)} X=${toHex(X)} Y=${toHex(Y)} SP=${toHex(SP)} PC=${toHex(PC, 4)} P=${toHex(P)} ${flags}`,
	];

	const vrs = useVirtualRegisters().virtualRegisters.value;
	if (vrs.length) lines.push(vrs.map((vr) => `${vr.key}=${toHex(registerValue(vr), vr.size * 2)}`).join(" "));

	return lines.join("\n");
}

export const regsCmd = defineCommand({
	description:
		"Without argument: shows the CPU registers, the flags, and the virtual registers (VR).\n" +
		"Save/Restore current CPU registers (A, X, Y, SP, P, PC) onto/from an internal stack.\n" +
		"`return` restores them too, except the I flag, which stays as it is: after a routine called with G " +
		"(an install routine's CLI or SEI holds, as after the Monitor's G).\n" +
		"Usage: regs [save|restore|return]",
	group: "Monitor",
	paramDef: ["name?"],
	fn: ({ vm, params }: CommandContext) => {
		const cmd = params[0] as ParamListItemIdentifier | undefined;
		if (!cmd) return showRegisters(vm);
		switch (cmd.text.toLowerCase()) {
			case "save":
				vm.saveRegisters();
				return "Registers saved to internal stack.";
			case "restore":
				vm.restoreRegisters();
				return "Registers restored from internal stack.";
			case "return":
				vm.restoreRegisters(FLAG_I);
				return "Registers restored from internal stack, the I flag kept.";
			default:
				throw new Error(`Unknown command: ${cmd.text}`);
		}
	},
});

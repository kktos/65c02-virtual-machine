import { readonly, ref } from "vue";
import type { RegisterDescriptor } from "@/types/registers";

/** The CPU's register names, as the expressions and SET know them: a virtual register can't take one. */
export const CPU_REGISTER_NAMES = ["A", "X", "Y", "SP", "PC", "P", "FLAGS"];

// The VR command's registers: shown in the registers panel and by REGS, read in expressions, written by SET.
const virtualRegisters = ref<RegisterDescriptor[]>([]);

/** The virtual register named `name`, case ignored (as the console ignores it). */
const findVirtualRegister = (name: string) => {
	const up = name.toUpperCase();
	return virtualRegisters.value.find((r) => r.key.toUpperCase() === up);
};

const addVirtualRegister = (vr: RegisterDescriptor) => {
	if (CPU_REGISTER_NAMES.includes(vr.key.toUpperCase())) throw new Error(`${vr.key} is a CPU register`);
	if (findVirtualRegister(vr.key)) throw new Error(`Virtual register ${vr.key} already exists`);
	virtualRegisters.value.push(vr);
};

const clearVirtualRegisters = () => {
	virtualRegisters.value = [];
};

/** A register's value as a number: a boolean one (true/false) reads 1/0. */
export const registerValue = (reg: RegisterDescriptor) => {
	const value = reg.read();
	return typeof value === "number" ? value : value ? 1 : 0;
};

export function useVirtualRegisters() {
	return {
		virtualRegisters: readonly(virtualRegisters),
		findVirtualRegister,
		addVirtualRegister,
		clearVirtualRegisters,
	};
}

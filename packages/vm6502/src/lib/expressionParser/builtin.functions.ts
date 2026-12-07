import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { type ExpressionParser, type ParsedResult, TokenType } from "./expressionParser";
import { useBreakpoints } from "@/composables/useBreakpoints";
import type { Breakpoint } from "@/types/breakpoint.interface";
import { toHex } from "../hex.utils";

/** HOOK's types, as ON's */
const BP_TYPES: ReadonlySet<string> = new Set(["pc", "read", "write", "access"]);

/** The registers INC can step, and the mask of each */
const INC_REGISTERS = { A: 0xff, X: 0xff, Y: 0xff, SP: 0xff, PC: 0xffff } as const;

export type BuiltinFunctionArgIdentifer = { type: "identifier"; value: number; text: string };
export type BuiltinFunctionArg =
	| { type: "string"; value: string }
	| { type: "number"; value: number }
	| BuiltinFunctionArgIdentifer
	| { type: "regex"; value: RegExp };

type BuiltinFunctionDef = {
	minArgs: number;
	maxArgs: number;
	impl: (args: BuiltinFunctionArg[], vm: VirtualMachine, parser: ExpressionParser) => ParsedResult;
};

export const BUILTINS: Record<string, BuiltinFunctionDef> = {
	HEX: {
		minArgs: 1,
		maxArgs: 2,
		impl: (args) => {
			const val = args[0];
			if (val.type !== "number") throw new Error("HEX expects a number as first argument");
			const width = args[1] !== undefined ? Number(args[1]) : 0;
			let str = toHex(val.value, width);
			return { type: TokenType.STRING, value: str, raw: str };
		},
	},
	HI: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args) => {
			const val = args[0];
			if (val.type !== "number") throw new Error("HI expects a number");
			const res = (val.value >> 8) & 0xff;
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	LO: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args) => {
			const val = args[0];
			if (val.type !== "number") throw new Error("LO expects a number");
			const res = val.value & 0xff;
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	PEEK: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args, vm) => {
			const val = args[0];
			if (val.type !== "number") throw new Error("PEEK expects a number");
			const res = vm.readAsCpu(val.value);
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	INT: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args) => {
			const val = args[0];
			if (val.type !== "number") throw new Error("INT expects a number");
			const res = val.value | 0;
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	VAL: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args, _vm, parser) => {
			const val = args[0];
			if (val.type !== "string") throw new Error("VAL expects a symbol name");
			const res = parser.resolveSymbol(val.value);
			return { type: TokenType.INTEGER, value: res, raw: res?.toString() ?? "" };
		},
	},
	LEN: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args) => {
			const val = args[0];
			if (val.type !== "string") throw new Error("LEN expects a string");
			const res = val.value.length;
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	ASC: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args) => {
			const val = args[0];
			if (val.type !== "string") throw new Error("ASC expects a string");
			const res = val.value.charCodeAt(0);
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	SUBSTR: {
		minArgs: 2,
		maxArgs: 2,
		impl: (args) => {
			const val = args[0];
			const index = args[1];

			if (val.type !== "string" || (index.type !== "number" && index.type !== "identifier"))
				throw new Error("SUBSTR expects a string and an index");
			const res = val.value[index.value];
			return { type: TokenType.STRING, value: res, raw: res };
		},
	},
	SLOT: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args, vm) => {
			const val = args[0];
			if (val.type !== "string") throw new Error('SLOT expects a card id, e.g. SLOT("videocard")');
			const id = val.value.toLowerCase();
			const res = vm.slots.find((s) => s.card?.toLowerCase() === id)?.slot ?? 0;
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	CARD: {
		minArgs: 1,
		maxArgs: 1,
		impl: (args, vm) => {
			const val = args[0];
			if (val.type !== "number") throw new Error("CARD expects a slot number");
			const res = vm.slots.find((s) => s.slot === val.value)?.card ?? "";
			return { type: TokenType.STRING, value: res, raw: res };
		},
	},
	HOOK: {
		minArgs: 2,
		maxArgs: 2,
		impl: (args) => {
			const [type, address] = args;
			if (type.type !== "string" || !BP_TYPES.has(type.value.toLowerCase()))
				throw new Error(`HOOK expects a type (${[...BP_TYPES].join(", ")}) and an address`);
			if (address.type !== "number") throw new Error("HOOK expects an address");
			const bp = useBreakpoints().getBreakpoint({
				type: type.value.toLowerCase() as Breakpoint["type"],
				address: address.value,
			});
			const res = !bp?.command ? 0 : bp.enabled ? 1 : 2;
			return { type: TokenType.INTEGER, value: res, raw: res.toString() };
		},
	},
	INC: {
		minArgs: 1,
		maxArgs: 2,
		impl: (args, vm) => {
			const val = args[0];
			if (val.type !== "identifier") throw new Error("INC expects an identifier");
			const reg = val.text.toUpperCase();
			let inc = 1;
			if (args.length > 1) {
				if (args[1].type !== "number") throw new Error("INC expects a number for increment");
				inc = args[1].value;
			}
			if (!Object.hasOwn(INC_REGISTERS, reg)) throw new Error(`Unknown register ${reg}`);
			const name = reg as keyof typeof INC_REGISTERS;
			const result = (vm.getRegisters()[name] + inc) & INC_REGISTERS[name];
			// Paused only: throws on a running machine, where the write would be lost
			vm.updateRegister(name, result);
			return { type: TokenType.INTEGER, value: result, raw: "" };
		},
	},
};

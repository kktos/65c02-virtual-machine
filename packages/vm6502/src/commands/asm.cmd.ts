import { useSymbols } from "@/composables/useSymbols";
import type { CommandContext, CommandResult } from "@/types/command";
import { defineCommand } from "@/composables/useCommands";
import { ExpressionParser, TokenType } from "@/lib/expressionParser/expressionParser";
import { miniAssemblerTokenizer } from "@/lib/mini-assembler/tokenizer";
import { assemble, type AssemblerSegment } from "@/lib/mini-assembler/mini-assembler";
import { toHex } from "@/lib/hex.utils";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

const { addSymbol, getAddressForLabel } = useSymbols();

/**
 * An assembly's state: its expression parser, and the `:local` labels, keyed by the global label they follow
 * (`LOOP:DONE`); `global` is the one of the expression being parsed.
 */
type AsmState = { parser: ExpressionParser; localSymbols: Map<string, number>; global: string };

export const asmCmd = defineCommand({
	description: "Start mini-assembler at `address`. Lines are assembled when the listing ends with `.`",
	paramDef: ["address"],
	group: "Assembler",
	fn: ({ vm, params }: CommandContext): CommandResult => {
		const address = (params[0] as number) & 0xffff;
		const state = createState(vm);
		const lines: string[] = [];

		return {
			__isMultiLineRequest: true,
			prompt: "!",
			terminator: ".",
			// Every line kept, comments and blank ones too: an error's line number the listing's (ASM its line 1)
			onLine: (line: string) => {
				lines.push(line.trim());
			},
			onComplete: () => {
				const result = assemble(address, lines.join("\n"), {
					firstLine: 2,
					parseExpressions: (expr, global) => parseExpressions(expr, global, state),
					defineSymbol: (name, value, isLocal, global) => defineSymbol(state, name, value, isLocal, global),
				});
				if (typeof result === "string") return { error: result };
				return writeSegments(vm, result.segments);
			},
		};
	},
});

/** One parser for the whole assembly: each expression is a new input; a `:local` label is looked up in its scope */
function createState(vm: VirtualMachine): AsmState {
	const parser = new ExpressionParser("", vm, miniAssemblerTokenizer);
	parser.readsRegisters = false;
	const state: AsmState = { parser, localSymbols: new Map(), global: "" };
	parser.resolveSymbol = (label: string, namespace?: string) =>
		label.startsWith(":")
			? state.localSymbols.get(`${state.global}${label}`)
			: getAddressForLabel(label, namespace);
	return state;
}

function parseExpressions(expr: string, global: string, state: AsmState): (number | string)[] {
	const result: (number | string)[] = [];
	const { parser } = state;
	state.global = global;
	parser.reset(miniAssemblerTokenizer(expr), expr);
	while (!parser.eof()) {
		const res = parser.parse();
		// A symbol not yet defined (a forward reference, in pass 1): NaN keeps its place, so the line's size
		// is right and the labels after it too. The parser stops at it: the rest of the item (`&$FF`) skipped
		if (res.value === undefined) {
			result.push(NaN);
			while (!parser.eof() && !parser.is(TokenType.COMMA)) parser.consume();
		} else result.push(res.value as number | string);
		if (!parser.match(TokenType.COMMA)) break;
	}
	return result;
}

/** A `:local` label is kept under the global one it follows; a global label is a symbol */
function defineSymbol({ localSymbols }: AsmState, name: string, value: number, isLocal: boolean, global: string) {
	if (isLocal) localSymbols.set(`${global}${name}`, value);
	else addSymbol(value, name);
}

/** Writes the bytes in memory; a range and its byte count per block of bytes in a row: a .ORG starts another */
function writeSegments(vm: VirtualMachine, segments: AssemblerSegment[]): string {
	const ranges: string[] = [];
	for (const { address, bytes } of segments) {
		const count = bytes.length;
		if (!count) continue;
		for (let i = 0; i < count; i++) vm.writePhysical(address + i, bytes[i] as number);
		const end = address + count - 1;
		ranges.push(`$${toHex(address, 4)}-$${toHex(end, 4)} (${count} byte${count > 1 ? "s" : ""})`);
	}
	if (!ranges.length) return "Assembled: no bytes";
	return `Assembled ${ranges.join(", ")}`;
}

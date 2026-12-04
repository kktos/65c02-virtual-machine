import { useSymbols } from "@/composables/useSymbols";
import type { CommandContext, CommandResult } from "@/types/command";
import { defineCommand } from "@/composables/useCommands";
import { ExpressionParser, TokenType } from "@/lib/expressionParser/expressionParser";
import { miniAssemblerTokenizer } from "@/lib/mini-assembler/tokenizer";
import { assemble, type AssemblerSegment } from "@/lib/mini-assembler/mini-assembler";
import { toHex } from "@/lib/hex.utils";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

const { addSymbol, getAddressForLabel } = useSymbols();

/** An assembly's state: its expression parser, and the `:local` labels since the last global one */
type AsmScope = { parser: ExpressionParser; localSymbols: Map<string, number> };

export const asmCmd = defineCommand({
	description: "Start mini-assembler at `address`. Lines are assembled when the listing ends with `.`",
	paramDef: ["address"],
	group: "Assembler",
	fn: ({ vm, params }: CommandContext): CommandResult => {
		const address = (params[0] as number) & 0xffff;
		const scope = createScope(vm);
		const lines: string[] = [];

		return {
			__isMultiLineRequest: true,
			prompt: "!",
			terminator: ".",
			onLine: (line: string) => {
				const trimmed = line.trim();
				if (trimmed && !trimmed.startsWith(";")) lines.push(trimmed);
			},
			onComplete: () => {
				const result = assemble(address, lines.join("\n"), {
					parseExpressions: (expr) => parseExpressions(expr, scope),
					defineSymbol: (name, value, isLocal) => defineSymbol(scope, name, value, isLocal),
				});
				if (typeof result === "string") return { error: result };
				return writeSegments(vm, result.segments);
			},
		};
	},
});

/** One parser for the whole assembly: each expression is a new input; a `:local` label is looked up in the scope */
function createScope(vm: VirtualMachine): AsmScope {
	const localSymbols = new Map<string, number>();
	const parser = new ExpressionParser("", vm, miniAssemblerTokenizer);
	parser.resolveSymbol = (label: string, namespace?: string) =>
		label.startsWith(":") ? localSymbols.get(label) : getAddressForLabel(label, namespace);
	return { parser, localSymbols };
}

function parseExpressions(expr: string, { parser }: AsmScope): (number | string)[] {
	const result: (number | string)[] = [];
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

/** A global label starts a new scope for the `:local` ones */
function defineSymbol({ localSymbols }: AsmScope, name: string, value: number, isLocal?: boolean) {
	if (isLocal) {
		localSymbols.set(name, value);
		return;
	}
	localSymbols.clear();
	addSymbol(value, name);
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

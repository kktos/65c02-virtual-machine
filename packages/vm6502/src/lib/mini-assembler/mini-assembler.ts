import { toHex } from "../hex.utils";
import { type AddressingMode, opcodeMap } from "../opcodes";

// Generate reverse map: Mnemonic -> Mode -> Opcode
const mnemonicMap = new Map<string, Map<AddressingMode, number>>();

for (const [byteStr, info] of Object.entries(opcodeMap)) {
	const byte = parseInt(byteStr, 10);
	const name = info.name.toUpperCase();
	if (!mnemonicMap.has(name)) mnemonicMap.set(name, new Map());
	mnemonicMap.get(name)!.set(info.mode, byte);
}

const BYTE_MODES = new Set(["ZP", "ZPX", "ZPY", "IDX", "IDY", "ZPI"]);
const WORD_MODES = new Set(["ABS", "ABX", "ABY", "IND", "IAX"]);

export type AssemblerSegment = {
	address: number;
	bytes: number[];
};

export type AssemblerOutput = {
	segments: AssemblerSegment[];
	finalPc: number;
};

type AssemblerLineResult = number | string;

type AssemblerOptions = {
	/**
	 * The comma-separated values of `expr`: numbers, strings; NaN for a symbol not yet defined.
	 * `scope`: the global label the `:local` ones in `expr` belong to ("" before the first one).
	 */
	parseExpressions: (expr: string, scope: string) => (number | string)[];
	/** A `:local` label belongs to `scope`, the last global label; a global one is a symbol */
	defineSymbol: (name: string, value: number, isLocal: boolean, scope: string) => void;
	/** The number of the text's first line, in an error (1 by default) */
	firstLine?: number;
};

/**
 * Where a pass is: which pass, the last global label (the scope of the `:local` ones), and `.PHASE`'s offset: the
 * address the code runs at minus the one it is written at (0 outside a `.PHASE`)
 */
type PassState = { isPass1: boolean; scope: string; phase: number };

/** The names pass 1 defined: a global's, a local's with its scope (`A:LOOP`), uppercase (case doesn't matter) */
type DefinedNames = Set<string>;

/** What pass 1 learnt of a line for pass 2: its operand named a symbol not defined yet */
type LineInfo = { forwardRef?: boolean };

/** The line without its comment: from a `;` outside a string ("…" or '…', `\` escaping) to the end */
export function stripComment(text: string) {
	let quote = "";
	for (let i = 0; i < text.length; i++) {
		const c = text[i];
		if (quote) {
			if (c === "\\") i++;
			else if (c === quote) quote = "";
		} else if (c === '"' || c === "'") quote = c;
		else if (c === ";") return text.slice(0, i);
	}
	return text;
}

/** Runs of whitespace as one space, outside strings ("…" or '…', `\` escaping): a string keeps its spaces */
export function collapseSpaces(text: string) {
	let out = "";
	let quote = "";
	for (let i = 0; i < text.length; i++) {
		const c = text[i];
		if (quote) {
			out += c;
			if (c === "\\" && i + 1 < text.length) out += text[++i];
			else if (c === quote) quote = "";
		} else if (/\s/.test(c)) {
			if (!out.endsWith(" ")) out += " ";
		} else {
			if (c === '"' || c === "'") quote = c;
			out += c;
		}
	}
	return out;
}

function assembleLine(
	pc: number,
	text: string,
	bytes: number[],
	options: AssemblerOptions,
	pass: PassState,
	line: LineInfo,
	defined: DefinedNames,
): AssemblerLineResult {
	const parseExpressions = (expr: string) => options.parseExpressions(expr, pass.scope);
	// An operand is one number (a string isn't one). More than one value (`LDA #1,2`): `extraValues`, an error
	let extraValues: string | undefined;
	const parseExpression = (expr: string) => {
		const values = parseExpressions(expr);
		if (values.length > 1) extraValues ??= `One value expected: ${expr}`;
		const [value] = values;
		return typeof value === "number" ? value : NaN;
	};
	// A name defined twice (a label, an EQU): an error, found in pass 1
	const defineSymbol = (name: string, value: number, isLocal: boolean): string | undefined => {
		if (pass.isPass1) {
			const key = (isLocal ? `${pass.scope}${name}` : name).toUpperCase();
			if (defined.has(key)) return `Duplicate label: ${name}`;
			defined.add(key);
		}
		options.defineSymbol(name, value, isLocal, pass.scope);
	};
	// A global label starts a new scope for the locals (a global EQU doesn't)
	const defineLabel = (name: string) => {
		const isLocal = name.startsWith(":");
		if (!isLocal) pass.scope = name;
		return defineSymbol(name, pc, isLocal);
	};
	const startBytesLen = bytes.length;

	// Normalize spaces
	let cleanText = collapseSpaces(stripComment(text).trim());
	if (!cleanText) return pc;

	// Handle EQU directive (e.g., "LABEL EQU $10" or "LABEL: EQU $10")
	const equMatch = cleanText.match(/^(:?[A-Z_][A-Z0-9_]*):?\s+(?:\.EQU|EQU)\s+(.+)$/i);
	if (equMatch) {
		const labelName = equMatch[1];
		const valueExpr = equMatch[2];
		const val = parseExpression(valueExpr);
		if (extraValues) return extraValues;
		return defineSymbol(labelName, val, labelName.startsWith(":")) ?? pc;
	}

	// Handle labels (e.g., "LABEL: LDA #$00" or "LABEL:")
	const colonIdx = cleanText.indexOf(":");
	if (colonIdx !== -1) {
		if (colonIdx === 0) {
			const spaceIdx = cleanText.indexOf(" ");
			const potentialLabel = cleanText.substring(0, spaceIdx > 0 ? spaceIdx : undefined).trim();
			const error = potentialLabel ? defineLabel(potentialLabel) : undefined;
			if (error) return error;
			cleanText = cleanText.substring(potentialLabel.length + 1).trim();
		} else {
			const potentialLabel = cleanText.substring(0, colonIdx);
			// A valid label should not contain internal spaces
			if (potentialLabel && !potentialLabel.includes(" ")) {
				const error = defineLabel(potentialLabel);
				if (error) return error;
				cleanText = cleanText.substring(colonIdx + 1).trim();
			}
		}
		if (!cleanText) return pc;
	}

	const spaceIdx = cleanText.indexOf(" ");
	let mnemonic = (spaceIdx === -1 ? cleanText : cleanText.substring(0, spaceIdx)).toUpperCase();
	let operandStr = spaceIdx === -1 ? "" : cleanText.substring(spaceIdx + 1).trim();

	if (mnemonic.startsWith(".")) {
		const compileString = (str: string) => {
			for (let i = 0; i < str.length; i++) {
				bytes.push(str.charCodeAt(i));
			}
		};

		switch (mnemonic) {
			case ".ORG": {
				const address = parseExpression(operandStr);
				if (extraValues) return extraValues;
				// In pass 1, a symbol defined later: the addresses after it are pass 2's
				if (Number.isNaN(address)) return pass.isPass1 ? address : ".ORG: unknown symbol";
				if (address < 0 || address > 0xffff) return `.ORG: address $${toHex(address)} out of range`;
				pass.phase = 0;
				return address;
			}
			// The code after it runs at this address, written where it is: its labels are the address's
			case ".PHASE": {
				const address = parseExpression(operandStr);
				if (extraValues) return extraValues;
				if (Number.isNaN(address)) return pass.isPass1 ? address : ".PHASE: unknown symbol";
				if (address < 0 || address > 0xffff) return `.PHASE: address $${toHex(address)} out of range`;
				pass.phase += address - pc;
				return address;
			}
			// Back to the address it is written at
			case ".DEPHASE": {
				const address = pc - pass.phase;
				pass.phase = 0;
				return address;
			}
			case ".BYTE":
			case ".DB": {
				const res = parseExpressions(operandStr);
				for (let i = 0; i < res.length; i++) {
					const val = res[i];
					if (typeof val === "string") compileString(val);
					else {
						if (Number.isNaN(val) && !pass.isPass1) return `.DB: byte ${i + 1}: unknown symbol`;
						if (val > 0xff) return `.DB: byte $${toHex(val)} value out of range`;
						bytes.push(val & 0xff);
					}
				}
				break;
			}
			case ".WORD":
			case ".DW": {
				const res = parseExpressions(operandStr);
				for (let i = 0; i < res.length; i++) {
					const val = res[i];
					if (typeof val !== "number") return `.DW: word ${val} is not a number`;
					if (Number.isNaN(val) && !pass.isPass1) return `.DW: word ${i + 1}: unknown symbol`;
					if (val > 0xffff) return `.DW: word $${toHex(val)} value out of range`;
					bytes.push(val & 0xff);
					bytes.push((val >> 8) & 0xff);
				}
				break;
			}
			case ".STR": {
				const res = parseExpressions(operandStr);
				for (let strIdx = 0; strIdx < res.length; strIdx++) {
					const val = res[strIdx];
					if (typeof val !== "string") return `".STR: value ${val} is not a string`;
					compileString(val);
				}
				break;
			}
			default:
				return `Unknown directive: ${mnemonic}`;
		}
		return pc + (bytes.length - startBytesLen);
	}

	// An instruction's operand without spaces around `,` `(` `)`: `($10), Y` is `($10),Y` (no strings to keep in it)
	operandStr = operandStr.replace(/\s*([,()])\s*/g, "$1");

	// Handle suffixes
	let forceMode: "byte" | "word" | null = null;
	if (mnemonic.endsWith(".B")) forceMode = "byte";
	else if (mnemonic.endsWith(".W")) forceMode = "word";
	if (forceMode) mnemonic = mnemonic.slice(0, -2);

	const modes = mnemonicMap.get(mnemonic);
	if (!modes) return `Unknown mnemonic: ${mnemonic}`;

	let mode: AddressingMode = "IMP";
	let value = 0;

	// Zero page for a value ≤ $FF, absolute otherwise, `.B`/`.W` forcing it. A symbol not defined yet in pass 1
	// is sized absolute: pass 2 keeps that, whatever its value, so the labels after it don't move
	const zeroPageOrAbsolute = (zp: AddressingMode, abs: AddressingMode): AddressingMode => {
		if (pass.isPass1 && Number.isNaN(value)) line.forwardRef = true;
		const wide =
			forceMode === "word" || (forceMode !== "byte" && (line.forwardRef || Number.isNaN(value) || value > 0xff));
		const chosen = wide ? abs : zp;
		// The instruction without that mode: the other one
		if (modes.has(chosen)) return chosen;
		return chosen === abs ? zp : abs;
	};

	if (!operandStr) {
		if (modes.has("IMP")) mode = "IMP";
		else if (modes.has("ACC")) mode = "ACC";
		else return "Missing operand";
	} else {
		// Operand parsing
		const upperOp = operandStr.toUpperCase();

		if (upperOp === "A" && modes.has("ACC")) {
			mode = "ACC";
		} else if (operandStr.startsWith("#")) {
			mode = "IMM";
			value = parseExpression(operandStr.substring(1));
		} else if (operandStr.startsWith("(")) {
			if (upperOp.endsWith(",X)")) {
				mode = mnemonic === "JMP" ? "IAX" : "IDX";
				value = parseExpression(operandStr.slice(1, -3));
			} else if (upperOp.endsWith("),Y")) {
				mode = "IDY";
				value = parseExpression(operandStr.slice(1, -3));
			} else if (operandStr.endsWith(")")) {
				mode = mnemonic === "JMP" ? "IND" : "ZPI";
				value = parseExpression(operandStr.slice(1, -1));
			} else {
				return `Invalid operand format: ${mnemonic} ${operandStr}`;
			}
		} else if (upperOp.endsWith(",X")) {
			value = parseExpression(operandStr.slice(0, -2));
			mode = zeroPageOrAbsolute("ZPX", "ABX");
		} else if (upperOp.endsWith(",Y")) {
			value = parseExpression(operandStr.slice(0, -2));
			mode = zeroPageOrAbsolute("ZPY", "ABY");
		} else {
			value = parseExpression(operandStr);
			mode = modes.has("REL") ? "REL" : zeroPageOrAbsolute("ZP", "ABS");
		}
	}
	if (extraValues) return extraValues;

	// If we are in Pass 1 and the value is unknown, we still need to return the estimated PC
	if (pass.isPass1 && Number.isNaN(value)) {
		const opcode = modes.get(mode);
		if (!opcode) return `Mode ${mode} not supported for ${mnemonic}`;

		let size = 1; // Opcode
		if (mode === "IMM" || mode === "REL" || BYTE_MODES.has(mode)) size += 1;
		else if (WORD_MODES.has(mode)) size += 2;

		return pc + size;
	}

	if (Number.isNaN(value)) return `Invalid operand value or symbol: ${mnemonic} ${operandStr}`;

	const opcode = modes.get(mode);
	if (!opcode) return `Mode ${mode} not supported for ${mnemonic}`;

	bytes.push(opcode);

	switch (mode) {
		case "IMM":
			if (value > 0xff || value < -128) return "Immediate value out of range";
			bytes.push(value & 0xff);
			break;
		case "REL":
			const offset = (value & 0xffff) - (pc & 0xffff) - 2;
			if (offset < -128 || offset > 127) return `Branch target out of range (offset ${offset})`;
			bytes.push(offset & 0xff);
			break;
		default:
			if (BYTE_MODES.has(mode)) {
				if (value > 0xff) return "Zero page address out of range";
				bytes.push(value & 0xff);
				break;
			}
			if (WORD_MODES.has(mode)) {
				bytes.push(value & 0xff);
				bytes.push((value >> 8) & 0xff);
				break;
			}
	}

	return pc + (bytes.length - startBytesLen);
}

export function assemble(pc: number, text: string, options: AssemblerOptions): AssemblerOutput | string {
	const lines = text.split(/\r?\n/);
	const lineInfos: LineInfo[] = lines.map(() => ({}));
	const startPc = pc;
	// An error: its line's number and text
	const lineError = (index: number, error: string) =>
		`Line ${index + (options.firstLine ?? 1)}: ${error}: ${lines[index]!.trim()}`;

	// --- PASS 1: Identify Labels ---
	let pass1Pc = startPc;
	const pass1: PassState = { isPass1: true, scope: "", phase: 0 };
	const defined: DefinedNames = new Set();
	for (const [index, line] of lines.entries()) {
		// We use a dummy bytes array just to track length in Pass 1
		const dummyBytes: number[] = [];
		const result = assembleLine(pass1Pc, line, dummyBytes, options, pass1, lineInfos[index]!, defined);
		if (typeof result === "string") return lineError(index, result);
		pass1Pc = result;
	}

	// --- PASS 2: Actual Assembly ---
	const segments: AssemblerSegment[] = [];
	let currentSegment: AssemblerSegment = { address: startPc, bytes: [] };
	segments.push(currentSegment);
	let currentPc = startPc;
	const pass2: PassState = { isPass1: false, scope: "", phase: 0 };

	for (const [index, line] of lines.entries()) {
		const bytesBefore = currentSegment.bytes.length;
		const written = currentPc - pass2.phase;
		const result = assembleLine(currentPc, line, currentSegment.bytes, options, pass2, lineInfos[index]!, defined);

		if (typeof result === "string") return lineError(index, result);

		// The segments are where the bytes are written: a .ORG starts another, a .PHASE / .DEPHASE doesn't
		const bytesAdded = currentSegment.bytes.length - bytesBefore;
		const writtenNext = result - pass2.phase;
		if (writtenNext !== written + bytesAdded) {
			currentSegment = { address: writtenNext, bytes: [] };
			segments.push(currentSegment);
		}
		currentPc = result;
	}

	return { segments, finalPc: currentPc - pass2.phase };
}

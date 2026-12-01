import { useComments } from "@/composables/useComments";
import { useFormatting, type DataBlock } from "@/composables/useDataFormattings";
import { useSymbols, type SymbolEntry } from "@/composables/useSymbols";
import type { DisassemblyLine } from "@/types/disassemblyline.interface";
import type { EmulatorRegisters } from "@/types/emulatorstate.interface";
import { formatAddress, toHex } from "./hex.utils";
import { runHypercall } from "./hypercalls.lib";
import { BRANCH_OPCODES, opcodeMap } from "./opcodes";

/**
 * `debug` true (default): the byte at that physical address (`readPhysical`, banks above $FFFF).
 * `debug` false: what the CPU would read there now (`readAsCpu`). Either way: no I/O side effects.
 */
type FunctionReadByte = (address: number, debug?: boolean) => number;
type FunctionGetScope = (address: number) => string;

const DATA_REGION_MAX_BYTES = 5;

const { getFormat } = useFormatting();
const { getSymbolForAddress, getLabelForAddress, addManySymbols, findSymbolWithOffset, hasRangeFlag } = useSymbols();
const { getBothComments } = useComments();

async function findPreviousInstruction(
	readByte: (address: number, debug?: boolean) => number,
	targetAddress: number,
	scope: string,
) {
	if (targetAddress <= 0) return 0;

	// Try to find a synchronization point by looking back.
	// We iterate from a reasonable lookback distance down to 1.
	const maxLookback = 12;

	for (let offset = maxLookback; offset >= 1; offset--) {
		const candidateStart = targetAddress - offset;
		if (candidateStart < 0) continue;

		// Disassemble a small chunk to see if it aligns with targetAddress
		const lines = await disassemble({ readByte, scope, fromAddress: candidateStart, lineCount: offset + 4 });

		// If we hit an invalid opcode, this starting point is likely misaligned.
		if (lines.some((line) => line.opc === "???")) continue;

		let prevAddr = -1;

		for (const line of lines) {
			if (line.addr === targetAddress) return prevAddr !== -1 ? prevAddr : candidateStart;
			if (line.addr > targetAddress) break;
			prevAddr = line.addr;
		}
	}

	// Fallback if something goes wrong
	return Math.max(0, targetAddress - 1);
}

function handleDataRegion(
	format: DataBlock,
	pc: number,
	disassembly: DisassemblyLine[],
	readByte: FunctionReadByte,
	symbol?: SymbolEntry,
	lowercase = false,
) {
	let byteCount = format.length;
	if (format.type === "word") byteCount *= 2;

	const bytes: number[] = [];
	for (let i = 0; i < byteCount; i++) bytes.push(readByte(pc + i));

	let opcode = "";
	const [comment, blockComment] = getBothComments(pc);
	let rawBytesStr = "";

	// Format Raw Bytes (limit for display)
	const displayBytes = bytes.slice(0, DATA_REGION_MAX_BYTES);
	rawBytesStr = displayBytes.map((b) => toHex(b, 2)).join(" ");
	if (bytes.length > DATA_REGION_MAX_BYTES) rawBytesStr += "...";

	switch (format.type) {
		case "string": {
			const text = bytes
				.map((b) => {
					const c = b & 0x7f;
					return c >= 32 && c <= 126 ? String.fromCharCode(c) : ".";
				})
				.join("");
			opcode = lowercase ? `.str "${text}"` : `.STR "${text}"`;
			break;
		}
		case "word": {
			const words: string[] = [];
			for (let i = 0; i < format.length; i++) {
				const lo = bytes[i * 2];
				const hi = bytes[i * 2 + 1];
				if (lo !== undefined && hi !== undefined) {
					const val = (hi << 8) | lo;
					words.push(`$${toHex(val, 4)}`);
				}
			}
			opcode = lowercase ? `.word ${words.join(", ")}` : `.WORD ${words.join(", ")}`;
			break;
		}
		default:
			rawBytesStr = "...";
			opcode = lowercase
				? `.byte ${bytes.map((b) => `$${toHex(b, 2)}`).join(", ")}`
				: `.BYTE ${bytes.map((b) => `$${toHex(b, 2)}`).join(", ")}`;
	}

	disassembly.push({
		label: symbol?.label ?? "",
		src: "",
		addr: pc,
		faddr: formatAddress(pc),
		mode: "IMP",
		opc: opcode,
		opr: "",
		oprn: 0,
		bytes: rawBytesStr,
		size: byteCount,

		info: "",
		comment,
		blockComment,

		cycles: 0,
	});

	return byteCount;
}

type DisassembleContext = {
	readByte: FunctionReadByte;
	scope: string;
	fromAddress: number;
	lineCount: number;
	registers?: EmulatorRegisters;
	pivotLineIndex?: number;
	lowercase?: boolean;
	/**
	 * Bytes that aren't the memory at those addresses (a file on a disk): no data formats, comments or hypercalls,
	 * which belong to the memory there.
	 */
	detached?: boolean;
	/** false: no labels, `$hex` addresses only */
	labels?: boolean;
};

/**
 * An operand address as a label, `label+$offset` (offset in hex, never negative), or `$hex` without a label.
 * `indexed`: the address is the base of an indexed access (`,X` / `,Y`): no label in a `[noindex]` range.
 */
function symbolOperand(
	address: number,
	ctx: DisassembleContext,
	digits: 2 | 4,
	indexed = false,
): { text: string; symbol?: SymbolEntry } {
	const raw = `$${toHex(address, digits)}`;
	if (ctx.labels === false) return { text: raw };
	if (indexed && hasRangeFlag(address, "noindex", ctx.scope)) return { text: raw };
	const match = findSymbolWithOffset(address, ctx.scope, digits === 2 ? 16 : 32);
	if (!match) return { text: raw };
	const { symbol, offset } = match;
	return { text: offset === 0 ? symbol.label : `${symbol.label}+$${toHex(offset, 2)}`, symbol };
}

export async function disassemble(ctx: DisassembleContext) {
	const disassembly: DisassemblyLine[] = [];

	let pc = ctx.fromAddress;

	if (ctx.pivotLineIndex && ctx.pivotLineIndex > 0)
		for (let i = 0; i < ctx.pivotLineIndex; i++) pc = await findPreviousInstruction(ctx.readByte, pc, ctx.scope);

	let lineCount = 0;
	const wannaDoPause = ctx.lineCount > 500;

	while (disassembly.length < ctx.lineCount) {
		// Safety check to prevent infinite loops if PC goes out of bounds
		if (pc > 0xffffff) break;

		lineCount++;
		if (wannaDoPause && lineCount % 100 === 0) {
			await new Promise((resolve) => setTimeout(resolve, 0));
			// await scheduler.yield();
		}

		const symbol = ctx.labels === false ? undefined : getSymbolForAddress(pc, ctx.scope);

		// Check for Custom Formatting (Data Directives)
		const format = ctx.detached ? undefined : getFormat(pc);
		if (format) {
			const byteCount = handleDataRegion(format, pc, disassembly, ctx.readByte, symbol, ctx.lowercase);
			pc += byteCount;
			continue;
		}

		const opcodeByte = ctx.readByte(pc);

		// Check for Hypercalls
		if (opcodeByte === 0x00 && !ctx.detached) {
			const result = runHypercall(ctx.readByte, pc);
			if (result.line) {
				if (ctx.lowercase) result.line.opc = result.line.opc.toLowerCase();
				disassembly.push(result.line);
				pc = result.pc;
				continue;
			}
		}

		const opcodeInfo = opcodeMap[opcodeByte];

		// Check for unknown opcode or if the instruction would read beyond memory bounds
		if (!opcodeInfo) {
			disassembly.push({
				label: "",
				src: "",
				addr: pc,
				faddr: formatAddress(pc),
				mode: "IMP",
				opc: "???",
				opr: "",
				oprn: 0,
				bytes: toHex(opcodeByte, 2),
				size: 1,

				info: "",
				comment: "",
				blockComment: "",

				cycles: 1,
			});
			pc++;
			continue;
		}

		const { name, bytes, cycles, mode } = opcodeInfo;
		const [comment, blockComment] = ctx.detached ? ["", ""] : getBothComments(pc);
		const line: DisassemblyLine = {
			label: symbol?.label ?? "",
			src: symbol?.src ?? "",
			addr: pc,
			faddr: formatAddress(pc),

			mode,
			opc: ctx.lowercase ? name.toLowerCase() : name,
			opr: "",
			oprn: 0,

			bytes: "",
			size: bytes,
			info: "",
			comment,
			blockComment,

			cycles,
		};

		const operandBytes: [number, number] = [ctx.readByte(pc + 1), ctx.readByte(pc + 2)] as const;

		const actualOperands = operandBytes.slice(0, bytes - 1);
		const allBytes = [opcodeByte, ...actualOperands];
		line.bytes = allBytes.map((b) => toHex(b, 2)).join(" ");

		let effectiveAddress: number | null = null;
		let dbgComment = "";
		switch (mode) {
			case "IMP":
			case "ACC":
				// No operand to format
				break;
			case "IMM":
				line.opr = `#$${toHex(operandBytes[0], 2)}`;
				dbgComment = `'${String.fromCharCode(operandBytes[0] & 0x7f)}' ${operandBytes[0]}`;
				break;
			case "ZP": {
				effectiveAddress = operandBytes[0] ?? 0;
				line.oprn = effectiveAddress;
				dbgComment = `$${toHex(effectiveAddress, 2)}: $${toHex(ctx.readByte(effectiveAddress, false))}`;
				line.opr = symbolOperand(effectiveAddress, ctx, 2).text;
				break;
			}
			case "ZPX": {
				effectiveAddress = operandBytes[0] ?? 0;
				line.oprn = effectiveAddress;
				line.opr = `${symbolOperand(effectiveAddress, ctx, 2, true).text},${ctx.lowercase ? "x" : "X"}`;
				if (ctx.registers) effectiveAddress = (effectiveAddress + ctx.registers.X) & 0xff;
				break;
			}
			case "ZPY": {
				let zpAddr = operandBytes[0] ?? 0;
				line.oprn = zpAddr;
				line.opr = `${symbolOperand(zpAddr, ctx, 2, true).text},${ctx.lowercase ? "y" : "Y"}`;
				if (ctx.registers) zpAddr = (zpAddr + ctx.registers.Y) & 0xff;
				dbgComment = `$${toHex(zpAddr, 2)}`;
				break;
			}
			case "ABS": {
				effectiveAddress = ((operandBytes[1] ?? 0) << 8) | (operandBytes[0] ?? 0);
				line.oprn = effectiveAddress;
				const { text, symbol } = symbolOperand(effectiveAddress, ctx, 4);
				line.opr = text;
				if (symbol) {
					if (symbol.scope) dbgComment = `[${symbol.scope}] `;
					dbgComment += `$${toHex(effectiveAddress, 4)}`;
				} else effectiveAddress = null;
				break;
			}
			case "ABX": {
				effectiveAddress = ((operandBytes[1] ?? 0) << 8) | (operandBytes[0] ?? 0);
				line.oprn = effectiveAddress;
				const baseOpr = symbolOperand(effectiveAddress, ctx, 4, true).text;
				line.opr = `${baseOpr},${ctx.lowercase ? "x" : "X"}`;
				if (ctx.registers) effectiveAddress = (effectiveAddress + ctx.registers.X) & 0xffff;
				dbgComment = `$${toHex(effectiveAddress, 4)}: $${toHex(ctx.readByte(effectiveAddress, false))}`;
				break;
			}
			case "ABY": {
				effectiveAddress = ((operandBytes[1] ?? 0) << 8) | (operandBytes[0] ?? 0);
				line.oprn = effectiveAddress;
				const baseOpr = symbolOperand(effectiveAddress, ctx, 4, true).text;
				line.opr = `${baseOpr},${ctx.lowercase ? "y" : "Y"}`;
				if (ctx.registers) effectiveAddress = (effectiveAddress + ctx.registers.Y) & 0xffff;
				dbgComment = `$${toHex(effectiveAddress, 4)}: $${toHex(ctx.readByte(effectiveAddress, false))}`;
				break;
			}
			case "REL": {
				const offset = operandBytes[0] ?? 0;
				effectiveAddress = pc + 2 + (offset < 0x80 ? offset : offset - 0x100);
				const label = ctx.labels === false ? undefined : getLabelForAddress(effectiveAddress, ctx.scope);
				line.opr = `${label ?? `$${toHex(effectiveAddress, 4)}`}`;
				line.oprn = effectiveAddress;
				if (!label) effectiveAddress = null;
				break;
			}
			case "IND": {
				const ind = ((operandBytes[1] ?? 0) << 8) | (operandBytes[0] ?? 0);
				line.oprn = ind;
				const baseOpr = symbolOperand(ind, ctx, 4).text;
				line.opr = `(${baseOpr})`;
				const lo = ctx.readByte(ind, false);
				const hi = ctx.readByte((ind + 1) & 0xffff, false);
				effectiveAddress = (hi << 8) | lo;
				break;
			}
			case "IAX": {
				// (Absolute, X)
				const iax = ((operandBytes[1] ?? 0) << 8) | (operandBytes[0] ?? 0);
				line.oprn = iax;
				const baseOpr = symbolOperand(iax, ctx, 4, true).text;
				line.opr = `(${baseOpr},${ctx.lowercase ? "x" : "X"})`;
				if (ctx.registers) {
					const ptr = (iax + ctx.registers.X) & 0xffff;
					const lo = ctx.readByte(ptr, false);
					const hi = ctx.readByte((ptr + 1) & 0xffff, false);
					effectiveAddress = (hi << 8) | lo;
				}
				break;
			}
			case "IDX": {
				// (Zero Page, X)
				let addr = operandBytes[0] ?? 0;
				line.oprn = addr;
				const baseOpr = symbolOperand(addr, ctx, 2, true).text;
				line.opr = `(${baseOpr},${ctx.lowercase ? "x" : "X"})`;
				if (ctx.registers) {
					addr = (addr + ctx.registers.X) & 0xff;
					const lo = ctx.readByte(addr, false);
					const hi = ctx.readByte((addr + 1) & 0xffff, false);
					addr = (hi << 8) | lo;
					dbgComment = `$${toHex(addr, 4)}: ${toHex(ctx.readByte(addr, false))}`;
				}
				break;
			}
			case "IDY": {
				// (Zero Page), Y
				let addr = operandBytes[0] ?? 0;
				line.oprn = addr;
				const baseOpr = symbolOperand(addr, ctx, 2).text;
				line.opr = `(${baseOpr}),${ctx.lowercase ? "y" : "Y"}`;
				if (ctx.registers) {
					const lo = ctx.readByte(addr, false);
					const hi = ctx.readByte((addr + 1) & 0xffff, false);
					const base = (hi << 8) | lo;
					addr = (base + ctx.registers.Y) & 0xffff;
					dbgComment = `$${toHex(addr, 4)}: ${toHex(ctx.readByte(addr, false))}`;
				}
				break;
			}
			case "ZPI": {
				// (Zero Page)
				const addr = operandBytes[0] ?? 0;
				line.oprn = addr;
				const baseOpr = symbolOperand(addr, ctx, 2).text;
				line.opr = `(${baseOpr})`;
				if (ctx.registers) {
					const ptr = operandBytes[0];
					const lo = ctx.readByte(ptr, false);
					const hi = ctx.readByte((ptr + 1) & 0xffff, false);
					effectiveAddress = (hi << 8) | lo;
				}
				break;
			}
			default:
				line.opr = `${operandBytes.map((b) => toHex(b, 2)).join(" ")}`;
				break;
		}

		if (!dbgComment && effectiveAddress !== null) {
			const hexAddr = toHex(effectiveAddress, 4);
			dbgComment = `$${hexAddr}`;
		}
		line.info = dbgComment;

		disassembly.push(line);
		pc += bytes;
	}

	return disassembly;
}

export type DisassembleRangeContext = {
	readByte: FunctionReadByte;
	scope: string;
	fromAddress: number;
	toAddress: number;
	registers?: EmulatorRegisters;
	lowercase?: boolean;
	detached?: boolean;
	labels?: boolean;
};

export async function disassembleRange(ctx: DisassembleRangeContext) {
	const { readByte, scope, fromAddress, toAddress, registers, lowercase, detached, labels } = ctx;
	const lines: DisassemblyLine[] = [];
	const start = Math.min(fromAddress, toAddress);
	const end = Math.max(fromAddress, toAddress);

	let loopCount = 0;
	let currentAddr = start;
	while (currentAddr <= end) {
		loopCount++;
		if (loopCount % 100 === 0) {
			await new Promise((resolve) => setTimeout(resolve, 0));
			// await scheduler.yield();
		}

		const chunk = await disassemble({
			readByte,
			scope,
			fromAddress: currentAddr,
			lineCount: 20,
			registers,
			lowercase,
			detached,
			labels,
		});
		if (!chunk || chunk.length === 0) break;

		for (const line of chunk) {
			if (line.addr > end) break;
			lines.push(line);
			currentAddr = line.addr + line.size;
		}
		// If the chunk didn't advance us (shouldn't happen), break to avoid infinite loop
		if (chunk[0]?.addr === currentAddr) break;
	}
	return lines;
}

type FormatDisassemblyOptions = {
	withOrg?: boolean;
	withAddr?: boolean;
	withBytes?: boolean;
	asMarkdown?: boolean;
};
function formatAddr(addr: number) {
	const bank = ((addr >> 16) & 0xff).toString(16).toUpperCase().padStart(2, "0");
	const offset = (addr & 0xffff).toString(16).toUpperCase().padStart(4, "0");
	return `$${bank}/${offset}`;
}
function disasmTextOnly(line: DisassemblyLine, asMarkdown = false) {
	const SPACE = asMarkdown ? String.fromCharCode(160) : " ";
	const finalComment = line.comment ? `; ${line.comment}` : "";
	const op = line.opc + (line.opr ? ` ${line.opr}` : "");
	let finalLine = `\t${op.padEnd(20, SPACE)} ${finalComment}`;
	if (line.label) finalLine = asMarkdown ? `**${line.label}**<br>${finalLine}` : `${line.label}:\n${finalLine}`;
	return finalLine;
}
function disasmWithAddr(line: DisassemblyLine, asMarkdown = false) {
	const SPACE = asMarkdown ? String.fromCharCode(160) : " ";
	const finalComment = line.comment ? `; ${line.comment}` : "";
	const op = line.opc + (line.opr ? ` ${line.opr}` : "");
	let finalLine = `${formatAddr(line.addr)}:  ${op.padEnd(20, SPACE)} ${finalComment}`;
	if (line.label) finalLine = asMarkdown ? `**${line.label}**<br>${finalLine}` : `${line.label}:\n${finalLine}`;
	return finalLine;
}
function disasmWithBytes(line: DisassemblyLine, asMarkdown = false) {
	const SPACE = asMarkdown ? String.fromCharCode(160) : " ";
	const finalComment = line.comment ? `; ${line.comment}` : "";
	const op = line.opc + (line.opr ? ` ${line.opr}` : "");
	let finalLine = `${formatAddr(line.addr)}:  ${line.bytes.padEnd(10, SPACE)} ${op.padEnd(20, SPACE)} ${finalComment}`;
	if (line.label) finalLine = asMarkdown ? `**${line.label}**<br>${finalLine}` : `${line.label}:\n${finalLine}`;
	return finalLine;
}

export const formatDisassemblyAsText = (
	lines: DisassemblyLine[],
	{ withOrg, withAddr, withBytes, asMarkdown }: FormatDisassemblyOptions = {
		withOrg: true,
		withAddr: false,
		withBytes: false,
		asMarkdown: false,
	},
) => {
	let mapper = withAddr ? (withBytes ? disasmWithBytes : disasmWithAddr) : disasmTextOnly;
	let output = lines.map((line) => mapper(line, asMarkdown)).join(asMarkdown ? "<br>" : "\n");
	return withOrg ? `\t.ORG $${toHex(lines[0]?.addr ?? 0, 4)}\n${output}` : output;
};

export async function generateLabels(
	fromAddress: number,
	_scope: string,
	toAddress: number,
	vm: { read: FunctionReadByte; getScope: FunctionGetScope },
	onProgress?: (percentage: number) => void,
) {
	let pc = fromAddress;
	const totalSize = toAddress - fromAddress;
	if (totalSize <= 0) return;

	let lastReportedProgress = -1;

	const symbolsToAdd: Omit<SymbolEntry, "id" | "disk" | "src">[] = [];

	while (pc < toAddress) {
		// Check for Custom Formatting (Data Directives)
		const currentProgress = Math.floor(((pc - fromAddress) / totalSize) * 100);
		if (currentProgress > lastReportedProgress) {
			onProgress?.(currentProgress);
			lastReportedProgress = currentProgress;
		}

		const format = getFormat(pc);
		if (format) {
			let len = format.length;
			if (format.type === "word") len *= 2;
			pc += len;
			continue;
		}

		const opcodeByte = vm.read(pc);
		const info = opcodeMap[opcodeByte];

		if (!info) {
			pc++;
			continue;
		}

		let target: number | null = null;
		let labelPrefix: "L" | "D" | null = null;

		// Determine target address and label type based on opcode and mode
		if (BRANCH_OPCODES.has(info.name)) {
			labelPrefix = "L";
			switch (info.mode) {
				case "REL": {
					const offset = vm.read(pc + 1);
					const signedOffset = offset < 0x80 ? offset : offset - 0x100;
					target = (pc + 2 + signedOffset) & 0xffff;
					break;
				}
				case "ABS":
				case "IND": // JMP ($1234) - label the pointer
				case "IAX": {
					// JMP ($1234,X) - label the pointer
					const lo = vm.read(pc + 1);
					const hi = vm.read(pc + 2);
					target = (hi << 8) | lo;
					break;
				}
			}
		} else {
			// Not a branch, so it could be a data reference
			labelPrefix = "D";
			switch (info.mode) {
				case "ABS":
				case "ABX":
				case "ABY": {
					const lo = vm.read(pc + 1);
					const hi = vm.read(pc + 2);
					target = (hi << 8) | lo;
					break;
				}
				case "ZP":
				case "ZPX":
				case "ZPY":
				case "IDX":
				case "IDY":
				case "ZPI": {
					target = vm.read(pc + 1);
					break;
				}
				default: {
					// Not a data reference mode we care about (e.g., IMM, ACC, IMP)
					target = null;
					labelPrefix = null;
					break;
				}
			}
		}

		// If we found a target that needs a label, add it
		if (target !== null) {
			const currentScope = vm.getScope(target);
			if (labelPrefix !== null && !getLabelForAddress(target, [currentScope])) {
				const label =
					labelPrefix === "L"
						? `L${toHex(target, 4)}`
						: `${labelPrefix}${toHex(target, target > 0xff ? 4 : 2)}`;
				symbolsToAdd.push({
					addr: target,
					label,
					ns: "user",
					scope: currentScope,
				});
			}
		}

		pc += info.bytes;
	}

	if (symbolsToAdd.length > 0) await addManySymbols(symbolsToAdd);

	onProgress?.(100);
}

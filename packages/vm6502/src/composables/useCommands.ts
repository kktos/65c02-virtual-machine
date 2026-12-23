import { computed, ref, watch } from "vue";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { ExpressionParser } from "@/lib/expressionParser/expressionParser";
import { findCommand } from "@/commands/machine-commands";
import { minimonitor, type MiniMonitorCommandRequest } from "@/lib/mini-monitor/mini-monitor";
import { useBreakpoints } from "./useBreakpoints";
import type {
	MultiLineRequest,
	CommandOutput,
	Command,
	ParamListItemIdentifier,
	ParamListItemRange,
	CommandContext,
	CommandResult,
	ErrorOutput,
} from "@/types/command";
import { useCmdConsole } from "./useCmdConsole";
import { parseParamList } from "@/lib/param-compiler.lib";
import type { OptionItemDef } from "@/types/options";
import { handleDoCommand, END_ROUTINE_MARKER } from "@/commands/do.cmd";
import type { QueueItem, Sink } from "@/types/queueitem";
import { handleIfCommand } from "@/commands/if.cmd";
import { handleWhileCommand } from "@/commands/while.cmd";
import { parseUserCommand, splitIntoCommands, splitTokensByPipe } from "@/lib/cli-commands.lib";
import { parseCommandParams } from "@/lib/cli-params.lib";

const HISTORY_MAX_SIZE = 50;
const LS_KEY_HISTORY = "vm6502-console-history";

type CommandRunResult = {
	success: CommandOutput[];
	error?: string;
	shouldClose: boolean;
};

const error = ref("");
const success = ref<CommandOutput[]>([]);
const last = ref<CommandOutput>();
const isLoading = ref(false);
const progress = ref(0);
const shouldClose = ref(false);
const multiLineSession = ref<MultiLineRequest | null>(null);
const isMultiLine = computed(() => multiLineSession.value !== null);
const multiLinePrompt = computed(() => multiLineSession.value?.prompt ?? "");
/**
 * Who ran a command: typed or clicked in the console, sent over MCP, a breakpoint's command, the machine init,
 * a file dropped on the app (an .asm listing)
 */
export type HistorySource = "user" | "mcp" | "bp" | "init" | "file";
/** `time` (ms since epoch) is missing on the entries saved before it was recorded */
export type HistoryEntry = { cmd: string; source: HistorySource; time?: number };

/** Reads the saved history. Entries saved as plain strings, before they had a source, were typed in the console. */
export function parseStoredHistory(json: string | null): HistoryEntry[] {
	let raw: unknown;
	try {
		raw = JSON.parse(json || "[]");
	} catch {
		return [];
	}
	if (!Array.isArray(raw)) return [];
	return raw.flatMap((e): HistoryEntry[] => {
		if (typeof e === "string") return [{ cmd: e, source: "user" }];
		if (e && typeof e === "object" && typeof e.cmd === "string") return [e as HistoryEntry];
		return [];
	});
}

const commandHistory = ref<HistoryEntry[]>(parseStoredHistory(localStorage.getItem(LS_KEY_HISTORY)));
const errorHistory = ref<string[]>([]);

const { addBreakpoint, removeBreakpoint } = useBreakpoints();

watch(commandHistory, (history) => localStorage.setItem(LS_KEY_HISTORY, JSON.stringify(history)), { deep: true });
watch(error, (err) => err && errorHistory.value.push(err));

export function isMultiLineRequest(r: unknown): r is MultiLineRequest {
	return typeof r === "object" && r !== null && "__isMultiLineRequest" in r;
}
export function isCommandOutput(r: unknown): r is CommandOutput {
	return typeof r === "object" && r !== null && "content" in r && "format" in r;
}
export function isMiniMonitorCommandRequest(r: unknown): r is MiniMonitorCommandRequest {
	return typeof r === "object" && r !== null && "type" in r;
}
export function isParamListItemIdentifier(r: unknown): r is ParamListItemIdentifier {
	return typeof r === "object" && r !== null && "text" in r && "value" in r;
}
export function isParamListItemRange(r: unknown): r is ParamListItemRange {
	return typeof r === "object" && r !== null && "start" in r && "end" in r;
}

export function defineCommand<O extends readonly OptionItemDef[]>(def: {
	description: string;
	group: string;
	paramDef?: string[];
	paramHelp?: string;
	options?: O;
	fn: (context: CommandContext<O>) => Promise<CommandResult> | CommandResult;
	closeOnSuccess?: boolean;
	staticParams?: {
		prepend?: (string | number)[];
		append?: (string | number)[];
	};
}): Command<O> {
	return {
		...def,
		params: def.paramDef,
		paramDef: def.paramDef ? parseParamList(def.paramDef) : undefined,
	} as Command<O>;
}

async function handleJsrOutput(output: any, vm: VirtualMachine, result: CommandRunResult) {
	// The registers can only be written paused (see updateRegister): a running machine is paused first, resumed after
	const wasRunning = vm.isRunningOrStarting;
	if (wasRunning) await vm.pauseAndWait();

	const registers = vm.getRegisters();
	const jsrAddress = output.address ?? registers.PC;
	const fakeReturnAddress = 0xfffe;
	const breakpointAddress = 0xffff;

	const sp = registers.SP;
	if (sp < 2) {
		result.error = "Stack overflow risk.  SP < 2.  Cannot execute JSR command.";
		if (wasRunning) vm.play();
		return;
	}

	vm.saveRegisters();
	// The routine's I flag holds (its CLI / SEI), as after the Monitor's G
	const lines = [`regs return`, `print "done"`];
	// Back to where it was: running on, or paused
	if (wasRunning) lines.push("run");
	// A hook left by a G whose routine never returned would keep its command: replaced
	const hook = { type: "pc", address: breakpointAddress } as const;
	removeBreakpoint(hook, vm);
	addBreakpoint({ ...hook, isTemporary: true, command: lines.join(";") }, vm);

	vm.updateRegister("SP", sp - 2);
	vm.writePhysical(0x0100 + sp, fakeReturnAddress >> 8);
	vm.writePhysical(0x0100 + sp - 1, fakeReturnAddress & 0xff);
	vm.updateRegister("PC", jsrAddress);
	vm.play();
}

/** A line that opens a nested block: its first word is one of the request's `nests` */
const opensNestedBlock = (request: Pick<MultiLineRequest, "nests">, line: string) =>
	!!request.nests?.includes(line.trim().split(/\s+/)[0]?.toUpperCase() ?? "");

async function processMultilineSession(input: string) {
	const result: CommandRunResult = { success: [], shouldClose: false };
	const session = multiLineSession.value!;

	const trimmedInput = input.trim().toUpperCase();
	const isTerminator = trimmedInput === session.terminator;
	const closesNested = isTerminator && (session.depth ?? 0) > 0;
	if (isTerminator && !closesNested) {
		multiLineSession.value = null;
		try {
			const res = await session.onComplete();
			if (typeof res === "string") result.success.push({ content: res, format: "text" });
			else result.error = res.error;
		} catch (e: any) {
			result.error = e.message || "Execution failed";
		}
	} else {
		// a nested block's own terminator, or its opener: the lines of the outer block
		if (closesNested) session.depth = (session.depth ?? 0) - 1;
		else if (opensNestedBlock(session, input)) session.depth = (session.depth ?? 0) + 1;
		session.lines?.push(input);
		const res = await session.onLine(input, session.lines ? session.lines.length - 1 : 0);
		if (res) {
			if (res.error) result.error = res.error;
			if (res.content) result.success.push({ content: res.content, format: "text" });
			if (res.prompt) session.prompt = res.prompt;
		}
	}
	return result;
}

const isCommentOrBlank = (source: string) => {
	const trimmed = source.trim();
	return trimmed === "" || trimmed.startsWith(";");
};

export async function executeSubQueue(
	subQueue: QueueItem[],
	cmdParser: ExpressionParser,
	isPiped: boolean,
	vm: VirtualMachine,
): Promise<CommandRunResult> {
	const result: CommandRunResult = { success: [], shouldClose: false };

	try {
		while (subQueue.length > 0) {
			const item = subQueue.shift()!;
			if (item.type === "marker") continue;
			// Routine lines come unfiltered (see expandRoutineLines): nothing to run on a comment or a blank line
			if (isCommentOrBlank(item.source)) continue;

			if (!item.tokens) {
				const parser = new ExpressionParser(item.source, vm);
				const tokens = parser.getTokens();

				const { first, chain } = splitTokensByPipe(tokens);
				item.tokens = first;
				item.chain = chain;
			}

			cmdParser.reset(item.tokens, item.source);
			if (cmdParser.matchIdentifier("IF")) {
				handleIfCommand(cmdParser, item, subQueue);
				continue;
			}
			if (cmdParser.matchIdentifier("WHILE")) {
				handleWhileCommand(cmdParser, item, subQueue);
				continue;
			}
			if (cmdParser.matchIdentifier("BREAK")) {
				const headerIdx = subQueue.findIndex((i: any) => i.isLoopHeader);
				if (headerIdx !== -1) subQueue.splice(0, headerIdx + 1);
				continue;
			}
			if (cmdParser.matchIdentifier("RETURN")) {
				// Evaluate return value if an expression is provided
				if (!cmdParser.eof()) {
					const res = cmdParser.parse();
					if (res.value !== undefined) {
						result.success.push({ content: String(res.value), format: "text" });
					}
				}

				// Find the end of the routine in the current queue
				const routineEndIdx = subQueue.findIndex((i) => i.type === "marker" && i.value === END_ROUTINE_MARKER);
				if (routineEndIdx !== -1) {
					// Discard all lines until the end of the routine
					subQueue.splice(0, routineEndIdx + 1);
				} else {
					// If no marker is found, we are likely in a piped/sub-queue execution; clear it to return
					subQueue.length = 0;
				}
				continue;
			}

			// Chain Logic
			const chain = [item.tokens];
			if (item.chain) chain.push(...item.chain);

			let pipeValue: any = item.injectedPipe ?? undefined;

			for (let i = 0; i < chain.length; i++) {
				cmdParser.reset(chain[i], item.source);

				const isLastInChain = i === chain.length - 1;
				const currentSink: Sink = (output: CommandOutput | MiniMonitorCommandRequest | ErrorOutput) => {
					if (isLastInChain) {
						if (isMiniMonitorCommandRequest(output)) {
							if (output.type === "JSR") return handleJsrOutput(output, vm, result);
						} else {
							if ("error" in output) {
								result.error = output.error;
							} else result.success.push(output);
						}
					} else {
						pipeValue = isCommandOutput(output) ? output.content : output;
					}
				};

				const { cmd, paramIndex: initialParamIndex, userParams, isValidCmd } = parseUserCommand(cmdParser);

				if (!isValidCmd) {
					const output = await minimonitor(item.source, vm);
					await currentSink(output);
					continue;
				}

				if (cmd === "DO") {
					try {
						await handleDoCommand(cmdParser, item, subQueue, isLastInChain, currentSink, pipeValue, vm);
					} catch (e) {
						currentSink({ error: (e as Error).message });
					}
					continue;
				}

				let paramIndex = initialParamIndex;
				// parseUserCommand found it
				const cmdSpec = findCommand(cmd)!;
				const {
					params: finalParams,
					opts: finalOpts,
					injectedConsumed,
				} = parseCommandParams(cmdParser, cmd, paramIndex, userParams, cmdSpec, pipeValue);

				const cmdResult = await cmdSpec.fn({
					vm,
					progress,
					params: finalParams,
					opts: finalOpts,
					isPiped: isPiped || (chain.length > 1 && !isLastInChain),
				});

				if (isMultiLineRequest(cmdResult)) {
					const request = cmdResult;
					if (pipeValue) {
						if (!injectedConsumed) {
							// console.log(typeof pipeValue, pipeValue);
							pipeValue.split("\n").forEach(async (line: string, index: number) => {
								const res = await request.onLine(line, index);
								if (typeof res === "object" && res.error) currentSink({ error: res.error });
							});
						}
						const res = await request.onComplete();
						if (typeof res === "string") currentSink({ content: res, format: "text" });
						else throw new Error(res.error);
						continue;
					}

					const isInsideRoutine = subQueue.some((i) => i.type === "marker");
					if (isInsideRoutine) {
						let foundTerminator = false;
						let lineIndex = 0;
						let depth = 0;
						while (subQueue.length > 0) {
							const nextItem = subQueue.shift();
							if (!nextItem || nextItem.type !== "line") continue;

							if (nextItem.source.trim().toUpperCase() === request.terminator) {
								if (depth === 0) {
									foundTerminator = true;
									break;
								}
								depth--;
							} else if (opensNestedBlock(request, nextItem.source)) depth++;
							const res = await request.onLine(nextItem.source, lineIndex);
							if (res) {
								if (res.error) throw new Error(res.error);
								if (res.content) result.success.push({ content: res.content, format: "text" });
								if (res.prompt && multiLineSession.value) multiLineSession.value.prompt = res.prompt;
							}
							lineIndex++;
						}
						if (!foundTerminator)
							throw new Error(
								`Multi-line command started in routine but terminator '${request.terminator}' was not found.`,
							);
						const res = await request.onComplete();
						if (typeof res === "string") currentSink({ content: res, format: "text" });
						else throw new Error(res.error);
						continue;
					}

					if (!isLastInChain) throw new Error("Cannot pipe from a multi-line command request.");

					if (subQueue.length > 0)
						throw new Error(
							"Commands that start multi-line mode cannot be combined with other commands using ';'.",
						);
					multiLineSession.value = {
						__isMultiLineRequest: true,
						prompt: request.prompt,
						terminator: request.terminator,
						nests: request.nests,
						depth: 0,
						onComplete: request.onComplete,
						onLine: request.onLine,
						lines: [],
					};
					return result;
				}

				if (cmdResult) {
					if (typeof cmdResult === "string") currentSink({ content: cmdResult, format: "text" });
					else currentSink(cmdResult);
				}

				if (cmdSpec.closeOnSuccess) result.shouldClose = true;

				item.injectedPipe = undefined;
			}
		}
	} catch (e) {
		result.error = (e as Error).message || "Execution failed";
	}
	return result;
}

async function processLine(cmdInput: string, vm: VirtualMachine): Promise<CommandRunResult> {
	let result: CommandRunResult = { success: [], shouldClose: false };

	if (multiLineSession.value) return processMultilineSession(cmdInput);

	const input = cmdInput.trim();
	if (!input) return result;

	const cmdParser = new ExpressionParser(input, vm);
	const commandQueue = splitIntoCommands(input, vm);
	return executeSubQueue(commandQueue, cmdParser, false, vm);
}

// Errors are printed here, once, whoever the caller is (console, breakpoint command, init, MCP).
function reportError(message: string) {
	useCmdConsole().print("error", message);
	error.value = message;
}

export type CommandReport = { ok: boolean; output: CommandOutput[]; error?: string };
export type RunCommandOptions = {
	/**
	 * The caller is not the console (MCP…): refuse to run while the console is in multi-line mode
	 * (the lines would go into the user's session), and don't leave a multi-line session open.
	 */
	standalone?: boolean;
	/** Who runs the command, recorded in the history (default: "user") */
	source?: HistorySource;
};

/** The same command again from the same caller only refreshes the time of the last entry */
function addToHistory(cmd: string, source: HistorySource, time: number) {
	const history = commandHistory.value;
	const lastEntry = history.at(-1);
	if (lastEntry?.cmd === cmd && lastEntry.source === source) {
		lastEntry.time = time;
		return;
	}
	history.push({ cmd, source, time });
	if (history.length > HISTORY_MAX_SIZE) history.splice(0, history.length - HISTORY_MAX_SIZE);
}

// Commands run one at a time, in call order, whoever the caller is (console, breakpoint command,
// init, MCP): a call made while another one runs waits for its turn instead of being dropped.
let queueTail: Promise<unknown> = Promise.resolve();

function runCommand(cmdInput: string, vm: VirtualMachine | null, opts: RunCommandOptions = {}): Promise<CommandReport> {
	const run = queueTail.then(() => runNow(cmdInput, vm, opts));
	queueTail = run.catch(() => undefined);
	return run;
}

async function executeCommand(cmdInput: string, vm: VirtualMachine | null, opts: RunCommandOptions = {}) {
	return (await runCommand(cmdInput, vm, opts)).ok;
}

async function runNow(cmdInput: string, vm: VirtualMachine | null, opts: RunCommandOptions): Promise<CommandReport> {
	if (!vm) {
		reportError("Virtual Machine not initialized.");
		return { ok: false, output: [], error: error.value };
	}
	const userSession = multiLineSession.value;
	if (opts.standalone && userSession)
		return {
			ok: false,
			output: [],
			error: `The console is in multi-line mode (finish it with '${userSession.terminator}' first)`,
		};

	isLoading.value = true;
	progress.value = 0;
	error.value = "";
	last.value = success.value.at(-1);
	success.value = [];
	shouldClose.value = false;

	const startedAt = Date.now();
	let input = cmdInput;
	const lines = input.split(/\r?\n/);

	try {
		for (const line of lines) {
			const result = await processLine(line, vm);
			if (result.error) {
				reportError(result.error);
				break;
			}
			if (result.success.length > 0) success.value.push(...result.success);
			if (result.shouldClose) shouldClose.value = true;
		}

		const cleanInput = cmdInput.trim();
		if (cleanInput) addToHistory(cleanInput, opts.source ?? "user", startedAt);

		const openSession = multiLineSession.value;
		// The hint once, for a session this input opened and left open: not when the input ended it itself (a pasted
		// or dropped listing), nor for a standalone caller, whose session is closed below
		if (openSession && openSession !== userSession && !opts.standalone && !error.value)
			success.value.push({
				content: `Type '${openSession.terminator}' on a new line to finish.`,
				format: "text",
			});
		if (opts.standalone && openSession) {
			multiLineSession.value = null;
			return {
				ok: false,
				output: [...success.value],
				error: `Multi-line command not terminated: send its lines and '${openSession.terminator}' in the same call`,
			};
		}
		return { ok: !error.value, output: [...success.value], error: error.value || undefined };
	} catch (e: any) {
		reportError(e.message || "Execution failed");
		return { ok: false, output: [...success.value], error: error.value };
	} finally {
		isLoading.value = false;
	}
}

export function useCommands() {
	return {
		error,
		errorHistory,
		success,
		last,
		isLoading,
		progress,
		executeCommand,
		runCommand,
		commandHistory,
		shouldClose,
		isMultiLine,
		multiLinePrompt,
	};
}

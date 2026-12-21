<template>
	<div
		ref="disasmTable"
		class="overflow-hidden font-mono text-[0.78rem] text-gray-400 relative"
		@keydown.escape="clearSelection"
		@contextmenu="handleContextMenu"
		tabindex="0"
	>
		<!-- ── Procedure Context Badge ────────────────────────────────── -->
		<ProcContextFloatPanel v-if="lines.length > 0" :addr="lines[0].addr" :pos="{ right: '1rem', top: '2.1rem' }" />

		<!-- ── X-Ref Panel ────────────────────────────────────────────── -->
		<XRefFloatPanel
			v-if="xrefState.show"
			v-model:show="xrefState.show"
			:addr="xrefState.addr"
			:label="xrefState.label"
			:pos="{ right: '1.5rem', top: '4.5rem' }"
		/>

		<div class="overflow-auto">
			<div :style="{ display: 'grid', gridTemplateColumns }">
				<!-- ── Header ───────────────────────────────────────────────── -->
				<div
					class="col-span-full grid sticky top-0 z-[5] border-b border-gray-700"
					:style="{ gridTemplateColumns }"
				>
					<div />
					<!--
						COMMENT shrinks to fit (minmax(0, 1fr)): its label is right-aligned with flex so that,
						when the column is narrower than the label, it overflows leftwards (not scrollable)
						instead of rightwards, which would add a horizontal scrollbar.
					-->
					<div
						v-for="col in columns"
						:key="col.key"
						class="px-1.5 py-0.5 tracking-widest uppercase opacity-80 select-none"
						:class="{ 'flex justify-end': col.key === 'comment' }"
					>
						{{ col.label }}
					</div>
				</div>

				<!-- ── Rows ─────────────────────────────────────────────────── -->
				<template v-for="(row, idx) in rows" :key="idx">
					<BlockCommentViewer
						v-if="row.line.blockComment"
						class="col-span-full"
						:text="row.line.blockComment"
						:addr="row.line.addr"
					/>

					<DisasmLabel
						v-if="row.line.label"
						:line="row.line"
						@show-x-ref="onShowXRef"
						class="col-span-full flex items-center h-5 px-2 even:bg-white/[0.06]"
					/>

					<div
						class="col-span-full grid items-top cursor-pointer transition-colors duration-75 select-none even:bg-white/[0.06] hover:bg-[#3194f969]"
						:class="rowBorderClass(row)"
						:style="{
							gridTemplateColumns,
							backgroundColor: rowBackgroundColor(row),
						}"
						@mousedown="handleRowMouseDown(row, $event)"
						@click="handleRowClick(row, $event)"
					>
						<!-- Gutter indicator -->
						<div class="flex items-center justify-center">
							<div
								:class="{ 'border-yellow-500': row.highlight === 'pc' }"
								class="border-l-4 border-transparent min-h-5"
							></div>
							<button
								@click.stop="onToggleBreakpoint(row.line.addr)"
								class="w-full h-full flex items-center justify-center cursor-pointer group"
							>
								<span
									class="w-2 h-2 rounded-full transition-colors"
									:class="getBreakpointClass(row.line.addr)"
								></span>
							</button>
						</div>

						<!-- Data cells -->
						<div
							v-for="col in columns"
							:key="col.key"
							class="px-1.5 leading-5"
							:style="{ color: columnColors[col.key] }"
							:class="[cellTextClass(row)]"
						>
							<CellValue :col="col.key" :line="row.line" :data-id="col.key" />
							<span
								v-if="col.key === 'opc' && row.highlight === 'pc' && branchTaken !== null"
								class="ml-2"
								:class="branchTaken ? 'text-green-400' : 'text-red-400'"
								:title="branchTaken ? 'Branch taken' : 'Branch not taken'"
								:aria-label="branchTaken ? 'Branch taken' : 'Branch not taken'"
								role="img"
							>
								{{ branchTaken ? "→" : "↓" }}
							</span>
						</div>
					</div>
				</template>
			</div>
		</div>
	</div>
</template>

<script setup lang="ts">
import { computed, defineComponent, h, inject, reactive, type Ref } from "vue";
import { useKeyModifier } from "@vueuse/core";
import { BRANCH_OPCODES, type AddressingMode } from "@/lib/opcodes";
import DisasmLabel from "./DisasmLabel.vue";
import ProcContextFloatPanel from "./ProcContextFloatPanel.vue";
import XRefFloatPanel from "./XRefFloatPanel.vue";
import type { DisassemblyLine, DisassemblyLineKeys } from "@/types/disassemblyline.interface";
import { useSettings } from "@/composables/useSettings";
import { useBreakpoints } from "@/composables/useBreakpoints";
import { useDisasmSelection } from "@/composables/useDisasmSelection";
import { useMachine } from "@/composables/useMachine";
import type { EmulatorRegisters } from "@/types/emulatorstate.interface";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import BlockCommentViewer from "./BlockCommentViewer.vue";

// ── Injections / composables ───────────────────────────────────────────────

const vm = inject<Ref<VirtualMachine>>("vm");
const { settings } = useSettings();
const { isRunning } = useMachine();

// ── XRef State ─────────────────────────────────────────────────────────────

const xrefState = reactive({
	show: false,
	addr: 0,
	label: "",
});

const onShowXRef = (addr: number, label: string) => {
	Object.assign(xrefState, { show: true, addr, label });
};

// ── Types ──────────────────────────────────────────────────────────────────

type HighlightReason = "pc" | "breakpoint" | "selected" | "watch" | null;

interface DisassemblyRow {
	line: DisassemblyLine;
	highlight: HighlightReason;
}

interface ColumnDef {
	key: DisassemblyLineKeys;
	label: string;
	visible: boolean;
	canGrow: boolean;
}

// ── Props / emits ──────────────────────────────────────────────────────────

const props = defineProps<{
	address: number;
	lines: DisassemblyLine[];
	registers: EmulatorRegisters;
	onRowClick?: (row: DisassemblyRow) => void;
}>();

const emit = defineEmits<{
	(e: "cellClick", cellId: string, line: DisassemblyLine): void;
}>();
// ── Column config ──────────────────────────────────────────────────────────

const COLUMN_WIDTHS: Partial<Record<ColumnDef["key"], string>> = {
	faddr: "10ch",
	bytes: "10ch",
	opc: "30ch",
	info: "14ch",
	comment: "1fr",
	cycles: "2ch",
};
// not used for now
// const COLUMN_CLASSES: Partial<Record<ColumnDef["key"], string>> = {
// 	faddr: "text-emerald-300 font-semibold",
// 	bytes: "text-emerald-700 text-[0.72rem]",
// 	opc: "text-yellow-300 font-bold tracking-wide",
// 	opr: "text-orange-300",
// 	info: "text-sky-300 text-[0.72rem]",
// 	comment: "text-emerald-800 italic",
// };

// ── Selection ──────────────────────────────────────────────────────────────

const orderedAddrs = computed(() => props.lines.map((l) => l.addr));

const { isSelected, handleClick: selectionClick, clearSelection } = useDisasmSelection(() => orderedAddrs.value);

// ── Row building ───────────────────────────────────────────────────────────

const rows = computed(() =>
	props.lines.map((line) => ({
		line,
		highlight: (props.address === line.addr ? "pc" : null) as HighlightReason,
	})),
);

const branchTaken = computed(() => {
	if (isRunning.value) return null;

	const line = props.lines.find((line) => line.addr === props.address);
	if (line?.mode !== "REL") return null;

	const { C, Z, N, V } = props.registers;
	switch (line.opc.toUpperCase()) {
		case "BCC":
			return !C;
		case "BCS":
			return C;
		case "BEQ":
			return Z;
		case "BNE":
			return !Z;
		case "BMI":
			return N;
		case "BPL":
			return !N;
		case "BVC":
			return !V;
		case "BVS":
			return V;
		case "BRA":
			return true;
		default:
			return null;
	}
});

const columns = computed(() => {
	const DEFAULT_COLUMNS: ColumnDef[] = [
		{ key: "faddr", label: "ADDR", visible: true, canGrow: true },
		{ key: "bytes", label: "BYTES", visible: settings.disassembly.showBytes, canGrow: true },
		{ key: "opc", label: "OPCODE", visible: true, canGrow: true },
		{ key: "info", label: "INFO", visible: settings.disassembly.showInfo, canGrow: true },
		{ key: "comment", label: "COMMENT", visible: settings.disassembly.showComments, canGrow: true },
		{ key: "cycles", label: "#", visible: settings.disassembly.showCycles, canGrow: false },
	];
	return DEFAULT_COLUMNS.filter((c) => c.visible);
});

const columnWidths = computed(() => {
	const widths = { ...COLUMN_WIDTHS };
	for (let idx = columns.value.length - 1; idx >= 0; idx--) {
		const col = columns.value[idx];
		if (col.canGrow) {
			widths[col.key] = "minmax(0, 1fr)";
			break;
		}
	}
	return widths;
});

const columnColors = computed<Partial<Record<ColumnDef["key"], string>>>(() => ({
	faddr: settings.disassembly.syntax.addr,
	bytes: settings.disassembly.syntax.bytes,
	opc: settings.disassembly.syntax.opcode,
	info: settings.disassembly.syntax.info,
	comment: settings.disassembly.syntax.comment,
}));

const highlightColors = computed(() => ({
	pc: settings.disassembly.syntax.pcLine,
	breakpoint: "",
	selected: "",
	watch: "",
}));

const gridTemplateColumns = computed(() => {
	const tracks = columns.value.map((c) => columnWidths.value[c.key] ?? "auto");
	return `1.4rem ${tracks.join(" ")}`;
});

// ── Row styling helpers ────────────────────────────────────────────────────

function rowBackgroundColor(row: DisassemblyRow): string {
	if (isSelected(row.line.addr)) return "rgba(49, 148, 249, 0.25)";
	if (row.highlight) return highlightColors.value[row.highlight];
	return "";
}

function rowBorderClass(row: DisassemblyRow): string {
	if (isSelected(row.line.addr)) return "border-b-blue-500/50";
	if (row.highlight === "pc") return "border-b-yellow-500/60";
	if (row.highlight === "breakpoint") return "border-b-red-500/50";
	return "border-b-transparent";
}

function cellTextClass(row: DisassemblyRow): string {
	if (isSelected(row.line.addr)) return "!text-blue-100";
	if (row.highlight === "pc") return "font-bold";
	if (row.highlight === "breakpoint") return "!text-red-300";
	if (row.highlight === "selected") return "!text-indigo-200";
	if (row.highlight === "watch") return "!text-yellow-200";
	return "";
}

// ── Event handlers ─────────────────────────────────────────────────────────

// Ctrl+hover underlines the address / operand that Ctrl+click follows
const isCtrlPressed = useKeyModifier("Control", { initial: false });

const MEMORY_OPERAND_MODES = new Set<AddressingMode>(["ZP", "ZPX", "ZPY", "ABS", "ABX", "ABY", "IDX", "IDY", "ZPI"]);

/** true when the operand is an address that can be followed (branch target or memory location) */
function isOperandFollowable(line: DisassemblyLine): boolean {
	if (line.opc.startsWith(".")) return false;
	return BRANCH_OPCODES.has(line.opc.toUpperCase()) || MEMORY_OPERAND_MODES.has(line.mode);
}

/** the Ctrl+click target under the pointer: the address cell or a followable operand */
function followTargetOf(event: MouseEvent): "addr" | "opc" | null {
	let target = event.target as HTMLElement | null;
	while (target && !target.dataset?.id) target = target.parentElement;
	switch (target?.dataset?.id) {
		case "faddr":
			return "addr";
		case "operand":
			return "opc";
		default:
			return null;
	}
}

/*
	Follow on mousedown, not click: on macOS Ctrl+click is a right-click and never fires "click".
	Following re-renders the rows before the "contextmenu" (macOS) / "click" event that ends the gesture
	arrives, so that event no longer targets the operand: remember the follow to swallow it.
*/
let followedOnMouseDown = false;

function handleRowMouseDown(row: DisassemblyRow, event: MouseEvent) {
	followedOnMouseDown = false;
	if (event.button !== 0 || !event.ctrlKey) return;
	const cellId = followTargetOf(event);
	if (!cellId) return;
	event.preventDefault();
	followedOnMouseDown = true;
	emit("cellClick", cellId, row.line);
}

function handleContextMenu(event: MouseEvent) {
	if (!followedOnMouseDown) return;
	followedOnMouseDown = false;
	event.preventDefault();
}

function handleRowClick(row: DisassemblyRow, event: MouseEvent) {
	if (followedOnMouseDown) {
		followedOnMouseDown = false;
		return;
	}

	selectionClick(row.line.addr, event);
	// props.onRowClick?.(row);
}

// ── Breakpoints ────────────────────────────────────────────────────────────

const { pcBreakpoints, toggleBreakpoint } = useBreakpoints();

const onToggleBreakpoint = (address: number) => toggleBreakpoint({ type: "pc", address }, vm?.value);

const getBreakpointClass = (address: number) => {
	if (!pcBreakpoints.value.has(address)) return "bg-gray-700 group-hover:bg-red-500/50";
	return pcBreakpoints.value.get(address)
		? "bg-red-500 shadow-[0_0_6px_rgba(239,68,68,0.6)]"
		: "bg-transparent border-2 border-red-500/40";
};

// ── Operand syntax highlighting ────────────────────────────────────────────

const parseOperand = (opr: string) => {
	if (!opr) return [];
	const tokens: { text: string; color: string }[] = [];
	const regex = /(\$[0-9A-Fa-f]+)|(\d+)|([a-zA-Z_][a-zA-Z0-9_.]*)|([(),#])/g;
	let match: RegExpExecArray | null;
	let lastIndex = 0;

	while ((match = regex.exec(opr)) !== null) {
		if (match.index > lastIndex) tokens.push({ text: opr.substring(lastIndex, match.index), color: "" });

		const text = match[0];
		let color = "";
		if (match[1] || match[2]) color = settings.disassembly.syntax.number;
		else if (match[3])
			color = ["A", "X", "Y"].includes(text.toUpperCase())
				? settings.disassembly.syntax.register
				: settings.disassembly.syntax.label;
		else if (match[4]) color = settings.disassembly.syntax.punctuation;

		tokens.push({ text, color });
		lastIndex = regex.lastIndex;
	}
	if (lastIndex < opr.length) tokens.push({ text: opr.substring(lastIndex), color: "" });
	return tokens;
};

const CellValue = defineComponent(
	(props: { col: DisassemblyLineKeys; line: DisassemblyLine }) => {
		return () => {
			if (props.col === "opc") {
				const tokens = parseOperand(props.line["opr"]);
				const operand = tokens.map((t) => h("span", { style: { color: t.color } }, t.text));
				const children = isOperandFollowable(props.line)
					? [
							h(
								"span",
								{
									"data-id": "operand",
									class: isCtrlPressed.value ? "cursor-pointer hover:underline" : "",
									title: "Ctrl+Click to follow",
								},
								operand,
							),
						]
					: operand;
				const isPseudo = props.line["opc"].startsWith(".");
				children.unshift(
					h(
						"span",
						{
							style: {
								"margin-right": ".5rem",
								color: settings.disassembly.syntax[isPseudo ? "pseudo" : "opcode"],
							},
						},
						props.line["opc"],
					),
				);
				return h("span", children);
			}
			if (props.col === "faddr")
				return h(
					"div",
					{ class: isCtrlPressed.value ? "cursor-pointer hover:underline" : "" },
					String(props.line[props.col]),
				);
			return h("div", String(props.line[props.col]));
		};
	},
	{ props: ["col", "line"] },
);
</script>

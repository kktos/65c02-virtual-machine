<template>
	<div
		:id="id"
		:class="[
			'relative h-full flex flex-col bg-black transition-all duration-200',
			isActive ? 'ring-1 ring-inset ring-cyan-500' : '',
		]"
	>
		<!-- Toolbar flush against the panel frame -->
		<div class="flex flex-wrap items-center gap-1 shrink-0 bg-gray-800 border-b border-gray-700">
			<div class="flex flex-1 items-center gap-1">
				<AddressNavigator
					:name="historyName"
					@goto="handleGoto"
					:parse="parseTarget"
					:extra-providers="[memorySearchProvider]"
					:placeholder="placeholder"
					title='Enter address ($D000, 1:D000, or with views: 2:bank2:D500, aux:rom:E000), symbol, start with " for text search (e.g. "HELLO), or hex bytes (e.g. A9 00)'
				/>
				<div class="flex items-center pl-1 border-l border-gray-700">
					<Button
						variant="ghost"
						size="icon"
						class="h-6 w-6 text-gray-400 hover:text-cyan-300"
						:class="{ 'text-cyan-300': isLive }"
						@click="isLive = !isLive"
						:title="isLive ? 'Disable Live Update' : 'Enable Live Update'"
					>
						<Eye v-if="isLive" class="h-4 w-4" />
						<EyeOff v-else class="h-4 w-4" />
					</Button>
				</div>
			</div>

			<MemoryScopeChip
				:address="startAddress"
				:debug-options="debugOptions"
				:defaults="debugDefaults"
				:tick="memoryTick"
				v-model:overrides="debugOverrides"
				@pick-bank="pickBank"
			/>

			<BinaryLoader :address="startAddress" :debug-overrides="debugOverrides" />

			<!-- Active Debug Badges -->
			<div v-if="activeDebugBadges.length > 0" class="flex items-center gap-1 ml-auto">
				<div
					v-for="badge in activeDebugBadges"
					:key="badge.id"
					class="flex items-center px-2 py-0.5 rounded bg-cyan-900/40 border border-cyan-700/50 text-[10px] text-cyan-200 font-medium shadow-sm"
				>
					<span v-if="badge.value" class="text-cyan-100 font-bold">{{ badge.value }}</span>
				</div>
			</div>

			<!-- Settings -->
			<Button
				ref="settingsBtn"
				variant="ghost"
				size="icon"
				class="h-6 w-6 text-gray-400 hover:text-cyan-300"
				:class="[
					activeDebugBadges.length > 0 ? '' : 'ml-auto',
					{ 'text-cyan-300 bg-gray-700': isSettingsOpen },
				]"
				@click="isSettingsOpen = !isSettingsOpen"
				title="Memory View Options"
			>
				<Settings2 class="h-4 w-4" />
			</Button>

			<div class="flex items-center border-l border-gray-700 pl-1">
				<Button
					variant="ghost"
					size="icon"
					class="h-6 w-6 text-gray-400 hover:text-cyan-300"
					@click="$emit('split', startAddress)"
					title="Split View"
				>
					<Split class="h-4 w-4" />
				</Button>
				<Button
					v-if="canClose"
					variant="ghost"
					size="icon"
					class="h-6 w-6 text-gray-400 hover:text-red-400"
					@click="$emit('close')"
					title="Close View"
				>
					<X class="h-4 w-4" />
				</Button>
			</div>
		</div>

		<!-- Table viewport: its size drives the visible rows and bytes per line -->
		<div
			ref="scrollContainer"
			class="font-mono text-xs overflow-y-hidden flex-grow min-h-0 bg-black px-1"
			@wheel="throttledWheelHandler"
			@mouseup="endSelection"
			@mouseleave="endSelection"
		>
			<table class="w-full table-fixed">
				<thead>
					<tr class="text-gray-400 sticky top-0 bg-black border-b border-gray-700 shadow-md">
						<th class="py-1 text-left w-16">Addr</th>
						<th v-for="i in bytesPerLine" :key="i" class="text-center w-[1.5rem]">
							{{ "+" + (i - 1).toString(16).toUpperCase() }}
						</th>
						<th class="py-1 text-left w-auto pl-4">ASCII</th>
					</tr>
				</thead>
				<tbody v-if="visibleRowCount > 0">
					<tr
						v-for="lineIndex in visibleRowCount"
						:key="lineIndex"
						class="h-[18px] leading-[18px] hover:bg-gray-700/50 transition duration-100 text-gray-300"
					>
						<td class="p-0 text-left text-indigo-300 font-bold font-mono">
							{{ formatAddress(startAddress + (lineIndex - 1) * bytesPerLine) }}
						</td>

						<td v-for="byteIndex in bytesPerLine" :key="byteIndex" class="p-0">
							<MemoryHexLine
								:line-index="lineIndex"
								:line-data="
									currentMemorySlice.subarray(
										(lineIndex - 1) * bytesPerLine,
										lineIndex * bytesPerLine,
									)
								"
								:line-start-address="startAddress + (lineIndex - 1) * bytesPerLine"
								:bytes-per-line="bytesPerLine"
								:byte-offset-in-line="byteIndex - 1"
								:editing-index="editingIndex"
								:editing-mode="editingMode"
								:editing-value="editingValue"
								:selection-anchor="selectionAnchor"
								:selection-head="selectionHead"
								:highlighted-range="highlightedRange"
								:context-menu="contextMenu"
								:debug-overrides="debugOverrides"
								@start-editing="startEditing"
								@start-selection="startSelection"
								@update-selection="updateSelection"
								@contextmenu="handleContextMenu"
								@blur="handleBlur"
								@keydown="handleKeyDown"
								@set-ref="setInputRef"
								@change="(idx, target) => handleHexChange(idx, { target } as any)"
							/>
						</td>

						<td class="p-0 pl-4 whitespace-nowrap flex">
							<template v-for="byteIndex in bytesPerLine" :key="byteIndex">
								<MemoryAsciiLine
									:line-index="lineIndex"
									:line-data="
										currentMemorySlice.subarray(
											(lineIndex - 1) * bytesPerLine,
											lineIndex * bytesPerLine,
										)
									"
									:line-start-address="startAddress + (lineIndex - 1) * bytesPerLine"
									:bytes-per-line="bytesPerLine"
									:byte-offset-in-line="byteIndex - 1"
									:editing-index="editingIndex"
									:editing-mode="editingMode"
									:editing-value="editingValue"
									:selection-anchor="selectionAnchor"
									:selection-head="selectionHead"
									:highlighted-range="highlightedRange"
									:high-bit-enabled="highBitEnabled"
									:debug-overrides="debugOverrides"
									@start-editing="startEditing"
									@start-selection="startSelection"
									@update-selection="updateSelection"
									@blur="handleBlur"
									@keydown="handleKeyDown"
									@set-ref="setInputRef"
									@change="(idx, target) => handleAsciiChange(idx, { target } as any)"
								/>
							</template>
						</td>
					</tr>
				</tbody>
			</table>
		</div>

		<!-- Selection Status Bar -->
		<MemorySelectionStatus
			:selected-range="selectedRange"
			:format-type="selectedFormatType"
			@format="formatAs"
			@cancel-selection="cancelSelection"
			class="shrink-0"
		/>

		<Popover
			:open="contextMenu.isOpen"
			@update:open="(val) => (contextMenu.isOpen = val)"
			:key="`${contextMenu.x}-${contextMenu.y}`"
		>
			<PopoverTrigger as-child>
				<div
					class="fixed w-0 h-0 invisible"
					:style="{ top: contextMenu.y + 'px', left: contextMenu.x + 'px' }"
				></div>
			</PopoverTrigger>
			<PopoverContent
				class="w-48 p-1 bg-gray-800 border-gray-700 text-gray-200 text-xs"
				align="start"
				side="bottom"
				:side-offset="10"
			>
				<div class="px-2 py-1.5 text-xs font-semibold text-gray-400 border-b border-gray-700 mb-1">
					Address: {{ formatAddress(contextMenu.address) }}
				</div>
				<button
					@click="disassembleHere"
					class="w-full text-left px-2 py-1.5 hover:bg-gray-700 rounded flex items-center"
				>
					Disassemble Here
				</button>
				<button
					@click="openAddSymbol"
					class="w-full text-left px-2 py-1.5 hover:bg-gray-700 rounded flex items-center"
				>
					Add/Edit Label
				</button>
				<button
					@click="addBp('read')"
					class="w-full text-left px-2 py-1.5 hover:bg-gray-700 rounded flex items-center"
				>
					Break on Read
				</button>
				<button
					@click="addBp('write')"
					class="w-full text-left px-2 py-1.5 hover:bg-gray-700 rounded flex items-center"
				>
					Break on Write
				</button>
				<button
					@click="addBp('access')"
					class="w-full text-left px-2 py-1.5 hover:bg-gray-700 rounded flex items-center"
				>
					Break on Access
				</button>
			</PopoverContent>
		</Popover>

		<MemorySettingsPanel
			:is-open="isSettingsOpen"
			:debug-options="settingsOptions"
			v-model:overrides="debugOverrides"
			v-model:high-bit="highBitEnabled"
			:ignore-ref="settingsBtnEl"
			@close="isSettingsOpen = false"
			@reset="resetSettings"
		/>

		<AddSymbolPopover
			:is-open="symbolPopover.isOpen"
			@update:is-open="(val) => (symbolPopover.isOpen = val)"
			:x="symbolPopover.x"
			:y="symbolPopover.y"
			:address="symbolPopover.address"
			:initial-length="symbolPopover.initialLength"
		/>
	</div>
</template>

<script lang="ts" setup>
import { Split, X, Eye, EyeOff, Settings2 } from "lucide-vue-next";
import { computed, inject, nextTick, onMounted, onUnmounted, type Ref, ref, watch } from "vue";
import MemoryAsciiLine from "./MemoryAsciiLine.vue";
import MemoryHexLine from "./MemoryHexLine.vue";
import AddressNavigator from "@/app/debugger/AddressNavigator.vue";
import AddSymbolPopover from "@/components/AddSymbolPopover.vue";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import type { SearchProvider, SearchSuggestion } from "@/composables/useSymbols";
import { useBreakpoints } from "@/composables/useBreakpoints";
import { useAddressHistory } from "@/composables/useAddressHistory";
import { useDebuggerNav } from "@/composables/useDebuggerNav";
import { useDisassembly } from "@/composables/useDisassembly";
import { useFormatting } from "@/composables/useDataFormattings";
import { onKeyStroke, useThrottleFn } from "@vueuse/core";
import { formatAddress } from "@/lib/hex.utils";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import BinaryLoader from "./BinaryLoader.vue";
import { useMachine } from "@/composables/useMachine";
import MemorySelectionStatus from "./MemorySelectionStatus.vue";
import MemorySettingsPanel from "./MemorySettingsPanel.vue";
import MemoryScopeChip from "./MemoryScopeChip.vue";
import { isScopeOption, parseMemoryTarget, withoutScopeOptions } from "@/lib/memory-scope.lib";
import { useDebugOptions } from "@/composables/useDebugOptions";
import type { MemRange } from "@/composables/useMemView";

const vm = inject<Ref<VirtualMachine>>("vm");
const { addFormatting, updateFormatting, removeManyFormattings, getFormatCovering } = useFormatting();
const { isRunning } = useMachine();

const props = withDefaults(
	defineProps<{
		id?: string;
		/** The jump history (Back / Forward) of this pane */
		historyName?: string;
		canClose?: boolean;
		initialAddress?: number;
		/** The bytes to mark (picked on the screen) */
		highlight?: MemRange;
		listenToNav?: boolean;
		isActive?: boolean;
	}>(),
	{ historyName: "memory", listenToNav: true },
);

const emit = defineEmits<{
	(e: "split", address: number): void;
	(e: "close"): void;
	(e: "update:address", address: number): void;
}>();

const placeholder = ref(`addr, symbol, "|'text, bytes`);
const banks = vm?.value.machineConfig.memory.banks || 1;
const totalMemory = banks * 0x10000;
const bytesPerLine = ref(16);
const startAddress = ref<number>(props.initialAddress ?? 0x0000);

const { recordJump, trackLocation, historyNavigationEvent } = useAddressHistory(props.historyName);
trackLocation(() => startAddress.value);
// Back / Forward / the history list. Not immediate: a pane remounts (a split) with its history and its address
watch(historyNavigationEvent, (event) => {
	if (event && event.address < totalMemory) startAddress.value = event.address;
});
/** a jump from outside the navigator (disassembly, memory map, set memview, screen picker): in the history too */
/** The chip's Main / Aux over an address carrying its bank: the same address, without it, the view picking the bank */
const pickBank = (view: string) => {
	debugOverrides.value = { ...debugOverrides.value, bank: view };
	jumpTo(startAddress.value & 0xffff);
};

const jumpTo = (address: number) => {
	if (address === startAddress.value) return;
	recordJump(address);
	startAddress.value = address;
};

const scrollContainer = ref<HTMLElement | null>(null);
const containerHeight = ref(0);
const ROW_HEIGHT_ESTIMATE = 18; // Height of a row in pixels (the tbody rows: h-[18px])
const HEADER_HEIGHT_ESTIMATE = 24.5; // Height of the sticky column header row
let resizeObserver: ResizeObserver | null = null;

const { memoryViewAddress, setActiveTab } = useDebuggerNav();
const { requestJump } = useDisassembly();

const visibleRowCount = computed(() => {
	if (containerHeight.value === 0) return 10; // Default before mounted
	return Math.max(1, Math.floor((containerHeight.value - HEADER_HEIGHT_ESTIMATE) / ROW_HEIGHT_ESTIMATE));
});
const { debugOptions, debugOverrides, defaults: debugDefaults, resetOptions } = useDebugOptions("memory");
/** The scope options are the toolbar chip's, not the settings' */
const settingsOptions = computed(() => withoutScopeOptions(debugOptions.value));
const scopeOptions = computed(() => debugOptions.value.flatMap((group) => group.rows.flat()).filter(isScopeOption));
const isSettingsOpen = ref(false);
const settingsBtn = ref<InstanceType<typeof Button> | null>(null);
const settingsBtnEl = computed(() => (settingsBtn.value?.$el as HTMLElement | undefined) ?? null);

const isLive = ref(false);
let pollInterval: number | undefined;

const currentMemorySlice = ref<Uint8Array>(new Uint8Array());
/** Counts the reads of the memory: what the toolbar's chip shows of the CPU's mapping is read again with them */
const memoryTick = ref(0);
const refreshMemory = () => {
	memoryTick.value++;
	const start = startAddress.value;
	const length = visibleRowCount.value * bytesPerLine.value;

	if (vm?.value) currentMemorySlice.value = vm.value.readPhysicalRange(start, length, debugOverrides.value);
	else currentMemorySlice.value = new Uint8Array(length);
};

// It also echoes update:address (a scroll): the same address as startAddress, no jump
watch(
	() => props.initialAddress,
	(newAddress) => {
		if (newAddress !== null && newAddress !== undefined) jumpTo(newAddress);
	},
);

watch(startAddress, (newAddr) => {
	emit("update:address", newAddr);
});

// A jump can open the memory window before its viewer has finished loading.
watch(
	memoryViewAddress,
	(newAddress) => {
		if (!props.listenToNav || newAddress === null) return;
		memoryViewAddress.value = null;
		jumpTo(newAddress);
	},
	{ immediate: true },
);

watch(isLive, (active) => {
	clearInterval(pollInterval);
	if (active) {
		refreshMemory();
		pollInterval = window.setInterval(refreshMemory, 250); // 4 FPS
	}
});

// Watch for changes in startAddress or the tick, and update the slice
watch(
	[startAddress, visibleRowCount, debugOverrides, isRunning, bytesPerLine],
	() => {
		if (!isLive.value) refreshMemory();
	},
	{ immediate: true, deep: true },
);

const highBitEnabled = ref(false);

const resetSettings = () => {
	resetOptions();
	highBitEnabled.value = false;
};

const memorySearchProvider: SearchProvider = (query) => {
	if (!vm?.value) return [];

	const q = query.trim();
	if (q.length < 2) return [];

	let targetBytes: number[] = [];
	let label = "";
	let is7bit = false;

	// 1. String Search: "foo
	if (q.startsWith("'")) {
		const text = q.slice(1);
		if (text.length === 0) return [];
		for (let i = 0; i < text.length; i++) targetBytes.push(text.charCodeAt(i));
		label = `'${text}'`;
	} else if (q.startsWith('"')) {
		const text = q.slice(1);
		if (text.length === 0) return [];
		for (let i = 0; i < text.length; i++) targetBytes.push(text.charCodeAt(i) | 0x80);
		label = `"${text}"`;
	} else if (q.startsWith("*")) {
		const text = q.slice(1);
		if (text.length === 0) return [];
		for (let i = 0; i < text.length; i++) targetBytes.push(text.charCodeAt(i));
		is7bit = true;
		label = `"${text}"`;
	} else {
		// 2. Hex Search: A9 00
		const hex = q.replace(/^(\$|0x)/i, "").replace(/\s/g, "");
		// Must be valid hex and full bytes (even length)
		if (!/^[0-9A-Fa-f]+$/.test(hex) || hex.length % 2 !== 0) return [];
		for (let i = 0; i < hex.length; i += 2) targetBytes.push(parseInt(hex.slice(i, i + 2), 16));
		label = `Bytes ${q}`;
	}

	if (targetBytes.length === 0) return [];

	// Use the VM's search method for efficiency and to handle memory banking correctly.
	const searchResults = vm.value.search(targetBytes, 0, totalMemory - 1, is7bit);

	if (!searchResults) return [];

	const MAX_RESULTS = 20;
	const results: SearchSuggestion[] = searchResults.slice(0, MAX_RESULTS).map((found) => ({
		label: `${label}`,
		addr: found.address,
		value: q,
		scope: "MEM",
	}));

	return results;
};

/** What is typed with views (`2:bank2:D500`): the address, the views to set */
const parseTarget = (text: string) => {
	const target = parseMemoryTarget(text, scopeOptions.value);
	return target && { address: target.address, extra: target.views };
};

const handleGoto = (addr: number, views?: unknown) => {
	if (views) debugOverrides.value = { ...debugOverrides.value, ...(views as Record<string, unknown>) };
	if (addr < totalMemory) startAddress.value = addr;
};

const highlightedRange = computed(() => props.highlight ?? null);

// --- Context Menu ---
const contextMenu = ref({
	isOpen: false,
	x: 0,
	y: 0,
	address: 0,
});

const handleContextMenu = (index: number, event: MouseEvent) => {
	contextMenu.value = {
		isOpen: true,
		x: event.clientX,
		y: event.clientY,
		address: startAddress.value + index,
	};
};

const closeContextMenu = () => {
	contextMenu.value.isOpen = false;
};

const symbolPopover = ref({
	isOpen: false,
	x: 0,
	y: 0,
	address: 0,
	initialLength: 1,
});

const openAddSymbol = () => {
	const range = selectedRange.value;
	const contextAddr = contextMenu.value.address;

	let symbolAddr = contextAddr;
	let symbolSize = 1;

	// Check if a multi-cell range is selected and the context click was inside it
	if (range && range.size > 1 && contextAddr >= range.start && contextAddr <= range.end) {
		symbolAddr = range.start;
		symbolSize = range.size;
	}

	symbolPopover.value = {
		isOpen: true,
		x: contextMenu.value.x,
		y: contextMenu.value.y,
		address: symbolAddr,
		initialLength: symbolSize,
	};
	closeContextMenu();
};

const disassembleHere = () => {
	requestJump(contextMenu.value.address);
	setActiveTab("disassembly");
	closeContextMenu();
};

const { addBreakpoint } = useBreakpoints();

const addBp = (type: "read" | "write" | "access") => {
	if (!vm?.value) return;
	const addr = contextMenu.value.address;
	addBreakpoint({ type, address: addr }, vm.value);
	closeContextMenu();
};

/** One badge per memory option the user moved away from its default */
const activeDebugBadges = computed(() => {
	const badges: { id: string; label: string; value?: string }[] = [];

	for (const group of debugOptions.value) {
		for (const row of group.rows) {
			for (const opt of row) {
				if (isScopeOption(opt)) continue; // the chip shows it
				const val = debugOverrides.value[opt.id];
				if (val === undefined || val === debugDefaults.value[opt.id]) continue;

				if (opt.type === "boolean") {
					if (val === true) badges.push({ id: opt.id, label: opt.label });
				} else if (opt.type === "select") {
					const selectedOption = opt.options?.find((o) => o.value === val);
					badges.push({ id: opt.id, label: opt.label, value: selectedOption?.label ?? String(val) });
				} else if (opt.type === "number") {
					badges.push({ id: opt.id, label: opt.label, value: String(val) });
				}
			}
		}
	}
	return badges;
});

onKeyStroke("Escape", (e) => {
	if (!props.isActive) return;
	if (editingIndex.value === null && selectedRange.value) {
		cancelSelection();
		e.preventDefault();
	}
});

onMounted(() => {
	if (scrollContainer.value) {
		// Set initial height and observe for changes
		resizeObserver = new ResizeObserver((entries) => {
			if (entries[0]) {
				const { width, height } = entries[0].contentRect;
				// Hidden (a closed floating panel is display: none): no size, keep the last layout. Else no
				// byte per line (-1) breaks the memory read and the rows, and the viewer stops following its address.
				if (width === 0 || height === 0) return;
				containerHeight.value = height;

				// Calculate columns: Addr(64) + Padding(~36) + Scroll(~20) = ~120px overhead
				// Cell Width = Hex(24) + Ascii(~12) = ~36px per byte
				const availableWidth = width - 20;
				bytesPerLine.value = Math.floor(availableWidth / 36);
				// const snapped = Math.max(4, Math.floor(possibleBytes / 4) * 4); // Snap to 4
				// const snapped = Math.max(1, Math.floor(possibleBytes / 1) * 1); // Snap to 1
				// if (bytesPerLine.value !== snapped) bytesPerLine.value = snapped;
			}
		});
		resizeObserver.observe(scrollContainer.value);
	}
});

onUnmounted(() => {
	resizeObserver?.disconnect();
	clearInterval(pollInterval);
});

// --- Selection Logic ---
const selectionAnchor = ref<number | null>(null);
const selectionHead = ref<number | null>(null);
const isSelecting = ref(false);

const selectedRange = computed(() => {
	if (editingIndex.value !== null) return null;
	if (selectionAnchor.value === null || selectionHead.value === null) return null;
	const start = Math.min(selectionAnchor.value, selectionHead.value);
	const end = Math.max(selectionAnchor.value, selectionHead.value);
	return { start, end, size: end - start + 1 };
});

const startSelection = (index: number, event: MouseEvent) => {
	if (event.button !== 0) return; // Left click only
	const addr = startAddress.value + index;

	if (editingIndex.value !== null) handleBlur();

	isSelecting.value = true;
	if (event.shiftKey && selectionAnchor.value !== null) {
		selectionHead.value = addr;
	} else {
		selectionAnchor.value = addr;
		selectionHead.value = addr;
	}
};

const updateSelection = (index: number) => {
	if (isSelecting.value) {
		selectionHead.value = startAddress.value + index;
	}
};

const endSelection = () => {
	if (!isSelecting.value) return;
	isSelecting.value = false;

	// A plain click on any byte of a formatting selects the whole formatted range
	if (selectionAnchor.value === null || selectionAnchor.value !== selectionHead.value) return;
	const format = getFormatCovering(selectionAnchor.value);
	if (!format) return;
	selectionAnchor.value = format.address;
	selectionHead.value = format.address + Math.max(format.length, 1) - 1;
};

/** The formatting the selection is exactly, if any: its type is highlighted, and Byte/String/None act on it */
const selectedFormat = computed(() => {
	const range = selectedRange.value;
	if (!range) return undefined;
	const format = getFormatCovering(range.start);
	return format && format.address === range.start && format.length === range.size ? format : undefined;
});
const selectedFormatType = computed(() => selectedFormat.value?.type ?? null);

const cancelSelection = () => {
	selectionAnchor.value = null;
	selectionHead.value = null;
};

const formatAs = async (type: "byte" | "string" | "none") => {
	const range = selectedRange.value;
	if (!range) return;

	// The selection is exactly an existing formatting: change or remove it instead of adding another rule.
	// By id, so it works wherever the rule lives (system or disk, any group).
	const existingId = selectedFormat.value?.id;

	if (type === "none") {
		if (existingId !== undefined) await removeManyFormattings(new Set([existingId]));
	} else if (existingId !== undefined) await updateFormatting(existingId, { type });
	else await addFormatting(range.start, type, range.size);
	cancelSelection();
};

const editingIndex = ref<number | null>(null);
const editingMode = ref<"hex" | "ascii" | null>(null);
const editingValue = ref("");
const activeInputRef = ref<HTMLInputElement | null>(null);

const setInputRef = (el: unknown, index: number) => {
	if (el && index === editingIndex.value) {
		activeInputRef.value = el as HTMLInputElement;
	}
};

const handleBlur = (index?: number) => {
	// If the blur event comes from a cell that is no longer being edited (because we moved to another one), ignore it.
	if (typeof index === "number" && editingIndex.value !== index) return;
	editingIndex.value = null;
	editingMode.value = null;
};

const getAsciiChar = (byte: number | undefined) => {
	if (byte === undefined) return "·";
	const val = byte & 0x7f;
	if (val >= 32 && val <= 126) return String.fromCharCode(val);
	return "·";
};

const startEditing = async (index: number, mode: "hex" | "ascii") => {
	if (editingIndex.value === index && editingMode.value === mode) return;

	selectionAnchor.value = null;
	selectionHead.value = null;

	editingIndex.value = index;
	editingMode.value = mode;

	if (mode === "hex") {
		const byte = currentMemorySlice.value[index];
		editingValue.value = byte?.toString(16).toUpperCase().padStart(2, "0") ?? "";
	} else {
		editingValue.value = getAsciiChar(currentMemorySlice.value[index]);
	}

	await nextTick();

	if (activeInputRef.value) {
		activeInputRef.value.focus();
		activeInputRef.value.select();
	}
};

const handleKeyDown = (index: number, event: KeyboardEvent, mode: "hex" | "ascii") => {
	let direction = 0;

	switch (event.key) {
		case "ArrowUp":
			direction = -bytesPerLine.value;
			break;
		case "ArrowDown":
			direction = bytesPerLine.value;
			break;
		case "ArrowLeft":
			direction = -1;
			break;
		case "Enter":
		case "ArrowRight":
			direction = 1;
			break;
		case "Escape":
			(event.target as HTMLElement).blur();
			cancelSelection();
			return;
		default: {
			if (mode !== "hex") return;
			if (event.key === " ") {
				direction = 1;
				break;
			}
			if (event.key.length === 1 && !event.ctrlKey && !event.metaKey && !event.altKey) {
				if (!/^[0-9a-fA-F]$/.test(event.key)) event.preventDefault();
			}
			return;
		}
	}

	event.preventDefault();

	const targetAbs = startAddress.value + index + direction;

	if (targetAbs < 0 || targetAbs > 0xffffff) return;

	const visibleBytes = visibleRowCount.value * bytesPerLine.value;
	const endAddress = startAddress.value + visibleBytes;

	if (targetAbs >= startAddress.value && targetAbs < endAddress) {
		const targetIndex = targetAbs - startAddress.value;
		startEditing(targetIndex, mode);
	} else {
		if (targetAbs < startAddress.value) {
			startAddress.value = Math.max(0, startAddress.value - bytesPerLine.value);
		} else {
			startAddress.value = Math.min(0xffffff, startAddress.value + bytesPerLine.value);
		}

		nextTick(() => {
			const newTargetIndex = targetAbs - startAddress.value;
			if (newTargetIndex >= 0 && newTargetIndex < visibleBytes) startEditing(newTargetIndex, mode);
		});
	}
};

const handleHexChange = (index: number, event: Event) => {
	const target = event.target as HTMLInputElement;
	if (editingIndex.value === index && editingMode.value === "hex") editingValue.value = target.value;
	const value = parseInt(target.value, 16);
	if (!Number.isNaN(value) && value >= 0 && value <= 0xff && debugOverrides.value) {
		vm?.value.writePhysical(startAddress.value + index, value, debugOverrides.value);
		if (!isLive.value) refreshMemory();
	}

	if (target.value.length === 2) {
		const nextIndex = index + 1;
		const visibleBytes = visibleRowCount.value * bytesPerLine.value;
		if (nextIndex < visibleBytes) {
			startEditing(nextIndex, "hex");
		} else {
			(event.target as HTMLElement).blur();
		}
	}
};

const handleAsciiChange = (index: number, event: Event) => {
	const target = event.target as HTMLInputElement;
	if (editingIndex.value === index && editingMode.value === "ascii") editingValue.value = target.value;
	const val = target.value;
	if (val.length > 0) {
		let code = val.charCodeAt(0);
		if (highBitEnabled.value) code |= 0x80;
		if (debugOverrides.value) {
			vm?.value.writePhysical(startAddress.value + index, code, debugOverrides.value);
			if (!isLive.value) refreshMemory();
		}
		const nextIndex = index + 1;
		const visibleBytes = visibleRowCount.value * bytesPerLine.value;
		if (nextIndex < visibleBytes) {
			startEditing(nextIndex, "ascii");
		} else {
			(event.target as HTMLElement).blur();
		}
	}
};

const throttledWheelHandler = useThrottleFn((event: WheelEvent) => {
	event.preventDefault();
	const scrollAmount = bytesPerLine.value * (event.ctrlKey ? visibleRowCount.value : 1);

	if (event.deltaY > 0) {
		// Scrolling down -> increase address
		const newAddress = startAddress.value + scrollAmount;
		startAddress.value = Math.min(newAddress, 0xffffff - visibleRowCount.value * bytesPerLine.value + 1);
	} else if (event.deltaY < 0) {
		// Scrolling up -> decrease address
		const newAddress = startAddress.value - scrollAmount;
		startAddress.value = Math.max(newAddress, 0);
	}
}, 16); // Throttle to ~60fps to prevent jank on high-precision scroll wheels
</script>

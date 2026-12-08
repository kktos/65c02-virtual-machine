<template>
	<!-- The video fills the window; the debugger panels float over it: floating windows following its size -->
	<div ref="root" class="flex h-screen flex-col overflow-hidden">
		<div
			class="flex min-h-0 flex-1 overflow-hidden bg-[conic-gradient(#000_0_25%,#333_0_50%,#000_0_75%,#333_0_100%)] [background-size:1rem_1rem]"
			:class="DIRECTION[toolbarSide]"
		>
			<!-- The main toolbar, along the edge picked: the machine toolbar, the debugger one beside it -->
			<MainToolbar>
				<template #machine><slot name="video-header" /></template>
				<template #debugger><slot name="toolbar" /></template>
			</MainToolbar>
			<div class="relative min-h-0 min-w-0 flex-1">
				<slot name="video" />
			</div>
		</div>

		<FloatingWindow :id="PANEL_WINDOW_ID.state" title="Registers" :options="options.state">
			<slot name="state" />
		</FloatingWindow>
		<FloatingWindow :id="PANEL_WINDOW_ID.stack" title="Stack" :options="options.stack">
			<slot name="stack" />
		</FloatingWindow>
		<FloatingWindow :id="PANEL_WINDOW_ID.trace" title="Execution trace" :options="options.trace">
			<slot name="trace" />
		</FloatingWindow>
		<FloatingWindow :id="PANEL_WINDOW_ID.code" title="Disassembly" :options="options.code">
			<slot name="code" />
		</FloatingWindow>
		<FloatingWindow :id="PANEL_WINDOW_ID.memory" title="Memory" :options="options.memory">
			<slot name="memory" />
		</FloatingWindow>

		<!-- Opens the panels closed with their close box -->
		<DebuggerMenu :bounds="bounds" />
	</div>
</template>

<script setup lang="ts">
import { useElementSize, useWindowSize } from "@vueuse/core";
import { computed, ref } from "vue";
import FloatingWindow, { type FloatingWindowOptions } from "@/components/FloatingWindow.vue";
import {
	PANEL_DEFAULTS,
	PANEL_IDS,
	PANEL_WINDOW_ID,
	type PanelId,
	type ToolbarSide,
	useAppLayout,
} from "@/composables/useAppLayout";
import DebuggerMenu from "./DebuggerMenu.vue";
import MainToolbar from "./MainToolbar.vue";

/** The toolbar comes first in the flow, the video after it: the direction puts it on its edge */
const DIRECTION: Record<ToolbarSide, string> = {
	top: "flex-col",
	bottom: "flex-col-reverse",
	left: "flex-row",
	right: "flex-row-reverse",
};
const { toolbarSide } = useAppLayout();

// Smallest panel sizes (px)
const MIN_WIDTH = 320;
const MIN_STATE = 120;
const MIN_HEIGHT = 160;

/** Each panel's own: Registers and Stack as wide as their content, the height alone resized */
const PANEL_OPTIONS: Record<PanelId, FloatingWindowOptions> = {
	state: { resizable: "height", minHeight: MIN_STATE },
	stack: { resizable: "height", minHeight: MIN_HEIGHT },
	trace: { minWidth: MIN_WIDTH, minHeight: MIN_HEIGHT },
	code: { minWidth: MIN_WIDTH, minHeight: MIN_HEIGHT },
	memory: { minWidth: MIN_WIDTH, minHeight: MIN_HEIGHT },
};

const root = ref<HTMLElement | null>(null);
const { width, height } = useElementSize(root);
const bounds = computed(() => ({ width: width.value, height: height.value }));

/**
 * The panels: open from the start, never unmounted (closed, only hidden), following the window's size, folding
 * to their title bar. No backdrop blur: it'd be the containing block of the position: fixed elements inside.
 * Their default places are fractions of the window (PANEL_DEFAULTS).
 */
const windowSize = useWindowSize();
const options = computed(() => {
	const W = windowSize.width.value;
	const H = windowSize.height.value;
	return Object.fromEntries(
		PANEL_IDS.map((id) => {
			const d = PANEL_DEFAULTS[id];
			const panel: FloatingWindowOptions = {
				defaultOpen: true,
				keepMounted: true,
				scaleWithViewport: true,
				collapsible: true,
				contentScrollable: false,
				backdropBlur: false,
				minWidth: 0,
				defaultX: d.x * W,
				defaultY: d.y * H,
				defaultWidth: d.w * W,
				defaultHeight: d.h * H,
				...PANEL_OPTIONS[id],
			};
			return [id, panel];
		}),
	) as Record<PanelId, FloatingWindowOptions>;
});
</script>

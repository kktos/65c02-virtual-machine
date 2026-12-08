<template>
	<!-- The video fills the window; the debugger panels float over it: floating windows following its size -->
	<div ref="root" class="flex h-screen flex-col overflow-hidden">
		<div
			class="flex min-h-0 flex-1 flex-col overflow-hidden bg-[conic-gradient(#000_0_25%,#333_0_50%,#000_0_75%,#333_0_100%)] [background-size:1rem_1rem]"
		>
			<!-- The top bar: the machine toolbar, the debugger one beside it -->
			<div class="flex shrink-0 flex-wrap bg-gray-800">
				<div class="min-w-80 flex-1 basis-0">
					<slot name="video-header" />
				</div>
				<div class="min-w-80 flex-1 basis-0 border-l border-gray-700">
					<slot name="toolbar" />
				</div>
			</div>
			<div class="relative min-h-0 flex-1">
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
import { PANEL_DEFAULTS, PANEL_IDS, PANEL_WINDOW_ID, type PanelId } from "@/composables/useAppLayout";
import DebuggerMenu from "./DebuggerMenu.vue";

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

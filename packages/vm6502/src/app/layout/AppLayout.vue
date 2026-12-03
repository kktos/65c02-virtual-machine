<template>
	<!-- The video fills the window; the debugger panels float over it (position: fixed, see LayoutPanel) -->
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

		<LayoutPanel id="state" title="Registers" :bounds="bounds" resize="height" :min-height="MIN_STATE">
			<slot name="state" />
		</LayoutPanel>
		<LayoutPanel id="stack" title="Stack" :bounds="bounds" resize="height" :min-height="MIN_HEIGHT">
			<slot name="stack" />
		</LayoutPanel>
		<LayoutPanel
			id="trace"
			title="Execution trace"
			:bounds="bounds"
			:min-width="MIN_WIDTH"
			:min-height="MIN_HEIGHT"
		>
			<slot name="trace" />
		</LayoutPanel>
		<LayoutPanel id="code" title="Disassembly" :bounds="bounds" :min-width="MIN_WIDTH" :min-height="MIN_HEIGHT">
			<slot name="code" />
		</LayoutPanel>
		<LayoutPanel id="memory" title="Memory" :bounds="bounds" :min-width="MIN_WIDTH" :min-height="MIN_HEIGHT">
			<slot name="memory" />
		</LayoutPanel>

		<!-- Opens the panels closed with their close box -->
		<DebuggerMenu :bounds="bounds" />
	</div>
</template>

<script setup lang="ts">
import { useElementSize } from "@vueuse/core";
import { computed, ref } from "vue";
import LayoutPanel from "./LayoutPanel.vue";
import DebuggerMenu from "./DebuggerMenu.vue";

// Smallest panel sizes (px)
const MIN_WIDTH = 320;
const MIN_STATE = 120;
const MIN_HEIGHT = 160;

const root = ref<HTMLElement | null>(null);
const { width, height } = useElementSize(root);
const bounds = computed(() => ({ width: width.value, height: height.value }));
</script>

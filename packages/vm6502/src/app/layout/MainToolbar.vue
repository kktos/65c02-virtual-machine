<template>
	<!--
		The main toolbar, along the edge picked in the layout menu (useAppLayout's toolbarSide).
		Top / bottom: the machine bar and the debugger one side by side, wrapping one under the other when narrow.
		Left / right: one narrow column, the machine bar above the debugger one, scrolled when too tall.
		.toolbar-vertical lays the dividers flat (style.css).
	-->
	<div
		class="flex shrink-0 bg-gray-800 border-gray-700"
		:class="
			toolbarVertical
				? [
						'toolbar-vertical w-12 flex-col overflow-y-auto overflow-x-hidden [scrollbar-width:none]',
						toolbarSide === 'left' ? 'border-r' : 'border-l',
					]
				: 'flex-wrap'
		"
	>
		<div :class="toolbarVertical ? '' : ['min-w-80 flex-1 basis-0', edgeBorder]">
			<slot name="machine" />
		</div>
		<div
			class="border-gray-700"
			:class="toolbarVertical ? 'border-t' : ['min-w-80 flex-1 basis-0 border-l', edgeBorder]"
		>
			<slot name="debugger" />
		</div>
	</div>
</template>

<script setup lang="ts">
import { computed, provide } from "vue";
import { TOOLBAR_POPOVER_SIDE, useAppLayout } from "@/composables/useAppLayout";

const { toolbarSide, toolbarVertical } = useAppLayout();

/** Top / bottom: each bar's own edge rule, on the video's side, so wrapped bars stay apart */
const edgeBorder = computed(() => (toolbarSide.value === "bottom" ? "border-t" : "border-b"));

/** The toolbar's menus open away from the window edge, over the video (PopoverContent) */
const OPPOSITE = { top: "bottom", bottom: "top", left: "right", right: "left" } as const;
provide(
	TOOLBAR_POPOVER_SIDE,
	computed(() => OPPOSITE[toolbarSide.value]),
);
</script>

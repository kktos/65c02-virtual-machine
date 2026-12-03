<template>
	<FloatingWindow
		v-if="panel && component"
		:key="panel.path"
		ref="panelWindow"
		:id="`card-panel-${panel.path}`"
		:title="panel.title"
		:options="{
			defaultWidth: 520,
			defaultHeight: 600,
			minWidth: 360,
			minHeight: 260,
			defaultX: Math.max(0, (viewportWidth - 520) / 2),
			defaultY: 60,
			contentScrollable: false,
		}"
		@close="emit('close')"
	>
		<!-- The panel fills the window, its own parts scroll (unmounted on close, which stops its polling) -->
		<component :is="component" :target="panel.target" class="h-full min-h-0 p-3" />
	</FloatingWindow>
</template>

<script lang="ts" setup>
import { computed, nextTick, ref, watch } from "vue";
import FloatingWindow from "@/components/FloatingWindow.vue";
import { panelComponent } from "@/composables/useCardPanel";
import type { PanelTarget } from "@/types/panel.interface";

/** The panel shown (its component's path, see `SlotCardType.panel`), none: closed. */
export interface OpenPanel {
	title: string;
	path: string;
	target: PanelTarget;
}

const props = defineProps<{ panel?: OpenPanel }>();
const emit = defineEmits<{ close: [] }>();

const component = computed(() => (props.panel ? panelComponent(props.panel.path) : undefined));
const panelWindow = ref<InstanceType<typeof FloatingWindow> | null>(null);
const viewportWidth = window.innerWidth;

// A panel asked for: its window opened (where and as large as it was last left)
watch(
	() => props.panel,
	async (panel) => {
		if (!panel) return;
		await nextTick();
		panelWindow.value?.open();
	},
	{ immediate: true },
);
</script>

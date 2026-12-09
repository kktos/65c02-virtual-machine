<template>
	<Popover v-if="hasMouse" v-model:open="open">
		<PopoverTrigger as-child>
			<button ref="trigger" class="toolbar-btn group" :aria-pressed="!!element || hover" :title="title">
				<MousePointer2 class="h-4 w-4" :class="iconClass" />
			</button>
		</PopoverTrigger>
		<PopoverContent align="end" class="w-64 p-2 bg-gray-800 border-gray-700 text-gray-100">
			<div class="px-1 mb-1 text-[10px] uppercase text-gray-400 font-bold tracking-wider">Mouse</div>
			<div class="flex flex-col gap-0.5">
				<button
					v-for="item in modes"
					:key="item.id"
					class="flex items-start gap-2 px-1 py-1 rounded text-left hover:bg-gray-700"
					:aria-checked="current === item.id"
					role="menuitemradio"
					@click="choose(item.id, $event)"
				>
					<Check
						class="h-3 w-3 mt-0.5 shrink-0"
						:class="current === item.id ? 'text-green-400' : 'invisible'"
					/>
					<span class="flex flex-col">
						<span class="text-xs text-gray-200">{{ item.label }}</span>
						<span class="text-[10px] text-gray-400">{{ item.hint }}</span>
					</span>
				</button>
			</div>
		</PopoverContent>
	</Popover>
</template>

<script lang="ts" setup>
/**
 * The host mouse as the machine's, chosen in the toolbar's popover: off, or one of two ways:
 * - captured (pointer lock): the motion, unlimited, sent as a wrapping position (the card counts the moves);
 * - hover (a flag, kept): while running, the pointer over the screen is sent as an absolute position on the
 *   picture (the "absolute" input on), which the card maps onto its clamping window: the machine's cursor stays
 *   under the host's, hidden there. Paused, the screen is the debugger's (ScreenPicker's Ctrl-click).
 */
import { useEventListener, useLocalStorage, usePointerLock } from "@vueuse/core";
import { Check, MousePointer2 } from "lucide-vue-next";
import { computed, ref, watch, watchEffect } from "vue";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { useMachine } from "@/composables/useMachine";
import type { MachineInputDevice } from "@/types/machine.interface";

const { vm, isRunning, videoCanvas } = useMachine();
const trigger = ref<HTMLElement | null>(null);

// Use VueUse's pointer lock composable
const { lock, element } = usePointerLock(trigger);

const hover = useLocalStorage("mouse-hover", false);

const mouseConfig = ref<MachineInputDevice | null>(null);
const hasMouse = computed(() => !!mouseConfig.value);

// The host mouse position, in units (one per pointer-lock movement pixel), wrapping around at HOST_RANGE.
// The machine only uses the movement between two readings (the AppleMouse counts motion, its card clamps it):
// wrapping instead of clamping here means no motion is ever lost at a host-side edge. Same value as the
// Apple II MouseCard's MOUSE_HOST_RANGE; a power of 2, so position / HOST_RANGE is exact in the Float32 input.
const HOST_RANGE = 1024;
const mouseX = ref(0);
const mouseY = ref(0);

const wrap = (v: number) => ((v % HOST_RANGE) + HOST_RANGE) % HOST_RANGE;

watch(
	() => vm?.value,
	async (newVm) => {
		mouseConfig.value = null;
		if (newVm) {
			await newVm.ready;
			mouseConfig.value = newVm.inputs.find((d) => d.type === "mouse") ?? null;
		}
	},
	{ immediate: true },
);

const control = (id: string) => mouseConfig.value?.controls.find((c) => c.id === id)?.index;

const setAxes = (x: number, y: number) => {
	const machine = vm.value;
	if (!machine) return;
	const axisX = control("axis_x");
	if (axisX !== undefined) machine.setAnalogInput(axisX, x);
	const axisY = control("axis_y");
	if (axisY !== undefined) machine.setAnalogInput(axisY, y);
};

const setAbsolute = (on: boolean) => {
	const index = control("absolute");
	if (index !== undefined) vm.value?.setInputButton(index, on);
};

/** Relative motion again: the axes back to the wrapping position, then the card takes it as its new reference */
const toRelative = () => {
	setAxes(mouseX.value / HOST_RANGE, mouseY.value / HOST_RANGE);
	setAbsolute(false);
};

// --- The mode ---

type Mode = "off" | "hover" | "capture";
const modes: { id: Mode; label: string; hint: string }[] = [
	{ id: "off", label: "Off", hint: "The host mouse isn't the machine's" },
	{ id: "hover", label: "Hover", hint: "Over the screen, while running" },
	{ id: "capture", label: "Capture", hint: "Pointer locked, Esc to release" },
];

const open = ref(false);
/** Captured, else the flag kept (capture lasts until Esc, back to that flag then) */
const current = computed<Mode>(() => (element.value ? "capture" : hover.value ? "hover" : "off"));

const title = computed(() =>
	element.value
		? "Mouse captured (Esc to release)"
		: hover.value
			? "Mouse: hover (over the screen, while running)"
			: "Mouse: off",
);
const iconClass = computed(() =>
	element.value
		? "text-green-400 group-hover:text-green-300"
		: hover.value
			? "text-cyan-400 group-hover:text-cyan-300"
			: "text-gray-400 group-hover:text-gray-300",
);

const choose = (mode: Mode, e: MouseEvent) => {
	open.value = false;
	if (mode === "capture") {
		// Already locked: Esc releases it
		if (element.value) return;
		toRelative();
		// The click is the user gesture pointer lock needs; the trigger button is the element locked
		lock(e);
		return;
	}
	hover.value = mode === "hover";
};

/** Hover mode is live: the flag on, the machine running, the mouse not captured */
const hovering = computed(() => hover.value && isRunning.value && !element.value && hasMouse.value);

watch(hovering, (on) => {
	if (!on) {
		releaseButtons();
		toRelative();
	}
});

// Over the screen the machine draws its own cursor: hide the host's (a class: ScreenPicker sets the inline style)
watchEffect(() => videoCanvas.value?.classList.toggle("cursor-none", hovering.value));

// --- Buttons ---

// Map DOM buttons (0=Left, 2=Right) to our config IDs
const buttonId = (button: number) => (button === 0 ? "btn_0" : button === 2 ? "btn_1" : undefined);

const setButton = (button: number, pressed: boolean) => {
	const id = buttonId(button);
	const index = id ? control(id) : undefined;
	if (index !== undefined) vm.value?.setInputButton(index, pressed);
};

const releaseButtons = () => {
	setButton(0, false);
	setButton(2, false);
};

// --- Captured ---

useEventListener(document, "mousemove", (e: MouseEvent) => {
	if (!element.value || !mouseConfig.value) return;
	mouseX.value = wrap(mouseX.value + e.movementX);
	mouseY.value = wrap(mouseY.value + e.movementY);
	// As 0.0 <= value < 1.0
	setAxes(mouseX.value / HOST_RANGE, mouseY.value / HOST_RANGE);
});

useEventListener(document, "mousedown", (e: MouseEvent) => {
	if (element.value) setButton(e.button, true);
});
useEventListener(document, "mouseup", (e: MouseEvent) => {
	if (element.value) setButton(e.button, false);
});

// Prevent context menu when locked so right-click works as a button
useEventListener(document, "contextmenu", (e: Event) => {
	if (element.value) e.preventDefault();
});

// --- Hover ---

const pointTo = (e: MouseEvent) => {
	const at = vm.value?.clientToPicture(e.clientX, e.clientY);
	if (!at) return false;
	setAxes(at.u, at.v);
	setAbsolute(true);
	return true;
};

useEventListener(videoCanvas, "mousemove", (e: MouseEvent) => {
	if (hovering.value) pointTo(e);
});
useEventListener(videoCanvas, "mousedown", (e: MouseEvent) => {
	if (!hovering.value || !pointTo(e)) return;
	e.preventDefault();
	setButton(e.button, true);
});
useEventListener(videoCanvas, "mouseup", (e: MouseEvent) => {
	if (hovering.value) setButton(e.button, false);
});
// Out of the screen: no button left held (its mouseup would go elsewhere); the cursor stays where it was
useEventListener(videoCanvas, "mouseleave", () => {
	if (hovering.value) releaseButtons();
});
useEventListener(videoCanvas, "contextmenu", (e: MouseEvent) => {
	if (hovering.value) e.preventDefault();
});
</script>

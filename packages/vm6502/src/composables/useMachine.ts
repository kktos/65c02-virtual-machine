// c:\devwork\65c02-virtual-machine\packages\vm6502\src\composables\useMachine.ts
import { useLocalStorage } from "@vueuse/core";
import { markRaw, reactive, readonly, ref, shallowRef, watch } from "vue";
import { availableMachines } from "../machines";
import type { MachineConfig } from "../types/machine.interface";
import { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { INSTRUCTION_TRACE_DEFAULT_SIZE } from "@/virtualmachine/cpu/instructionTrace";
import { useFormatting } from "./useDataFormattings";
import { useNotes } from "./useNotes";
import { useSymbols } from "./useSymbols";
import { toast } from "vue-sonner";
import { useBreakpoints } from "../composables/useBreakpoints";
import type { EmulatorRegisters } from "@/types/emulatorstate.interface";
import { useCommands } from "./useCommands";
import { setMachineCommands } from "@/commands/machine-commands";
import { useRoutines } from "./useRoutines";
import { useRunUntil } from "./useRunUntil";
import { useDiskDrive } from "./useDiskDrive";
import { useDiskEditor } from "./useDiskEditor";
import { monitorFor, slotLayoutFor } from "./useSlots";
import { useVirtualRegisters } from "./useVirtualRegisters";
import type { StopInfo } from "@/types/stopinfo.interface";
import { setHypercallDisassembly } from "@/lib/hypercalls.lib";
import { savedCanvasSize } from "@/lib/debug-overrides.lib";
import { applyHypercall } from "@/lib/hypercallEffects";
import { useMemoryMap } from "./useMemoryMap";

// Initialize global state with the default machine (same default as App.vue used)
const selectedMachine = ref<MachineConfig>(availableMachines[1] as MachineConfig);
const isRunning = ref(false);
// "Break on BRK": stop the CPU on a BRK instead of running it. On by default (the worker's default too);
// kept here so it survives a machine change and the toolbar and the `brk` command agree.
const breakOnBrk = ref(true);
// The toolbar's Trace switch: a new VM (power cycle, machine switch) starts tracing again if it is on
const traceEnabled = ref(false);
const traceSize = ref(200);
const instructionsKept = useLocalStorage("trace-instructions-kept", INSTRUCTION_TRACE_DEFAULT_SIZE);
// Cycles after the program consumes a typed key before it gets the next one (the `key delay` command); null: the
// machine's default. Kept here to survive a machine change. A program that eats typed keys needs a longer one.
const keyDelay = ref<number | null>(null);
const videoCanvas = ref<HTMLCanvasElement | null>(null);
const vm = shallowRef<VirtualMachine | null>(null);

watch(traceSize, (size) => vm.value?.setTraceSize(size));
watch(instructionsKept, (size) => {
	const machine = vm.value;
	if (!machine) return;
	machine.instructionTraceSize = size;
	// The instruction buffer's size is applied when recording starts.
	if (machine.isTraceEnabled) machine.setTrace(true);
});

// The VM's plain state, mirrored for the views (set from its callbacks in setupVmListeners)
const videoAspect = ref(4 / 3);
const traceOverflow = ref(false);
const monitor = ref(0);
const registers: EmulatorRegisters = reactive({
	A: 0,
	X: 0,
	Y: 0,
	PC: 0,
	SP: 0,
	P: 0,
	C: false,
	Z: false,
	I: false,
	D: false,
	B: false,
	V: false,
	N: false,
});
const { virtualRegisters, addVirtualRegister, clearVirtualRegisters } = useVirtualRegisters();

// --- UI frame loop ---
// The worker writes the registers to a SharedArrayBuffer, which Vue can't track: copy them into `registers`
// once per animation frame, then run the per-frame callbacks (`onUiFrame`).
// Paused, the registers only change on a step, a command or an edit: they're read on every frame, so the views
// show the change at once. Running, they change all the time and can't be read at 60 Hz anyway: they're read
// every RUNNING_SYNC_MS, which also spares the views (the disassembly first) a re-render on every frame.
const RUNNING_SYNC_MS = 100;
const uiFrameCallbacks = new Set<() => void>();
let uiFrameRequest = 0;
let lastRegistersSync = 0;

const uiFrame = (now: number) => {
	uiFrameRequest = requestAnimationFrame(uiFrame);
	const machine = vm.value;
	if (!machine) return;
	if (!isRunning.value || now - lastRegistersSync >= RUNNING_SYNC_MS) {
		// Only the values that changed trigger the views
		Object.assign(registers, machine.getRegisters());
		lastRegistersSync = now;
	}
	for (const cb of uiFrameCallbacks) cb();
};

const startUiLoop = () => {
	if (!uiFrameRequest && typeof requestAnimationFrame === "function") uiFrameRequest = requestAnimationFrame(uiFrame);
};

/** Calls `cb` on every animation frame, after the registers are synced. Returns the unsubscribe function. */
const onUiFrame = (cb: () => void) => {
	uiFrameCallbacks.add(cb);
	return () => {
		uiFrameCallbacks.delete(cb);
	};
};

const setupVmListeners = (targetVm: VirtualMachine) => {
	const { executeCommand } = useCommands();
	const { handleStop } = useRunUntil();

	videoAspect.value = targetVm.videoAspect;
	traceOverflow.value = targetVm.traceOverflow;
	monitor.value = targetVm.monitor;
	targetVm.onVideoAspect = (aspect) => (videoAspect.value = aspect);
	targetVm.onTraceOverflow = (overflow) => (traceOverflow.value = overflow);
	targetVm.onMonitor = (output) => (monitor.value = output);
	targetVm.onHypercall = applyHypercall;

	targetVm.onmessage = async (event) => {
		const { type, error, message, address, breakpointType } = event.data;

		switch (type) {
			case "error":
				if (error === "unimplemented_opcode") {
					isRunning.value = false; // Ensure UI reflects the paused state
					alert(`Emulator Halted!\n\nError: ${message}`);
				} else console.error("Error received from worker:", event.data);
				break;
			case "isRunning":
				// Update the local isRunning ref based on the worker's state
				isRunning.value = event.data.isRunning;
				// A breakpoint (or the end of a step over / out) is done with on its `breakpointHit`, which follows
				{
					const stop = event.data.stop as StopInfo | undefined;
					if (stop && stop.reason !== "breakpoint" && stop.reason !== "step") handleStop(targetVm, stop);
				}
				break;
			case "break": {
				isRunning.value = false;
				const msg = `BRK hit at $${address.toString(16).toUpperCase()}`;
				toast.error(msg, {
					style: {
						color: "white",
						background: "#810707",
					},
					closeButton: true,
					closeButtonPosition: "top-left",
					duration: Infinity,
				});
				targetVm.refreshVideo();
				break;
			}
			case "breakpointHit": {
				// This hit's stop: the hook's command may run the machine into the next one before it's done
				const stop = targetVm.lastStop;
				try {
					const bp = useBreakpoints().takeHit(breakpointType, address, targetVm);
					if (bp?.command) await executeCommand(bp.command, targetVm, { source: "bp" });
					else {
						targetVm.refreshVideo();
						targetVm.syncBusState();
					}
				} finally {
					if (stop) handleStop(targetVm, stop);
				}
				break;
			}
			case "mediaChanged":
				useDiskDrive()
					.saveWrites(event.data.key, event.data.data)
					.catch((e) =>
						toast.error(`The disk's writes weren't saved: ${e instanceof Error ? e.message : e}`),
					);
				break;
			default:
				console.log("Message received from worker:", event.data);
		}
	};

	// targetVm.onLog((payload) => {
	// 	if (!payload.message) return;

	// 	// logs.value.push(payload.message);
	// 	// if (logs.value.length > 500) logs.value.shift();
	// 	// nextTick(() => {
	// 	// 	if (logEndRef.value) logEndRef.value.scrollIntoView({ behavior: "smooth" });
	// 	// });
	// });
};

/** Starts `newMachine` (default: the current one again, a power cycle). Resolves once it is set up, its disk back in. */
const loadMachine = async (newMachine?: MachineConfig) => {
	isRunning.value = false;
	vm.value?.terminate();

	if (newMachine) selectedMachine.value = newMachine;
	// The disk editor reads the machine's disk formats, shows its viewers. Another machine closes its disk: it
	// isn't in that machine's library, its file systems and viewers aren't its own
	useDiskEditor().setMachine(selectedMachine.value);

	console.log(`Main: Loading machine ${selectedMachine.value.name}`);

	setHypercallDisassembly(!!selectedMachine.value.hypercalls);
	// The memory map starts over with the machine's own regions (a program adds its own, by hypercalls)
	{
		const { addRegion, clearRegions } = useMemoryMap();
		clearRegions();
		for (const region of selectedMachine.value.regions ?? []) addRegion(region);
	}
	const newVm = new VirtualMachine(
		selectedMachine.value,
		{ slots: slotLayoutFor(selectedMachine.value) },
		{ monitor: monitorFor(selectedMachine.value), canvas: savedCanvasSize(selectedMachine.value.name) },
	);
	newVm.instructionTraceSize = instructionsKept.value;
	vm.value = markRaw<VirtualMachine>(newVm);
	setupVmListeners(newVm);
	clearVirtualRegisters();
	startUiLoop();

	if (videoCanvas.value) newVm.initVideo(videoCanvas.value);

	const { loadBreakpoints } = useBreakpoints();
	loadBreakpoints(newVm);

	newVm.ready
		.then(() => {
			newVm.initAudio();
			newVm.setBreakOnBrk(breakOnBrk.value);
			newVm.setTraceSize(traceSize.value);
			if (traceEnabled.value) newVm.setTrace(true);
			if (keyDelay.value !== null && newVm.bus?.setKeyDelay)
				newVm.setKeyDelay(keyDelay.value).catch(() => undefined);
		})
		.catch((e) => {
			// e.g. a ROM file not fetched (see the machine's README)
			console.error(`Main: ${selectedMachine.value.name} could not start:`, e);
			toast.error(`${selectedMachine.value.name}: ${e instanceof Error ? e.message : String(e)}`, {
				position: "bottom-center",
			});
		});

	{
		const { initFormats, setDiskKey } = useFormatting();
		await initFormats(selectedMachine.value.name, selectedMachine.value.debug?.dataBlocks);
		setDiskKey("*");
	}

	{
		const { executeCommand } = useCommands();
		const { initSymbols } = useSymbols();
		await initSymbols(selectedMachine.value.name);

		// The machine's commands before its init script, which may run them
		for (const name of setMachineCommands(selectedMachine.value.commands))
			toast.warning(
				`${selectedMachine.value.name}: its command '${name}' is left out, a console command has that name.`,
			);

		const initScript = selectedMachine.value.routines?.init;
		const { initRoutines, setRoutine } = useRoutines();
		try {
			// The init script and the routines it defines are part of the machine sources: read-only.
			// The user routines saved for this machine are loaded afterwards.
			const renamed = await initRoutines(
				selectedMachine.value.name,
				initScript
					? async () => {
							setRoutine("init", initScript, [], { readonly: true });
							await executeCommand("do init", newVm, { source: "init" });
						}
					: undefined,
			);
			for (const { from, to } of renamed)
				toast.warning(
					`Your routine '${from}' was renamed '${to}': the machine now defines a routine '${from}'.`,
				);
		} catch (e) {
			console.error("Failed to init routines", e);
			toast.error(`Routines: ${e instanceof Error ? e.message : e}`);
		}
	}

	{
		const { initNotes, setDiskKey } = useNotes();
		await initNotes(selectedMachine.value.name);
		setDiskKey("*");
	}

	// The drive gets back the last disk inserted in it (empty without a drive). Last, so its labels / formats /
	// notes win over the "*" ones above; awaited, so a caller (switch_machine) doesn't race it with its own disk.
	try {
		await newVm.ready;
	} catch {
		return; // reported above
	}
	if (vm.value !== newVm) return; // another machine was loaded meanwhile
	try {
		await useDiskDrive().restoreLastDisk(newVm);
	} catch (e) {
		console.error("Failed to restore the last disk:", e);
	}
};

const setBreakOnBrk = (enabled: boolean) => {
	breakOnBrk.value = enabled;
	vm.value?.setBreakOnBrk(enabled);
};

const setTraceEnabled = (enabled: boolean) => {
	traceEnabled.value = enabled;
	vm.value?.setTrace(enabled);
};

const setKeyDelay = async (cycles: number) => {
	keyDelay.value = Math.max(0, Math.round(cycles));
	return vm.value?.setKeyDelay(keyDelay.value);
};

export function useMachine() {
	return {
		selectedMachine,
		isRunning,
		videoCanvas,
		loadMachine,
		vm,
		/** The displayed frame's width / height: the layout sizes the video area from it. */
		videoAspect: readonly(videoAspect),
		/** The jumps trace lost entries between two polls. */
		traceOverflow: readonly(traceOverflow),
		/** The output the monitor is plugged into (`vm.setMonitor` changes it). */
		monitor: readonly(monitor),
		/** The UI's copy of the CPU registers, synced by the frame loop: for the views. Code reads `vm.getRegisters()`. */
		registers: readonly(registers),
		onUiFrame,
		virtualRegisters,
		addVirtualRegister,
		breakOnBrk: readonly(breakOnBrk),
		setBreakOnBrk,
		traceEnabled: readonly(traceEnabled),
		traceSize,
		instructionsKept,
		setTraceEnabled,
		keyDelay: readonly(keyDelay),
		setKeyDelay,
	};
}

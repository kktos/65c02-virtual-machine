// A mini-assembler listing (.asm, its first command ASM <address>) dropped anywhere on the app runs in the debugger
// console, as if pasted there. A drop an element handled already (a disk drive's) is left alone; another file
// dropped is ignored, rather than the browser leaving the emulator to show it.

import { onMounted, onUnmounted, type Ref } from "vue";
import { toast } from "vue-sonner";
import { isAsmFileName, isAsmListing } from "@/lib/asm-listing.utils";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { useCmdConsole } from "./useCmdConsole";
import { useCommands } from "./useCommands";

const hasFiles = (e: DragEvent) => !!e.dataTransfer?.types.includes("Files");

export function useAsmFileDrop(vm: Ref<VirtualMachine | null>) {
	const { showConsole, print } = useCmdConsole();
	const { runCommand, error } = useCommands();

	const onDragOver = (e: DragEvent) => {
		if (e.defaultPrevented || !hasFiles(e)) return;
		e.preventDefault();
		e.dataTransfer!.dropEffect = "copy";
	};

	const onDrop = async (e: DragEvent) => {
		if (e.defaultPrevented || !hasFiles(e)) return;
		e.preventDefault();
		const file = e.dataTransfer!.files[0];
		if (!file || !isAsmFileName(file.name)) return;

		const text = await file.text();
		if (!isAsmListing(text)) {
			toast.error(`${file.name}: not a mini-assembler listing, its first command must be ASM <address>`);
			return;
		}
		showConsole();
		print("text", `Dropped ${file.name}`);
		// Standalone: refused while the console is in a multi-line command, and a listing without its terminator
		// doesn't leave one open. Those errors are returned, not printed (the others are, by runCommand).
		const report = await runCommand(text, vm.value, { standalone: true, source: "file" });
		if (!report.ok && report.error && report.error !== error.value) print("error", report.error);
	};

	onMounted(() => {
		window.addEventListener("dragover", onDragOver);
		window.addEventListener("drop", onDrop);
	});
	onUnmounted(() => {
		window.removeEventListener("dragover", onDragOver);
		window.removeEventListener("drop", onDrop);
	});
}

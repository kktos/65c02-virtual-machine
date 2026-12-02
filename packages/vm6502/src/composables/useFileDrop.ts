// A file dropped anywhere on the app is opened as its kind says (useFileOpen): a machine's file (an Applesoft listing
// typed at the //e's prompt), a mini-assembler listing run in the console, a disk image put in the drive. A drop an
// element handled already (the disk drive's) is left alone; a file the machine doesn't take is refused with a toast,
// rather than the browser leaving the emulator to show it.

import { onMounted, onUnmounted, type Ref } from "vue";
import { toast } from "vue-sonner";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { useFileOpen } from "./useFileOpen";

const hasFiles = (e: DragEvent) => !!e.dataTransfer?.types.includes("Files");

export function useFileDrop(vm: Ref<VirtualMachine | null>) {
	const { openFile } = useFileOpen();

	const onDragOver = (e: DragEvent) => {
		if (e.defaultPrevented || !hasFiles(e)) return;
		e.preventDefault();
		e.dataTransfer!.dropEffect = "copy";
	};

	const onDrop = async (e: DragEvent) => {
		if (e.defaultPrevented || !hasFiles(e)) return;
		e.preventDefault();
		const file = e.dataTransfer!.files[0];
		if (!file || !vm.value) return;

		try {
			const opened = await openFile(vm.value, file.name, new Uint8Array(await file.arrayBuffer()));
			// A listing shows in the console
			if (opened.output === undefined) toast.success(opened.message);
		} catch (err) {
			toast.error((err as Error).message || `${file.name}: failed`);
		}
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

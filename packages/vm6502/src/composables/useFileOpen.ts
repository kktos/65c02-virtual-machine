// Opens a file given to the app (dropped on it: useFileDrop, or the MCP's open_file), as its kind says
// (lib/file-handlers.lib.ts): a machine's file typed on its keyboard (MachineConfig.files), a card's given to it (a MOD
// to the sound card's RAM: SlotCardType.files), a mini-assembler listing run in the console, a disk image put in the
// drive. Throws when the machine doesn't take it, or it fails.

import { acceptedExtensions, routeFile, typedFileText } from "@/lib/file-handlers.lib";
import { isAsmListing } from "@/lib/asm-listing.utils";
import type { FileHandlerConfig } from "@/types/machine.interface";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { useCmdConsole } from "./useCmdConsole";
import { useCommands } from "./useCommands";
import { diskExtensions, useDiskDrive } from "./useDiskDrive";
import { useMachine } from "./useMachine";

export type OpenedFile = {
	/** What took it: the machine's handler's label, "mini-assembler listing" or "disk image" */
	as: string;
	message: string;
	/** Typed: the keys queued, skipped (no key for them) */
	queued?: number;
	skipped?: number;
	/** A listing: the console's output */
	output?: string;
};

const decode = (bytes: Uint8Array) => new TextDecoder().decode(bytes);

export function useFileOpen() {
	const { showConsole, print } = useCmdConsole();
	const { runCommand, error } = useCommands();
	const { insertFile } = useDiskDrive();
	const { isRunning } = useMachine();

	async function typeFile(vm: VirtualMachine, name: string, text: string, handler: FileHandlerConfig) {
		const { queued = 0, skipped = 0 } = await vm.typeText(typedFileText(handler.action, text));
		const paused = isRunning.value ? "" : " The machine is paused: they're typed when it runs.";
		const message = `${name}: typing ${queued} keys${skipped ? ` (${skipped} skipped: no key for them)` : ""}.${paused}`;
		return { as: handler.label, message, queued, skipped };
	}

	async function runListing(vm: VirtualMachine, name: string, text: string) {
		if (!isAsmListing(text))
			throw new Error(`${name}: not a mini-assembler listing, its first command must be ASM <address>`);
		showConsole();
		print("text", `Opened ${name}`);
		// Standalone: refused while the console is in a multi-line command, and a listing without its terminator
		// doesn't leave one open. Those errors are returned, not printed (the others are, by runCommand).
		const report = await runCommand(text, vm, { standalone: true, source: "file" });
		if (!report.ok) {
			const message = report.error || `${name}: failed`;
			if (message !== error.value) print("error", message);
			throw new Error(message);
		}
		const output = report.output.map((o) => o.content).join("\n");
		return { as: "mini-assembler listing", message: `${name}: run in the console`, output };
	}

	async function openFile(vm: VirtualMachine, name: string, bytes: Uint8Array): Promise<OpenedFile> {
		const config = vm.machineConfig;
		const disks = config.disk?.enabled ? diskExtensions(vm) : [];
		const cardFiles = vm.cardFiles;
		const route = routeFile(name, config.files, disks, cardFiles);
		if (!route) {
			const takes = acceptedExtensions(config.files, disks, cardFiles).join(", ");
			throw new Error(`${name}: the ${config.name} doesn't take this file (it takes ${takes})`);
		}
		switch (route.kind) {
			case "machine":
				return typeFile(vm, name, decode(bytes), route.handler);
			case "card": {
				const done = await vm.panelAction({ slot: route.slot }, route.handler.action, bytes);
				if (!done) throw new Error(`${name}: the card in slot ${route.slot} didn't take it`);
				return { as: route.handler.label, message: `${name}: ${route.handler.label} (slot ${route.slot})` };
			}
			case "asm":
				return runListing(vm, name, decode(bytes));
			case "disk":
				await insertFile(vm, name, bytes.slice().buffer);
				return { as: "disk image", message: `${name}: in the drive` };
		}
	}

	return { openFile };
}

// The //e's console commands for the ProDOS disk in the drive (MachineConfig.commands), as BASIC.SYSTEM's but
// without it: the file is read or written straight in the disk, as it is now in the drive (its writes in), while
// the machine runs whatever it runs (paused meanwhile).
// - BSAVE name start:end: memory to a BIN file (its aux type the start address); an existing BIN file replaced.
// - BLOAD name [address]: a file to memory, at its aux type for a BIN file.
// Behind the guest's back: a file it has open on that disk (ProDOS keeping the bitmap in memory) may be
// overwritten by its next writes. At BASIC's prompt, or with nothing open, it is safe.

import { DiskImage } from "@/lib/disk/formats/apple2/diskImage";
import { isProdosVolume, readDirectory, readFile, VOLUME_DIR_BLOCK } from "@/lib/disk/formats/apple2/prodos";
import { addFile, deleteFile, findPath, MAX_EOF } from "@/lib/disk/formats/apple2/prodos.write";
import { toHex } from "@/lib/hex.utils";
import type { CommandContext, CommandDef, ParamListItemRange } from "@/types/command";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

const GROUP = "Apple //e";
const BIN = 0x06;

const hex = (address: number) => `$${toHex(address, address > 0xffff ? 5 : 4)}`;

/** The pathname param: a name (VMTEST) or a string ("/VOL/DIR/FILE.BIN") */
function pathOf(param: unknown): string {
	if (typeof param === "string") return param;
	if (param && typeof param === "object" && "text" in param) return String(param.text);
	throw new Error('A file name: NAME, or a pathname in quotes ("/VOLUME/DIR/NAME").');
}

/** The disk in the drive, as a ProDOS volume; with the machine paused meanwhile, running again after `body`. */
async function withProdosDisk<T>(
	vm: VirtualMachine,
	body: (image: DiskImage, save: () => Promise<void>) => Promise<T>,
) {
	const running = vm.isRunningOrStarting;
	if (running) await vm.pauseAndWait();
	try {
		const media = await vm.getDisk();
		if (!media) throw new Error("No disk in the drive.");
		const image = new DiskImage(media.data.subarray(media.start, media.start + media.length), media.order);
		if (!isProdosVolume(image)) throw new Error("The disk in the drive isn't a ProDOS volume.");
		const save = async () => {
			if (!(await vm.setDisk(media.data))) throw new Error("The disk was ejected: nothing written.");
		};
		return await body(image, save);
	} finally {
		if (running) vm.play();
	}
}

const bsaveCmd: CommandDef = {
	description:
		"Saves memory to a BIN file on the ProDOS disk in the drive, as BASIC.SYSTEM's BSAVE (its aux type the start " +
		"address), without it: written in the disk as it is now. A BIN file of that name is replaced. Safe at " +
		"BASIC's prompt; a program with a file open on that disk may overwrite it.",
	paramDef: ["name|string", "range"],
	paramHelp: 'NAME|"/VOL/DIR/NAME" start:end',
	group: GROUP,
	fn: ({ vm, params }: CommandContext) => {
		const path = pathOf(params[0]);
		const { start, end } = params[1] as ParamListItemRange;
		const length = end - start + 1;
		if (length > MAX_EOF) throw new Error(`${length} bytes: too big for a ProDOS file.`);
		vm.syncBusState(); // the language card's banking decides what $D000-$FFFF reads
		const data = vm.readPhysicalRange(start, length);

		return withProdosDisk(vm, async (image, save) => {
			const { keyBlock, name, entry } = findPath(image, path);
			if (entry) {
				if (entry.fileType !== BIN) throw new Error(`${name} isn't a BIN file: not replaced.`);
				deleteFile(image, keyBlock, name);
			}
			const saved = addFile(image, keyBlock, {
				name,
				data,
				fileType: BIN,
				auxType: start & 0xffff,
				locked: false,
			});
			await save();
			const where = keyBlock === VOLUME_DIR_BLOCK ? "" : ` in ${readDirectory(image, keyBlock).name}`;
			return `${entry ? "Replaced" : "Saved"} ${saved}${where} on /${readDirectory(image).name}: ${hex(start)}-${hex(end)} (${length} bytes)`;
		});
	},
};

const bloadCmd: CommandDef = {
	description:
		"Loads a file of the ProDOS disk in the drive to memory, as BASIC.SYSTEM's BLOAD, without it: a BIN file at " +
		"its aux type (its load address), any file at the address given.",
	paramDef: ["name|string", "number?"],
	paramHelp: 'NAME|"/VOL/DIR/NAME" [address]',
	group: GROUP,
	fn: ({ vm, params }: CommandContext) => {
		const path = pathOf(params[0]);
		return withProdosDisk(vm, async (image) => {
			const { name, entry } = findPath(image, path);
			if (!entry) throw new Error(`${path}: no such file.`);
			if (entry.storageType === 0xd) throw new Error(`${name} is a directory.`);
			const address = (params[1] as number | undefined) ?? (entry.fileType === BIN ? entry.auxType : undefined);
			if (address === undefined) throw new Error(`${name} isn't a BIN file: give the address to load it at.`);
			const { data, error } = readFile(image, entry);
			if (error) throw new Error(`${name}: ${error}`);
			const end = address + data.length - 1;
			if (data.length && end >> 16 !== address >> 16)
				throw new Error(`${name} (${data.length} bytes) doesn't fit in the bank from ${hex(address)}.`);

			vm.syncBusState();
			data.forEach((byte, i) => vm.writePhysical(address + i, byte));
			const after = vm.readPhysicalRange(address, data.length);
			const missed = data.reduce((n, byte, i) => n + (after[i] === byte ? 0 : 1), 0);
			const range = data.length ? `${hex(address)}-${hex(end)}` : hex(address);
			return `Loaded ${name} at ${range} (${data.length} bytes)${missed ? `; ${missed} not written (ROM, I/O)` : ""}`;
		});
	},
};

export const diskCommands: Record<string, CommandDef> = {
	BSAVE: bsaveCmd,
	BLOAD: bloadCmd,
};

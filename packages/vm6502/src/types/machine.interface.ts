import type { DataBlock } from "@/composables/useDataFormattings";
import type { SymbolDict } from "@/composables/useSymbols";
import type { Dict } from "@/types/dict.type";
import type { CommandDef } from "@/types/command";

export interface DebugOption {
	id: string;
	label: string;
	/**
	 * "label" is a sub-heading inside a group: only its label is shown, it holds no value.
	 * "slider" is a number picked between `min` and `max`, its value shown beside it.
	 * "note" is a message line (its label, or `message`), it holds no value either.
	 */
	type: "boolean" | "select" | "number" | "slider" | "color" | "label" | "note";
	/** A select's choices; `running`: choosing it starts the machine (what it shows needs the CPU running) */
	options?: { label: string; value: string | number; color?: string; running?: boolean }[];
	min?: number;
	max?: number;
	defaultValue?: string | number | boolean;
	savable?: boolean;
	disableIf?: { optionId: string; value: string | number | boolean };
	/** A note's text from the current values, shown only when there is one (otherwise its label, always) */
	message?: (values: Record<string, unknown>) => string | undefined;
	/** A note's look: info (default) or warning */
	level?: "info" | "warning";
	/**
	 * Memory options only: the (linear, 16-bit) address ranges this option picks a view of (a ROM / RAM bank...).
	 * The memory viewer offers it in its toolbar's scope chip, for the address shown, not in its settings.
	 */
	forAddress?: { start: number; end: number }[];
}

export interface DebugGroup {
	label: string;
	category: string;
	rows: DebugOption[][];
}

export interface MemoryChunk {
	bank?: number; // Optional for single-bank machines
	addr: number;
	/** The bytes, or hex text ("A9 00 …"). */
	data?: Uint8Array | string;
	/**
	 * Instead of `data`: a file the main thread fetches, relative to the app (e.g. "roms/pet/kernal.bin" for
	 * public/roms/pet/kernal.bin). For ROMs that aren't in the repo. Must be `size` bytes when given.
	 */
	src?: string;
	size?: number;
	tag?: string;
}

export interface MemoryRegion {
	name: string;
	start: number;
	/** 0 makes it a marker: a single address (e.g. HIMEM) drawn as a line across the map. */
	size: number;
	color?: string;
	removable?: boolean;
	bank?: number;
}

export interface MemoryConfig {
	size: number;
	banks?: number;
	chunks?: MemoryChunk[];
	buffer?: SharedArrayBuffer;
}

export interface VideoConfig {
	width: number;
	height: number;
	class: string; // exported class name
	path: string; // Path relative to the worker for dynamic import
	buffer?: SharedArrayBuffer;
	payload?: unknown;
	/**
	 * The tests of the machine's own output (their options, in the "video" category): offered only while the monitor
	 * is plugged into it (a video card's output has none). The video sets them up itself (`Video.setupTests`).
	 */
	tests?: DebugGroup[];
	/** The output the monitor is plugged into at power on: 0 the machine's own, n the video card's in slot n. */
	monitor?: number;
}

export interface DiskConfig {
	enabled: boolean;
	/** The drive, as the UI names it */
	name?: string;
	/** Bytes per block in the activity log's map (512: ProDOS blocks, 256: CBM sectors). Default 512. */
	blockSize?: number;
	/**
	 * For a ROM that doesn't boot from the disk itself: the keys typed after a cold boot to start the disk
	 * (the PET: `LOAD"*",8` and `RUN`). Without it, the cold boot boots the disk.
	 */
	bootKeys?: string;
	/**
	 * The formats the machine's disks are in (ids of `lib/disk/formats`: "apple2", "cbm"). Their extensions are
	 * the image files the drive takes (the library lists those, a file must be one of them); the disk editor
	 * tries them in order. None: the drive takes no image.
	 */
	formats?: string[];
	/**
	 * The disk editor: the viewers of a file / sector's bytes, in the order of their buttons. A string is one of
	 * the editor's own ("hex", "text", "disasm"); an object, a viewer of the machine's (a component of its own, loaded
	 * when shown). A file shows those its type fits (its disk format says: `DiskFile.viewers`, by id). The hex
	 * dump is always there.
	 */
	viewers?: (string | MachineDiskViewer)[];
	/**
	 * Which of the viewers a file fits, by its type (`DiskFile.type`, its format says): the first rule that
	 * matches. No rule matches, or a file with no type: all of them.
	 */
	fileViewers?: MachineFileViewers[];
}

/** A rule of `disk.fileViewers`: the files it matches, and the viewers they fit */
export interface MachineFileViewers {
	/** Their type codes (the disk format's: ProDOS types on the Apple II, CBM's 0-4); none: any type */
	types?: number[];
	/** Their load addresses; none: any */
	addresses?: number[];
	/** Their length, bounds included; none: any */
	length?: { min?: number; max?: number };
	/** The viewers they fit (ids), best first; []: the hex dump only */
	viewers: string[];
}

/**
 * A disk editor viewer of a machine's own. Its component takes { bytes, base, skip, raw } (see
 * `app/diskeditor/viewers/index.ts`).
 */
export interface MachineDiskViewer {
	/** What the disk formats name it by (`DiskFile.viewers`) */
	id: string;
	/** Its button */
	label: string;
	/** Its button's tooltip */
	title: string;
	/** Its component: relative to `src/machines`, without `.vue`; it must be a `*.viewer.vue` */
	path: string;
	/** The bytes it wants from the raw sectors / blocks, from the one shown (a picture's 8K); without, that one */
	span?: number;
	/** A file's bytes only, not raw sectors / blocks (a listing) */
	fileOnly?: boolean;
}

export interface MachineInputControl {
	id: string;
	label: string;
	type: "button" | "axis";
	index?: number;
}

export type InputDeviceType = "joystick" | "paddle" | "gamepad" | "mouse";

export interface MachineInputDevice {
	type: InputDeviceType;
	label: string;
	controls: MachineInputControl[];
}

/** A card type a machine's slots take (its bus knows how to build it from `id`). */
export interface SlotCardType {
	id: string;
	label: string;
	/** The slots it can go in (default: all of them). */
	slots?: number[];
	/**
	 * A video card: the size of its picture. The monitor can be plugged into it (see `videoOutputs`, slots.lib.ts),
	 * the video buffer is made large enough for it. On the //e, the card draws it: `ISlotCard.createPicture`.
	 */
	video?: { width: number; height: number };
	/**
	 * Its debug options, shown while it is in a slot. The "video" ones go to the machine's video with the others of
	 * that category (on the //e, to the card's picture: `ApplePicture.setDebugOverrides`): their ids must be its own.
	 */
	debug?: DebugGroup[];
	/**
	 * Its panel, shown from the slots' popover while it is in a slot: a Vue component, `path` relative to
	 * `src/machines`, without `.vue` (the file must be a `*.panel.vue`), its default export. See `PanelProps`.
	 */
	panel?: string;
	/**
	 * Its input devices (the AppleMouse's mouse), there while it is in a slot, after the machine's own `inputs`:
	 * `VirtualMachine.inputs`. One set per card type, however many slots it is in.
	 */
	inputs?: MachineInputDevice[];
}

/** Which card in which slot: slot number → card id. A slot not in it is empty. */
export type SlotLayout = Record<number, string>;

/** A machine's expansion slots, numbered 1 to `count`. */
export interface SlotsConfig {
	count: number;
	cards: SlotCardType[];
	/** Slots the machine itself answers for (slot → what is there, e.g. the //e's 80-column firmware): shown, never offered. */
	builtin?: Record<number, string>;
	/** The layout when the user has set none. */
	default: SlotLayout;
}

/** The machine's setup as the user chose it, given to its bus constructor. */
export interface BusOptions {
	/** The cards in the slots (see `MachineConfig.slots`); none given: the machine's default. */
	slots?: SlotLayout;
}

/**
 * A device the machine has besides its slot cards (the //e's timer…), its class loaded at run time like the bus and
 * the video: from `path` (relative to `src/machines`, without `.ts`; the file must be a `*.device.ts`), the export
 * named `class`. Built and wired by the bus (`IBus.installDevices`), on both threads.
 */
export interface DeviceConfig {
	/** Unique in the machine: names it in the save states. */
	id: string;
	/** As the debugger names it (default: `id`). */
	label?: string;
	class: string; // exported class name
	path: string; // Path relative to src/machines for dynamic import
	/** For the bus: how it wires the device (the //e: its I/O addresses, its IMU ID) and the device's own settings. */
	options?: Dict;
	/** Its panel, as a slot card's (`SlotCardType.panel`). */
	panel?: string;
}

/**
 * A set of native traps (cpu/nativeTraps.ts): a ROM's routines run in JS, loaded by the worker at run time like the
 * devices, off until turned on by its name (`VirtualMachine.setNativeTraps`).
 */
export interface NativeTrapsConfig {
	/** What turns it on or off ("applesoft") */
	name: string;
	/** Its module under machines/, without `.ts`: a `*.traps.ts` ("apple2/native/applesoft.traps") */
	path: string;
	/** The module's export: a function returning the traps, by address (`() => Map<number, NativeTrap>`) */
	export: string;
	/** The traps run only while the bus maps this scope at their address (`IBus.getScope`: "rom"), else the code does */
	scope?: string;
}

/** A device whose class is loaded, given to the bus to build and wire (see `DeviceConfig`). */
export interface LoadedDevice {
	config: DeviceConfig;
	/** What the bus builds it with is the machine's own contract (the //e: `AppleDeviceClass`). */
	Class: new (...args: never[]) => object;
}

/** A text file typed on the machine's keyboard, as if pasted at its prompt (a BASIC listing). */
export interface TypeFileAction {
	kind: "type";
	/** Typed before the file (`NEW\n`) */
	before?: string;
	/** Typed after it (`RUN\n`) */
	after?: string;
}

/**
 * A kind of file the machine takes: dropped on the app, or opened by the MCP's `open_file` (`useFileOpen`). Looked up
 * before the app's own (an .asm listing runs in the console, a disk image goes in the drive): it may take theirs.
 */
export interface FileHandlerConfig {
	/** Its extensions, without the dot, whatever their case ("bas") */
	extensions: string[];
	/** What it is, as the messages name it ("Applesoft BASIC program") */
	label: string;
	action: TypeFileAction;
}

export interface MachineSpeed {
	label: string;
	value: number;
}

export interface MachineConfig {
	name: string;
	speed?: number;
	/**
	 * Run `BRK <cmd>` (cmd $01-$05) as a hypercall (log, add memory region…) instead of a BRK.
	 * Off by default: real software can have those bytes after a BRK.
	 */
	hypercalls?: boolean;
	/**
	 * The profiler's BASIC line: the address of the word holding the line being run (Applesoft's CURLIN, $75), the
	 * cycles grouped by it too. None: by address only.
	 */
	profileLine?: number;
	/**
	 * The profiler's regions: its report sums the cycles of each (`start`-`end`, a 16-bit range, bank 0; the other
	 * banks are `aux`): who the time goes to (the BASIC's interpreter, the firmware, a DOS, the program).
	 */
	profileRegions?: { name: string; start: number; end: number }[];
	/** The real machine's clock in MHz (1 by default), for times computed from cycles (the profiler's). */
	clockMhz?: number;
	memory: MemoryConfig;
	regions?: MemoryRegion[];
	bus: {
		class: string; // exported class name
		path: string; // Path relative to the worker for dynamic import
		payload?: unknown;
		/** What the bus is built with (`new BusClass(memory, options)`), on both threads. */
		options?: BusOptions;
	};
	/** Expansion slots the user can fill (none: the machine has no slots). */
	slots?: SlotsConfig;
	/** The devices the bus installs besides the slot cards, in this order. */
	devices?: DeviceConfig[];
	/** Routines of its ROMs that can run in JS (native traps), off until turned on: see `NativeTrapsConfig`. */
	nativeTraps?: NativeTrapsConfig[];
	video?: VideoConfig;
	disk?: DiskConfig;
	/** The files the machine takes (a BASIC listing): see `FileHandlerConfig` */
	files?: FileHandlerConfig[];
	css?: string[];
	/** The input devices the machine always has (the //e's game port); a card's come with it (`SlotCardType.inputs`). */
	inputs?: MachineInputDevice[];
	speeds?: MachineSpeed[];
	debug?: {
		symbols?: SymbolDict;
		options?: DebugGroup[];
		dataBlocks?: Record<number, Record<string, DataBlock>>;
	};
	routines?: Record<string, string>;
	/**
	 * The machine's own console commands (or aliases: the name of another of them), in a HELP group of their own:
	 * the machine's name. Upper case names; a built-in command's name is not allowed (see machine-commands.ts).
	 */
	commands?: Record<string, CommandDef | string>;
}

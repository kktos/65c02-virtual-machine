import type { Dict } from "@/types/dict.type";
import type { InterruptsState } from "@/types/interrupts.interface";
import type { LoadedDevice } from "@/types/machine.interface";
import type { PanelTarget } from "@/types/panel.interface";
import type { CpuRegisters } from "@/virtualmachine/cpu/cpuRegisters";
import type { NativeTrapSet } from "@/virtualmachine/cpu/nativeTraps";

/**
 * The disk in a drive, live (with the writes made to it): its file, and where its image is in it and its sector
 * order (`DiskImage`). What `getMedia` gives, `setMedia` takes back (the same layout).
 */
export type MediaFile = { data: Uint8Array; start: number; length: number; order: "dos" | "prodos" };

export interface MachineStateSpec {
	id: string;
	label: string;
	type: "led" | "hex" | "text";
	group?: string;
}

/**
 * Defines the interface for the system bus, which connects the CPU to memory and other devices.
 */
export interface IBus {
	/** `cold`: a power-up (the Apple's Ctrl-OpenApple-Reset: the ROM forgets the warm start and boots). */
	reset(cold?: boolean): void;
	tick(deltaCycles: number): void;

	/** Reads an 8-bit value from the specified address. */
	read(address: number, isOpcodeFetch?: boolean): number;

	/** Reads memory directly, bypassing mapping logic if possible. */
	readRaw?(address: number): number;

	/** Writes an 8-bit value to the specified address. */
	write(address: number, value: number): void;
	ioWrite(address: number, value: number, worker: Worker): void;

	/** Loads data into memory, allowing for bank switching or specific hardware handling. */
	load(address: number, data: Uint8Array, bank?: number, tag?: string): void;

	/**
	 * The CPU's interrupt inputs, given once the CPU is set up: `irq` drives the (level-triggered) IRQ line, the
	 * devices ORed by the bus; `nmi` is an NMI edge. For machines whose devices interrupt the CPU.
	 */
	setInterruptLines?(lines: InterruptLines): void;

	/**
	 * Builds and wires the machine's devices (`MachineConfig.devices`, their classes loaded by `loadDevices`), once,
	 * right after the constructor: a separate step as loading them is async.
	 */
	installDevices?(devices: LoadedDevice[]): void;

	/**
	 * Vectored IRQs (an IMU, see docs/IMU.md). IRQ only, never BRK / NMI: called after the pushes, `sp` the SP after
	 * them. The winning ID and its handler, or undefined to fetch $FFFE/F.
	 */
	irqVector?(sp: number): { id: number; address: number } | undefined;
	/** On every RTI, after the opcode fetch, before the pulls: `sp` the SP before them. */
	onRti?(sp: number): void;
	/** The IMU's state for the debugger (no side effects), with what each ID is wired to. Absent: no IMU. */
	getInterrupts?(): InterruptsState;
	/** What the panel of a card or a device shows (its `info()`), null when there is none there. */
	getPanelInfo?(target: PanelTarget): unknown;
	/** An action of a card's or a device's panel (its `action()`); false: none there, or no actions. */
	panelAction?(target: PanelTarget, name: string, value?: unknown): boolean;

	/**
	 * `handler` gets the cycles gone by since its last call (a bus may batch them). `nextEvent`: the cycles from
	 * then until it must be called (it raises an interrupt), Infinity when nothing is coming.
	 */
	registerTickHandler(handler: (cycles: number) => void, nextEvent?: () => number): void;
	unregisterTickHandler(handler: (cycles: number) => void): void;

	search(
		pattern: (number | null)[],
		startAddress: number,
		endAddress: number,
		is7Bit: boolean,
		candidates?: number[][],
	): { address: number; location: string }[];

	/** Optional method to handle keyboard input. */
	pressKey?(key: string, code?: string, ctrl?: boolean, shift?: boolean, alt?: boolean, meta?: boolean): void;

	/** Optional method to handle key release. With no key, all the keys are up (the page lost the focus). */
	releaseKey?(key?: string, code?: string): void;

	/**
	 * Keys typed by software (paste, `type_keys`, the `key` command): queued, and given to the program as it reads
	 * them. Returns how many were queued, and skipped (no key for them).
	 */
	typeText?(text: string): { queued: number; skipped: number };

	/** Holds a key down (the first character of `key`, or a key code), until `holdKey(null)`. */
	holdKey?(key: string | number | null): void;

	/** Empties the typed keys queue. */
	clearKeys?(): void;

	/** Cycles after a key is consumed before the next typed key is given (see AppleKeyboard). */
	setKeyDelay?(cycles: number): void;

	getKeyboardState?(): KeyboardState;

	/**
	 * The inspector's view (memory viewer, hexdump): the byte at a physical address, without side effects. The bank
	 * is in the address (`$1:2000` the Apple's aux RAM), not taken from the banking soft switches; `overrides` pick
	 * the views the address alone doesn't (main or aux for a bank-0 address, language card bank, $Cxxx ROM). I/O
	 * reads what the CPU would, without triggering anything (the Apple's `peekHandlers`).
	 */
	readPhysical?(address: number, overrides?: Dict | string): number;

	/**
	 * The CPU's view: what it would read at `address` now, with the current banking (ALTZP, RAMRD, 80STORE, language
	 * card…), without side effects: no soft switch flipped, no slot ROM switched. For the disassembler's operand
	 * values, expressions, virtual registers.
	 */
	readAsCpu?(address: number): number;

	/** `readPhysical` over `length` bytes. */
	readPhysicalRange?(address: number, length: number, overrides?: Dict | string): Uint8Array;

	/**
	 * The text screen as plain text, one string per row (debug read: no side effects).
	 * Options left out are those of the displayed screen (`getTextMode`) when the bus knows it.
	 */
	getTextScreen?(options?: TextScreenOptions): string[];

	/** Which text screen is displayed, from the video soft switches. */
	getTextMode?(): TextMode;

	/** Writes memory with optional overrides, bypassing side effects if possible. */
	writePhysical?(address: number, value: number, overrides?: Dict): void;

	/** Returns a list of available debug options for the UI. */
	setDebugOverrides?(overrides: Dict): void;

	/** Returns a list of machine state specifications for the UI. */
	getMachineStateSpecs?(): (MachineStateSpec | [MachineStateSpec, MachineStateSpec])[];

	/** Saves the internal state of the bus (e.g., softswitch flags). */
	saveState?(): Dict;

	/**
	 * Everything the bus and its devices hold outside memory (soft switches, counters, cards…), for a save
	 * state: `restoreSnapshot` puts it back. Structured-cloneable; may share immutable data (a disk image).
	 * Live inputs (joystick, paddle positions) are not part of it.
	 */
	snapshot?(): unknown;
	restoreSnapshot?(state: unknown): void;

	setRegistersView?(view: DataView): void;
	/**
	 * The CPU's registers (given by the CPU), for the devices that read or set them during an instruction: while it
	 * runs, the CPU keeps them out of the registers view.
	 */
	setCpuRegisters?(registers: CpuRegisters): void;

	/** Routines of its ROMs that can run in JS (native traps, off until turned on): see cpu/nativeTraps.ts. */
	nativeTraps?(): NativeTrapSet[];
	syncState?(): void;
	syncStateFromBuffer?(view: DataView): Dict;
	prepareWorkerPayloads?(): Promise<{ video?: unknown; bus?: unknown }>;

	/** Inserts media (disk, tape, etc.) into the machine. Metadata can specify drive/slot. */
	insertMedia?(data: Uint8Array, metadata?: Dict): void;

	/** Removes the media inserted with the same metadata (drive/slot). */
	ejectMedia?(metadata?: Dict): void;

	/** The disk in the drive (metadata: drive/slot) as it is now; null: no disk. */
	getMedia?(metadata?: Dict): MediaFile | null;

	/** New bytes for the disk in the drive (changed from `getMedia`'s): saved as its writes are. False: no disk. */
	setMedia?(data: Uint8Array, metadata?: Dict): boolean;

	initAudio?(sampleRate: number): void;
	enableAudio?(isEnabled: boolean): void;
	/** The CPU clock in MHz (0: "Max"), for what runs at the pace of the cycles (e.g. the sound). */
	setClockSpeed?(mhz: number): void;
	/** At "Max": the CPU's clock measured, in MHz, for what keeps a real pace whatever the CPU's (e.g. a VBL). */
	setMeasuredClock?(mhz: number): void;

	/** Returns the memory scope (e.g., "main", "aux", "rom", "lc_bank1") for the given address based on current state. */
	getScope?(address: number): string;
	/** Returns the possible memory scopes. */
	getScopes?(): string[];

	/** Returns the memory bank for address using MMU rules */
	getBank?(address: number): number;
}

/**
 * The keyboard: typed keys waiting, the key held (code), the delay between typed keys (cycles), the latch (the last
 * key, 7 bits) and its strobe, and whether a key is down (the //e's AKD).
 */
export type KeyboardState = {
	queued: number;
	held: number | null;
	delay: number;
	latch: number;
	strobe: boolean;
	keyDown: boolean;
};

/** The CPU's interrupt inputs (see `IBus.setInterruptLines`). */
export type InterruptLines = { irq(active: boolean): void; nmi(): void };

/** Which text screen `getTextScreen` reads. */
export type TextScreenOptions = { page?: 1 | 2; cols?: 40 | 80; altCharset?: boolean };

/**
 * The displayed text screen. `shown`: "full" in text mode, "mixed" when graphics leave only the
 * last 4 rows of text, "hidden" in full-screen graphics.
 */
export type TextMode = { page: 1 | 2; cols: 40 | 80; shown: "full" | "mixed" | "hidden" };

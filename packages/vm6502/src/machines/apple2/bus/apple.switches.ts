// biome-ignore-all lint/suspicious/noAssignInExpressions: compactness

import type { AppleBus } from "../apple.bus";
import { FIRST_AUX_BANK } from "../shared-memory.consts";
import * as SoftSwitches from "./softswitches.consts";

// Cycles per paddle unit
const PADDLE_TIMEOUT_MULTIPLIER = 11.18;
/** The slot whose I/O space holds the IMU's registers ($C0B0-$C0B7). */
const IMU_SLOT = 3;
/** In that space, from here ($C0B8-$C0BF): free for a device (conf/devices.conf.ts: the timer). */
const IMU_SIZE = 8;

export function installSoftSwitches(bus: AppleBus) {
	const readHandlers: Array<() => number> = Array.from({ length: 256 });
	const writeHandlers: Array<(val: number) => void> = Array.from({ length: 256 });
	// What a read would return, without its side effects (readPhysical / readAsCpu): 0 where reading is the action
	// (a toggle, the strobe, a card's data port), the value where reading only reads (`onPureRead`)
	const peekHandlers: Array<() => number> = Array.from({ length: 256 }, () => () => 0);

	// Initialize with default no-op/error handlers
	readHandlers.fill(() => 0);
	readHandlers.forEach((_, index, handlers) => {
		handlers[index] = () => {
			console.warn(`I/O READ: $C0${index.toString(16).padStart(2, "0")}`);
			return 0;
		};
	});
	writeHandlers.fill(() => {});
	writeHandlers.forEach((_, index, handlers) => {
		handlers[index] = (val: number) => {
			console.warn(`I/O WRITE: $C0${index.toString(16).padStart(2, "0")}: ${val.toString(16).padStart(2, "0")}`);
		};
	});

	/** A read that may act (flip a switch, clear a latch…): a peek there gives 0. */
	const onRead = (address: number, handler: () => number) => (readHandlers[address & 0xff] = handler);
	/** A read that only reads: a peek gives the same value. */
	const onPureRead = (address: number, handler: () => number) => {
		readHandlers[address & 0xff] = handler;
		peekHandlers[address & 0xff] = handler;
	};
	const onWrite = (address: number, handler: (val: number) => void) => (writeHandlers[address & 0xff] = handler);
	const onAccess = (address: number, handler: () => void) => {
		onRead(address, () => {
			handler();
			return 0;
		});
		onWrite(address, () => handler());
	};
	const warnOnAccess = (name: string, address: number, isSilent: boolean) => {
		if (isSilent) {
			onRead(address, () => 0);
			onWrite(address, () => {});
		} else {
			onRead(address, () => {
				console.warn(`I/O READ: ${name} $${address.toString(16).padStart(4, "0")}`);
				return 0;
			});
			onWrite(address, (val: number) =>
				console.warn(
					`I/O WRITE: ${name} $${address.toString(16).padStart(4, "0")}: ${val.toString(16).padStart(2, "0")}`,
				),
			);
		}
	};

	// --- Accelerator Cards ---
	warnOnAccess("TRANSWARP", SoftSwitches.TRANSWARP, true);
	warnOnAccess("FASTCHIP", SoftSwitches.FASTCHIP_6A, true);
	warnOnAccess("FASTCHIP", SoftSwitches.FASTCHIP_6B, true);
	warnOnAccess("FASTCHIP", SoftSwitches.FASTCHIP_6D, true);
	warnOnAccess("FASTCHIP", SoftSwitches.FASTCHIP_6E, true);
	warnOnAccess("FASTCHIP", SoftSwitches.FASTCHIP_6F, true);
	warnOnAccess("ZIPCHIP", SoftSwitches.ZIPCHIP_5A, true);
	warnOnAccess("ZIPCHIP", SoftSwitches.ZIPCHIP_5B, true);
	warnOnAccess("ZIPCHIP", SoftSwitches.ZIPCHIP_5C, true);
	warnOnAccess("ZIPCHIP", SoftSwitches.ZIPCHIP_5D, true);
	warnOnAccess("ZIPCHIP", SoftSwitches.ZIPCHIP_5E, true);
	warnOnAccess("ZIPCHIP", SoftSwitches.ZIPCHIP_5F, true);

	// --- Keyboard ---
	// A device (devices/keyboard.device.ts) takes over $C000-$C00F reads and $C010. Without one: nothing typed.
	for (let addr = SoftSwitches.KBD; addr <= SoftSwitches.KBDSTRB; addr++) onPureRead(addr, () => 0);
	onWrite(SoftSwitches.KBDSTRB, () => {});

	// The //e's status reads ($C011-$C01F): the flag in bit 7, the keyboard latch in bits 0-6 (the strobe untouched)
	const flagWithLatch = (isOn: boolean) => (isOn ? 0x80 : 0x00) | (bus.keyboard?.latch ?? 0);

	// --- Annunciator for Double Res Video ---
	onAccess(SoftSwitches.SETAN3, () => {
		bus.dblRes = false;
		/*
			src : https://mirrors.apple2.org.za/ftp.apple.asimov.net/documentation/hardware/video/Video-7%20RGB-SL7.pdf
			src : https://www.fenarinarsa.com/?p=1440#Les_modes_DHGR_des_cartes_RGB_Apple_Video-7_Chat_Mauve_EVEFelineIIc

			the whole mechanism is quite simple:
			  there is a hidden 2-bit register in the card and to set the bits, we need to do a sequence of CLRAN3/SETAN3 (which will push a bit to the hidden register).
			  As this is a 2-bit register, we need 2 sequences of CLRAN3/SETAN3.
			  The value of the bit to push is set with COL80ON:0/COL80OFF:1.
			  The first push is bit 0, the second is bit 1.
			  Here are the modes:
			  	<hidden bit> : <mode>
				00 : 140x192 colours
				01 : 160x192 colours
				10 : mixed 140x192 colours / 560x192 b&w
				11 : 560x192 b&w
		*/
		if (bus.video7SeqState === 1) {
			// Sequence complete, push the bit
			if (bus.video7NextBit === 0) {
				// This is the first push, for bit 0.
				bus.video7Register = (bus.video7Register & 0b10) | (bus.col80 ? 0x00 : 0x01); //bus.video7BitToPush;
				bus.video7NextBit = 1; // Next push will be for bit 1.
			} else {
				// This is the second push, for bit 1.
				bus.video7Register = (bus.video7Register & 0b01) | ((bus.col80 ? 0x00 : 0x01) << 1); //(bus.video7BitToPush << 1);
				bus.video7NextBit = 0; // Reset for the next 2-bit sequence.
			}
		}
		// Any access to SETAN3 resets the sequence state, regardless of whether it completed a sequence.
		bus.video7SeqState = 0;
	});
	onAccess(SoftSwitches.CLRAN3, () => {
		bus.dblRes = true;
		// CLRAN3 always starts the sequence.
		bus.video7SeqState = 1;
	});

	// --- Video State Reads ---
	onPureRead(SoftSwitches.STORE80, () => flagWithLatch(bus.store80));
	onPureRead(SoftSwitches.COL80, () => flagWithLatch(bus.col80));
	onPureRead(SoftSwitches.ALTCHARSET, () => flagWithLatch(bus.altChar));
	onPureRead(SoftSwitches.TEXT, () => flagWithLatch(bus.text));
	onPureRead(SoftSwitches.MIXED, () => flagWithLatch(bus.mixed));
	onPureRead(SoftSwitches.PAGE2, () => flagWithLatch(bus.page2));
	onPureRead(SoftSwitches.HIRES, () => flagWithLatch(bus.hires));
	onPureRead(SoftSwitches.TBCOLOR, () => bus.tbColor);
	onPureRead(SoftSwitches.CLOCKCTL, () => bus.brdrColor);

	// The //e's: bit 7 clear in the VBL (the IIc's and the IIgs's the other way)
	onPureRead(SoftSwitches.RDVBLBAR, () => flagWithLatch(!bus.inVbl));

	// --- Video State Writes ---
	onWrite(SoftSwitches.STORE80OFF, () => (bus.store80 = false));
	onWrite(SoftSwitches.STORE80ON, () => (bus.store80 = true));
	onWrite(SoftSwitches.COL80OFF, () => (bus.col80 = false));
	onWrite(SoftSwitches.COL80ON, () => (bus.col80 = true));
	onWrite(SoftSwitches.ALTCHARSETOFF, () => (bus.altChar = false));
	onWrite(SoftSwitches.ALTCHARSETON, () => (bus.altChar = true));
	onWrite(SoftSwitches.TBCOLOR, (v) => (bus.tbColor = v));
	onWrite(SoftSwitches.CLOCKCTL, (v) => (bus.brdrColor = v));

	// R/W switches that trigger state changes
	// The mode switches, seen by the cards too (ISlotCard.videoSwitch); not MIXED, nor PAGE2 (with 80STORE, aux memory)
	const videoSwitch = (address: number, handler: () => void) =>
		onAccess(address, () => {
			handler();
			for (const card of bus.slots) card?.videoSwitch?.(address);
		});
	videoSwitch(SoftSwitches.TEXTOFF, () => (bus.text = false));
	videoSwitch(SoftSwitches.TEXTON, () => (bus.text = true));
	onAccess(SoftSwitches.MIXEDOFF, () => (bus.mixed = false));
	onAccess(SoftSwitches.MIXEDON, () => (bus.mixed = true));
	onAccess(SoftSwitches.PAGE2OFF, () => (bus.page2 = false));
	onAccess(SoftSwitches.PAGE2ON, () => (bus.page2 = true));
	videoSwitch(SoftSwitches.HIRESOFF, () => (bus.hires = false));
	videoSwitch(SoftSwitches.HIRESON, () => (bus.hires = true));

	// --- Memory Management ---
	onPureRead(SoftSwitches.RAMRD, () => flagWithLatch(bus.ramRdAux));
	onPureRead(SoftSwitches.RAMWRT, () => flagWithLatch(bus.ramWrAux));
	onPureRead(SoftSwitches.ALTZP, () => flagWithLatch(bus.altZp));
	onPureRead(SoftSwitches.INTCXROM, () => flagWithLatch(bus.intCxRom));
	onPureRead(SoftSwitches.SLOTC3ROM, () => flagWithLatch(bus.slotC3Rom));
	onPureRead(SoftSwitches.RDLCBNK2, () => flagWithLatch(bus.lcBank2));
	onPureRead(SoftSwitches.RDLCRAM, () => flagWithLatch(bus.lcReadRam));

	onWrite(SoftSwitches.RAMRDOFF, () => (bus.ramRdAux = false));
	onWrite(SoftSwitches.RAMRDON, () => (bus.ramRdAux = true));
	onWrite(SoftSwitches.RAMWRTOFF, () => (bus.ramWrAux = false));
	onWrite(SoftSwitches.RAMWRTON, () => (bus.ramWrAux = true));
	onWrite(SoftSwitches.ALTZPOFF, () => (bus.altZp = false));
	onWrite(SoftSwitches.ALTZPON, () => (bus.altZp = true));
	onWrite(SoftSwitches.INTCXROMOFF, () => (bus.intCxRom = false));
	onWrite(SoftSwitches.INTCXROMON, () => (bus.intCxRom = true));
	onWrite(SoftSwitches.SLOTC3ROMOFF, () => (bus.slotC3Rom = false));
	onWrite(SoftSwitches.SLOTC3ROMON, () => (bus.slotC3Rom = true));

	// --- Memory Bank Selection ---
	// The RamWorks card's banks count from 0, the linear banks from 1 (0 is main)
	onWrite(SoftSwitches.BANKSEL, (v) => bus.selectAuxBank(v + FIRST_AUX_BANK));
	onPureRead(SoftSwitches.BANKSEL, () => bus.auxMemBank - FIRST_AUX_BANK);

	// --- Game I/O ---
	onPureRead(SoftSwitches.PB0, () => (bus.pb0 ? 0x80 : 0x00));
	onPureRead(SoftSwitches.PB1, () => (bus.pb1 ? 0x80 : 0x00));
	onPureRead(SoftSwitches.PB2, () => (bus.joy_pb2 ? 0x80 : 0x00));
	onPureRead(SoftSwitches.PB3, () => (bus.joy_pb3 ? 0x80 : 0x00));

	onAccess(SoftSwitches.PTRIG, () => {
		bus.paddleTimers[0] = bus.totalCycles + (bus.paddleValues[0] as number) * PADDLE_TIMEOUT_MULTIPLIER;
		bus.paddleTimers[1] = bus.totalCycles + (bus.paddleValues[1] as number) * PADDLE_TIMEOUT_MULTIPLIER;
		bus.paddleTimers[2] = bus.totalCycles + (bus.paddleValues[2] as number) * PADDLE_TIMEOUT_MULTIPLIER;
		bus.paddleTimers[3] = bus.totalCycles + (bus.paddleValues[3] as number) * PADDLE_TIMEOUT_MULTIPLIER;
	});
	onPureRead(SoftSwitches.PADDL0, () => (bus.totalCycles < bus.paddleTimers[0] ? 0x80 : 0x00));
	onPureRead(SoftSwitches.PADDL1, () => (bus.totalCycles < bus.paddleTimers[1] ? 0x80 : 0x00));
	onPureRead(SoftSwitches.PADDL2, () => (bus.totalCycles < bus.paddleTimers[2] ? 0x80 : 0x00));
	onPureRead(SoftSwitches.PADDL3, () => (bus.totalCycles < bus.paddleTimers[3] ? 0x80 : 0x00));

	// --- Speaker ---
	onAccess(SoftSwitches.SPEAKER, () => bus.speaker.toggle());

	// --- Language Card ($C080-$C08F) ---
	for (let addr = 0xc080; addr <= 0xc08f; addr++) {
		onRead(addr, () => {
			updateLcState(bus, addr);
			return 0;
		});
		onWrite(addr, () => updateLcState(bus, addr));
	}

	// --- Slot I/O ($C090-$C0FF) ---
	for (let addr = 0xc090; addr <= 0xc0ff; addr++) {
		const slot = ((addr >> 4) & 0x0f) - 8;
		const offset = addr & 0x0f;
		if (slot === IMU_SLOT) {
			// Slot 3's I/O (no card in slot 3, see docs/IMU.md): the IMU's registers, then nothing until a device takes it
			if (offset < IMU_SIZE) {
				onPureRead(addr, () => bus.imu.read(offset));
				onWrite(addr, (v) => bus.imu.write(offset, v));
			} else {
				onPureRead(addr, () => 0);
				onWrite(addr, () => {});
			}
			continue;
		}
		onRead(addr, () => bus.slots[slot]?.readIo(offset) ?? 0);
		peekHandlers[addr & 0xff] = () => bus.slots[slot]?.peekIo?.(offset) ?? 0;
		onWrite(addr, (v) => bus.slots[slot]?.writeIo(offset, v));
	}

	return { readHandlers, writeHandlers, peekHandlers };
}

function updateLcState(bus: AppleBus, address: number) {
	const bit0 = (address & 0b0001) !== 0; // 0=Read RAM/ROM, 1=Write RAM (maybe)
	const bit1 = (address & 0b0010) !== 0; // 0=Read RAM/ROM, 1=Read ROM
	const bit3 = (address & 0b1000) !== 0; // 0=Bank 2, 1=Bank 1

	bus.lcBank2 = !bit3;
	bus.lcReadRam = bit0 === bit1;

	// Write Enable Logic:
	if (!bit0) {
		bus.lcWriteRam = false;
		bus.lcPreWriteCount = 0;
	} else {
		bus.lcPreWriteCount++;
		if (bus.lcPreWriteCount > 1) {
			bus.lcWriteRam = true;
			bus.lcPreWriteCount = 0;
		}
	}

	// let state = `${bus.lcReadRam ? "READ RAM" : "READ ROM"}`;
	// if (bus.lcReadRam) state += ` ${bus.lcBank2 ? "BANK2" : "BANK1"}`;
	// state += `${bus.lcWriteRam ? " WRITE RAM" : ""}`;
	// const flags = address & 0xff;
	// console.log(flags.toString(16).toUpperCase(), (flags & 0xf).toString(2).padStart(4, "0"), state);
}

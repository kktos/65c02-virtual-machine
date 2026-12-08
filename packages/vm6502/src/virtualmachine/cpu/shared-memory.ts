import type { EmulatorRegisters } from "@/types/emulatorstate.interface";

/**
 * Defines the layout of the SharedArrayBuffer used for communication
 * between the main thread (UI) and the CPU worker.
 */

// --- Register Offsets (in bytes) ---
// We will use DataView to handle mixed data types (8-bit and 16-bit).
export const REG_A_OFFSET = 0; // 8-bit Accumulator
export const REG_X_OFFSET = 1; // 8-bit X Register
export const REG_Y_OFFSET = 2; // 8-bit Y Register
export const REG_SP_OFFSET = 3; // 8-bit Stack Pointer

// Status flags are packed into a single byte. Each bit represents a flag.
export const REG_STATUS_OFFSET = 4; // 8-bit Status Register (P)
export const FLAG_N_MASK = 0b1000_0000; // Negative
export const FLAG_V_MASK = 0b0100_0000; // Overflow
export const FLAG_5_MASK = 0b0010_0000; // Break
export const FLAG_B_MASK = 0b0001_0000; // Break

export const FLAG_D_MASK = 0b0000_1000; // Decimal
export const FLAG_I_MASK = 0b0000_0100; // Interrupt Disable
export const FLAG_Z_MASK = 0b0000_0010; // Zero
export const FLAG_C_MASK = 0b0000_0001; // Carry

export const REG_PC_OFFSET = 6; // 16-bit Program Counter (using 2 bytes)

// --- Cycles run since power-on (Float64): the console's CYCLES. The CPU's while it runs, as the registers. ---
export const REG_CYCLES_OFFSET = 8;

// --- Machine Speed - Uses 8 bytes (Float64). ---
export const REG_SPEED_OFFSET = 24; // Offset in shared memory to store the computed speed.

// --- Machine State ---
// This section is for machine-specific state flags that need to be synced with the UI.
export const MACHINE_STATE_OFFSET1 = 32; // Start of machine state flags. Using 3 bytes for Apple II.
export const MACHINE_STATE_OFFSET2 = 33;
export const MACHINE_STATE_OFFSET3 = 34;
export const REG_TBCOLOR_OFFSET = 35; // Text/Background color (IIgs)
export const REG_BORDERCOLOR_OFFSET = 36; // Border color (IIgs)
export const REG_BANKSEL_OFFSET = 37; // Bank Sel

// --- Input State ---
// A generic block for analog and digital inputs (e.g., joysticks, paddles, gamepads)
export const INPUT_STATE_OFFSET = 40;
export const MAX_ANALOG_INPUTS = 4;
export const MAX_DIGITAL_INPUTS = 16;

// Layout:
// INPUT_STATE_OFFSET+0:  analog 0 (Float32, -1.0 to 1.0)
// INPUT_STATE_OFFSET+4:  analog 1 (Float32, -1.0 to 1.0)
// INPUT_STATE_OFFSET+8:  analog 2 (Float32, -1.0 to 1.0)
// INPUT_STATE_OFFSET+12: analog 3 (Float32, -1.0 to 1.0)
export const INPUT_ANALOG_0_OFFSET = INPUT_STATE_OFFSET + 0;
export const INPUT_ANALOG_1_OFFSET = INPUT_STATE_OFFSET + 4;
export const INPUT_DIGITAL_OFFSET = INPUT_STATE_OFFSET + 16; // 2 bytes for buttons (16 bits)

// --- Stack Metadata ---
export const STACK_METADATA_OFFSET = 256; // 256 bytes for stack metadata

// --- Memory Section ---
// We'll leave some space for future expansion of the register/status section.
export const MEMORY_OFFSET = 512; // Main memory starts at byte 512 (256 regs + 256 stack meta)

/** The CPU registers as the shared registers view holds them now. */
export const readRegisters = (view: DataView): EmulatorRegisters => {
	const P = view.getUint8(REG_STATUS_OFFSET);
	return {
		A: view.getUint8(REG_A_OFFSET),
		X: view.getUint8(REG_X_OFFSET),
		Y: view.getUint8(REG_Y_OFFSET),
		PC: view.getUint16(REG_PC_OFFSET, true),
		SP: view.getUint8(REG_SP_OFFSET),
		P,
		C: (P & FLAG_C_MASK) !== 0,
		Z: (P & FLAG_Z_MASK) !== 0,
		I: (P & FLAG_I_MASK) !== 0,
		D: (P & FLAG_D_MASK) !== 0,
		B: (P & FLAG_B_MASK) !== 0,
		V: (P & FLAG_V_MASK) !== 0,
		N: (P & FLAG_N_MASK) !== 0,
	};
};

/** The P bit of each flag `writeRegister` sets alone. */
const FLAG_MASKS = {
	N: FLAG_N_MASK,
	V: FLAG_V_MASK,
	B: FLAG_B_MASK,
	D: FLAG_D_MASK,
	I: FLAG_I_MASK,
	Z: FLAG_Z_MASK,
	C: FLAG_C_MASK,
} as const;

/**
 * Writes one register (or one flag: non-zero sets it) into the shared registers view. `P` writes the whole status
 * byte but B and bit 5 (not real flags), which stay as they are.
 */
export const writeRegister = (view: DataView, reg: keyof EmulatorRegisters, value: number) => {
	switch (reg) {
		case "A":
			view.setUint8(REG_A_OFFSET, value);
			break;
		case "X":
			view.setUint8(REG_X_OFFSET, value);
			break;
		case "Y":
			view.setUint8(REG_Y_OFFSET, value);
			break;
		case "SP":
			view.setUint8(REG_SP_OFFSET, value);
			break;
		case "PC":
			view.setUint16(REG_PC_OFFSET, value, true);
			break;
		case "P": {
			const keep = FLAG_B_MASK | FLAG_5_MASK;
			const status = view.getUint8(REG_STATUS_OFFSET);
			view.setUint8(REG_STATUS_OFFSET, (value & ~keep) | (status & keep));
			break;
		}
		default: {
			// B is not a real flag, but toggling it is allowed for debugging
			const mask = FLAG_MASKS[reg];
			const status = view.getUint8(REG_STATUS_OFFSET);
			view.setUint8(REG_STATUS_OFFSET, value ? status | mask : status & ~mask);
		}
	}
};

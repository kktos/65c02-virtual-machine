export const SCREEN = 0x8000; // 1K, mirrored up to $8FFF
export const SCREEN_COLS = 40;
export const SCREEN_ROWS = 25;

// The 2K character ROM sits outside the CPU's 64K address space in the shared memory buffer.
export const CHARGEN = 0x10000;
export const PET_MEMORY_SIZE = CHARGEN + 0x800;

/** Shared state byte (MACHINE_STATE_OFFSET1): the character set the VIA's CA2 selects. */
export const PET_LOWERCASE_MASK = 0x01;

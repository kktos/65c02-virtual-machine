// What a file given to the app is for (dropped on it, or the MCP's open_file): by its extension, the machine's own
// kinds of files first (MachineConfig.files: a BASIC listing typed at its prompt), then its cards' (SlotCardType.files:
// a MOD to the sound card), then the app's: a mini-assembler listing (.asm) runs in the console, a disk image goes in
// the drive. The doing is useFileOpen's.

import type { CardFileHandler, FileHandlerConfig, TypeFileAction } from "@/types/machine.interface";
import { isAsmFileName } from "./asm-listing.utils";

export type FileRoute =
	| { kind: "machine"; handler: FileHandlerConfig }
	| { kind: "card"; slot: number; handler: CardFileHandler }
	| { kind: "asm" }
	| { kind: "disk" };

/** A card's kind of file, and the slot of the card (VirtualMachine.cardFiles) */
export type CardFile = { slot: number; handler: CardFileHandler };

const takes = (extensions: string[], ext: string) => extensions.some((e) => e.toLowerCase() === ext);

/** The extension, lower case, without the dot ("" for none) */
export const extensionOf = (name: string) => /\.([^./\\]+)$/.exec(name)?.[1]?.toLowerCase() ?? "";

/** `diskExtensions`: the drive's images (".po", ".2mg"…), none if the machine has no drive; `cardFiles`: its cards' */
export function routeFile(
	name: string,
	files: FileHandlerConfig[] = [],
	diskExtensions: string[] = [],
	cardFiles: CardFile[] = [],
): FileRoute | undefined {
	const ext = extensionOf(name);
	const handler = ext ? files.find((h) => takes(h.extensions, ext)) : undefined;
	if (handler) return { kind: "machine", handler };
	const card = ext ? cardFiles.find((c) => takes(c.handler.extensions, ext)) : undefined;
	if (card) return { kind: "card", ...card };
	if (isAsmFileName(name)) return { kind: "asm" };
	const lower = name.toLowerCase();
	if (diskExtensions.some((e) => lower.endsWith(e.toLowerCase()))) return { kind: "disk" };
	return undefined;
}

/** The extensions taken (".bas", ".asm", ".po"…), for the message of a file that isn't */
export function acceptedExtensions(
	files: FileHandlerConfig[] = [],
	diskExtensions: string[] = [],
	cardFiles: CardFile[] = [],
) {
	const dotted = (extensions: string[]) => extensions.map((e) => `.${e.toLowerCase()}`);
	const exts = [
		...files.flatMap((h) => dotted(h.extensions)),
		...cardFiles.flatMap((c) => dotted(c.handler.extensions)),
		".asm",
		...diskExtensions,
	];
	return [...new Set(exts)];
}

/** The keys to type: `before`, the file (a BOM dropped, its lines ending in one new line), `after` */
export function typedFileText(action: TypeFileAction, text: string) {
	const body = text.replace(/^﻿/, "").replace(/\r\n?/g, "\n").replace(/\n*$/, "");
	return `${action.before ?? ""}${body ? `${body}\n` : ""}${action.after ?? ""}`;
}

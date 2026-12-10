// A file written to a disk through its format's writer (`OpenedDisk.target`, `OpenedDisk.edit`), whatever the
// format: where it goes (a path on the disk), its name, its type and aux type (given, from a CiderPress-style
// name `NAME#fc0801`, or from the extension), replacing one with the same name. No DOM, no Vue: the MCP's
// `send_file` runs it inside `writeLibraryDisk` (the disk manager), on the bytes of the disk.

import type { DiskFileCopy, OpenedDisk } from "./diskFormat.type";

/** CiderPress-style file name `NAME#TTAAAA`: ProDOS type, aux type (a `.ext` after it is dropped) */
export function parseCiderName(name: string): { name: string; fileType: number; auxType: number } | null {
	const m = name.match(/^(.+)#([0-9a-f]{2})([0-9a-f]{4})(?:\.[^.#]*)?$/i);
	return m
		? {
				name: m[1] as string,
				fileType: Number.parseInt(m[2] as string, 16),
				auxType: Number.parseInt(m[3] as string, 16),
			}
		: null;
}

/**
 * Where a path on the disk goes: the directory (one of the format's `target.dirs()`, by id) and the file's name.
 * `to`: `/VOL/DIR/NAME`, or relative to the root (`DIR/NAME`, `NAME`); a directory (a trailing `/`, or a path that
 * is one) keeps `name`, the host file's; none: the root. Case doesn't matter, the ids' case is the disk's.
 */
export function resolveDiskPath(
	dirs: { id: string }[],
	rootId: string,
	to: string | undefined,
	name: string,
): { dirId: string; name: string } {
	const wanted = (to ?? "").trim();
	if (!wanted) return { dirId: rootId, name };
	const findDir = (id: string) => dirs.find((d) => d.id.toUpperCase() === id.toUpperCase().replace(/\/+$/, ""))?.id;
	const asDir = wanted.endsWith("/");
	const clean = wanted.replace(/\/+$/, "");
	// absolute (the volume's name first), else from the root
	const candidates = [clean, `${rootId}/${clean.replace(/^\/+/, "")}`];
	for (const path of candidates) {
		const dir = findDir(path);
		if (dir) return { dirId: dir, name };
		if (asDir) continue;
		const at = path.lastIndexOf("/");
		const parent = at > 0 ? findDir(path.slice(0, at)) : undefined;
		if (parent) return { dirId: parent, name: path.slice(at + 1) };
	}
	throw new Error(`No directory for '${wanted}' (the disk's: ${dirs.map((d) => d.id).join(", ")})`);
}

export type DiskFileSpec = {
	data: Uint8Array;
	/** The file's name on the computer: the name on the disk when `to` gives none, its type and aux type (`#`) */
	hostName: string;
	to?: string;
	fileType?: number;
	auxType?: number;
	locked?: boolean;
	/** One with the same name is deleted first */
	replace?: boolean;
};

export type DiskFileWritten = { to: string; fileType: number; auxType: number; length: number; replaced: boolean };

/**
 * Writes a file on a disk. `open` opens the disk's bytes again each time (a format reads its directories when it
 * opens). Throws why not: a format that writes nothing (its `readOnlyReason`), no such directory, the name taken
 * (without `replace`), no room.
 */
export function writeDiskFile(open: () => OpenedDisk | null, spec: DiskFileSpec): DiskFileWritten {
	const disk = open();
	if (!disk) throw new Error("Not a disk this machine reads");
	const target = disk.target;
	if (!target) throw new Error(disk.readOnlyReason ?? "Files can't be written to this disk");

	const cider = parseCiderName(spec.hostName);
	const base = cider?.name ?? spec.hostName;
	const guess = target.typeFor(base);
	const fileType = spec.fileType ?? cider?.fileType ?? guess.fileType;
	const auxType = spec.auxType ?? cider?.auxType ?? guess.auxType;

	const path = resolveDiskPath(target.dirs(), disk.root?.id ?? "", spec.to, base);
	const name = target.fileName(path.name);

	let replaced = false;
	if (spec.replace) {
		const id = `${path.dirId}/${name}`;
		const edit = disk.edit;
		if (edit?.info(id)) {
			edit.remove(id);
			replaced = true;
		}
	}

	// Opened again: the removal changed the directory
	const writer = (replaced ? open() : disk)?.target;
	if (!writer) throw new Error("Files can't be written to this disk");
	const copy: DiskFileCopy = {
		name,
		data: writer.importData(spec.data, fileType),
		fileType,
		auxType,
		locked: spec.locked === true,
	};
	const [result] = writer.addFiles(path.dirId, [copy]);
	if (!result || result.error) throw new Error(result?.error ?? `${name}: not written`);
	return { to: result.to ?? `${path.dirId}/${name}`, fileType, auxType, length: copy.data.length, replaced };
}

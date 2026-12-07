// Which of the disk editor's viewers are shown, and the one shown: the machine's (its config's `disk.viewers`),
// those the file fits (`DiskFile.viewers`, its format says by its type), the hex dump always. A pick holds while
// the viewer the files prefer stays the same: a BASIC program's listing picked away to the hex dump stays the hex
// dump for the next program, a picture opens in its HGR view.

export const HEX_VIEWER = "hex";

/** A viewer, as far as picking one goes. fileOnly: for a file's bytes, not raw sectors / blocks (a listing). */
export type ViewerChoice = { id: string; fileOnly?: boolean };

/** The viewer picked, and the one preferred then */
export type ViewerPick = { id: string; over: string };

/**
 * The viewers shown, in the machine's order (`machine`: the hex dump first), and the one preferred: the first of
 * `fit` there, else the hex dump. fit null: any of them, the hex dump preferred. raw: sectors / blocks shown, no
 * viewer of a file's bytes.
 */
export function shownViewers<T extends ViewerChoice>(machine: T[], fit: readonly string[] | null, raw: boolean) {
	const list = machine.filter((v) => v.id === HEX_VIEWER || ((!fit || fit.includes(v.id)) && !(raw && v.fileOnly)));
	const hex = list.find((v) => v.id === HEX_VIEWER) ?? (list[0] as T);
	const preferred = fit?.flatMap((id) => (id === HEX_VIEWER ? [] : list.filter((v) => v.id === id)))[0] ?? hex;
	return { list, preferred };
}

/** The viewer shown: the one picked if it's shown and the same one is preferred as when it was picked */
export const currentViewer = <T extends ViewerChoice>(list: T[], preferred: T, pick: ViewerPick): T =>
	(pick.over === preferred.id && list.find((v) => v.id === pick.id)) || preferred;

import { clamp } from "./trackPointer";

export interface Rect {
	x: number;
	y: number;
	width: number;
	height: number;
}

/** The area two rectangles share (0 when they don't touch) */
const overlap = (a: Rect, b: Rect) => {
	const w = Math.min(a.x + a.width, b.x + b.width) - Math.max(a.x, b.x);
	const h = Math.min(a.y + a.height, b.y + b.height) - Math.max(a.y, b.y);
	return w > 0 && h > 0 ? w * h : 0;
};

/**
 * Where to put a box of `size`, near `from`, on a screen of `screen` size, hiding as little of `others` as it can:
 * `from` itself when it hides nothing. The spots tried: `from`, the screen's edges, and against each other box's
 * sides; the one hiding the least wins, the nearest to `from` among equals.
 */
export const freeSpot = (
	from: { x: number; y: number },
	size: { width: number; height: number },
	screen: { width: number; height: number },
	others: Rect[],
) => {
	const covered = (x: number, y: number) => others.reduce((sum, other) => sum + overlap({ x, y, ...size }, other), 0);
	if (covered(from.x, from.y) === 0) return from;

	const maxX = screen.width - size.width;
	const maxY = screen.height - size.height;
	const xs = new Set([from.x, 0, maxX, ...others.flatMap((o) => [o.x - size.width, o.x + o.width])]);
	const ys = new Set([from.y, 0, maxY, ...others.flatMap((o) => [o.y - size.height, o.y + o.height])]);

	let best = { ...from, area: covered(from.x, from.y), distance: 0 };
	for (const rawX of xs) {
		const x = clamp(rawX, 0, maxX);
		for (const rawY of ys) {
			const y = clamp(rawY, 0, maxY);
			const area = covered(x, y);
			const distance = Math.hypot(x - from.x, y - from.y);
			if (area < best.area || (area === best.area && distance < best.distance)) best = { x, y, area, distance };
		}
	}
	return { x: best.x, y: best.y };
};

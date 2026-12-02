/**
 * Pointer handling for the page's large drag surfaces (the δ strip, the ball, the ruler of sheet 6,
 * the cuts of sheet 5). Their CSS is `touch-action: pan-y`, so on a touch screen a vertical swipe
 * that starts on them scrolls the page, as it does anywhere else.
 *
 * A mouse or a pen acts at once, on press. A touch waits: once it has moved SLOP px and more across
 * than down, it is a drag and acts (the pointer is captured); a lift that never moved that far is a
 * tap and acts once, where it lifted; anything else is a scroll and is left to the browser, which
 * cancels the pointer. Small grab handles (44 px, drawn smaller) are not surfaces: they keep
 * `touch-action: none` and take a drag in every direction.
 */
export const SLOP = 8;

export type DragHandlers = {
	onpointerdown: (e: PointerEvent) => void;
	onpointermove: (e: PointerEvent) => void;
	onpointerup: (e: PointerEvent) => void;
	onpointercancel: (e: PointerEvent) => void;
};

/**
 * `start(e)` decides whether the press grabs anything (false: ignore it); `move(e)` acts at a
 * position; `end()` lets go. For a touch, `start` and the first `move` run when the drag is
 * recognised (or on the tap).
 */
export function surfaceDrag(cb: { start?: (e: PointerEvent) => boolean | void; move: (e: PointerEvent) => void; end?: () => void }): DragHandlers {
	let state: 'idle' | 'pending' | 'drag' = 'idle';
	let x0 = 0, y0 = 0;
	const grab = (e: PointerEvent) => {
		if (cb.start?.(e) === false) { state = 'idle'; return false; }
		state = 'drag';
		try { (e.currentTarget as Element).setPointerCapture(e.pointerId); } catch { /* the pointer is gone */ }
		cb.move(e);
		return true;
	};
	const reset = () => { if (state === 'drag') cb.end?.(); state = 'idle'; };
	return {
		onpointerdown(e) {
			if (e.pointerType === 'touch') { state = 'pending'; x0 = e.clientX; y0 = e.clientY; }
			else grab(e);
		},
		onpointermove(e) {
			if (state === 'drag') { cb.move(e); return; }
			if (state !== 'pending') return;
			const dx = Math.abs(e.clientX - x0), dy = Math.abs(e.clientY - y0);
			if (dx > SLOP && dx > dy) grab(e);
			else if (dy > SLOP) state = 'idle'; // a scroll: the browser has it
		},
		onpointerup(e) {
			if (state === 'pending') grab(e); // a tap
			reset();
		},
		onpointercancel() { reset(); }
	};
}

/**
 * The page's state lives in the URL hash, each sheet under its own keys (sheet 1: delta, map,
 * point, view; sheet 2: s2.map, s2.l; …). Every control writes its keys here. A drag calls this on
 * every pointer move, so writes are merged and flushed at most once per THROTTLE_MS with
 * history.replaceState (no history entries; browsers refuse replaceState called hundreds of times
 * a second).
 */
const THROTTLE_MS = 150;
let pending: Record<string, string | null> = {};
let timer: ReturnType<typeof setTimeout> | null = null;
let lastFlush = 0;

function flush() {
	timer = null;
	lastFlush = Date.now();
	const keys = pending;
	pending = {};
	try {
		const h = new URLSearchParams(location.hash.slice(1));
		for (const [k, v] of Object.entries(keys)) {
			if (v === null) h.delete(k); else h.set(k, v);
		}
		const s = h.toString().replace(/%2C/g, ',');
		history.replaceState(history.state, '', s ? `#${s}` : location.pathname + location.search);
	} catch { /* no history in this context */ }
}

/** Set (string) or remove (null) keys of the hash; throttled, the last value of a key wins. */
export function writeHash(keys: Record<string, string | null>) {
	Object.assign(pending, keys);
	if (timer) return;
	timer = setTimeout(flush, Math.max(0, THROTTLE_MS - (Date.now() - lastFlush)));
}

/** The hash as search parameters (read once, on mount). */
export const readHash = () => new URLSearchParams(location.hash.slice(1));

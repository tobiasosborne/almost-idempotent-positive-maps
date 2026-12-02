/**
 * Sheet furniture that is drawn as figures: the registration cross, and the entries of the colour
 * bar, computed from what the sheet's figures actually print.
 */
import type { DisplayList, Form, SubPath } from './display.ts';
import { inksUsed } from './display.ts';
import { REG_ARM, REG_SCALE } from './svg.ts';

/** Size of the box that holds one registration cross (equal to the token --reg-size, tested). */
export const REG_BOX = 2 * (REG_ARM + 7);

/**
 * A registration cross printed twice, centred in its box: in ink, and again in pink offset on the
 * diagonal by η × REG_SCALE sheet units (the token --reg-scale). Registered exactly when η = 0.
 * For η far outside the theorem (the transpose has η = 2) the offset is capped at the box, so the
 * cross reads "badly off" without leaving its corner; `capped` says so. With η = null (a sheet with
 * nothing yet to measure) only the ink impression is printed.
 */
export function regCrossFigure(eta: number | null): DisplayList & { capped: boolean } {
  const c = REG_BOX / 2;
  const max = (REG_ARM * Math.SQRT2) / REG_SCALE;
  const shown = eta === null ? null : Math.min(eta, max);
  return {
    width: REG_BOX, height: REG_BOX, capped: eta !== null && eta > max,
    items: [{ kind: 'regcross', x: c, y: c, eta: shown }],
    alt: `registration cross, second impression offset by η = ${eta}`,
  };
}

/** The entries the colour bar can carry: the five inks, and the one overprint that means something. */
export type KeyId = 'ink' | 'pink' | 'green' | 'cyan' | 'yellow' | 'pink-over-cyan';

function bbox(paths: SubPath[]): [number, number, number, number] {
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const p of paths) {
    const pts = p.kind === 'ellipse' ? [[p.cx - p.rx, p.cy - p.ry], [p.cx + p.rx, p.cy + p.ry]] : p.pts;
    for (const [x, y] of pts) { x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y); }
  }
  return [x0, y0, x1, y1];
}

/** Whether a pink form overprints a cyan form somewhere in this list (bounding boxes overlap). */
export function pinkOverCyan(list: DisplayList): boolean {
  const forms = list.items.filter((i): i is Form => i.kind === 'form');
  const cy = forms.filter((f) => f.ink === 'cyan').map((f) => bbox(f.paths));
  const pk = forms.filter((f) => f.ink === 'pink').map((f) => bbox(f.paths));
  return cy.some((a) => pk.some((b) => a[0] < b[2] && b[0] < a[2] && a[1] < b[3] && b[1] < a[3]));
}

/** The key entries a sheet needs: every ink its figures print, and pink over cyan where it occurs. */
export function keyFor(lists: DisplayList[]): Set<KeyId> {
  const out = new Set<KeyId>();
  for (const l of lists) {
    for (const k of inksUsed(l)) out.add(k);
    if (pinkOverCyan(l)) out.add('pink-over-cyan');
  }
  return out;
}

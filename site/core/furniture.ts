/**
 * Sheet furniture that is drawn as figures: the registration cross, and the entries of the colour
 * bar, computed from what the sheet's figures actually print.
 */
import type { DisplayList, Form, SubPath } from './display.ts';
import { inksUsed } from './display.ts';
import { REG_ARM, REG_SCALE } from './svg.ts';

/** Size of the box that holds one registration cross (equal to the token --reg-size, tested). */
export const REG_BOX = 2 * (REG_ARM + 7);

/** Sheet units per unit of η in the offset of the pink registration cross (the token --reg-scale). */
export const REG_PX_PER_ETA = REG_SCALE;

/** Distance of a corner cross's centre from the sheet's edges, in sheet units (page.css places it). */
export const REG_INSET = 8;

/**
 * A registration cross printed twice, centred in its box: in ink, and again in pink offset by
 * η × REG_SCALE sheet units (the token --reg-scale). Registered exactly when η = 0. The offset runs
 * along `dir` (default the diagonal); `max` stops the pink impression at that distance, for a cross
 * that must stay inside a margin. With η = null (a sheet with nothing yet to measure) only the ink
 * impression is printed.
 */
export function regCrossFigure(eta: number | null, opts: { dir?: [number, number]; max?: number } = {}): DisplayList {
  const c = REG_BOX / 2;
  return {
    width: REG_BOX, height: REG_BOX,
    items: [{ kind: 'regcross', x: c, y: c, eta, ...opts }],
    alt: `registration cross, second impression offset by η = ${eta}`,
  };
}

export type Corner = 'tl' | 'tr' | 'bl' | 'br';

/**
 * The four corner crosses of a sheet `width` units wide. As on a press whose pink plate has slipped,
 * every pink impression is shifted by the same vector: η × REG_SCALE to the right, the same factor on
 * every sheet. It runs along the sheet's top or bottom margin, a band that holds nothing else, so it
 * never lands on content. The left pinks stay on the sheet up to the right-hand crosses (`max`;
 * `clamped` beyond, which for a sheet 390 units wide is η > 2.4); the right pinks leave the sheet at
 * its edge, where page.css trims them.
 */
export function cornerCrosses(eta: number | null, width: number): { corner: Corner; list: DisplayList }[] & { clamped: boolean } {
  const max = Math.max(0, width - 2 * (REG_INSET + REG_BOX / 2));
  const out = (['tl', 'tr', 'bl', 'br'] as Corner[]).map((corner) => ({
    corner,
    list: regCrossFigure(eta, { dir: [1, 0], max }),
  })) as { corner: Corner; list: DisplayList }[] & { clamped: boolean };
  out.clamped = eta !== null && eta * REG_SCALE > max;
  return out;
}

/** The number in the registration label: four decimals, or two significant digits below 10⁻³. */
export function regNumber(eta: number): string {
  if (eta === 0) return '0';
  return Math.abs(eta) >= 1e-3 ? eta.toFixed(4) : eta.toExponential(1).replace(/e([+-]?)(\d+)/, (_, s, e) => `·10${s === '-' ? '⁻' : ''}${[...e].map((d) => '⁰¹²³⁴⁵⁶⁷⁸⁹'[+d]).join('')}`).replace(/^(-?[\d.]+)·/, '$1·');
}

/**
 * The one label beside the top-left pair: what the offset between the ink and the pink cross is.
 * `symbol` names the sheet's quantity (η by default; empty on a sheet with no map, where the crosses
 * are simply in register); `value` replaces the printed number when the sheet holds it in a form a
 * double cannot (a number like 10⁻¹¹⁰⁸): with `eta` 0 the crosses are then drawn in register and the
 * label says the true offset is too small to see.
 */
export function regLabel(eta: number | null, symbol = 'η', value?: string, clamped = false): string {
  if (eta === null) return '';
  const v = value ?? regNumber(eta);
  if (eta === 0 && value === undefined) return symbol ? `in register: ${symbol} = 0, exact` : 'in register: exact';
  if (eta === 0) return `${symbol} = ${v}: the pink is off by too little to see`;
  return `pink printed off by ${symbol} = ${v} (1 = ${REG_SCALE} px)` + (clamped ? ', stopped at the far corner' : '');
}

/**
 * The same label in at most 48 characters for a phone's top margin (one line in the number face at
 * 12 px, 7.2 px a character, fits 49 in 358 px): the scale and the long clauses are left out.
 */
export function regLabelShort(eta: number | null, symbol = 'η', value?: string, clamped = false): string {
  if (eta === null) return '';
  const v = value ?? regNumber(eta);
  if (eta === 0 && value === undefined) return symbol ? `in register: ${symbol} = 0` : 'in register: exact';
  if (eta === 0) return `${symbol} = ${v}: too small to see`;
  return `pink off by ${symbol} = ${v}` + (clamped ? ', stopped' : '');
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

/**
 * Section 6, "The three theorems, stated plainly": the ruler. A tape of powers of ten from 485 down
 * to 10⁻¹¹⁰⁸, one perforation hole per decade (1111 holes: 10², 10¹, …, 10⁻¹¹⁰⁸), laid in rows of
 * `perRow` decades, 485 at the top left and 10⁻¹¹⁰⁸ at the bottom right. Yellow under the tape where
 * the first theorem applies (η ≤ 1/16); yellow tracks under the last row where the second (applied to
 * the algebra of the first, ε = 485η ≤ 10⁻¹¹⁰⁵) and the third (η ≤ 10⁻¹¹⁰⁸) apply. The reader's η is an
 * ink ring; the errors the theorems allow at that η (4η, 485η, and Cη where the third theorem
 * applies) and the lower bound η/8 are pink rings, joined to η by a pink bar.
 *
 * Numbers. η and every bound are kept as m·10ᵉ with an integer exponent e and 1 ≤ m < 10 (`Sci`);
 * the constants come from engine/constants.ts as exact records. No value below 10⁻³⁰⁰ ever passes
 * through a double; positions on the ruler use log₁₀ values, which are of size at most 1111.
 *
 * Meaning of t (film): the tape is laid row by row, t ∈ [0, 0.8] (row r appears at t ≥ 0.8·r/rows);
 * the yellow from t = 0.8; the reader's ring and the pink from t = 0.9. The page draws t = 1.
 */
import type { DisplayList, Form, Item, Label, Pt, Ring, TextInk } from './display.ts';
import { poly, rect } from './display.ts';
import {
  N1_CONST, N1_P_DISTANCE, N1_THRESHOLD, N2_THRESHOLD, N3_CONST, N3_LOWER_CONST, N3_THRESHOLD, exactLog10,
} from '../engine/index.ts';
import type { Exact } from '../engine/index.ts';

/** m·10ᵉ with 1 ≤ m < 10 and e an integer (or m = 0). */
export type Sci = { m: number; e: number };

export function sciFromLog(L: number): Sci {
  const e = Math.floor(L);
  let m = 10 ** (L - e);
  if (m >= 10) return { m: 1, e: e + 1 };
  if (m < 1) m = 1;
  return { m, e };
}

export function sciLog(s: Sci): number {
  return Math.log10(s.m) + s.e;
}

function norm(m: number, e: number): Sci {
  if (m === 0) return { m: 0, e: 0 };
  const k = Math.floor(Math.log10(m));
  let mm = m / 10 ** k, ee = e + k;
  if (mm >= 10) { mm /= 10; ee += 1; }
  if (mm < 1) { mm *= 10; ee -= 1; }
  return { m: mm, e: ee };
}

/** s · c for an ordinary number c (a small constant: 4, 485, 1/8). */
export function sciMul(s: Sci, c: number): Sci {
  return norm(s.m * c, s.e);
}

/** s · x for an exact record x (the huge constant C of the third theorem). */
export function sciMulExact(s: Sci, x: Exact): Sci {
  const digits = x.mantissa.length;
  return norm(s.m * (Number(x.mantissa) / 10 ** (digits - 1)), s.e + x.exponent + digits - 1);
}

/** An exact record as Sci. */
export function sciOfExact(x: Exact): Sci {
  return sciMulExact({ m: 1, e: 0 }, x);
}

/** Whether a ≤ b. */
export function sciLe(a: Sci, b: Sci): boolean {
  if (a.m === 0) return true;
  if (b.m === 0) return false;
  return a.e < b.e || (a.e === b.e && a.m <= b.m + 1e-12);
}

/**
 * Reads a value typed or linked by the reader, exactly: the result is a decimal mantissa and an
 * integer exponent, never a float of the whole value (10⁻¹¹⁰⁸ is far below the smallest double).
 * Accepted: `0.0564`, `5.64e-2`, `1e-1108`, `10^-1108`, `10^(-1108)`, `10**-1108`, `10⁻¹¹⁰⁸`,
 * `5.64·10^-2`, `5.64*10^-2`, `5.64×10⁻²`, `5.64x10^-2`, and a bare negative integer `-1108`, read
 * as the power of ten 10⁻¹¹⁰⁸ (η is never negative, so the reading is unambiguous). The minus sign
 * may be the ASCII hyphen or U+2212; spaces (a `+` in a URL becomes one) are ignored. Anything else
 * gives null.
 */
export function parseSci(s: string): Sci | null {
  const SUPS: Record<string, string> = { '⁻': '-', '⁺': '+', '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4', '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9' };
  let u = s.replace(/\s+/g, '').replace(/\u2212/g, '-');
  // superscript exponents become ^…
  u = u.replace(/([⁻⁺⁰¹²³⁴⁵⁶⁷⁸⁹]+)/g, (r) => '^' + r.split('').map((c) => SUPS[c]).join(''));
  if (/^-\d+$/.test(u)) u = '1e' + u;
  const pow = u.match(/^(?:(\d+(?:\.\d*)?)[·*×xX])?10(?:\^|\*\*)\(?([+-]?\d+)\)?$/);
  if (pow) u = `${pow[1] ?? '1'}e${pow[2]}`;
  const t = u.match(/^(\d+(?:\.\d*)?)(?:e([+-]?\d+))?$/i);
  if (!t) return null;
  const [int, frac = ''] = t[1].split('.');
  const digits = (int + frac).replace(/^0+/, '');
  if (!digits) return null;
  const lead = (int + frac).length - digits.length;
  const e = Number(t[2] ?? 0) + int.length - 1 - lead;
  if (!Number.isSafeInteger(e)) return null;
  return { m: Number(digits[0] + '.' + digits.slice(1)), e };
}

/** '5.64e-2' style, for the URL. */
export function sciToString(s: Sci): string {
  return `${Number(s.m.toPrecision(3))}e${s.e}`;
}

const SUP: Record<string, string> = { '-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹' };
export const supText = (n: number) => String(n).split('').map((c) => SUP[c] ?? c).join('');

/**
 * Text of a value: decimals with `sig` figures for 10⁻⁴ ≤ v < 10⁴, else m·10ᵉ, with ᵉ as superscript
 * characters (`html: false`) or as <sup> (`html: true`).
 */
export function sciFormat(s: Sci, sig = 3, html = false): string {
  if (s.m === 0) return '0';
  let { m, e } = s;
  const mr = Number(m.toPrecision(sig));
  if (mr >= 10) { m = 1; e += 1; } else m = mr;
  if (e >= -4 && e < 4) {
    const v = m * 10 ** e;
    const dec = Math.max(0, sig - 1 - e);
    return v.toFixed(dec).replace(/(\.\d*?)0+$/, '$1').replace(/\.$/, '');
  }
  const ms = Number(m.toPrecision(sig)).toString();
  const exp = html ? `<sup>${String(e).replace('-', '−')}</sup>` : supText(e);
  return `${ms === '1' ? '' : ms + '·'}10${exp}`;
}

// ---------------------------------------------------------------------------------------------
// Constants of the ruler, from the engine

/** log₁₀ of the ruler's top, 485 (the first theorem's constant). */
export const TOP_LOG = Math.log10(N1_CONST);
/** log₁₀ of the ruler's bottom, the third theorem's threshold 10⁻¹¹⁰⁸. */
export const BOTTOM_LOG = exactLog10(N3_THRESHOLD);
/** The first theorem's threshold 1/16. */
export const FIRST_LOG = Math.log10(N1_THRESHOLD);
/** Where 485η = 1. */
export const BITE_LOG = -Math.log10(N1_CONST);
/** The second theorem applied to the algebra of the first: 485η ≤ 10⁻¹¹⁰⁵. */
export const SECOND_LOG = exactLog10(N2_THRESHOLD) - Math.log10(N1_CONST);
/** log₁₀ of C of the third theorem. */
export const C3_LOG = exactLog10(N3_CONST);
/** The reader's η ranges over [10⁻¹¹⁰⁸, 1]. */
export const ETA_MIN_LOG = BOTTOM_LOG;
export const ETA_MAX_LOG = 0;

/** The integer exponents with a hole: from ⌊log 485⌋ = 2 down to −1108. */
export function holeExponents(): number[] {
  const out: number[] = [];
  for (let e = Math.floor(TOP_LOG); e >= BOTTOM_LOG; e--) out.push(e);
  return out;
}

export type Reading = {
  eta: Sci;
  L: number;
  /** η ≤ 1/16 */
  first: boolean;
  /** 485η < 1: the first theorem's Jordan bound says something */
  bites: boolean;
  /** 485η ≤ 10⁻¹¹⁰⁵ (and η ≤ 1/16): the second theorem applies to the algebra of the first */
  second: boolean;
  /** η ≤ 10⁻¹¹⁰⁸ */
  third: boolean;
  fourEta: Sci;
  bound485: Sci;
  /** Cη of the third theorem */
  boundC: Sci;
  /** η/8, the lower bound */
  lower: Sci;
  /** decades from η down to 10⁻¹¹⁰⁸ */
  decades: number;
};

const SIXTEENTH: Sci = { m: 6.25, e: -2 };

/** What the theorems say at η, all from the engine's constants. */
export function reading(eta: Sci): Reading {
  const bound485 = sciMul(eta, N1_CONST);
  const first = sciLe(eta, SIXTEENTH);
  return {
    eta, L: sciLog(eta), first,
    bites: !sciLe({ m: 1, e: 0 }, bound485),
    second: first && sciLe(bound485, sciOfExact(N2_THRESHOLD)),
    third: sciLe(eta, sciOfExact(N3_THRESHOLD)),
    fourEta: sciMul(eta, N1_P_DISTANCE),
    bound485,
    boundC: sciMulExact(eta, N3_CONST),
    lower: sciMul(eta, 1 / N3_LOWER_CONST),
    decades: sciLog(eta) - BOTTOM_LOG,
  };
}

/** The worked example's η = 0.0564, as the content states it (sheet 1 computes it from δ = 0.06). */
export const WORKED_ETA: Sci = { m: 5.64, e: -2 };

// ---------------------------------------------------------------------------------------------
// Geometry

export type RulerGeom = {
  width: number; perRow: number; pitch: number; x0: number; rowH: number; top: number; halfH: number; holeR: number;
  /** extra space under the first row, for its named values */
  gap0: number;
};

/** Sheet y of the centre line of row r. */
export function rowY(g: RulerGeom, r: number): number {
  return g.top + r * g.rowH + (r > 0 ? g.gap0 : 0);
}

/** The two layouts: 100 decades a row (wide page), 50 a row (phone). */
export function rulerGeom(perRow: 100 | 50): RulerGeom {
  if (perRow === 100) return { width: 1296, perRow, pitch: 12, x0: 56 + 3.2 * 12, rowH: 46, top: 58, halfH: 6, holeR: 2.6, gap0: 40 };
  return { width: 400, perRow, pitch: 6.3, x0: 56 + 3.2 * 6.3, rowH: 44, top: 58, halfH: 5, holeR: 1.9, gap0: 44 };
}

/** The column of a log value: decades below 10⁰ (negative above it). */
const colOf = (L: number) => -L;

/** Row of a column: the decades [r·perRow, (r + 1)·perRow) lie in row r; above 10⁰ is row 0. */
export function rowOf(g: RulerGeom, L: number): number {
  const c = colOf(L);
  const last = Math.floor(colOf(BOTTOM_LOG) / g.perRow);
  return Math.min(last, Math.max(0, Math.floor(c / g.perRow)));
}

/** Sheet position of a log value on the ruler (the centre line of its row). */
export function rulerXY(g: RulerGeom, L: number): Pt {
  const r = rowOf(g, L);
  return [g.x0 + (colOf(L) - r * g.perRow) * g.pitch, rowY(g, r)];
}

export function rowCount(g: RulerGeom): number {
  return Math.floor(colOf(BOTTOM_LOG) / g.perRow) + 1;
}

/** The log value under a sheet point (for dragging), clamped to the reader's range. */
export function logAt(g: RulerGeom, x: number, y: number): number {
  let r = 0, best = Infinity;
  for (let k = 0; k < rowCount(g); k++) { const d = Math.abs(y - rowY(g, k)); if (d < best) { best = d; r = k; } }
  const c = r * g.perRow + (x - g.x0) / g.pitch;
  return Math.min(ETA_MAX_LOG, Math.max(ETA_MIN_LOG, -c));
}

/** The pieces of [La, Lb] (La ≥ Lb, logs) row by row, as [x0, x1, y]. */
export function spans(g: RulerGeom, La: number, Lb: number): [number, number, number][] {
  const out: [number, number, number][] = [];
  const ra = rowOf(g, La), rb = rowOf(g, Lb);
  for (let r = ra; r <= rb; r++) {
    const y = rowY(g, r);
    const xa = r === ra ? rulerXY(g, La)[0] : g.x0 + 0;
    const xb = r === rb ? rulerXY(g, Lb)[0] : g.x0 + (g.perRow - 1) * g.pitch + g.pitch * 0.5;
    out.push([Math.min(xa, xb), Math.max(xa, xb), y]);
  }
  return out;
}

/** How far past 10⁻¹¹⁰⁸ the tracks of the second and third theorems run, in decades: they go on below. */
export const TRACK_TAIL = 6;

export const RULER_WORDS = {
  top: '485',
  sixteenth: '1/16',
  bite: '1/485',
  worked: 'worked example',
  second: 'second theorem',
  third: 'third theorem',
  eta: 'η',
  bounds: { four: '4η', '485': '485η', C: 'Cη', lower: 'η/8' },
  rowStart: (e: number) => `10${supText(e)}`,
};

function lab(x: number, y: number, text: string, ink: TextInk = 'ink', anchor: Label['anchor'] = 'start', face: Label['face'] = 'text'): Label {
  return { kind: 'label', x, y, text, ink, anchor, face, size: 'label' };
}

function tape(g: RulerGeom, c0: number, c1: number, y: number, holes: Pt[]): Form {
  const x0 = g.x0 + c0 * g.pitch, x1 = g.x0 + c1 * g.pitch, h = g.halfH;
  const pts: Pt[] = [];
  for (let k = 0; k <= 10; k++) { const a = -Math.PI / 2 + (Math.PI * k) / 10; pts.push([x1 + h * Math.cos(a), y + h * Math.sin(a)]); }
  for (let k = 0; k <= 10; k++) { const a = Math.PI / 2 + (Math.PI * k) / 10; pts.push([x0 + h * Math.cos(a), y + h * Math.sin(a)]); }
  return { kind: 'form', ink: 'ink', coverage: 1, role: 'tape', paths: [poly(pts, true)], holes: { pitch: [g.pitch, 0], measures: [1, 0], r: g.holeR, centres: holes } };
}

/**
 * The ruler at the reader's η. Rows of `perRow` decades; row 0 begins at 485 (column −log 485, left of
 * 10⁰) and the last row ends at 10⁻¹¹⁰⁸.
 */
/** The end tracks: offsets below the last tape and their height (sheet units). */
const TRACK_Y = [9, 27] as const;
const TRACK_H = 11;

export function rulerFigure(eta: Sci, perRow: 100 | 50 = 100, t = 1, words = RULER_WORDS): DisplayList {
  const g = rulerGeom(perRow);
  const rd = reading(eta);
  const items: Item[] = [];
  const rows = rowCount(g);
  const lastCol = colOf(BOTTOM_LOG);
  const holesByRow: Pt[][] = [...Array(rows)].map(() => []);
  for (const e of holeExponents()) { const [x, y] = rulerXY(g, e); holesByRow[rowOf(g, e)].push([x, y]); }
  // yellow first: under the tape, where the first theorem applies (η ≤ 1/16)
  if (t >= 0.8) {
    for (const [a, b, y] of spans(g, FIRST_LOG, BOTTOM_LOG)) {
      items.push({ kind: 'form', ink: 'yellow', coverage: 1, role: 'first', paths: [rect(a, y - g.halfH - 3, b - a + (y === rowY(g, rows - 1) ? g.halfH + 2 : 0), 2 * g.halfH + 6)] });
    }
    const yl = rowY(g, rows - 1);
    const xEnd = rulerXY(g, BOTTOM_LOG)[0];
    const xs = rulerXY(g, SECOND_LOG)[0];
    const tail = TRACK_TAIL * g.pitch;
    // the two tracks at the very end are what the sheet is about: drawn as wide as the tape
    items.push({ kind: 'form', ink: 'yellow', coverage: 1, role: 'second', paths: [rect(xs, yl + g.halfH + TRACK_Y[0], xEnd + tail - xs, TRACK_H)] });
    items.push({ kind: 'form', ink: 'yellow', coverage: 1, role: 'third', paths: [rect(xEnd, yl + g.halfH + TRACK_Y[1], tail, TRACK_H)] });
  }
  for (let r = 0; r < rows; r++) {
    if (t < (0.8 * r) / rows) continue;
    const c0 = r === 0 ? colOf(TOP_LOG) : r * perRow;
    const c1 = Math.min(lastCol, (r + 1) * perRow - 1) - r * perRow;
    items.push(tape(g, c0 - (r === 0 ? 0 : r * perRow), c1, rowY(g, r), holesByRow[r]));
    if (r > 0) items.push(lab(0, rowY(g, r) + 4, words.rowStart(-r * perRow), 'ink', 'start'));
  }
  // named values: 485 left of the start; 1/16, the worked example and 1/485 below the first row
  const top = rulerXY(g, TOP_LOG);
  items.push(lab(top[0] - g.halfH - 4, top[1] + 4, words.top, 'ink', 'end'));
  const p16 = rulerXY(g, FIRST_LOG), pb = rulerXY(g, BITE_LOG), pw = rulerXY(g, sciLog(WORKED_ETA));
  const yb = top[1] + g.halfH + 3;
  items.push({ kind: 'outline', ink: 'ink', weight: 0.6, role: 'marks', paths: [poly([[p16[0], yb], [p16[0], yb + 14]]), poly([[pw[0], yb], [pw[0], yb + 30]]), poly([[pb[0], yb], [pb[0], yb + 14]])] });
  items.push(lab(p16[0] - 4, yb + 14, words.sixteenth, 'ink', 'end'));
  items.push({ ...lab(pw[0] + 4, yb + 30, words.worked, 'ink', 'start'), size: 'small' });
  items.push(lab(pb[0] + 4, yb + 14, words.bite, 'ink', 'start'));
  items.push({ kind: 'ring', ink: 'ink', x: pw[0], y: pw[1], r: 5.5, width: 1.2, role: 'worked' });
  if (t >= 0.8) {
    const yl = rowY(g, rows - 1);
    // beside the tracks on the wide ruler; on the narrow one there is no room, so below them
    const beside = perRow === 100;
    const xe = beside ? rulerXY(g, BOTTOM_LOG)[0] + TRACK_TAIL * g.pitch + 8 : 0;
    const y0 = beside ? yl + g.halfH + TRACK_Y[0] + TRACK_H - 1 : yl + g.halfH + TRACK_Y[1] + TRACK_H + 20;
    const dy = beside ? TRACK_Y[1] - TRACK_Y[0] : 19;
    items.push({ ...lab(xe, y0, words.second, 'ink', 'start'), size: 'small' });
    items.push({ ...lab(xe, y0 + dy, words.third, 'ink', 'start'), size: 'small' });
  }
  // the reader's η and the bounds at it
  if (t >= 0.9) {
    const pinks: [number, string][] = [[sciLog(rd.lower), 'lower']];
    if (rd.first) pinks.push([sciLog(rd.fourEta), 'four'], [sciLog(rd.bound485), '485']);
    if (rd.third) pinks.push([sciLog(rd.boundC), 'C']);
    const hi = Math.max(...pinks.map((p) => p[0])), lo = Math.min(...pinks.map((p) => p[0]));
    for (const [a, b, y] of spans(g, Math.min(hi, TOP_LOG), Math.max(lo, BOTTOM_LOG))) {
      items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'allowed', paths: [rect(a, y - g.halfH - 15, Math.max(b - a, 1), 5)] });
    }
    // the outermost bounds are named: the largest allowed error on the left, η/8 on the right
    const named: [number, string][] = [[hi, pinks.find((p) => p[0] === hi)![1]], [lo, 'lower']];
    for (const [L, role] of named) {
      const [x, y] = rulerXY(g, Math.min(TOP_LOG, Math.max(BOTTOM_LOG, L)));
      items.push(lab(x, y - g.halfH - 22, words.bounds[role as keyof typeof words.bounds], 'pink', role === 'lower' ? 'start' : 'end'));
    }
    for (const [L, role] of pinks) {
      const Lc = Math.min(TOP_LOG, Math.max(BOTTOM_LOG, L));
      const [x, y] = rulerXY(g, Lc);
      items.push({ kind: 'ring', ink: 'pink', x, y: y - g.halfH - 12.5, r: 5, width: 2.2, role: `bound-${role}`, knockout: true });
    }
    const [x, y] = rulerXY(g, rd.L);
    items.push({ kind: 'ring', ink: 'ink', x, y, r: 10, width: 3.6, knockout: true, role: 'eta' } as Ring);
    items.push({ kind: 'form', ink: 'ink', coverage: 1, role: 'eta-dot', paths: [{ kind: 'ellipse', cx: x, cy: y, rx: 2.4, ry: 2.4 }] });
  }
  const height = rowY(g, rows - 1) + (perRow === 100 ? 56 : 92);
  const alt = `A ruler of powers of ten from 485 down to 10⁻¹¹⁰⁸, ${holeExponents().length} holes, one per decade, in ${rows} rows. η = ${sciFormat(eta)}.`;
  return { width: g.width, height, items, alt };
}

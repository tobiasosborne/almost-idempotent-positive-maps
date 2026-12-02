/**
 * The figures of section 4, "The genuine Jordan algebras": a plate of the finite-dimensional
 * JB-algebras (dictionary, "Finite-dimensional JB-algebras"), every member printed in green
 * because it is exact.
 *
 * A hermitian n×n matrix is a grid of n × n squares. A square on or above the diagonal carries one
 * stroke for each real number needed to write that entry: 1 on the diagonal (a real number), k off
 * it (k = 1, 2, 4, 8 real components of a real number, complex number, quaternion, octonion). A
 * square below the diagonal is the conjugate of its mirror image, needs no new real number, and is
 * printed as an outline only. So the strokes printed are n + k·n(n − 1)/2, the dimension.
 * A spin factor S_m is printed as the identity (one square, one stroke) beside a bar holding its m
 * anticommuting generators (one stroke each): m + 1 strokes, the dimension of ℝ ⊕ ℝ^m.
 *
 * Meaning of t (build-up for the film; the page draws t = 1): the squares are printed at t = 0 and
 * the strokes are struck one at a time in reading order, round(t · dimension) of them at time t, so
 * the film counts the dimension out loud.
 */
import type { DisplayList, Item, Pt, SubPath } from './display.ts';
import { poly, rect } from './display.ts';

/** The four division algebras by their number of real components. */
export type Field = 'R' | 'C' | 'H' | 'O';

/** Real components of an entry: ℝ 1, ℂ 2, ℍ 4, 𝕆 8. */
export const COMPONENTS: Record<Field, number> = { R: 1, C: 2, H: 4, O: 8 };

export type Member =
  | { kind: 'matrix'; field: Field; n: number }
  | { kind: 'spin'; m: number };

/**
 * The real dimension of a member: n + k·n(n − 1)/2 for hermitian n×n matrices whose entries have
 * k real components; m + 1 for the spin factor S_m = ℝ ⊕ ℝ^m.
 */
export function dimension(x: Member): number {
  if (x.kind === 'spin') return x.m + 1;
  const k = COMPONENTS[x.field];
  return x.n + (k * x.n * (x.n - 1)) / 2;
}

/**
 * The series printed on the plate. Hermitian matrices over ℝ, ℂ, ℍ for n = 1 … 5 (n = 1 is the
 * real numbers in each row); over the octonions only n = 3, the exceptional algebra (the only
 * octonion member of the classification); spin factors for m = 2 … 12.
 */
export const PLATE: { rows: { id: Field; members: Member[] }[]; spin: Member[] } = {
  rows: (['R', 'C', 'H', 'O'] as Field[]).map((f) => ({
    id: f,
    members: (f === 'O' ? [3] : [1, 2, 3, 4, 5]).map((n): Member => ({ kind: 'matrix', field: f, n })),
  })),
  spin: Array.from({ length: 11 }, (_, i): Member => ({ kind: 'spin', m: i + 2 })),
};

/** A short id for a member, used in the URL: 'H3', 'O3', 'S8'. */
export function memberId(x: Member): string {
  return x.kind === 'spin' ? `S${x.m}` : `${x.field}${x.n}`;
}

/** The member with this id, if it is on the plate. */
export function memberFromId(id: string): Member | null {
  const all = [...PLATE.rows.flatMap((r) => r.members), ...PLATE.spin];
  return all.find((x) => memberId(x) === id) ?? null;
}

/**
 * Geometry in sheet units. CELL is the pitch of the grid; a square is CELL − GUTTER wide. Strokes are
 * all the same length and pitch, in rows of at most four, so a stroke is one unit of count wherever
 * it is printed.
 */
export const PLATE_GEOM = { CELL: 40, GUTTER: 4, STROKE_LEN: 13, STROKE_PITCH: 6.5, ROW_GAP: 4, STROKE_W: 2.2, PER_ROW: 4 };

const TINT = 0.3; // coverage of a square that carries strokes
const W_OUTLINE = 0.9;

/** Stroke centres for s strokes in a box (x, y, w, h): rows of at most PER_ROW, centred. */
export function strokeSegments(s: number, x: number, y: number, w: number, h: number): [Pt, Pt][] {
  const G = PLATE_GEOM;
  const rows = Math.ceil(s / G.PER_ROW);
  const cols = Math.min(s, G.PER_ROW);
  return strokeGrid(s, rows, cols, x, y, w, h);
}

function strokeGrid(s: number, rows: number, cols: number, x: number, y: number, w: number, h: number): [Pt, Pt][] {
  const G = PLATE_GEOM;
  const out: [Pt, Pt][] = [];
  const blockH = rows * G.STROKE_LEN + (rows - 1) * G.ROW_GAP;
  const y0 = y + (h - blockH) / 2;
  for (let i = 0; i < s; i++) {
    const r = Math.floor(i / cols), c = i % cols;
    const inRow = r === rows - 1 ? s - r * cols : cols;
    const x0 = x + w / 2 - ((inRow - 1) * G.STROKE_PITCH) / 2;
    const sx = x0 + c * G.STROKE_PITCH, sy = y0 + r * (G.STROKE_LEN + G.ROW_GAP);
    out.push([[sx, sy], [sx, sy + G.STROKE_LEN]]);
  }
  return out;
}

type Box = { x: number; y: number; w: number; h: number; strokes: number };

/** The squares of a member that carry strokes, and those printed as outlines only. */
function layout(x: Member): { carry: Box[]; mirror: Box[]; width: number; height: number } {
  const G = PLATE_GEOM, s = G.CELL - G.GUTTER, o = G.GUTTER / 2;
  if (x.kind === 'matrix') {
    const k = COMPONENTS[x.field];
    const carry: Box[] = [], mirror: Box[] = [];
    for (let i = 0; i < x.n; i++)
      for (let j = 0; j < x.n; j++) {
        const b = { x: j * G.CELL + o, y: i * G.CELL + o, w: s, h: s, strokes: i === j ? 1 : k };
        (j >= i ? carry : mirror).push(i > j ? { ...b, strokes: 0 } : b);
      }
    return { carry, mirror, width: x.n * G.CELL, height: x.n * G.CELL };
  }
  // the spin factor: the identity, then the m generators in a bar two strokes high
  const cols = Math.ceil(x.m / 2);
  const barW = Math.max(20, (cols + 1) * G.STROKE_PITCH);
  return {
    carry: [
      { x: o, y: o, w: s, h: s, strokes: 1 },
      { x: G.CELL + o, y: o, w: barW, h: s, strokes: x.m },
    ],
    mirror: [],
    width: G.CELL + barW + G.GUTTER,
    height: G.CELL,
  };
}

/** The stroke segments of a member in reading order (the order the film strikes them). */
export function memberStrokes(x: Member): [Pt, Pt][] {
  const L = layout(x);
  const segs: [Pt, Pt][] = [];
  L.carry.forEach((b, i) => {
    // the generators of a spin factor sit in two rows, so the bar grows with m
    const spinBar = x.kind === 'spin' && i === 1;
    segs.push(...(spinBar
      ? strokeGrid(b.strokes, Math.min(2, b.strokes), Math.ceil(b.strokes / 2), b.x, b.y, b.w, b.h)
      : strokeSegments(b.strokes, b.x, b.y, b.w, b.h)));
  });
  return segs;
}

/**
 * One member of the plate as a display list, at the plate's one common scale: tinted green squares
 * where entries carry real numbers, with one green stroke per real number; green outlines below the
 * diagonal, where an entry is the conjugate of its mirror image.
 */
export function memberFigure(x: Member, t = 1): DisplayList {
  const L = layout(x);
  const items: Item[] = [];
  const sq = (b: Box): SubPath => rect(b.x, b.y, b.w, b.h);
  if (L.mirror.length) items.push({ kind: 'outline', ink: 'green', weight: W_OUTLINE, role: 'mirror', paths: L.mirror.map(sq) });
  items.push({ kind: 'form', ink: 'green', coverage: TINT, role: 'entries', paths: L.carry.map(sq) });
  const segs = memberStrokes(x);
  const shown = Math.round(Math.min(1, Math.max(0, t)) * segs.length);
  if (shown > 0) items.push({ kind: 'outline', ink: 'green', weight: PLATE_GEOM.STROKE_W, role: 'strokes', paths: segs.slice(0, shown).map((s) => poly(s)) });
  const d = dimension(x);
  const alt = x.kind === 'spin'
    ? `Spin factor with ${x.m} generators: ${d} strokes, dimension ${d}.`
    : `Hermitian ${x.n}×${x.n} matrices, ${COMPONENTS[x.field]} real components per off-diagonal entry: ${d} strokes, dimension ${d}.`;
  return { width: L.width, height: L.height, items, alt };
}

/** The number of strokes a display list prints (the count the reader makes). */
export function strokeCount(list: DisplayList): number {
  return list.items.reduce((s, it) => s + (it.kind === 'outline' && it.role === 'strokes' ? it.paths.length : 0), 0);
}

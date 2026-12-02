/**
 * The display-list vocabulary of the press-proof language (site/design/GRAMMAR.md).
 *
 * A figure is a pure function (state, t) → DisplayList. A display list is plain data: no DOM, no
 * colours, no fonts. Inks are ids; the renderer (svg.ts) maps them to the tokens of
 * site/design/tokens.css, which stay the single source of colour.
 *
 * Units. Coordinates are abstract sheet units, y pointing down, origin at the top left of the
 * figure's box of size width × height. Mapping: 1 sheet unit = 1 CSS px when the figure is shown at
 * its nominal width (so 1 unit = 0.2646 mm in print at 96 px per inch). The page scales a figure
 * uniformly to its column; nothing in a figure depends on the scale.
 */

/** The five inks of the grammar, one meaning each. */
export type Ink = 'ink' | 'pink' | 'green' | 'cyan' | 'yellow';

/** Text colours: the text-safe versions of the inks (cyan and yellow are never text). */
export type TextInk = 'ink' | 'pink' | 'green' | 'muted';

/** Coverage of a flat form: a token of tokens.css (`--a-cyan`, `--a-pink`) or a number in [0, 1]. */
export type Coverage = 'a-cyan' | 'a-pink' | number;

export type Pt = [number, number];

/** A sub-path: an ellipse (axis-aligned) or a polyline, closed or open. */
export type SubPath =
  | { kind: 'ellipse'; cx: number; cy: number; rx: number; ry: number }
  | { kind: 'poly'; pts: Pt[]; closed: boolean };

/**
 * Perforation: round paper holes punched through a form on a fixed pitch. The centres are computed
 * by the figure (only holes lying wholly inside the form are kept); the pitch is recorded so that a
 * caption, and a test, can state what one hole step measures.
 */
export type Perforation = {
  /** Distance between neighbouring holes, in sheet units, across (x) and in height (y). */
  pitch: [number, number];
  /** What one step measures in the figure's own coordinates (e.g. Bloch units), across and in height. */
  measures: [number, number];
  r: number;
  centres: Pt[];
};

/** A flat form: closed sub-paths filled with one ink at a coverage, even-odd, optionally perforated. */
export type Form = {
  kind: 'form';
  ink: Ink;
  coverage: Coverage;
  paths: SubPath[];
  holes?: Perforation;
  /** 'nonzero' prints the union of overlapping sub-paths in one layer of ink (default 'evenodd'). */
  fillRule?: 'evenodd' | 'nonzero';
  /** A name for tests and for the key ('error', 'ball', …); not rendered. */
  role?: string;
};

/** An outline: sub-paths stroked with one ink at a hairline weight (sheet units), optionally dashed. */
export type Outline = {
  kind: 'outline';
  ink: Ink;
  weight: number;
  paths: SubPath[];
  dash?: [number, number];
  role?: string;
};

/**
 * A ring with a paper hole: a marker for a point and its images, one ink per meaning.
 * `knockout` fills the hole with paper (for a ring printed over a solid form, as on the δ strip).
 */
export type Ring = { kind: 'ring'; ink: Ink; x: number; y: number; r: number; width: number; knockout?: boolean; role?: string };

/** A direct label. `face` picks the text face or the number face of the grammar. */
export type Label = {
  kind: 'label';
  x: number;
  y: number;
  text: string;
  ink: TextInk;
  anchor: 'start' | 'middle' | 'end';
  face: 'text' | 'num';
  /** 'label' is the 12 px small-label size of the grammar; 'small' the 14 px caption size. */
  size: 'label' | 'small';
};

/**
 * A registration cross, printed twice: in ink at (x, y), and again in pink offset on the diagonal by
 * eta × REG_SCALE (the token --reg-scale). With eta = 0 the two impressions register exactly. With
 * eta = null only the first impression is printed: the sheet shows nothing yet to measure.
 */
export type RegCross = {
  kind: 'regcross'; x: number; y: number; eta: number | null;
  /** Unit direction of the pink impression's offset (default: the diagonal, down and right). */
  dir?: [number, number];
  /** The largest offset drawn, in sheet units; beyond it the pink impression stops at this distance. */
  max?: number;
};

export type Item = Form | Outline | Ring | Label | RegCross;

export type DisplayList = {
  width: number;
  height: number;
  items: Item[];
  /** Accessible description of the still state. */
  alt: string;
};

/** An axis-aligned ellipse sub-path. */
export function ellipse(cx: number, cy: number, rx: number, ry: number): SubPath {
  return { kind: 'ellipse', cx, cy, rx, ry };
}

/** A polyline sub-path. */
export function poly(pts: Pt[], closed = false): SubPath {
  return { kind: 'poly', pts, closed };
}

/** A rectangle as a closed polyline. */
export function rect(x: number, y: number, w: number, h: number): SubPath {
  return poly([[x, y], [x + w, y], [x + w, y + h], [x, y + h]], true);
}

/** Linear interpolation; used by figures to define their build-up in t. */
export function lerp(a: number, b: number, s: number): number {
  return a + (b - a) * s;
}

/** Clamp s to [0, 1] after mapping [a, b] onto it: the progress of a phase [a, b] of t. */
export function phase(t: number, a: number, b: number): number {
  if (b <= a) return t >= b ? 1 : 0;
  return Math.min(1, Math.max(0, (t - a) / (b - a)));
}

/** The inks a display list prints, in order of first use. */
export function inksUsed(list: DisplayList): Ink[] {
  const out: Ink[] = [];
  const add = (k: Ink) => { if (!out.includes(k)) out.push(k); };
  for (const it of list.items) {
    if (it.kind === 'form' || it.kind === 'outline' || it.kind === 'ring') add(it.ink);
    else if (it.kind === 'regcross') { add('ink'); if (it.eta !== null) add('pink'); }
  }
  return out;
}

/** Forms with the given role. */
export function formsWithRole(list: DisplayList, role: string): Form[] {
  return list.items.filter((it): it is Form => it.kind === 'form' && it.role === role);
}

/** Items (any kind) with the given role. */
export function withRole(list: DisplayList, role: string): Item[] {
  return list.items.filter((it) => 'role' in it && it.role === role);
}

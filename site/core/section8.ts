/**
 * The figure of section 8, "How sure we are": the proof map. Every lemma of the written proof is a
 * mark, joined to the lemmas it uses; the eight theorems stated in Lean stand in a column of their
 * own, joined to the lemmas their Lean docstrings cite. All of it is read from site/data/proofmap.json
 * and site/data/lean-excerpts.json; nothing is placed by hand (positions come from graphlayout.ts).
 *
 * The marks (see the sheet's key):
 * - a theorem stated in Lean: a square, printed twice in register, ink outline and green fill;
 * - a lemma with an established Lean counterpart (a Lean docstring or the architecture table names it):
 *   a disc printed twice in register, ink ring and green disc;
 * - a lemma proved on paper and reviewed, no counterpart found: the ink ring alone (paper hole);
 * - a lemma written but not reviewed, dropped from the route, or superseded: a thin ink ring;
 * - a search (for a counterexample or a lower bound) with no theorem claimed: a thin dashed ring.
 * Joins: a hairline from each lemma to every lemma it uses (dotted where the table names a whole family
 * of lemmas); a join that closes one of the two cycles of the table is bowed. Pressing a mark draws
 * everything it rests on, and everything that rests on it, in heavier ink.
 *
 * Meaning of t (build-up progress for the film; the page always draws t = 1): t ∈ [0, 0.6] prints the
 * ink, layer by layer from the first lemmas to the theorems, each join with the later of its two
 * ends; t ∈ [0.6, 1] lands the green impression, in the same order. The selection is drawn at t = 1.
 */
import type { DisplayList, Item, Label, Pt, SubPath } from './display.ts';
import { ellipse, phase, poly, rect } from './display.ts';
import { layoutGraph } from './graphlayout.ts';
import type { Layout } from './graphlayout.ts';
import proofmap from '../data/proofmap.json' with { type: 'json' };
import excerpts from '../data/lean-excerpts.json' with { type: 'json' };

// ---------------------------------------------------------------------------------------------
// The data, as the figure uses it

export type Status = 'accepted' | 'draft' | 'off-path' | 'superseded' | 'explored' | 'rejected' | 'open' | 'input';

export type LemmaDecl = { name: string; keyword: string; file: string; line: number; citation: string };

export type Lemma = {
  id: string;
  label: string;
  status: Status;
  statusRaw: string;
  /** The section of the lemma table it is listed under: 'N1', 'N2', 'N3' or 'Side'. */
  band: string;
  serves: string[];
  uses: string[];
  usesFamily: string[];
  externalInputs: string[];
  lean: {
    established: boolean;
    evidence: string[];
    declarations: LemmaDecl[];
    files: string[];
    architecture: string[];
    headlineTheorems: string[];
  };
};

export type Theorem = {
  /** Lean full name, e.g. AlmostIdempotent.n1. */
  name: string;
  short: string;
  /** The headline result it belongs to (proofmap.json headlines[].key). */
  headline: string;
  file: string;
  firstLine: number;
  lastLine: number;
  theoremLine: number;
  text: string;
  /**
   * Lemmas it is joined to: the roots of its headline whose evidence is its own docstring in Main.lean;
   * if there are none, the roots whose evidence is another docstring of Main.lean for the same headline
   * (the abstract lower bound). A root added by hand from the paper (the optimality of the first
   * theorem's rate) is not joined to a Lean theorem: Lean does not state it.
   */
  roots: string[];
};

export type Edge = { from: string; to: string; kind: 'explicit' | 'wildcard' | 'alias'; inCycle: boolean };

type RawNode = (typeof proofmap.nodes)[number];

const bandOf = (n: RawNode) => n.dagSection.split(' ')[0];

export const LEMMAS: Lemma[] = proofmap.nodes.map((n) => ({
  id: n.id,
  label: n.label,
  status: n.status as Status,
  statusRaw: n.statusRaw,
  band: bandOf(n),
  serves: n.serves,
  uses: n.dependsOn,
  usesFamily: n.dependsOnViaWildcard,
  externalInputs: n.externalInputs,
  lean: {
    established: n.lean.established,
    evidence: n.lean.evidence,
    declarations: (n.lean.declarations ?? []).map((d) => ({ name: d.name, keyword: d.keyword, file: d.file, line: d.line, citation: d.citation })),
    files: (n.lean.modules ?? []).map((m) => m.file),
    architecture: (n.lean.architecture ?? []).flatMap((a) => a.paths),
    headlineTheorems: n.lean.headlineTheorems ?? []
  }
}));

export const EDGES: Edge[] = proofmap.edges.map((e) => ({
  from: e.from, to: e.to, kind: e.kind as Edge['kind'], inCycle: Boolean((e as { inCycle?: boolean }).inCycle)
}));

/** The eight theorems of Main.lean, in the order of the headlines of proofmap.json. */
export const THEOREMS: Theorem[] = proofmap.headlines.flatMap((h) => h.leanDeclarations.map((name) => {
  const ex = excerpts.theorems.find((t) => t.name === name);
  if (!ex) throw new Error(`section8: no excerpt for ${name}`);
  const cited = h.roots.filter((r) => r.evidence.includes(`docstring of ${name} `)).map((r) => r.id);
  return {
    name, short: name.replace(/^AlmostIdempotent\./, ''), headline: h.key, file: ex.file,
    firstLine: ex.firstLine, lastLine: ex.lastLine, theoremLine: ex.theoremLine, text: ex.text,
    roots: cited.length ? cited : h.roots.filter((r) => r.evidence.startsWith('lean/AlmostIdempotent/Main.lean')).map((r) => r.id)
  };
}));

export const PRINT_AXIOMS = excerpts.printAxioms;

/** The three axioms, as `#print axioms` names them, in the order of the first line of its output. */
export function axiomNames(): string[] {
  const m = PRINT_AXIOMS.text.match(/depends on axioms: \[([^\]]*)\]/);
  if (!m) throw new Error('section8: no axioms line');
  return m[1].split(',').map((s) => s.trim());
}

/** A content-file key for a Lean name: `n3_lower_bound` → `n3LowerBound`, `Quot.sound` → `QuotSound`. */
export const contentKey = (name: string) => name.replace(/[._](.)/g, (_, c: string) => c.toUpperCase());

/** The bands of the map: the sections of the lemma table, in the table's order. */
export const BANDS = ['N1', 'N2', 'N3', 'Side'];

/** Whether a lemma lies on the route to some headline result. */
export const onRoute = (l: Lemma) => l.serves.length > 0;

export type MarkKind = 'theorem' | 'lean' | 'paper' | 'thin' | 'search';

export function markKind(l: Lemma): MarkKind {
  if (l.status === 'explored') return 'search';
  if (l.status !== 'accepted') return 'thin';
  return l.lean.established ? 'lean' : 'paper';
}

/** Counts shown on the sheet, each computed here from the data (the sheet states each rule). */
export function counts() {
  const by = (s: Status) => LEMMAS.filter((l) => l.status === s).length;
  return {
    lemmas: LEMMAS.length,
    joins: EDGES.length,
    accepted: by('accepted'),
    lean: LEMMAS.filter((l) => l.lean.established).length,
    acceptedNoLean: LEMMAS.filter((l) => l.status === 'accepted' && !l.lean.established).length,
    dropped: by('off-path') + by('superseded') + by('draft'),
    searches: by('explored'),
    theorems: THEOREMS.length,
    axioms: axiomNames().length,
    cycles: proofmap.checks.cycles.length
  };
}

// ---------------------------------------------------------------------------------------------
// Neighbourhoods

const usesOf = new Map<string, string[]>();
const usersOf = new Map<string, string[]>();
for (const l of LEMMAS) { usesOf.set(l.id, []); usersOf.set(l.id, []); }
for (const t of THEOREMS) { usesOf.set(t.name, [...t.roots]); usersOf.set(t.name, []); }
for (const e of EDGES) { usesOf.get(e.from)!.push(e.to); usersOf.get(e.to)!.push(e.from); }
for (const t of THEOREMS) for (const r of t.roots) usersOf.get(r)!.push(t.name);

function closure(start: string, next: Map<string, string[]>): Set<string> {
  const seen = new Set<string>();
  const stack = [...(next.get(start) ?? [])];
  while (stack.length) {
    const v = stack.pop()!;
    if (seen.has(v)) continue;
    seen.add(v);
    stack.push(...(next.get(v) ?? []));
  }
  seen.delete(start);
  return seen;
}

/** Everything a mark rests on (transitively), and everything that rests on it. */
export function cone(id: string): { below: Set<string>; above: Set<string> } {
  return { below: closure(id, usesOf), above: closure(id, usersOf) };
}

export function isMark(id: string): boolean {
  return usesOf.has(id);
}

// ---------------------------------------------------------------------------------------------
// Layout

let cached: Layout | null = null;
/** The layered layout of the lemma map (deterministic; computed once). */
export function mapLayout(): Layout {
  cached ??= layoutGraph({
    nodes: LEMMAS.map((l) => ({ id: l.id, band: l.band, sub: onRoute(l) ? 0 : 1 })),
    edges: EDGES,
    bands: BANDS,
    starts: THEOREMS.flatMap((t) => t.roots)
  });
  return cached;
}

/**
 * The mark named by a link (`#s8.mark=…`): a lemma id, a theorem's full Lean name, or its short name
 * (`n1`, `side_spin`, the name without `AlmostIdempotent.`). Returns the mark's id, or null.
 */
export function resolveMark(s: string | null): string | null {
  if (!s) return null;
  if (isMark(s)) return s;
  const t = THEOREMS.find((th) => th.short === s || th.name === `AlmostIdempotent.${s}`);
  return t ? t.name : null;
}

export type ProofMapWords = {
  /** Band names, by band (short: "first theorem"). */
  bands: Record<string, string>;
  /** Plain names of the theorems, by Lean short name. */
  theorems: Record<string, string>;
  /** The count under a band's name: k of the n lemmas on its route are named in Lean. */
  count: (k: number, n: number) => string;
  /** The name of a band's quiet rows. */
  offRoute: string;
};

export const PROOFMAP_WORDS: ProofMapWords = {
  bands: { N1: 'first theorem', N2: 'second theorem', N3: 'third theorem', Side: 'side result' },
  theorems: Object.fromEntries(THEOREMS.map((t) => [t.short, t.short])) as Record<string, string>,
  count: (k, n) => `${k} of ${n} on the route named in Lean`,
  offRoute: 'off the final route'
};

export type ProofMapState = { selected: string | null };

/** A pressable mark of the figure: its id (lemma id or Lean name), centre and radius of its target. */
export type Hit = { id: string; x: number; y: number; r: number };

export type ProofMap = DisplayList & { hits: Hit[] };

type Geometry = {
  width: number;
  /** wide only: the gutter at the left that holds each band's name, count and tally */
  gutter: number;
  /** start of the flow, and of the across axis */
  u0: number; v0: number;
  /** height of a quiet row and of a route row (a route row holds its lemmas' names under them) */
  dv: number; dvRoute: number;
  /** extra space before each band */
  bandGap: number;
  /** the theorems: their u, the room between the last layer and them, their least spacing */
  theoremU: number; fan: number; theoremDv: number;
  /** radius of a route mark and of a quiet mark; half side of a theorem square */
  r: number; rQuiet: number; square: number;
  /** names printed under the route marks, at most this many lines (one more where nothing lies below) */
  labelLines: number;
};

/**
 * Geometry of the two arrangements, in sheet units. The figure is computed in flow coordinates
 * (u along the order of use, v across it) and printed with u → x, v → y ('wide': the whole width of
 * a 1440 sheet; bands named in a gutter at the left with a tally of their lemmas; route lemmas
 * named under their marks; the theorems in a named column at the right) or u → y, v → x ('tall':
 * for a phone, unnamed marks, the theorems in a row at the foot, named by the list under it).
 */
export const ARRANGEMENTS: Record<'wide' | 'tall', Geometry> = {
  wide: {
    width: 1296, gutter: 196,
    u0: 222, v0: 6,
    dv: 22, dvRoute: 74, bandGap: 22,
    theoremU: 1036, fan: 70, theoremDv: 46,
    r: 9, rQuiet: 6.5, square: 12.5,
    labelLines: 4
  },
  tall: {
    width: 360, gutter: 0,
    u0: 40, v0: 10,
    dv: 17, dvRoute: 17, bandGap: 10,
    theoremU: 600, fan: 70, theoremDv: 22,
    r: 5.5, rQuiet: 5.5, square: 7,
    labelLines: 0
  }
};

export type Arrangement = keyof typeof ARRANGEMENTS;

/** Kept for tests and the key: the wide geometry. */
export const MAP_BOX = ARRANGEMENTS.wide;

/**
 * Line height and a generous mean advance of the label face at 12 px (the page sets the map's labels
 * at 12 px), for wrapping names, in sheet units. Measured in the browser: Commissioner at 12 px
 * averages 5.49 px per character over the 56 names, at most 5.86 for any one name.
 */
export const LABEL_LINE = 13.5, LABEL_ADVANCE = 6.0;

const W_JOIN = 0.55, W_QUIET = 0.28, W_HEAVY = 2.1, W_RING = 2.2, W_THIN = 1;
/** Joins outside the pressed mark's cone are printed lighter still, so the cone reads at a glance. */
const W_REST = 0.3;

/** Sampled cubic Bézier in flow coordinates from p0 to p3, tangent to the flow at both ends, bowed across by `bow`. */
function join(p0: Pt, p3: Pt, bow = 0): Pt[] {
  const mu = (p3[0] - p0[0]) * 0.5;
  const c1: Pt = [p0[0] + mu, p0[1] + bow], c2: Pt = [p3[0] - mu, p3[1] + bow];
  const pts: Pt[] = [];
  const N = Math.max(12, Math.ceil(Math.hypot(p3[0] - p0[0], p3[1] - p0[1]) / 4));
  for (let i = 0; i <= N; i++) {
    const s = i / N, u = 1 - s;
    pts.push([
      u * u * u * p0[0] + 3 * u * u * s * c1[0] + 3 * u * s * s * c2[0] + s * s * s * p3[0],
      u * u * u * p0[1] + 3 * u * u * s * c1[1] + 3 * u * s * s * c2[1] + s * s * s * p3[1]
    ]);
  }
  return pts;
}

/** Bows tried, in order (upward first: names lie under the marks), for a join that would pass over a mark or a name. */
const BOWS = [0, -0.7, -1.4, 0.7, -2.1, 1.4, -2.8, 2.1];

/** How many marks other than the two ends a sampled join passes within `clear` of. */
export function marksPassed(pts: Pt[], marks: Pt[], ends: [Pt, Pt], clear: number, endRadius: number): number {
  const far = (m: Pt) => ends.every((e) => Math.hypot(m[0] - e[0], m[1] - e[1]) > endRadius);
  return marks.filter(far).filter((m) => pts.some((q) => Math.hypot(q[0] - m[0], q[1] - m[1]) < clear)).length;
}

/** How many of the boxes [x0, y0, x1, y1] a sampled join enters. */
function boxesEntered(pts: Pt[], boxes: [number, number, number, number][]): number {
  return boxes.filter(([x0, y0, x1, y1]) => pts.some(([x, y]) => x > x0 && x < x1 && y > y0 && y < y1)).length;
}

/**
 * The join from p0 to p3 whose bow (first in BOWS among the best) passes over the fewest other marks,
 * then enters the fewest printed names.
 */
function clearJoin(p0: Pt, p3: Pt, marks: Pt[], g: Geometry, names: [number, number, number, number][] = []): Pt[] {
  let best = join(p0, p3), fewest = Infinity;
  for (const b of BOWS) {
    const pts = join(p0, p3, b * g.dv);
    const k = marksPassed(pts, marks, [p0, p3], g.r + 3, g.r * 2.5) * 10 + boxesEntered(pts, names);
    if (k < fewest) { best = pts; fewest = k; }
    if (k === 0) break;
  }
  return best;
}

/** Greedy word wrap of `text` into lines no wider than `width` at LABEL_ADVANCE per character; null if a word alone is too wide. */
export function wrap(text: string, width: number): string[] | null {
  const max = Math.floor(width / LABEL_ADVANCE);
  const lines: string[] = [];
  let line = '';
  // break at spaces, and after a hyphen inside a word
  for (const w of text.split(' ').flatMap((x) => x.split(/(?<=-)/))) {
    if (w.length > max) return null;
    if (!line) line = w;
    else if (line.length + (line.endsWith('-') ? 0 : 1) + w.length <= max) line += (line.endsWith('-') ? '' : ' ') + w;
    else { lines.push(line); line = w; }
  }
  if (line) lines.push(line);
  return lines;
}

export type MapPositions = {
  pos: Map<string, Pt>;
  /** across: start and end of each band (its marks), and the top of its cell */
  bandStart: Record<string, number>; bandEnd: Record<string, number>; bandTop: Record<string, number>;
  /** across: the first quiet row of each band, if it has one */
  quietStart: Record<string, number | null>;
  du: number;
  extent: [number, number];
};

/** Positions of every mark in flow coordinates (u, v), and the bands' extents. */
export function mapPositions(arr: Arrangement = 'wide'): MapPositions {
  const L = mapLayout();
  const g = ARRANGEMENTS[arr];
  const bandIndex = new Map<number, number>(); // row → index of its band in the band order
  const quietRow = new Set<number>();
  L.bandOrder.forEach((b, i) => {
    L.bandRows[b].sub.forEach(([r0, h], s) => {
      for (let r = r0; r < r0 + h; r++) { bandIndex.set(r, i); if (s === 1) quietRow.add(r); }
    });
  });
  const height = (row: number) => (quietRow.has(row) ? g.dv : g.dvRoute);
  // top of each row's cell
  const top: number[] = [];
  let acc = g.v0;
  for (let r = 0; r < L.rows; r++) {
    if (r === 0 || bandIndex.get(r) !== bandIndex.get(r - 1)) acc += g.bandGap;
    top.push(acc);
    acc += height(r);
  }
  // a route mark sits at the top of its cell (its name under it); a quiet mark in the middle
  const v = (row: number) => (quietRow.has(row) || g.labelLines === 0 ? top[row] + height(row) / 2 : top[row] + g.r + 3);
  const pos = new Map<string, Pt>();
  const du = (g.theoremU - g.fan - g.u0) / (L.layers - 1);
  for (const l of LEMMAS) pos.set(l.id, [g.u0 + L.layer[l.id] * du, v(L.row[l.id])]);
  const bandStart: Record<string, number> = {}, bandEnd: Record<string, number> = {}, bandTop: Record<string, number> = {};
  const quietStart: Record<string, number | null> = {};
  L.bandOrder.forEach((b) => {
    const rows = L.bandRows[b].sub.flatMap(([r0, h]) => Array.from({ length: h }, (_, k) => r0 + k));
    bandStart[b] = v(Math.min(...rows)) - g.r;
    bandEnd[b] = v(Math.max(...rows)) + g.r;
    bandTop[b] = top[Math.min(...rows)];
    const [q0, qh] = L.bandRows[b].sub[1];
    quietStart[b] = qh > 0 ? top[q0] : null;
  });
  const last = acc;
  // theorems: across, at the mean of the lemmas they are joined to, in that order, at least theoremDv apart
  const want = THEOREMS.map((t, i) => ({ t, i, v: t.roots.length ? t.roots.reduce((a, r) => a + pos.get(r)![1], 0) / t.roots.length : last - g.theoremDv / 2 }));
  want.sort((a, b) => a.v - b.v || a.i - b.i);
  let prev = -Infinity;
  for (const w of want) { w.v = Math.max(w.v, prev + g.theoremDv); prev = w.v; }
  const over = prev - (last - g.square);
  if (over > 0) for (const w of want) w.v -= over;
  let next = Infinity;
  for (const w of [...want].reverse()) { w.v = Math.min(w.v, next - g.theoremDv); next = w.v; }
  const lo = Math.min(...want.map((w) => w.v));
  if (lo < g.v0 + g.square) for (const w of want) w.v += g.v0 + g.square - lo;
  for (const w of want) pos.set(w.t.name, [g.theoremU, w.v]);
  return { pos, bandStart, bandEnd, bandTop, quietStart, du, extent: [g.theoremU, Math.max(last, ...want.map((w) => w.v + g.square))] };
}

/** The theorems in the order they stand across the map (top to bottom, or left to right). */
export function theoremOrder(arr: Arrangement = 'wide'): Theorem[] {
  const { pos } = mapPositions(arr);
  return [...THEOREMS].sort((a, b) => pos.get(a.name)![1] - pos.get(b.name)![1]);
}

/**
 * Names printed on the wide map: each route lemma's name, left-aligned under its mark, wrapped to the
 * room before the next mark in its row (or before the theorem column), if it takes at most
 * labelLines + 1 lines and its box clears every other mark and every name already placed. The others
 * are named when pressed.
 */
export function mapNames(arr: Arrangement = 'wide'): Map<string, string[]> {
  const g = ARRANGEMENTS[arr];
  const out = new Map<string, string[]>();
  if (g.labelLines === 0) return out;
  const L = mapLayout();
  const { pos } = mapPositions(arr);
  const boxes: [number, number, number, number][] = [];
  const marks = [...pos].map(([id, p]) => ({ id, p, r: id in L.layer ? g.r : g.square }));
  for (const l of LEMMAS) {
    if (!onRoute(l)) continue;
    const [u, v] = pos.get(l.id)!;
    const sameRow = LEMMAS.filter((m) => m.id !== l.id && L.row[m.id] === L.row[l.id] && L.layer[m.id] > L.layer[l.id]);
    const nextU = sameRow.length ? Math.min(...sameRow.map((m) => pos.get(m.id)![0])) - g.r - 6 : g.theoremU - g.square - 14;
    const lines = wrap(l.label, nextU - (u - g.r));
    if (!lines || lines.length > g.labelLines + 1) continue;
    const box = nameBox(u, v, lines, g);
    const hitsMark = marks.some((m) => m.id !== l.id && m.p[0] + m.r > box[0] && m.p[0] - m.r < box[2] && m.p[1] + m.r > box[1] && m.p[1] - m.r < box[3]);
    const hitsName = boxes.some((b) => b[0] < box[2] && box[0] < b[2] && b[1] < box[3] && box[1] < b[3]);
    if (hitsMark || hitsName) continue;
    boxes.push(box);
    out.set(l.id, lines);
  }
  return out;
}

/** The box [x0, y0, x1, y1] that a name of these lines takes under the mark at (u, v). */
export function nameBox(u: number, v: number, lines: string[], g: Geometry = ARRANGEMENTS.wide): [number, number, number, number] {
  return [u - g.r, v + g.r + 3, u - g.r + Math.max(...lines.map((t) => t.length)) * LABEL_ADVANCE, v + g.r + 14 + (lines.length - 1) * LABEL_LINE + 4];
}

function label(x: number, y: number, text: string, opts: Partial<Label> = {}): Label {
  return { kind: 'label', x, y, text, ink: 'ink', anchor: 'start', face: 'text', size: 'label', ...opts };
}

/** The marks of one lemma or theorem, centred at p (also used by the key and the tallies). */
export function markItems(kind: MarkKind, p: Pt, green: boolean, r: number = MAP_BOX.r, s: number = MAP_BOX.square): Item[] {
  const [x, y] = p;
  switch (kind) {
    case 'theorem':
      return [
        ...(green ? [{ kind: 'form', ink: 'green', coverage: 1, paths: [rect(x - s, y - s, 2 * s, 2 * s)], role: 'theorem-green' } as Item] : []),
        { kind: 'outline', ink: 'ink', weight: W_RING, paths: [rect(x - s, y - s, 2 * s, 2 * s)], role: 'theorem-ink' }
      ];
    case 'lean':
      return [
        ...(green ? [{ kind: 'form', ink: 'green', coverage: 1, paths: [ellipse(x, y, r, r)], role: 'lemma-green' } as Item] : []),
        { kind: 'ring', ink: 'ink', x, y, r, width: W_RING, role: 'lemma-ink' }
      ];
    case 'paper':
      return [{ kind: 'ring', ink: 'ink', x, y, r, width: W_RING, role: 'lemma-ink' }];
    case 'thin':
      return [{ kind: 'outline', ink: 'ink', weight: W_THIN, paths: [ellipse(x, y, r - 1.5, r - 1.5)], role: 'lemma-thin' }];
    case 'search':
      return [{ kind: 'outline', ink: 'ink', weight: W_THIN, paths: [ellipse(x, y, r - 1.5, r - 1.5)], dash: [2, 2.2], role: 'lemma-search' }];
  }
}

const KIND_ORDER: MarkKind[] = ['lean', 'paper', 'thin', 'search'];

/**
 * A band's tally: one mark per lemma listed under it, the route first (named in Lean, then paper
 * only), then, after a gap of one place, the lemmas off the final route. Returns the items, the
 * number of lines used, and the two counts that the band's count line states.
 */
export function bandTally(band: string, x0: number, y0: number, pitch: number, perLine: number, r: number, role = 'tally'):
  { items: Item[]; lines: number; lean: number; route: number } {
  const ls = LEMMAS.filter((l) => l.band === band);
  const order = (xs: Lemma[]) => [...xs].sort((a, b) => KIND_ORDER.indexOf(markKind(a)) - KIND_ORDER.indexOf(markKind(b)));
  const route = order(ls.filter(onRoute)), off = order(ls.filter((l) => !onRoute(l)));
  const seq: (Lemma | null)[] = [...route, ...(off.length ? [null, ...off] : [])];
  const items: Item[] = [];
  seq.forEach((l, i) => {
    if (!l) return;
    const x = x0 + r + (i % perLine) * pitch, y = y0 + r + Math.floor(i / perLine) * pitch;
    for (const it of markItems(markKind(l), [x, y], true, r, r)) items.push({ ...it, role: `${role}-${(it as { role?: string }).role}` } as Item);
  });
  return { items, lines: Math.ceil(seq.length / perLine), lean: route.filter((l) => l.lean.established).length, route: route.length };
}

/**
 * The proof map. Layers follow the order of use (left to right, or top to bottom), bands lie across;
 * the theorems stand past the last layer.
 */
export function proofMapFigure(st: ProofMapState, t = 1, words: ProofMapWords = PROOFMAP_WORDS, arr: Arrangement = 'wide'): ProofMap {
  const L = mapLayout();
  const g = ARRANGEMENTS[arr];
  const P = mapPositions(arr);
  const { pos, bandStart, bandEnd, extent } = P;
  const xy = (p: Pt): Pt => (arr === 'wide' ? p : [p[1], p[0]]);
  const sel = st.selected && isMark(st.selected) ? st.selected : null;
  const c = sel ? cone(sel) : null;
  // a join is drawn heavy if it lies on a chain from the pressed mark down to what it rests on, or up
  // to what rests on it
  const litJoin = (user: string, used: string) => sel !== null &&
    (((user === sel || c!.below.has(user)) && c!.below.has(used)) || ((used === sel || c!.above.has(used)) && c!.above.has(user)));
  const layerOf = (id: string) => (id in L.layer ? L.layer[id] : L.layers);
  const ink = (id: string) => phase(t, 0, 0.6) * (L.layers + 1) > layerOf(id); // ink printed by t
  const green = (id: string) => phase(t, 0.6, 1) * (L.layers + 1) > layerOf(id);
  const byId = new Map(LEMMAS.map((l) => [l.id, l]));
  const quiet = (id: string) => { const l = byId.get(id); return !!l && !onRoute(l); };
  const rOf = (id: string) => (quiet(id) ? g.rQuiet : g.r);
  const items: Item[] = [];

  if (arr === 'wide') {
    // each band: a rule across the sheet, its name, its count and its tally in the gutter, and the
    // name of its quiet rows
    for (const b of L.bandOrder) {
      const y = P.bandTop[b] - g.bandGap + 6;
      items.push({ kind: 'outline', ink: 'ink', weight: 0.5, paths: [poly([[0, y], [g.width, y]])], role: 'band-rule' });
      items.push(label(0, y + 20, words.bands[b], { size: 'small' }));
      // the count, wrapped to the gutter; the tally under it
      const room = g.u0 - g.r - 18;
      const probe = bandTally(b, 0, 0, 13, 13, 4.6);
      const countLines = wrap(words.count(probe.lean, probe.route), room) ?? [words.count(probe.lean, probe.route)];
      countLines.forEach((ln, i) => items.push(label(0, y + 36 + i * LABEL_LINE, ln, { ink: 'muted' })));
      const yt = y + 46 + (countLines.length - 1) * LABEL_LINE;
      const tally = bandTally(b, 0, yt, 13, Math.floor(room / 13), 4.6);
      if (t > 0) items.push(...tally.items);
      const q = P.quietStart[b];
      if (q !== null) {
        const yq = Math.max(q + 13, yt + tally.lines * 13 + 16);
        items.push(label(0, yq, words.offRoute, { ink: 'muted' }));
      }
    }
  } else {
    const lines: number[] = [];
    for (const b of L.bandOrder) {
      const text = words.bands[b];
      const w = text.length * 6.6;
      // a name that would run off the sheet's right edge is pulled back to end at the edge
      const x = Math.max(0, Math.min(bandStart[b], Math.max(g.width, extent[1] + 4) - w));
      let line = 0;
      while ((lines[line] ?? -Infinity) > x - 4) line++;
      // the next name on this line must clear this band's rule as well as its name
      lines[line] = Math.max(x + w, bandEnd[b]);
      const y = 12 + line * 15;
      items.push(label(x, y, text, { ink: 'muted' }));
      items.push({ kind: 'outline', ink: 'ink', weight: 0.6, paths: [poly([[x, y + 4], [bandEnd[b], y + 4]])], role: 'band-rule' });
    }
  }
  const path = (pts: Pt[]): SubPath => poly(pts.map(xy));

  // joins, lemma to lemma
  const marks = [...pos.values()];
  const names = mapNames(arr);
  const nameBoxes = [...names].map(([id, lines]) => nameBox(pos.get(id)![0], pos.get(id)![1], lines, g));
  const reversed = new Set(L.reversed);
  for (const e of EDGES) {
    if (!(ink(e.from) && ink(e.to))) continue;
    const a = pos.get(e.from)!, b = pos.get(e.to)!;
    const heavy = litJoin(e.from, e.to);
    const pts = reversed.has(`${e.from}>${e.to}`) || a[0] <= b[0]
      // a join that closes a cycle (the user lies before the lemma it uses): bowed
      ? join([a[0] + rOf(e.from), a[1]], [b[0] - rOf(e.to), b[1]], -g.dv * 1.2)
      : clearJoin([b[0] + rOf(e.to), b[1]], [a[0] - rOf(e.from), a[1]], marks, g, nameBoxes);
    const dash: [number, number] | undefined = e.kind === 'wildcard' ? [1.2, 2.6] : undefined;
    const w = heavy ? W_HEAVY : sel ? W_REST : quiet(e.from) || quiet(e.to) ? W_QUIET : W_JOIN;
    items.push({ kind: 'outline', ink: 'ink', weight: w, paths: [path(pts)], ...(dash ? { dash } : {}), role: heavy ? 'join-lit' : e.inCycle ? 'join-cycle' : 'join' });
  }
  // joins, lemma to theorem
  for (const th of THEOREMS) {
    for (const r of th.roots) {
      if (!(ink(r) && ink(th.name))) continue;
      const a = pos.get(r)!, b = pos.get(th.name)!;
      const heavy = litJoin(th.name, r);
      items.push({ kind: 'outline', ink: 'ink', weight: heavy ? W_HEAVY : sel ? W_REST : W_JOIN, paths: [path(join([a[0] + rOf(r), a[1]], [b[0] - g.square, b[1]]))], role: heavy ? 'join-lit' : 'join-theorem' });
    }
  }
  // names under the route marks (wide), and the pressed lemma's name if it has none printed
  if (arr === 'wide' && t >= 1) {
    for (const [id, lines] of names) {
      const [u, v] = pos.get(id)!;
      lines.forEach((ln, i) => items.push(label(u - g.r, v + g.r + 14 + i * LABEL_LINE, ln)));
    }
    if (sel && byId.has(sel) && !names.has(sel)) {
      const [u, v] = pos.get(sel)!;
      const lines = wrap(byId.get(sel)!.label, 230) ?? [byId.get(sel)!.label];
      lines.forEach((ln, i) => items.push(label(u - rOf(sel), v + rOf(sel) + 14 + i * LABEL_LINE, ln, { size: 'label' })));
    }
  }
  // marks
  const hits: Hit[] = [];
  // the number of a theorem is its place among the statements (THEOREMS: first, second, third
  // theorem, the lower bounds, the side results), wherever its square stands on the map
  const tallIndex = new Map(THEOREMS.map((th, i) => [th.name, i + 1]));
  for (const l of LEMMAS) {
    const p = xy(pos.get(l.id)!);
    const r = rOf(l.id);
    hits.push({ id: l.id, x: p[0], y: p[1], r: Math.max(r + 4, Math.min(g.dv / 2, 13)) });
    if (ink(l.id)) items.push(...markItems(markKind(l), p, green(l.id), r, g.square));
  }
  for (const th of THEOREMS) {
    const p = xy(pos.get(th.name)!);
    hits.push({ id: th.name, x: p[0], y: p[1], r: Math.max(g.square + 3, Math.min(g.theoremDv / 2, 16)) });
    if (!ink(th.name)) continue;
    items.push(...markItems('theorem', p, green(th.name), g.r, g.square));
    if (arr === 'wide') {
      items.push(label(p[0] + g.square + 14, p[1] - 1, words.theorems[th.short] ?? th.short, { size: 'small' }));
      items.push(label(p[0] + g.square + 14, p[1] + 14, th.short, { face: 'num', ink: 'muted' }));
    } else {
      // tall: numbered in the statements' order, matching the list printed under the figure
      items.push(label(p[0], p[1] + g.square + 14, String(tallIndex.get(th.name)), { face: 'num', anchor: 'middle' }));
    }
  }
  // the selection: a ring around the pressed mark
  if (sel && t >= 1) {
    const p = xy(pos.get(sel)!);
    const r = byId.has(sel) ? rOf(sel) : g.square * 1.2;
    items.push({ kind: 'ring', ink: 'ink', x: p[0], y: p[1], r: r + 5.5, width: 1.4, role: 'selected' });
  }
  const alt = `The proof map: ${LEMMAS.length} lemmas of the written proof, each joined to the lemmas it uses, and the ${THEOREMS.length} theorems stated in Lean.`;
  // tall: the rows run across; the box widens if the data has more rows than the nominal width holds
  const low = Math.max(extent[1], ...nameBoxes.map((b) => b[3]));
  const [w, h] = arr === 'wide' ? [g.width, low + 10] : [Math.max(g.width, extent[1] + 4), extent[0] + g.square + 20];
  return { width: w, height: h, items, alt, hits };
}

/** A glyph of the key, drawn with the same marks as the map: one mark, or a short join. */
export function keyGlyph(kind: MarkKind | 'join' | 'family' | 'cycle'): DisplayList {
  const g = ARRANGEMENTS.wide;
  const W = 34, H = 22;
  const items: Item[] = [];
  if (kind === 'join' || kind === 'family') {
    items.push({ kind: 'outline', ink: 'ink', weight: 1, paths: [poly([[2, H / 2], [W - 2, H / 2]])], ...(kind === 'family' ? { dash: [1.2, 2.6] as [number, number] } : {}), role: 'join' });
  } else if (kind === 'cycle') {
    items.push({ kind: 'outline', ink: 'ink', weight: 1, paths: [poly(join([4, H - 4], [W - 4, H - 4], -H * 0.9))], role: 'join-cycle' });
  } else {
    const r = kind === 'thin' || kind === 'search' ? g.rQuiet : g.r;
    items.push(...markItems(kind, [W / 2, H / 2], true, r, g.square * 0.8));
  }
  return { width: W, height: H, items, alt: '' };
}

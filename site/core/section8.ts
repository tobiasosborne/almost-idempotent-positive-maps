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

export type ProofMapWords = {
  /** Band names, by band. */
  bands: Record<string, string>;
  /** Plain names of the theorems, by Lean short name. */
  theorems: Record<string, string>;
};

export const PROOFMAP_WORDS: ProofMapWords = {
  bands: { N1: 'first theorem', N2: 'second theorem', N3: 'third theorem', Side: 'side result' },
  theorems: Object.fromEntries(THEOREMS.map((t) => [t.short, t.short])) as Record<string, string>
};

export type ProofMapState = { selected: string | null };

/** A pressable mark of the figure: its id (lemma id or Lean name), centre and radius of its target. */
export type Hit = { id: string; x: number; y: number; r: number };

export type ProofMap = DisplayList & { hits: Hit[] };

/**
 * Geometry of the two arrangements, in sheet units. The figure is computed in flow coordinates
 * (u along the order of use, v across it) and printed with u → x, v → y ('wide': for a sheet about
 * 900 px wide or more, the theorems in a column at the right with their names) or u → y, v → x
 * ('tall': for a phone, the theorems in a row at the foot, named by the list beside the figure).
 */
export const ARRANGEMENTS = {
  wide: {
    width: 960,
    /** start of the flow, and of the across axis */
    u0: 22, v0: 2,
    /** distance between rows (across), and extra space before each band (for its name) */
    dv: 27, bandGap: 30,
    /** the theorems: their u, the room between the last layer and them, their least spacing */
    theoremU: 760, fan: 64, theoremDv: 40,
    r: 6.5, square: 8.5
  },
  tall: {
    width: 360,
    u0: 40, v0: 10,
    dv: 17, bandGap: 10,
    theoremU: 600, fan: 70, theoremDv: 22,
    r: 5.5, square: 7
  }
} as const;

export type Arrangement = keyof typeof ARRANGEMENTS;

/** Kept for tests and the key: the wide geometry. */
export const MAP_BOX = ARRANGEMENTS.wide;

const W_JOIN = 0.7, W_HEAVY = 1.9, W_RING = 2, W_THIN = 1;
/** Joins outside the pressed mark's cone are printed lighter, so the cone reads at a glance. */
const W_REST = 0.4;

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

/** Bows tried, in order, for a join that would pass over a mark it does not join (in rows). */
const BOWS = [0, -0.5, 0.5, -1, 1, -1.5, 1.5];

/** How many marks other than the two ends a sampled join passes within `clear` of. */
export function marksPassed(pts: Pt[], marks: Pt[], ends: [Pt, Pt], clear: number, endRadius: number): number {
  const far = (m: Pt) => ends.every((e) => Math.hypot(m[0] - e[0], m[1] - e[1]) > endRadius);
  return marks.filter(far).filter((m) => pts.some((q) => Math.hypot(q[0] - m[0], q[1] - m[1]) < clear)).length;
}

/** The join from p0 to p3 whose bow (first in BOWS among the best) passes over the fewest other marks. */
function clearJoin(p0: Pt, p3: Pt, marks: Pt[], g: (typeof ARRANGEMENTS)[Arrangement]): Pt[] {
  let best = join(p0, p3), fewest = Infinity;
  for (const b of BOWS) {
    const pts = join(p0, p3, b * g.dv);
    const k = marksPassed(pts, marks, [p0, p3], g.r + 2.5, g.r * 2.5);
    if (k < fewest) { best = pts; fewest = k; }
    if (k === 0) break;
  }
  return best;
}

/** Positions of every mark in flow coordinates (u, v), the start of each band across, and the extent. */
export function mapPositions(arr: Arrangement = 'wide'): { pos: Map<string, Pt>; bandStart: Record<string, number>; bandEnd: Record<string, number>; extent: [number, number] } {
  const L = mapLayout();
  const g = ARRANGEMENTS[arr];
  const bandIndex = new Map<number, number>(); // row → index of its band in the band order
  L.bandOrder.forEach((b, i) => {
    for (const [r0, h] of L.bandRows[b].sub) for (let r = r0; r < r0 + h; r++) bandIndex.set(r, i);
  });
  const v = (row: number) => g.v0 + row * g.dv + (bandIndex.get(row)! + (arr === 'wide' ? 1 : 0)) * g.bandGap + g.r;
  const pos = new Map<string, Pt>();
  const du = (g.theoremU - g.fan - g.u0) / (L.layers - 1);
  for (const l of LEMMAS) pos.set(l.id, [g.u0 + L.layer[l.id] * du, v(L.row[l.id])]);
  const bandStart: Record<string, number> = {}, bandEnd: Record<string, number> = {};
  L.bandOrder.forEach((b) => {
    const rows = L.bandRows[b].sub.flatMap(([r0, h]) => Array.from({ length: h }, (_, k) => r0 + k));
    bandStart[b] = v(Math.min(...rows)) - g.r;
    bandEnd[b] = v(Math.max(...rows)) + g.r;
  });
  const last = v(L.rows - 1);
  // theorems: across, at the mean of the lemmas they are joined to, in that order, at least theoremDv apart
  const want = THEOREMS.map((t, i) => ({ t, i, v: t.roots.length ? t.roots.reduce((a, r) => a + pos.get(r)![1], 0) / t.roots.length : last }));
  want.sort((a, b) => a.v - b.v || a.i - b.i);
  let prev = -Infinity;
  for (const w of want) { w.v = Math.max(w.v, prev + g.theoremDv); prev = w.v; }
  const over = prev - last;
  if (over > 0) for (const w of want) w.v -= over;
  let next = Infinity;
  for (const w of [...want].reverse()) { w.v = Math.min(w.v, next - g.theoremDv); next = w.v; }
  const lo = Math.min(...want.map((w) => w.v));
  if (lo < g.v0 + g.r) for (const w of want) w.v += g.v0 + g.r - lo;
  for (const w of want) pos.set(w.t.name, [g.theoremU, w.v]);
  return { pos, bandStart, bandEnd, extent: [g.theoremU, Math.max(last, ...want.map((w) => w.v)) + g.r] };
}

/** The theorems in the order they stand across the map (top to bottom, or left to right). */
export function theoremOrder(arr: Arrangement = 'wide'): Theorem[] {
  const { pos } = mapPositions(arr);
  return [...THEOREMS].sort((a, b) => pos.get(a.name)![1] - pos.get(b.name)![1]);
}

function label(x: number, y: number, text: string, opts: Partial<Label> = {}): Label {
  return { kind: 'label', x, y, text, ink: 'ink', anchor: 'start', face: 'text', size: 'label', ...opts };
}

/** The marks of one lemma or theorem, centred at p (also used by the key). */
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

/**
 * The proof map. Layers follow the order of use (left to right, or top to bottom), bands lie across;
 * the theorems stand past the last layer.
 */
export function proofMapFigure(st: ProofMapState, t = 1, words: ProofMapWords = PROOFMAP_WORDS, arr: Arrangement = 'wide'): ProofMap {
  const L = mapLayout();
  const g = ARRANGEMENTS[arr];
  const { pos, bandStart, bandEnd, extent } = mapPositions(arr);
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
  const items: Item[] = [];

  // band names: wide, above each band at the left; tall, above the map, on as many lines as needed
  if (arr === 'wide') {
    for (const b of L.bandOrder) items.push(label(g.u0 - g.r, bandStart[b] - 9, words.bands[b], { ink: 'muted' }));
  } else {
    const lines: number[] = [];
    for (const b of L.bandOrder) {
      const text = words.bands[b];
      const w = text.length * 6.6;
      let line = 0;
      while ((lines[line] ?? -Infinity) > bandStart[b] - 4) line++;
      lines[line] = bandStart[b] + w;
      const y = 12 + line * 15;
      items.push(label(bandStart[b], y, text, { ink: 'muted' }));
      items.push({ kind: 'outline', ink: 'ink', weight: 0.6, paths: [poly([[bandStart[b], y + 4], [bandEnd[b], y + 4]])], role: 'band-rule' });
    }
  }
  const path = (pts: Pt[]): SubPath => poly(pts.map(xy));

  // joins, lemma to lemma
  const marks = [...pos.values()];
  const reversed = new Set(L.reversed);
  const quiet = (id: string) => { const l = LEMMAS.find((x) => x.id === id); return !!l && !onRoute(l); };
  for (const e of EDGES) {
    if (!(ink(e.from) && ink(e.to))) continue;
    const a = pos.get(e.from)!, b = pos.get(e.to)!;
    const heavy = litJoin(e.from, e.to);
    const pts = reversed.has(`${e.from}>${e.to}`) || a[0] <= b[0]
      // a join that closes a cycle (the user lies before the lemma it uses): bowed
      ? join([a[0] + g.r, a[1]], [b[0] - g.r, b[1]], -g.dv * 0.9)
      : clearJoin([b[0] + g.r, b[1]], [a[0] - g.r, a[1]], marks, g);
    const dash: [number, number] | undefined = e.kind === 'wildcard' ? [1.2, 2.6] : undefined;
    const w = heavy ? W_HEAVY : sel ? W_REST : quiet(e.from) || quiet(e.to) ? W_JOIN * 0.8 : W_JOIN;
    items.push({ kind: 'outline', ink: 'ink', weight: w, paths: [path(pts)], ...(dash ? { dash } : {}), role: heavy ? 'join-lit' : e.inCycle ? 'join-cycle' : 'join' });
  }
  // joins, lemma to theorem
  for (const th of THEOREMS) {
    for (const r of th.roots) {
      if (!(ink(r) && ink(th.name))) continue;
      const a = pos.get(r)!, b = pos.get(th.name)!;
      const heavy = litJoin(th.name, r);
      items.push({ kind: 'outline', ink: 'ink', weight: heavy ? W_HEAVY : sel ? W_REST : W_JOIN, paths: [path(join([a[0] + g.r, a[1]], [b[0] - g.square, b[1]]))], role: heavy ? 'join-lit' : 'join-theorem' });
    }
  }
  // marks
  const hits: Hit[] = [];
  const tallIndex = new Map([...THEOREMS].sort((a, b) => pos.get(a.name)![1] - pos.get(b.name)![1]).map((th, i) => [th.name, i + 1]));
  for (const l of LEMMAS) {
    const p = xy(pos.get(l.id)!);
    hits.push({ id: l.id, x: p[0], y: p[1], r: g.dv / 2 });
    if (ink(l.id)) items.push(...markItems(markKind(l), p, green(l.id), g.r, g.square));
  }
  for (const th of THEOREMS) {
    const p = xy(pos.get(th.name)!);
    hits.push({ id: th.name, x: p[0], y: p[1], r: Math.max(g.dv, g.theoremDv) / 2 });
    if (!ink(th.name)) continue;
    items.push(...markItems('theorem', p, green(th.name), g.r, g.square));
    if (arr === 'wide') {
      items.push(label(p[0] + g.square + 9, p[1] - 2, words.theorems[th.short] ?? th.short));
      items.push(label(p[0] + g.square + 9, p[1] + 12, th.short, { face: 'num', ink: 'muted' }));
    } else {
      // tall: numbered in the order across, matching the list printed under the figure
      items.push(label(p[0], p[1] + g.square + 14, String(tallIndex.get(th.name)), { face: 'num', anchor: 'middle' }));
    }
  }
  // the selection: a ring around the pressed mark
  if (sel && t >= 1) {
    const p = xy(pos.get(sel)!);
    items.push({ kind: 'ring', ink: 'ink', x: p[0], y: p[1], r: g.r + 5, width: 1.4, role: 'selected' });
  }
  const alt = `The proof map: ${LEMMAS.length} lemmas of the written proof, each joined to the lemmas it uses, and the ${THEOREMS.length} theorems stated in Lean.`;
  // tall: the rows run across; the box widens if the data has more rows than the nominal width holds
  const [w, h] = arr === 'wide' ? [g.width, extent[1] + 16] : [Math.max(g.width, extent[1] + 4), extent[0] + g.square + 20];
  return { width: w, height: h, items, alt, hits };
}

/** A glyph of the key, drawn with the same marks as the map: one mark, or a short join. */
export function keyGlyph(kind: MarkKind | 'join' | 'family' | 'cycle'): DisplayList {
  const g = ARRANGEMENTS.wide;
  const W = 34, H = 20;
  const items: Item[] = [];
  if (kind === 'join' || kind === 'family') {
    items.push({ kind: 'outline', ink: 'ink', weight: W_JOIN * 1.4, paths: [poly([[2, H / 2], [W - 2, H / 2]])], ...(kind === 'family' ? { dash: [1.2, 2.6] as [number, number] } : {}), role: 'join' });
  } else if (kind === 'cycle') {
    items.push({ kind: 'outline', ink: 'ink', weight: W_JOIN * 1.4, paths: [poly(join([4, H - 4], [W - 4, H - 4], -H * 0.9))], role: 'join-cycle' });
  } else {
    items.push(...markItems(kind, [W / 2, H / 2], true, g.r, g.square));
  }
  return { width: W, height: H, items, alt: '' };
}

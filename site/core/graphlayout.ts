/**
 * A small deterministic layered layout for a dependency graph (used by the proof map of sheet 8).
 * Pure: the same input gives the same output, with no randomness and no clock.
 *
 * Input: nodes, each in a band (a group to be kept together, e.g. "lemmas listed under the first
 * theorem") and a sub-band (0 for the route, 1 for the quiet rows below it); edges `from` uses `to`.
 * The graph need not be acyclic.
 *
 * Steps:
 * 1. Cycles. A depth-first search from the given start nodes (then from every other node in input
 *    order) follows the uses-edges; an edge to a node still on the stack closes a cycle and is set
 *    aside for layering (`reversed`). The rest is acyclic.
 * 2. Layers (columns, left to right in the order of use). First as soon as possible: a node that uses
 *    nothing is in layer 0, any other one layer after the latest node it uses. Then every node that is
 *    used by something is moved right, to one layer before the earliest node that uses it, so that a
 *    lemma sits next to its first user. Every acyclic edge goes from a later layer to an earlier one.
 *    Last, the quiet nodes (sub-band 1) are spread out: taken in the order of use, each goes to the
 *    layer between its latest used node and its earliest user that holds the fewest quiet nodes of
 *    its band so far (a node nobody uses may go at most one layer further right).
 * 3. Band order. A band with no edge to another band goes last (in the order given). Every order of
 *    the other bands is tried; the one whose finished layout (steps 4 and 5) has the fewest proper
 *    crossings of the straight segments joining the ends of each edge wins, ties going to the
 *    earlier order in the enumeration (which starts from the order given).
 * 4. Crossing reduction. Within each layer nodes are sorted by (band, sub-band, barycentre of their
 *    neighbours' positions), sweeping left to right and right to left a fixed number of times.
 * 5. Rows. Each (band, sub-band) has as many rows as its fullest layer. The quiet rows of the first
 *    band lie above its route rows, those of every other band below, so the routes sit together. Within a layer the nodes of
 *    a sub-band keep their order and are put on the rows nearest the mean row of their neighbours.
 */

export type GNode = { id: string; band: string; sub: 0 | 1 };
/** `from` uses `to`. */
export type GEdge = { from: string; to: string };

export type LayoutInput = {
  nodes: GNode[];
  edges: GEdge[];
  /** Band names in the preferred order (ties in step 3 go to this order). */
  bands: string[];
  /** Start nodes of the cycle search, in order (e.g. the nodes the headline results cite). */
  starts: string[];
  /** Number of barycentre sweeps (each one left-to-right and one right-to-left). */
  sweeps?: number;
};

export type Layout = {
  layer: Record<string, number>;
  layers: number;
  /** Edges set aside to break cycles, as `from>to`. */
  reversed: string[];
  bandOrder: string[];
  /** The global row of each node (all bands stacked), and the band it lies in. */
  row: Record<string, number>;
  /** The row ranges of each band and sub-band: [first row, number of rows]. */
  bandRows: Record<string, { sub: [number, number][] }>;
  rows: number;
  crossings: number;
};

const key = (e: GEdge) => `${e.from}>${e.to}`;

/** Step 1: edges closing a cycle in a depth-first search, in a fixed order. */
export function cycleBreakers(nodes: GNode[], edges: GEdge[], starts: string[]): Set<string> {
  const uses = new Map<string, string[]>(nodes.map((n) => [n.id, []]));
  for (const e of edges) uses.get(e.from)!.push(e.to);
  const state = new Map<string, 0 | 1 | 2>(); // 1 on stack, 2 done
  const out = new Set<string>();
  const visit = (v: string) => {
    state.set(v, 1);
    for (const w of uses.get(v)!) {
      const s = state.get(w) ?? 0;
      if (s === 1) out.add(`${v}>${w}`);
      else if (s === 0) visit(w);
    }
    state.set(v, 2);
  };
  for (const v of [...starts, ...nodes.map((n) => n.id)]) if (!state.get(v)) visit(v);
  return out;
}

/** Step 2: layers, from the acyclic edges. */
export function layering(nodes: GNode[], edges: GEdge[]): Record<string, number> {
  const uses = new Map<string, string[]>(nodes.map((n) => [n.id, []]));
  const users = new Map<string, string[]>(nodes.map((n) => [n.id, []]));
  for (const e of edges) { uses.get(e.from)!.push(e.to); users.get(e.to)!.push(e.from); }
  // topological order (uses first), Kahn's algorithm in input order
  const indeg = new Map(nodes.map((n) => [n.id, uses.get(n.id)!.length]));
  const order: string[] = [];
  const queue = nodes.filter((n) => indeg.get(n.id) === 0).map((n) => n.id);
  while (queue.length) {
    const v = queue.shift()!;
    order.push(v);
    for (const u of users.get(v)!) {
      indeg.set(u, indeg.get(u)! - 1);
      if (indeg.get(u) === 0) queue.push(u);
    }
  }
  if (order.length !== nodes.length) throw new Error('layering: the edges given are not acyclic');
  const layer: Record<string, number> = {};
  for (const v of order) layer[v] = Math.max(-1, ...uses.get(v)!.map((w) => layer[w])) + 1;
  for (const v of [...order].reverse()) {
    const us = users.get(v)!;
    if (us.length) layer[v] = Math.max(layer[v], Math.min(...us.map((u) => layer[u])) - 1);
  }
  return layer;
}

/** Step 2, last part: spread the quiet nodes over the layers they may take. */
export function spreadQuiet(nodes: GNode[], edges: GEdge[], layer: Record<string, number>): Record<string, number> {
  const out = { ...layer };
  const uses = new Map<string, string[]>(nodes.map((n) => [n.id, []]));
  const users = new Map<string, string[]>(nodes.map((n) => [n.id, []]));
  for (const e of edges) { uses.get(e.from)!.push(e.to); users.get(e.to)!.push(e.from); }
  const L = Math.max(...Object.values(layer)) + 1;
  const count = new Map<string, number>();
  const ck = (band: string, l: number) => `${band}@${l}`;
  for (const n of nodes) if (n.sub === 0) continue; else count.set(ck(n.band, layer[n.id]), 0);
  // order of use: by current layer, then input order (a valid topological order of the acyclic edges)
  const quiet = nodes.filter((n) => n.sub === 1).sort((a, b) => layer[a.id] - layer[b.id] || nodes.indexOf(a) - nodes.indexOf(b));
  for (const n of quiet) {
    const lo = Math.max(-1, ...uses.get(n.id)!.map((w) => out[w])) + 1;
    const us = users.get(n.id)!;
    const hi = us.length ? Math.min(...us.map((u) => out[u])) - 1 : Math.min(L - 1, lo + 1);
    let best = lo, bestCount = Infinity;
    for (let l = lo; l <= Math.max(lo, hi); l++) {
      const c = count.get(ck(n.band, l)) ?? 0;
      if (c < bestCount) { best = l; bestCount = c; }
    }
    out[n.id] = best;
    count.set(ck(n.band, best), bestCount + 1);
  }
  return out;
}

function permutations<T>(xs: T[]): T[][] {
  if (xs.length <= 1) return [xs];
  return xs.flatMap((x, i) => permutations([...xs.slice(0, i), ...xs.slice(i + 1)]).map((p) => [x, ...p]));
}

function order(input: LayoutInput, layer: Record<string, number>, bandOrder: string[], edges: GEdge[]) {
  const band = new Map(input.nodes.map((n) => [n.id, n]));
  const bandIx = (id: string) => bandOrder.indexOf(band.get(id)!.band) * 2 + band.get(id)!.sub;
  const nbrs = new Map<string, string[]>(input.nodes.map((n) => [n.id, []]));
  for (const e of edges) { nbrs.get(e.from)!.push(e.to); nbrs.get(e.to)!.push(e.from); }
  const L = Math.max(...Object.values(layer)) + 1;
  const cols: string[][] = Array.from({ length: L }, () => []);
  for (const n of input.nodes) cols[layer[n.id]].push(n.id);
  const pos: Record<string, number> = {};
  const setPos = () => cols.forEach((c) => c.forEach((id, i) => { pos[id] = i / Math.max(1, c.length - 1); }));
  for (const c of cols) c.sort((a, b) => bandIx(a) - bandIx(b));
  setPos();
  const sweeps = input.sweeps ?? 6;
  for (let s = 0; s < sweeps; s++) {
    for (const dir of [1, -1]) {
      const seq = dir === 1 ? cols.map((_, i) => i) : cols.map((_, i) => L - 1 - i);
      for (const li of seq) {
        const c = cols[li];
        const bary = new Map(c.map((id) => {
          const ns = nbrs.get(id)!.filter((w) => (dir === 1 ? layer[w] < li : layer[w] > li));
          return [id, ns.length ? ns.reduce((a, w) => a + pos[w], 0) / ns.length : pos[id]];
        }));
        c.sort((a, b) => bandIx(a) - bandIx(b) || bary.get(a)! - bary.get(b)! || 0);
        c.forEach((id, i) => { pos[id] = i / Math.max(1, c.length - 1); });
      }
    }
  }
  return { cols };
}

/** Proper crossings of the straight segments joining (layer, row) of the two ends of every edge. */
export function geometricCrossings(edges: GEdge[], layer: Record<string, number>, row: Record<string, number>): number {
  const seg = edges.map((e) => [layer[e.from], row[e.from], layer[e.to], row[e.to]]);
  const orient = (ax: number, ay: number, bx: number, by: number, cx: number, cy: number) =>
    Math.sign((bx - ax) * (cy - ay) - (by - ay) * (cx - ax));
  let c = 0;
  for (let i = 0; i < seg.length; i++) {
    for (let j = i + 1; j < seg.length; j++) {
      const [a1, a2, b1, b2] = [seg[i].slice(0, 2), seg[i].slice(2), seg[j].slice(0, 2), seg[j].slice(2)];
      const shared = [a1, a2].some((p) => [b1, b2].some((q) => p[0] === q[0] && p[1] === q[1]));
      if (shared) continue;
      const d1 = orient(a1[0], a1[1], a2[0], a2[1], b1[0], b1[1]), d2 = orient(a1[0], a1[1], a2[0], a2[1], b2[0], b2[1]);
      const d3 = orient(b1[0], b1[1], b2[0], b2[1], a1[0], a1[1]), d4 = orient(b1[0], b1[1], b2[0], b2[1], a2[0], a2[1]);
      if (d1 * d2 < 0 && d3 * d4 < 0) c++;
    }
  }
  return c;
}

export function rowsFor(input: LayoutInput, layer: Record<string, number>, bandOrder: string[]) {
  const { cols } = order(input, layer, bandOrder, input.edges);
  const node = new Map(input.nodes.map((n) => [n.id, n]));
  const groupKey = (id: string) => `${node.get(id)!.band}/${node.get(id)!.sub}`;
  const height = new Map<string, number>();
  for (const c of cols) {
    const count = new Map<string, number>();
    for (const id of c) count.set(groupKey(id), (count.get(groupKey(id)) ?? 0) + 1);
    for (const [g, k] of count) height.set(g, Math.max(height.get(g) ?? 0, k));
  }
  const bandRows: Layout['bandRows'] = {};
  const first = new Map<string, number>();
  let rows = 0;
  bandOrder.forEach((b, i) => {
    bandRows[b] = { sub: [[0, 0], [0, 0]] };
    for (const s of i === 0 ? [1, 0] : [0, 1]) {
      const h = height.get(`${b}/${s}`) ?? 0;
      first.set(`${b}/${s}`, rows);
      bandRows[b].sub[s] = [rows, h];
      rows += h;
    }
  });
  const row: Record<string, number> = {};
  for (const c of cols) {
    const seen = new Map<string, number>();
    for (const id of c) { const g = groupKey(id); const k = seen.get(g) ?? 0; row[id] = first.get(g)! + k; seen.set(g, k + 1); }
  }
  // pull rows towards the mean row of the neighbours, keeping order and bounds within the group
  const nbrs = new Map<string, string[]>(input.nodes.map((n) => [n.id, []]));
  for (const e of input.edges) { nbrs.get(e.from)!.push(e.to); nbrs.get(e.to)!.push(e.from); }
  for (let pass = 0; pass < 4; pass++) {
    for (const c of cols) {
      const groups = new Map<string, string[]>();
      for (const id of c) { const g = groupKey(id); if (!groups.has(g)) groups.set(g, []); groups.get(g)!.push(id); }
      for (const [g, ids] of groups) {
        const lo = first.get(g)!, hi = lo + height.get(g)! - 1;
        const want = ids.map((id) => {
          const inGroup = nbrs.get(id)!.filter((w) => groupKey(w) === g);
          const use = inGroup.length ? inGroup : nbrs.get(id)!;
          return use.length ? Math.round(use.reduce((a, w) => a + row[w], 0) / use.length) : row[id];
        });
        const r = want.map((w) => Math.min(hi, Math.max(lo, w)));
        for (let i = 1; i < r.length; i++) r[i] = Math.max(r[i], r[i - 1] + 1);
        for (let i = r.length - 1; i >= 0; i--) r[i] = Math.min(r[i], hi - (r.length - 1 - i));
        for (let i = 1; i < r.length; i++) r[i] = Math.max(r[i], r[i - 1] + 1);
        ids.forEach((id, i) => { row[id] = r[i]; });
      }
    }
  }
  return { row, bandRows, rows };
}

/** The whole layout (steps 1 to 5). */
export function layoutGraph(input: LayoutInput): Layout {
  const broken = cycleBreakers(input.nodes, input.edges, input.starts);
  const acyclic = input.edges.filter((e) => !broken.has(key(e)));
  const layer = spreadQuiet(input.nodes, acyclic, layering(input.nodes, acyclic));
  const L = Math.max(...Object.values(layer)) + 1;
  let best: (ReturnType<typeof rowsFor> & { bandOrder: string[]; crossings: number }) | null = null;
  const bandOf = new Map(input.nodes.map((n) => [n.id, n.band]));
  const linked = new Set(input.edges.filter((e) => bandOf.get(e.from) !== bandOf.get(e.to)).flatMap((e) => [bandOf.get(e.from)!, bandOf.get(e.to)!]));
  const alone = input.bands.filter((b) => !linked.has(b));
  for (const head of permutations(input.bands.filter((b) => linked.has(b)))) {
    const bandOrder = [...head, ...alone];
    const r = rowsFor(input, layer, bandOrder);
    const crossings = geometricCrossings(input.edges, layer, r.row);
    if (!best || crossings < best.crossings) best = { ...r, bandOrder, crossings };
  }
  const b = best!;
  return { layer, layers: L, reversed: [...broken].sort(), bandOrder: b.bandOrder, row: b.row, bandRows: b.bandRows, rows: b.rows, crossings: b.crossings };
}

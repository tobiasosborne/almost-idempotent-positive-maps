import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { cycleBreakers, geometricCrossings, layering, layoutGraph, spreadQuiet } from './graphlayout.ts';
import type { GEdge, GNode } from './graphlayout.ts';
import {
  ARRANGEMENTS, BANDS, EDGES, LEMMAS, THEOREMS, axiomNames, cone, counts, keyGlyph, mapLayout, mapPositions, markKind,
  onRoute, proofMapFigure, theoremOrder, bandTally, mapNames, wrap, LABEL_ADVANCE, LABEL_LINE, resolveMark, PRINT_AXIOMS, nameBox
} from './section8.ts';
import { cmapCodepoints } from './fontcmap.ts';
import type { Arrangement } from './section8.ts';
import { inksUsed, withRole } from './display.ts';
import type { Form, Outline, Ring } from './display.ts';
import { toSvg } from './svg.ts';

const proofmap = JSON.parse(readFileSync(new URL('../data/proofmap.json', import.meta.url), 'utf8'));
const counted = JSON.parse(readFileSync(new URL('../data/counts.json', import.meta.url), 'utf8'));
const excerpts = JSON.parse(readFileSync(new URL('../data/lean-excerpts.json', import.meta.url), 'utf8'));

// ---------------------------------------------------------------------------------------------
// The layout function on small graphs

const n = (id: string, band = 'A', sub: 0 | 1 = 0): GNode => ({ id, band, sub });
const e = (from: string, to: string): GEdge => ({ from, to });

test('layout: a chain is laid out one layer per step, users to the right', () => {
  const L = layoutGraph({ nodes: [n('a'), n('b'), n('c')], edges: [e('c', 'b'), e('b', 'a')], bands: ['A'], starts: ['c'] });
  assert.deepEqual([L.layer.a, L.layer.b, L.layer.c], [0, 1, 2]);
  assert.equal(L.reversed.length, 0);
});

test('layout: a lemma with no dependencies sits one layer before its first user', () => {
  // d uses c uses b uses a; x uses nothing and is used by d only
  const layer = layering([n('a'), n('b'), n('c'), n('d'), n('x')], [e('b', 'a'), e('c', 'b'), e('d', 'c'), e('d', 'x')]);
  assert.equal(layer.x, layer.d - 1);
  assert.equal(layer.a, 0);
});

test('layout: cycles are broken by the depth-first search, the rest layered', () => {
  const nodes = [n('r'), n('p'), n('q')];
  const edges = [e('r', 'p'), e('p', 'q'), e('q', 'p')];
  const broken = cycleBreakers(nodes, edges, ['r']);
  assert.deepEqual([...broken], ['q>p']);
  const L = layoutGraph({ nodes, edges, bands: ['A'], starts: ['r'] });
  assert.ok(L.layer.r > L.layer.p && L.layer.p > L.layer.q);
  assert.throws(() => layering(nodes, edges));
});

test('layout: deterministic, and every acyclic edge goes from a later layer to an earlier one', () => {
  const a = mapLayout();
  const b = layoutGraph({
    nodes: LEMMAS.map((l) => ({ id: l.id, band: l.band, sub: onRoute(l) ? 0 : 1 })), edges: EDGES, bands: BANDS,
    starts: THEOREMS.flatMap((t) => t.roots)
  });
  assert.deepEqual(a, b);
  const reversed = new Set(a.reversed);
  for (const x of EDGES) {
    if (reversed.has(`${x.from}>${x.to}`)) continue;
    assert.ok(a.layer[x.from] > a.layer[x.to], `${x.from} → ${x.to}`);
  }
});

test('layout: quiet nodes are spread without breaking the order of use', () => {
  const nodes = [n('a'), n('u', 'A', 1), n('v', 'A', 1), n('w', 'A', 1), n('z')];
  const edges = [e('z', 'a'), e('z', 'u'), e('z', 'v'), e('z', 'w'), e('u', 'a'), e('v', 'a'), e('w', 'a')];
  const layer = spreadQuiet(nodes, edges, layering(nodes, edges));
  for (const x of edges) assert.ok(layer[x.from] > layer[x.to]);
});

test('layout: rows are distinct within a layer and lie inside their band', () => {
  const L = mapLayout();
  const seen = new Set<string>();
  for (const l of LEMMAS) {
    const k = `${L.layer[l.id]}:${L.row[l.id]}`;
    assert.ok(!seen.has(k), `two lemmas at ${k}`);
    seen.add(k);
    const [r0, h] = L.bandRows[l.band].sub[onRoute(l) ? 0 : 1];
    assert.ok(L.row[l.id] >= r0 && L.row[l.id] < r0 + h, `${l.id} outside its band`);
  }
});

test('layout: the band order chosen has no more crossings than the order of the lemma table', () => {
  const L = mapLayout();
  assert.equal(L.bandOrder[L.bandOrder.length - 1], 'Side', 'the side result is joined to no other band, so it goes last');
  const table = layoutGraph({
    nodes: LEMMAS.map((l) => ({ id: l.id, band: l.band, sub: onRoute(l) ? 0 : 1 })), edges: EDGES, bands: ['N1', 'N2', 'N3', 'Side'],
    starts: THEOREMS.flatMap((t) => t.roots)
  });
  assert.equal(L.crossings, geometricCrossings(EDGES, L.layer, L.row));
  assert.ok(L.crossings <= table.crossings);
});

// ---------------------------------------------------------------------------------------------
// The data as read

test('data: 56 lemmas, 111 joins, 8 theorems, 3 axioms, as the data files record', () => {
  const c = counts();
  assert.equal(c.lemmas, proofmap.checks.nodeCount);
  assert.equal(c.joins, proofmap.checks.edgeCount);
  assert.equal(c.lean, proofmap.checks.nodesWithLeanCounterpart);
  assert.equal(c.accepted, counted.nodesByStatus.counts.accepted);
  assert.equal(c.dropped, counted.nodesByStatus.counts['off-path'] + counted.nodesByStatus.counts.superseded + counted.nodesByStatus.counts.draft);
  assert.equal(c.searches, counted.nodesByStatus.counts.explored);
  assert.equal(c.lemmas, c.accepted + c.dropped + c.searches);
  assert.equal(c.theorems, excerpts.theorems.length);
  assert.deepEqual(axiomNames(), ['propext', 'Classical.choice', 'Quot.sound']);
  // every theorem's #print axioms line names exactly these three
  for (const t of THEOREMS) assert.ok(excerpts.printAxioms.text.includes(`'${t.name}' depends on axioms: [propext, Classical.choice, Quot.sound]`));
  assert.ok(excerpts.printAxioms.text.endsWith('CHECK PASSED'));
});

test('data: theorems are joined only to lemmas Main.lean cites; the optimality of the first rate is not', () => {
  const byName = new Map(THEOREMS.map((t) => [t.short, t]));
  assert.deepEqual(byName.get('n1')!.roots.sort(), ['n1-jordan', 'n1-spectral']);
  assert.deepEqual(byName.get('n2')!.roots, ['t2-effective']);
  assert.deepEqual(byName.get('n3')!.roots, ['t3-linear-general']);
  assert.deepEqual(byName.get('n3_lower_bound_abstract')!.roots, ['t3-linear-general']);
  assert.deepEqual(byName.get('side_spin')!.roots, ['s-spin']);
  assert.deepEqual(byName.get('side_simplex')!.roots, ['s-simplex']);
  assert.deepEqual(byName.get('jbModel_laws')!.roots, []);
  for (const t of THEOREMS) assert.ok(!t.roots.includes('n1-sharp'));
});

test('data: the cone of a theorem is what it rests on through the joins', () => {
  assert.deepEqual([...cone('AlmostIdempotent.n1').below].sort(), ['n1-holes', 'n1-jordan', 'n1-spectral', 'n1-weighted-kadison']);
  assert.equal(cone('AlmostIdempotent.jbModel_laws').below.size, 0);
  assert.ok(cone('n1-spectral').above.has('AlmostIdempotent.n3'));
});

// ---------------------------------------------------------------------------------------------
// The figure

const kinds = (list: ReturnType<typeof proofMapFigure>) => list.items;

for (const arr of ['wide', 'tall'] as Arrangement[]) {
  test(`figure (${arr}): one mark per lemma and theorem, green exactly where the data has a Lean counterpart`, () => {
    const f = proofMapFigure({ selected: null }, 1, undefined, arr);
    assert.equal(f.hits.length, LEMMAS.length + THEOREMS.length);
    const greenLemmas = withRole(f, 'lemma-green') as Form[];
    assert.equal(greenLemmas.length, LEMMAS.filter((l) => l.status === 'accepted' && l.lean.established).length);
    assert.equal(withRole(f, 'theorem-green').length, THEOREMS.length);
    // every lemma with a counterpart is accepted (so it is drawn as a disc, not a thin ring)
    for (const l of LEMMAS) if (l.lean.established) assert.equal(markKind(l), 'lean', l.id);
    // the green impression registers exactly with the ink one (same centre)
    const rings = withRole(f, 'lemma-ink') as Ring[];
    for (const g of greenLemmas) {
      const p = g.paths[0];
      assert.equal(p.kind, 'ellipse');
      if (p.kind === 'ellipse') assert.ok(rings.some((r) => r.x === p.cx && r.y === p.cy && r.r === p.rx));
    }
    assert.equal(withRole(f, 'lemma-search').length, LEMMAS.filter((l) => l.status === 'explored').length);
    // joins: one per edge, plus one per theorem root
    const joins = kinds(f).filter((i) => i.kind === 'outline' && /^join/.test(i.role ?? ''));
    assert.equal(joins.length, EDGES.length + THEOREMS.reduce((a, t) => a + t.roots.length, 0));
    assert.equal(withRole(f, 'join-lit').length, 0);
    // the figure prints only ink and green
    assert.deepEqual(inksUsed(f).sort(), ['green', 'ink']);
    // marks inside the box, at least one row apart
    const g = ARRANGEMENTS[arr];
    for (const h of f.hits) assert.ok(h.x >= 0 && h.x <= f.width && h.y >= 0 && h.y <= f.height, `${h.id} at ${h.x},${h.y}`);
    for (let i = 0; i < f.hits.length; i++) for (let j = i + 1; j < f.hits.length; j++) {
      const a = f.hits[i], b = f.hits[j];
      assert.ok(Math.hypot(a.x - b.x, a.y - b.y) >= Math.min(g.dv, g.theoremDv) - 1e-9, `${a.id} and ${b.id} overlap`);
    }
    assert.ok(toSvg(f).startsWith('<svg'));
  });
}

test('figure: pressing a theorem draws heavy exactly the joins of its cone', () => {
  const f = proofMapFigure({ selected: 'AlmostIdempotent.n1' });
  const lit = withRole(f, 'join-lit') as Outline[];
  // n1 → n1-jordan, n1 → n1-spectral, n1-jordan → n1-holes, n1-jordan → n1-spectral,
  // n1-holes → n1-weighted-kadison, n1-weighted-kadison → n1-spectral
  assert.equal(lit.length, 6);
  assert.equal(withRole(f, 'selected').length, 1);
});

test('figure: t = 0 prints nothing but the band names, counts and rules; t = 0.6 all ink and no green; t = 1 everything', () => {
  const f0 = proofMapFigure({ selected: null }, 0);
  assert.ok(f0.items.every((i) => i.kind === 'label' || (i as Outline).role === 'band-rule'));
  const f6 = proofMapFigure({ selected: null }, 0.6);
  assert.equal(withRole(f6, 'lemma-green').length + withRole(f6, 'theorem-green').length, 0);
  assert.equal(withRole(f6, 'lemma-ink').length, withRole(proofMapFigure({ selected: null }, 1), 'lemma-ink').length);
});

test('figure: labels are at least 12 px at the nominal width, and the wide labels fit the box', () => {
  const f = proofMapFigure({ selected: null }, 1);
  const labels = f.items.filter((i) => i.kind === 'label');
  assert.ok(labels.length >= THEOREMS.length * 2);
  // .fig-label is 13 px (marks.css); the longest theorem name must fit to the right of its square
  const css = readFileSync(new URL('./marks.css', import.meta.url), 'utf8');
  assert.match(css, /\.fig-label\{[^}]*font-size:13px/);
  for (const l of labels) if (l.kind === 'label') assert.ok(l.x + l.text.length * 7.2 <= f.width + 40, `label “${l.text}” runs out of the figure`);
});

test('one order: the tall map numbers each theorem by its place among the statements', () => {
  assert.deepEqual(THEOREMS.slice(0, 3).map((t) => t.short), ['n1', 'n2', 'n3']);
  const f = proofMapFigure({}, 1, undefined, 'tall');
  THEOREMS.forEach((t, i) => {
    const num = f.items.find((it) => it.kind === 'label' && it.face === 'num' && it.text === String(i + 1));
    assert.ok(num, `no number ${i + 1} for ${t.short}`);
  });
  // the squares themselves stand where their lemmas are, so the numbers are not in order down the map
  assert.notDeepEqual(theoremOrder('tall').map((t) => t.short), THEOREMS.map((t) => t.short));
});

test('key glyphs draw the same marks as the map', () => {
  assert.equal(withRole(keyGlyph('lean'), 'lemma-green').length, 1);
  assert.equal(withRole(keyGlyph('paper'), 'lemma-green').length, 0);
  assert.equal(withRole(keyGlyph('theorem'), 'theorem-green').length, 1);
  assert.equal(withRole(keyGlyph('cycle'), 'join-cycle').length, 1);
});

test('links: a mark is named by its lemma id, its full Lean name or its short Lean name', () => {
  assert.equal(resolveMark('n1'), 'AlmostIdempotent.n1');
  assert.equal(resolveMark('side_spin'), 'AlmostIdempotent.side_spin');
  assert.equal(resolveMark('AlmostIdempotent.n3'), 'AlmostIdempotent.n3');
  for (const t of THEOREMS) assert.equal(resolveMark(t.short), t.name);
  for (const l of LEMMAS) assert.equal(resolveMark(l.id), l.id);
  assert.equal(resolveMark('nonsense'), null);
  assert.equal(resolveMark(null), null);
});

test('band tallies: one mark per lemma of the band, and the counts are those of the data', () => {
  for (const b of BANDS) {
    const ls = LEMMAS.filter((l) => l.band === b);
    const t = bandTally(b, 0, 0, 13, 13, 4.6);
    const marks = t.items.filter((i) => /^tally-(lemma-ink|lemma-thin|lemma-search)$/.test((i as Ring).role ?? ''));
    assert.equal(marks.length, ls.length, b);
    assert.equal(t.route, ls.filter(onRoute).length);
    assert.equal(t.lean, ls.filter((l) => onRoute(l) && l.lean.established).length);
    assert.equal(withRole({ width: 0, height: 0, items: t.items, alt: '' }, 'tally-lemma-green').length, ls.filter((l) => markKind(l) === 'lean').length);
  }
});

test('names on the wide map: route lemmas only, wrapped within their room, clear of every other mark', () => {
  const names = mapNames('wide');
  const g = ARRANGEMENTS.wide;
  const { pos } = mapPositions('wide');
  assert.ok(names.size >= 20, `only ${names.size} route lemmas named`);
  for (const [id, lines] of names) {
    const l = LEMMAS.find((m) => m.id === id)!;
    assert.ok(onRoute(l));
    assert.equal(lines.join(' ').replace(/- /g, '-'), l.label);
    const [u, v] = pos.get(id)!;
    const [x0, y0, x1, y1] = nameBox(u, v, lines);
    for (const [other, p] of pos) {
      if (other === id) continue;
      const r = THEOREMS.some((t) => t.name === other) ? g.square : g.r;
      const inside = p[0] + r > x0 && p[0] - r < x1 && p[1] + r > y0 && p[1] - r < y1;
      assert.ok(!inside, `the name of ${id} runs over ${other}`);
    }
    for (const [o, ol] of names) {
      if (o === id) continue;
      const [a0, b0, a1, b1] = nameBox(pos.get(o)![0], pos.get(o)![1], ol);
      assert.ok(!(a0 < x1 && x0 < a1 && b0 < y1 && y0 < b1), `the names of ${id} and ${o} overlap`);
    }
  }
  assert.deepEqual(wrap('a b-c', 1000), ['a b-c']);
  assert.equal(wrap('abcdefghij', 3 * LABEL_ADVANCE), null);
});

test('code face: every character of the eight statements and the #print axioms output has a glyph', () => {
  const text = THEOREMS.map((t) => t.text).join('') + PRINT_AXIOMS.text;
  const outside = [...new Set([...text])].filter((c) => c.codePointAt(0)! > 0x7e).sort();
  // the characters outside ASCII, listed so that a new one is noticed
  assert.deepEqual(outside.join(''), '±²·¹ΔΕΥΦΨεηᵏ‖•⁰⁵⁶⁷⁸⁹⁻₀ₗₙℂℕℝ→↦∀∃∘∞∧≃≤≥⊗');
  // Section8.svelte sets code in 'S8 Code' (this file) first
  const svelte = readFileSync(new URL('../web/src/lib/components/Section8.svelte', import.meta.url), 'utf8');
  assert.match(svelte, /font-family: 'S8 Code';\s*src: url\('..\/..\/..\/..\/design\/fonts\/NotoSansMono-Regular.ttf'\)/);
  assert.match(svelte, /--f-code: 'S8 Code'/);
  const cmap = cmapCodepoints(readFileSync(new URL('../design/fonts/NotoSansMono-Regular.ttf', import.meta.url)));
  for (const c of [...new Set([...text])]) if (c !== '\n') assert.ok(cmap.has(c.codePointAt(0)!), `no glyph for ${c} (U+${c.codePointAt(0)!.toString(16)})`);
});

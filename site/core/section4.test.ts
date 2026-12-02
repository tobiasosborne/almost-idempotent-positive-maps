import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cliffordGenerators, identity, traceProduct } from '../engine/index.ts';
import { COMPONENTS, PLATE, PLATE_GEOM, dimension, memberFigure, memberFromId, memberId, memberStrokes, strokeCount } from './section4.ts';
import type { Member } from './section4.ts';
import { inksUsed } from './display.ts';
import type { Form } from './display.ts';

const all: Member[] = [...PLATE.rows.flatMap((r) => r.members), ...PLATE.spin];

test('section 4: the strokes printed are the dimension, for every member of the plate', () => {
  for (const x of all) assert.equal(strokeCount(memberFigure(x)), dimension(x), memberId(x));
});

test('section 4: dimensions agree with the closed forms of each family', () => {
  for (let n = 1; n <= 5; n++) {
    assert.equal(dimension({ kind: 'matrix', field: 'R', n }), (n * (n + 1)) / 2);
    assert.equal(dimension({ kind: 'matrix', field: 'C', n }), n * n);
    assert.equal(dimension({ kind: 'matrix', field: 'H', n }), n * (2 * n - 1));
  }
  // n = 1 is the real numbers in every row
  for (const f of ['R', 'C', 'H', 'O'] as const) assert.equal(dimension({ kind: 'matrix', field: f, n: 1 }), 1);
  assert.equal(dimension({ kind: 'matrix', field: 'O', n: 3 }), 27);
  assert.deepEqual(COMPONENTS, { R: 1, C: 2, H: 4, O: 8 });
});

test('section 4: spin factors, dimension m + 1 checked against the engine for even m', () => {
  // the identity and the 2k generators of the engine's faithful representation are orthogonal in
  // the trace inner product (Gram = 2^k · I), so they span a space of dimension 2k + 1
  for (let k = 1; k <= 6; k++) {
    const g = [identity(2 ** k), ...cliffordGenerators(k)];
    for (let i = 0; i < g.length; i++)
      for (let j = 0; j < g.length; j++) {
        const t = traceProduct(g[i], g[j]);
        assert.equal(t.im, 0);
        assert.equal(t.re, i === j ? 2 ** k : 0);
      }
    assert.equal(g.length, dimension({ kind: 'spin', m: 2 * k }));
  }
});

test('section 4: the plate holds the series the caption describes, and only green', () => {
  assert.deepEqual(PLATE.rows.map((r) => [r.id, r.members.map((x) => (x.kind === 'matrix' ? x.n : 0))]),
    [['R', [1, 2, 3, 4, 5]], ['C', [1, 2, 3, 4, 5]], ['H', [1, 2, 3, 4, 5]], ['O', [3]]]);
  assert.deepEqual(PLATE.spin.map((x) => (x.kind === 'spin' ? x.m : 0)), [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
  for (const x of all) assert.deepEqual(inksUsed(memberFigure(x)), ['green'], memberId(x));
  for (const x of all) assert.deepEqual(memberFromId(memberId(x)), x);
  assert.equal(memberFromId('O4'), null);
});

test('section 4: every stroke lies inside a tinted square, and strokes have one length and pitch', () => {
  for (const x of all) {
    const list = memberFigure(x);
    const sq = (list.items.find((i) => i.kind === 'form' && i.role === 'entries') as Form).paths.map((p) => {
      assert.equal(p.kind, 'poly');
      const xs = (p as { pts: [number, number][] }).pts.map((q) => q[0]), ys = (p as { pts: [number, number][] }).pts.map((q) => q[1]);
      return [Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)];
    });
    for (const [[x0, y0], [x1, y1]] of memberStrokes(x)) {
      assert.equal(x0, x1);
      assert.ok(Math.abs(y1 - y0 - PLATE_GEOM.STROKE_LEN) < 1e-12);
      assert.ok(sq.some(([a, b, c, d]) => x0 > a && x0 < c && y0 > b && y1 < d), `${memberId(x)} stroke at ${x0},${y0}`);
    }
    assert.ok(list.width > 0 && list.height > 0);
  }
  // octonion entries: two rows of four strokes, one pitch apart
  const segs = memberStrokes({ kind: 'matrix', field: 'O', n: 3 });
  assert.equal(segs.length, 27);
  assert.ok(Math.abs(segs[2][0][0] - segs[1][0][0] - PLATE_GEOM.STROKE_PITCH) < 1e-12);
});

test('section 4: t strikes the strokes one by one', () => {
  const x: Member = { kind: 'matrix', field: 'O', n: 3 };
  assert.equal(strokeCount(memberFigure(x, 0)), 0);
  assert.equal(strokeCount(memberFigure(x, 0.5)), 14);
  assert.equal(strokeCount(memberFigure(x, 1)), 27);
});

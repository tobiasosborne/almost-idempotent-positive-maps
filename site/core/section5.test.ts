import { test } from 'node:test';
import assert from 'node:assert/strict';
import { adjoint, get, identity, isHermitian, maxAbsDiff, mul, opNorm } from '../engine/index.ts';
import {
  DEFAULT5, GRID, HOLE5, HOLE_R5, PAD, adaptedBasis, blockOf, cellEntries, cutAt, cutHandles, gridFigure, padFigure, padV, peirceModel, rankNear, rotationTo, unitV,
} from './section5.ts';
import type { Section5State } from './section5.ts';
import { formsWithRole, inksUsed, withRole } from './display.ts';
import type { Form, Ring } from './display.ts';

const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const len = (f: Form) => Math.hypot(f.paths[0].kind === 'poly' ? f.paths[0].pts[1][0] - f.paths[0].pts[0][0] : 0, f.paths[0].kind === 'poly' ? f.paths[0].pts[1][1] - f.paths[0].pts[0][1] : 0);

const states: Section5State[] = [];
for (const rank of [1, 2] as const) for (const v of [[0, 0], [0.42, 0.3], [-0.7, 0.5], [0.1, -0.98], [0.6, -0.6]] as [number, number][]) for (const seed of [7, 11]) states.push({ v, rank, seed });

test('section 5: the adapted basis is unitary, its first columns span the range of p', () => {
  for (const st of states) {
    const U = adaptedBasis(st);
    assert.ok(maxAbsDiff(mul(adjoint(U), U), identity(3)) < 1e-12);
    const m = peirceModel(st);
    const pU = mul(mul(adjoint(U), m.p), U); // p in the adapted basis: diag(1, 0, 0) or diag(1, 1, 0)
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
      const z = get(pU, i, j);
      close(z.re, i === j && i < st.rank ? 1 : 0, 1e-12);
      close(z.im, 0, 1e-12);
    }
    if (st.rank === 1) { const v = unitV(st.v); for (let i = 0; i < 3; i++) close(get(U, i, 0).re, v[i], 1e-12); }
  }
});

test('section 5: the rotation takes e₃ to v and is a rotation', () => {
  const v = unitV([0.3, -0.5]);
  const R = rotationTo(v);
  for (let i = 0; i < 3; i++) close(R[i][2], v[i], 1e-12);
  const det = R[0][0] * (R[1][1] * R[2][2] - R[1][2] * R[2][1]) - R[0][1] * (R[1][0] * R[2][2] - R[1][2] * R[2][0]) + R[0][2] * (R[1][0] * R[2][1] - R[1][1] * R[2][0]);
  close(det, 1, 1e-12);
});

test('section 5: Peirce rules hold to rounding; the pieces sit exactly in their blocks', () => {
  for (const st of states) {
    const m = peirceModel(st);
    assert.ok(isHermitian(m.a));
    close(opNorm(m.a), 1, 1e-12);
    for (const r of Object.values(m.residuals)) assert.ok(r < 1e-14, `residual ${r}`);
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
      const b = blockOf(st.rank, i, j);
      const pieces = { one: m.pieces.one, half: m.pieces.half, zero: m.pieces.zero };
      for (const [k, M] of Object.entries(pieces)) {
        const mine = (k === 'one' && b === 1) || (k === 'half' && b === 0.5) || (k === 'zero' && b === 0);
        const z = get(M, i, j), az = get(m.aU, i, j);
        if (mine) { close(z.re, az.re, 1e-12); close(z.im, az.im, 1e-12); }
        else { close(z.re, 0, 1e-12); close(z.im, 0, 1e-12); }
      }
      const e = cellEntries(m, st.rank, i, j);
      close(e.product.re, b * e.a.re, 1e-12);
      close(e.product.im, b * e.a.im, 1e-12);
    }
  }
});

test('section 5: green bars are 1, ½ and 0 of the cyan bars, from the same edge and on the same holes', () => {
  for (const st of states.slice(0, 4).concat(states.slice(10, 14))) {
    const m = peirceModel(st);
    const G = gridFigure(st, 1, undefined, m);
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
      const e = cellEntries(m, st.rank, i, j);
      const mod = Math.hypot(e.a.re, e.a.im);
      const cyan = formsWithRole(G, `a-${i}${j}`)[0];
      const green = formsWithRole(G, `pa-${i}${j}`);
      const lc = len(cyan);
      close(lc, mod * GRID.L, 1e-9);
      assert.equal(withRole(G, `outline-${i}${j}`).length, 1);
      if (e.block === 0) assert.equal(green.length, 0);
      else {
        close(len(green[0]) / lc, e.block, 1e-9);
        const p0 = (green[0].paths[0] as { pts: [number, number][] }).pts[0], q0 = (cyan.paths[0] as { pts: [number, number][] }).pts[0];
        close(p0[0], q0[0]); close(p0[1], q0[1]);
        // the green's holes are the cyan's first holes: counting them reads the factor
        green[0].holes!.centres.forEach((c, k) => { close(c[0], cyan.holes!.centres[k][0]); close(c[1], cyan.holes!.centres[k][1]); });
      }
      close(cyan.holes!.pitch[0], HOLE5 * GRID.L);
      assert.equal(cyan.holes!.centres.length, Math.floor((mod * GRID.L - HOLE_R5) / (HOLE5 * GRID.L) + 0.5));
    }
    // one figure, no pink: the identities are exact
    assert.deepEqual(inksUsed(G).sort(), ['cyan', 'green', 'ink']);
    // a bar never leaves its cell: modulus at most ‖a‖ = 1, and L + margins fit in C
    assert.ok(GRID.L + 2 * 14 <= GRID.C);
  }
});

test('section 5: the cuts sit after the first rank rows and columns; the knobs set the rank', () => {
  for (const rank of [1, 2] as const) {
    const G = gridFigure({ ...DEFAULT5, rank });
    const cut = withRole(G, 'cut')[0] as { paths: { pts: [number, number][] }[] };
    close(cut.paths[0].pts[0][0], GRID.x0 + rank * GRID.C);
    close(cut.paths[1].pts[0][1], GRID.y0 + rank * GRID.C);
    const h = cutHandles(rank);
    const knobs = formsWithRole(G, 'cut-handle')[0].paths as { cx: number; cy: number }[];
    close(knobs[0].cx, h.top[0]); close(knobs[1].cy, h.left[1]);
    assert.equal(rankNear(h.top[0], h.top[1]), rank);
    assert.equal(rankNear(h.left[0], h.left[1]), rank);
  }
  assert.equal(rankNear(cutAt(1) + 0.4 * GRID.C, 0), 1);
  assert.equal(rankNear(cutAt(1) + 0.6 * GRID.C, 0), 2);
});

test('section 5: the pad marks v; the plane of rank two is the great circle at right angles to v', () => {
  const st: Section5State = { v: [0.42, 0.3], rank: 2, seed: 7 };
  const l = padFigure(st);
  const ring = withRole(l, 'v')[0] as Ring;
  close(ring.x, PAD.cx + PAD.R * 0.42); close(ring.y, PAD.cy - PAD.R * 0.3);
  const v = unitV(st.v);
  const range = withRole(l, 'range')[0];
  assert.ok(range.kind === 'outline' && range.paths[0].kind === 'poly');
  // every point of the projected circle is the top view of a unit vector ⊥ v
  for (const [X, Y] of (range.paths[0] as { pts: [number, number][] }).pts) {
    const x = (X - PAD.cx) / PAD.R, y = (PAD.cy - Y) / PAD.R;
    // z of the unit vector ⊥ v with this top view: z = −(v₁x + v₂y)/v₃, and |u| = 1
    const z = -(v[0] * x + v[1] * y) / v[2];
    close(x * x + y * y + z * z, 1, 1e-9);
  }
  const back = padV(ring.x, ring.y);
  close(back[0], 0.42); close(back[1], 0.3);
});

test('section 5: t: the basis turns for t ≤ ½, the green prints after', () => {
  const st = DEFAULT5;
  assert.equal(formsWithRole(gridFigure(st, 0.5), 'pa-00').length, 0);
  assert.equal(withRole(gridFigure(st, 0.25), 'cut').length, 0);
  assert.equal(withRole(gridFigure(st, 1), 'cut').length, 1);
  // at t = 0 the basis is the standard one, reordered: a's diagonal entries appear as they are
  const m = peirceModel(st);
  const l0 = gridFigure(st, 0, undefined, m);
  const f = formsWithRole(l0, 'a-00')[0];
  const lc = len(f);
  close(lc, Math.abs(get(m.a, 2, 2).re) * GRID.L, 1e-9);
});

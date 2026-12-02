import { test } from 'node:test';
import assert from 'node:assert/strict';
import { get, maxAbsDiff, mul, PX, PY, PZ, scale, transpose } from '../engine/index.ts';
import {
  DISC, HOLE3, MAT, PRESET_COMMUTING, PRESET_GENERAL, PRESET_REAL, PRESET_XY, bloch, cellAt, discAt, discFigure,
  discPoint, jordanModel, matrixFigure, meet,
} from './section3.ts';
import type { DiscPt, Section3State } from './section3.ts';
import { formsWithRole, inksUsed, withRole } from './display.ts';
import type { Form, Outline } from './display.ts';
import { rng } from '../engine/index.ts';

const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const box = (o: { paths: { kind: string; pts?: [number, number][] }[] }, k = 0): [number, number, number, number] => {
  const pts = o.paths[k].pts!;
  return [Math.min(...pts.map((p) => p[0])), Math.min(...pts.map((p) => p[1])), Math.max(...pts.map((p) => p[0])), Math.max(...pts.map((p) => p[1]))];
};

function randomState(seed: number, T: boolean): Section3State {
  const r = rng(seed);
  const pt = (): DiscPt => { const th = 2 * Math.PI * r(), q = Math.sqrt(r()); return [q * Math.cos(th), q * Math.sin(th)]; };
  return { a: pt(), b: pt(), transpose: T };
}

test('section 3: XY = iZ and X∘Y = 0, from the engine and in the preset', () => {
  assert.ok(maxAbsDiff(mul(PX, PY), scale({ re: 0, im: 1 }, PZ)) < 1e-15);
  const m = jordanModel({ ...PRESET_XY, transpose: false });
  assert.ok(maxAbsDiff(m.AB, scale({ re: 0, im: 1 }, PZ)) < 1e-15);
  assert.ok(maxAbsDiff(m.J, scale(0, PZ)) < 1e-15);
  close(m.commNorm, 2, 1e-12);
});

test('section 3: ba is the adjoint of ab; the two agree on a∘b and differ by the commutator', () => {
  for (let s = 1; s <= 40; s++) {
    const m = jordanModel(randomState(s, s % 2 === 0));
    assert.ok(m.adjointResidual < 1e-14);
    for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
      const ab = get(m.AB, i, j), ba = get(m.BA, i, j), J = get(m.J, i, j), C = get(m.C, i, j);
      close((ab.re + ba.re) / 2, J.re, 1e-12); close((ab.im + ba.im) / 2, J.im, 1e-12);
      close(ab.re - ba.re, C.re, 1e-12); close(ab.im - ba.im, C.im, 1e-12);
      assert.ok(Math.hypot(ab.re, ab.im) <= 1 + 1e-12); // entries of a product of two unit observables
    }
  }
});

test('section 3: a square never leaves its cell', () => {
  assert.ok(MAT.U * (1 + MAT.S / 2) <= MAT.C / 2);
});

test('section 3: green is exactly where the two impressions agree, centred on a∘b; pink is where they do not', () => {
  for (const st of [{ ...PRESET_GENERAL, transpose: false }, { ...PRESET_GENERAL, transpose: true }, randomState(3, false), randomState(8, true)]) {
    const m = jordanModel(st), l = matrixFigure(st, 1, undefined, m);
    for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
      const qa = box(withRole(l, `ab-${i}${j}`)[0] as Outline), qb = box(withRole(l, `ba-${i}${j}`)[0] as Outline);
      const A = cellAt(i, j, get(m.AB, i, j)), B = cellAt(i, j, get(m.BA, i, j)), J = cellAt(i, j, get(m.J, i, j));
      close((qa[0] + qa[2]) / 2, A[0]); close((qa[1] + qa[3]) / 2, A[1]);
      close((qb[0] + qb[2]) / 2, B[0]); close((qb[1] + qb[3]) / 2, B[1]);
      close(qa[2] - qa[0], MAT.S * MAT.U);
      const both = meet(qa, qb);
      const g = formsWithRole(l, `register-${i}${j}`);
      if (both) {
        const gb = box(g[0]);
        for (let k = 0; k < 4; k++) close(gb[k], both[k]);
        close((gb[0] + gb[2]) / 2, J[0]); close((gb[1] + gb[3]) / 2, J[1]);
        // the pink fringes are as wide as the commutator entry: across its real part, in height its imaginary part
        const c = get(m.C, i, j);
        close((qa[2] - qa[0]) - (gb[2] - gb[0]), Math.abs(c.re) * MAT.U, 1e-9);
        close((qa[3] - qa[1]) - (gb[3] - gb[1]), Math.abs(c.im) * MAT.U, 1e-9);
      } else {
        assert.equal(g.length, 0);
        const ring = withRole(l, `jordan-${i}${j}`)[0] as { x: number; y: number };
        close(ring.x, J[0]); close(ring.y, J[1]);
      }
      const pink = formsWithRole(l, `misregistration-${i}${j}`)[0] as Form | undefined;
      if (pink) {
        assert.equal(pink.paths.length, 2); // even-odd of the two squares: where exactly one prints
        close(pink.holes!.pitch[0], HOLE3 * MAT.U);
      }
    }
  }
});

test('section 3: commuting observables print one clean form in register: no pink', () => {
  const st = { ...PRESET_COMMUTING, transpose: false };
  const m = jordanModel(st);
  assert.ok(m.commNorm < 1e-12);
  const l = matrixFigure(st, 1, undefined, m);
  for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) assert.equal(formsWithRole(l, `misregistration-${i}${j}`).length, 0);
  assert.ok(!inksUsed(l).includes('pink') || withRole(l, 'ba-00').length > 0);
});

test('section 3: the transpose swaps the impressions and leaves the green where it was; defect 2', () => {
  for (let s = 1; s <= 20; s++) {
    const off = jordanModel(randomState(s, false)), on = jordanModel(randomState(s, true));
    assert.ok(on.reversed < 1e-14); // (ab)ᵀ = bᵀaᵀ
    close(on.kept, on.commNorm, 1e-12);
    assert.ok(on.jordanKept < 1e-14);
    close(on.defect, 2, 0); close(off.defect, 0, 0);
    // for traceless a, b: a∘b = (a·b)·1 is fixed by the transpose, so the green does not move
    assert.ok(maxAbsDiff(on.J, off.J) < 1e-14);
    // the black impression of the transposed pair, aᵀbᵀ = (ba)ᵀ, has the diagonal of ba: the diagonal swaps
    for (let k = 0; k < 2; k++) {
      const x = get(on.AB, k, k), y = get(off.BA, k, k);
      close(x.re, y.re, 1e-14); close(x.im, y.im, 1e-14);
    }
    assert.ok(maxAbsDiff(on.AB, transpose(off.BA)) < 1e-14);
  }
  // for a real pair aᵀ = a, so the impressions stay; the image (ab)ᵀ lands on ba, entry by entry
  const r0 = jordanModel({ ...PRESET_REAL, transpose: false }), r1 = jordanModel({ ...PRESET_REAL, transpose: true });
  assert.ok(maxAbsDiff(r1.AB, r0.AB) < 1e-14 && maxAbsDiff(r1.imageAB!, r0.BA) < 1e-14);
  // the thin circle about (ab)ᵀ is centred on the pink square
  const st = { ...PRESET_GENERAL, transpose: true }, m = jordanModel(st), l = matrixFigure(st, 1, undefined, m);
  for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
    const c = (withRole(l, `image-ab-${i}${j}`)[0] as Outline).paths[0] as { cx: number; cy: number };
    const B = cellAt(i, j, get(m.BA, i, j));
    close(c.cx, B[0]); close(c.cy, B[1]);
  }
});

test('section 3: the disc: unit Bloch vectors, rings at a and b, the transpose mirrors y', () => {
  const v = bloch([0.3, 0.4]);
  close(Math.hypot(...v), 1, 1e-15);
  const st = { ...PRESET_GENERAL, transpose: true };
  const l = discFigure(st);
  const a = withRole(l, 'a')[0] as { x: number; y: number }, aT = withRole(l, 'aT')[0] as { x: number; y: number };
  const A = discAt(st.a);
  close(a.x, A[0]); close(a.y, A[1]);
  close(aT.y - DISC.cy, -(A[1] - DISC.cy));
  const back = discPoint(A[0], A[1]);
  close(back[0], st.a[0]); close(back[1], st.a[1]);
});

test('section 3: t: the pink impression slides from ab to ba', () => {
  const st = { ...PRESET_GENERAL, transpose: false };
  const l0 = matrixFigure(st, 0.4);
  assert.equal(withRole(l0, 'ba-00').length, 0);
  const lh = matrixFigure(st, 0.75), m = jordanModel(st);
  const qb = box(withRole(lh, 'ba-01')[0] as Outline);
  const ab = get(m.AB, 0, 1), c = get(m.C, 0, 1);
  const P = cellAt(0, 1, { re: ab.re - 0.5 * c.re, im: ab.im - 0.5 * c.im });
  close((qb[0] + qb[2]) / 2, P[0]); close((qb[1] + qb[3]) / 2, P[1]);
});

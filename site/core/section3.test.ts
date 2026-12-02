import { test } from 'node:test';
import assert from 'node:assert/strict';
import { blochCoefficients, fromBloch, mul, PX, PY, PZ, maxAbsDiff, scale } from '../engine/index.ts';
import {
  COL, HOLE3, PLANE, PRESET_COMMUTING, SQUARE_SHIFT, PRESET_GENERAL, PRESET_XY, columnFigure, columns, jordanModel, planeAt, setCoeff,
} from './section3.ts';
import type { Coeffs, Section3State } from './section3.ts';
import { formsWithRole, inksUsed, withRole } from './display.ts';
import type { Outline, Ring } from './display.ts';
import { rng } from '../engine/index.ts';

const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const ring = (l: ReturnType<typeof columnFigure>, role: string) => withRole(l, role)[0] as Ring;
const bboxOf = (f: { paths: { kind: string; pts?: [number, number][] }[] }) => {
  const pts = f.paths.flatMap((p) => p.pts ?? []);
  return [Math.min(...pts.map((p) => p[0])), Math.min(...pts.map((p) => p[1])), Math.max(...pts.map((p) => p[0])), Math.max(...pts.map((p) => p[1]))];
};

function randomState(seed: number, transpose: boolean): Section3State {
  const r = rng(seed);
  const pick = (): Coeffs => {
    let c: Coeffs = setCoeff([0, 0, 0, 0], 0, 2 * r() - 1);
    for (let k = 1; k < 4; k++) c = setCoeff(c, k, 2 * r() - 1);
    return c;
  };
  return { a: pick(), b: pick(), transpose };
}

test('section 3: XY = iZ and X∘Y = 0, from the engine', () => {
  const m = jordanModel({ ...PRESET_XY, transpose: false });
  assert.ok(maxAbsDiff(mul(PX, PY), scale({ re: 0, im: 1 }, PZ)) < 1e-15);
  for (let k = 0; k < 4; k++) close(Math.hypot(m.jordan[k].re, m.jordan[k].im), 0, 1e-15);
  close(m.ab[3].im, 1, 1e-15);
  close(m.ab[3].re, 0, 1e-15);
  close(m.commNorm, 2, 1e-12);
});

test('section 3: the two impressions are mirror images in the real axis, about the Jordan product', () => {
  for (let s = 1; s <= 40; s++) {
    const m = jordanModel(randomState(s, s % 2 === 0));
    for (let k = 0; k < 4; k++) {
      close(m.ab[k].re, m.ba[k].re, 1e-12);
      close(m.ab[k].im, -m.ba[k].im, 1e-12);
      close(m.jordan[k].im, 0, 1e-12);
      close(m.jordan[k].re, (m.ab[k].re + m.ba[k].re) / 2, 1e-12);
      close(m.comm[k].re, 0, 1e-12);
      close(m.comm[k].im, m.ab[k].im - m.ba[k].im, 1e-12);
      // the plane is drawn to ±5/4 real and ±1 imaginary: nothing leaves it
      assert.ok(Math.abs(m.ab[k].re) <= PLANE.re + 1e-12 && Math.abs(m.ab[k].im) <= PLANE.im + 1e-12);
    }
    close(m.comm[0].im, 0, 1e-12); // the commutator is traceless: the identity column is always in register
  }
});

test('section 3: the extremes of the domain reach the edge of the plane and not beyond', () => {
  const e = jordanModel({ a: [0.5, 1, 0, 0], b: [0.5, 1, 0, 0], transpose: false });
  close(e.jordan[0].re, PLANE.re, 1e-12);
  const f = jordanModel({ a: [0, 1, 0, 0], b: [0, 0, 1, 0], transpose: false });
  close(f.ab[3].im, PLANE.im, 1e-12);
});

test('section 3: the transpose reverses the product and keeps the Jordan product; it is not idempotent', () => {
  for (let s = 1; s <= 20; s++) {
    const off = jordanModel(randomState(s, false)), on = jordanModel(randomState(s, true));
    assert.ok(on.reversed < 1e-12, `(ab)ᵀ = bᵀaᵀ: ${on.reversed}`);
    assert.ok(on.jordanKept < 1e-12);
    assert.ok(off.kept < 1e-15 && off.jordanKept < 1e-15);
    close(on.kept, on.commNorm, 1e-12); // (ab)ᵀ − aᵀbᵀ = bᵀaᵀ − aᵀbᵀ
    close(off.reversed, off.commNorm, 1e-12);
    close(on.defect, 2, 1e-12);
    close(off.defect, 0, 0);
  }
});

test('section 3: rings sit at the computed coefficients; the pink bar is the commutator, the green bar the Jordan product', () => {
  for (const T of [false, true]) {
    const st = { ...PRESET_GENERAL, transpose: T };
    const m = jordanModel(st);
    const cols = columns(st);
    cols.forEach((l, k) => {
      const ab = ring(l, 'ab'), ba = ring(l, 'ba');
      const PA = planeAt(m.ab[k]), PB = planeAt(m.ba[k]);
      close(ab.x, PA[0]); close(ab.y, PA[1]); close(ba.x, PB[0]); close(ba.y, PB[1]);
      assert.equal(ab.ink, 'ink'); assert.equal(ba.ink, 'pink');
      const pink = formsWithRole(l, 'commutator');
      if (Math.abs(m.comm[k].im) * COL.U > 0.01) {
        const [, y0, , y1] = bboxOf(pink[0] as never);
        close((y1 - y0) / COL.U, Math.abs(m.comm[k].im), 1e-9);
        assert.ok(pink[0].holes!.centres.every(([, y]) => y > y0 && y < y1));
        close(pink[0].holes!.pitch[1], HOLE3 * COL.U);
      } else assert.equal(pink.length, 0);
      const green = formsWithRole(l, 'jordan');
      if (Math.abs(m.jordan[k].re) * COL.U > 0.01) {
        const [x0, , x1] = bboxOf(green[0] as never);
        close((x1 - x0) / COL.U, Math.abs(m.jordan[k].re), 1e-9);
        assert.equal(green[0].ink, 'green');
      }
      if (T) {
        const img = withRole(l, 'image-ab')[0] as Outline;
        const c = img.paths[0] as { cx: number; cy: number };
        close(c.cx, PB[0], 1e-9); close(c.cy, PB[1], 1e-9); // (ab)ᵀ lands on bᵀaᵀ
      } else assert.equal(withRole(l, 'image-ab').length, 0);
    });
  }
});

test('section 3: a commuting pair registers exactly: no pink, rings coincide', () => {
  const st = { ...PRESET_COMMUTING, transpose: false };
  const m = jordanModel(st);
  assert.ok(m.commNorm < 1e-12);
  for (const l of columns(st)) {
    assert.equal(formsWithRole(l, 'commutator').length, 0);
    const ab = ring(l, 'ab'), ba = ring(l, 'ba');
    close(ab.x, ba.x, 1e-9); close(ab.y, ba.y, 1e-9);
  }
  // b = a² − 0.7·1 really is that function of a
  const A = fromBloch(...PRESET_COMMUTING.a);
  const c = blochCoefficients(mul(A, A));
  c.forEach((z, k) => close(z.re - (k === 0 ? SQUARE_SHIFT : 0), PRESET_COMMUTING.b[k], 1e-15));
  // every preset lies in the domain: clamping changes nothing
  for (const p of [PRESET_GENERAL, PRESET_XY, PRESET_COMMUTING]) for (const x of [p.a, p.b]) {
    for (let k = 0; k < 4; k++) close(setCoeff(x, k, x[k])[k], x[k], 0);
  }
});

test('section 3: inputs stay in the domain; cyan bars measure the coefficients', () => {
  let c: Coeffs = [0, 0.9, 0.3, 0];
  c = setCoeff(c, 3, 5);
  close(Math.hypot(c[1], c[2], c[3]), 1, 1e-12);
  c = setCoeff(c, 0, -4);
  close(c[0], -0.5, 0);
  const l = columnFigure({ ...PRESET_GENERAL, transpose: false }, 1);
  const [x0, , x1] = bboxOf(formsWithRole(l, 'input-a')[0] as never);
  close((x1 - x0) / COL.U, PRESET_GENERAL.a[1]);
  assert.deepEqual(inksUsed(l).sort(), ['cyan', 'green', 'ink', 'pink']);
});

test('section 3: t builds up; at t = 0 nothing is printed but the furniture of the column', () => {
  const st = { ...PRESET_GENERAL, transpose: true };
  const l0 = columnFigure(st, 3, 0);
  assert.equal(withRole(l0, 'ab').length, 0);
  assert.equal(formsWithRole(l0, 'commutator').length, 0);
  const lmid = columnFigure(st, 3, 0.5);
  assert.equal(withRole(lmid, 'ab').length, 1);
  assert.equal(formsWithRole(lmid, 'commutator').length, 0);
  const l1 = columnFigure(st, 3, 1);
  assert.equal(formsWithRole(l1, 'commutator').length, 1);
});

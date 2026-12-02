import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { SPIN_FAMILY_DISTANCE_BOUND, spinFamilyDefectBound, spinFamilyDefectSa } from '../engine/index.ts';
import { AXIS_STEP, NARROW, WIDE, axisFigure, axisPitch, headFigure, rowFigure, rowHeight, stripGeometry, xOf } from './section7.ts';
import type { SpinRow } from './section7.ts';
import { inksUsed, withRole } from './display.ts';
import type { Form, Outline } from './display.ts';

const data = JSON.parse(readFileSync(new URL('../data/spin-family.json', import.meta.url), 'utf8'));
const rows: SpinRow[] = data.spin;
const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);

test('section 7: the data file agrees with the engine and is ordered as the figure draws it', () => {
  assert.deepEqual(rows.map((r) => r.k), [4, 5, 6]);
  for (const r of rows) {
    assert.equal(r.n, 2 ** r.k - 1);
    assert.equal(r.twoToK, 2 ** r.k);
    assert.equal(r.m, 2 * r.k);
    assert.equal(r.defectHermitian.value, spinFamilyDefectSa(r.k));
    assert.equal(r.defectBound.value, spinFamilyDefectBound(r.k));
    assert.equal(r.defectFull.upper.value, 2 * spinFamilyDefectSa(r.k));
    assert.equal(r.distanceBound.value, SPIN_FAMILY_DISTANCE_BOUND);
    const v = [r.defectHermitian.value, r.defectFull.lower.value, r.defectFull.upper.value, r.defectBound.value];
    for (let i = 1; i < v.length; i++) assert.ok(v[i - 1] <= v[i], `k = ${r.k}`);
    assert.ok(r.defectBound.value < r.distanceBound.value);
  }
  assert.equal(data.simplex.minN, 256);
  close(data.simplex.distanceBound.value, 1 / 64, 0);
});

const minX = (p: unknown) => {
  const q = p as { kind: string; pts?: [number, number][]; cx?: number; rx?: number };
  return q.kind === 'ellipse' ? q.cx! - q.rx! : Math.min(...q.pts!.map((v) => v[0]));
};

test('section 7: n holes and one ghost slot; the pink outline is offset by the exact defect', () => {
  for (const L of [WIDE, NARROW]) for (const r of rows) {
    const list = rowFigure(r, L);
    const once = withRole(list, 'once')[0] as Form, twice = withRole(list, 'twice')[0] as Outline;
    assert.equal(once.holes!.centres.length, r.n);
    const g = stripGeometry(r, L);
    assert.equal(g.centres.length + 1, r.twoToK); // the ghost is the one slot more
    close(g.ghost - g.centres[g.centres.length - 1], g.pitch);
    close(minX(once.paths[0]), xOf(L, 0));
    close(minX(twice.paths[0]) - minX(once.paths[0]), r.defectHermitian.value * L.S);
    assert.equal(twice.paths.length, 1 + r.n); // strip outline and every hole, printed again
    close((twice.paths[1] as { cx: number }).cx - once.holes!.centres[0][0], r.defectHermitian.value * L.S);
    // the second impression is an outline only: no pink form anywhere
    assert.equal(list.items.filter((i) => i.kind === 'form' && i.ink === 'pink').length, 0);
    assert.equal(withRole(list, 'ghost').length, 1);
  }
});

test('section 7: the offset shrinks down the rows; the green edge is fixed at 1/3 and never reached', () => {
  for (const L of [WIDE, NARROW]) {
    const offs = rows.map((r) => {
      const l = rowFigure(r, L);
      return minX((withRole(l, 'twice')[0] as Outline).paths[0]) - L.x0;
    });
    assert.ok(offs[0] > offs[1] && offs[1] > offs[2]);
    for (const r of rows) {
      const list = rowFigure(r, L);
      const edge = (withRole(list, 'exact-edge')[0] as Outline).paths[0] as { pts: [number, number][] };
      close(edge.pts[0][0], xOf(L, 1 / 3));
      close(minX((withRole(list, 'exact-field')[0] as Form).paths[0]), xOf(L, 1 / 3));
      const g = stripGeometry(r, L);
      // the pink impression, and the ghost slot, end well before the green edge
      assert.ok(xOf(L, r.defectHermitian.value) + g.len + g.pitch < xOf(L, 1 / 3), `k = ${r.k}`);
      assert.ok(xOf(L, 0) + g.len + g.pitch <= L.x0 + L.FW + 1e-9);
      assert.deepEqual(new Set(inksUsed(list)), new Set(['green', 'pink', 'ink']));
      assert.equal(list.height, rowHeight(L));
    }
  }
});

test('section 7: axis holes every 0.01; head and axis carry the same green edge', () => {
  for (const L of [WIDE, NARROW]) {
    const ax = axisFigure(L, 1 / 3);
    const strip = withRole(ax, 'axis')[0] as Form;
    close(strip.holes!.measures[0], AXIS_STEP, 0);
    close(strip.holes!.pitch[0], axisPitch(L));
    close(strip.holes!.centres[1][0] - strip.holes!.centres[0][0], AXIS_STEP * L.S);
    assert.equal(strip.holes!.centres[0][0], L.x0);
    for (const f of [ax, headFigure(L, 1 / 3, { label: 'x' })]) {
      close(minX((withRole(f, 'exact-field')[0] as Form).paths[0]), xOf(L, 1 / 3));
    }
  }
});

test('section 7: t prints the ink first, lands the pink, then the green', () => {
  const r = rows[0];
  assert.equal(rowFigure(r, WIDE, 0).items.length, 0);
  const a = rowFigure(r, WIDE, 0.3);
  assert.equal(withRole(a, 'once').length, 1);
  assert.equal(withRole(a, 'twice').length, 0);
  const b = rowFigure(r, WIDE, 0.6);
  close(minX((withRole(b, 'twice')[0] as Outline).paths[0]) - WIDE.x0, 0.5 * r.defectHermitian.value * WIDE.S);
  assert.equal(withRole(b, 'exact-field').length, 0);
  assert.equal(withRole(rowFigure(r, WIDE, 1), 'exact-field').length, 1);
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { SPIN_FAMILY_DISTANCE_BOUND, spinFamilyDefectBound, spinFamilyDefectSa } from '../engine/index.ts';
import { AXIS_STEP, NARROW, WIDE, axisFigure, axisPitch, gridShape, headFigure, rowFigure, rowHeight, xOf } from './section7.ts';
import type { SpinRow } from './section7.ts';
import { inksUsed, withRole } from './display.ts';
import type { Form, Outline } from './display.ts';

const data = JSON.parse(readFileSync(new URL('../data/spin-family.json', import.meta.url), 'utf8'));
const rows: SpinRow[] = data.spin;
const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const xs = (p: { kind: string; pts?: [number, number][] }) => p.pts!.map((q) => q[0]);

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

test('section 7: 2^k squares with one cut away; the pink impression is offset by the exact defect', () => {
  for (const L of [WIDE, NARROW]) for (const r of rows) {
    const [c, h] = gridShape(r.k);
    assert.equal(c * h, r.twoToK);
    const list = rowFigure(r, L);
    const once = withRole(list, 'once')[0] as Outline, twice = withRole(list, 'twice')[0] as Outline;
    assert.equal(once.paths.length, 2); // outer and the hole
    close(Math.min(...xs(once.paths[0] as never)), xOf(L, 0));
    close(Math.min(...xs(twice.paths[0] as never)) - Math.min(...xs(once.paths[0] as never)), r.defectHermitian.value * L.S);
    // the hole is one square of the grid
    const hole = xs(once.paths[1] as never);
    close(Math.max(...hole) - Math.min(...hole), L.FW / c);
    // the cell grid divides the form into 2^k squares: (c − 1) + (h − 1) lines
    assert.equal((withRole(list, 'cells')[0] as Outline).paths.length, c + h - 2);
    // error drawn only where the impressions disagree (even-odd over both holed forms)
    assert.equal((withRole(list, 'error')[0] as Form).paths.length, 4);
  }
});

test('section 7: the measure is on the common scale, and the green begins at the proved 1/3', () => {
  for (const L of [WIDE, NARROW]) for (const r of rows) {
    const list = rowFigure(r, L);
    const exact = withRole(list, 'defect-exact')[0] as Form, bound = withRole(list, 'defect-bound')[0] as Outline;
    close(Math.max(...xs(exact.paths[0] as never)) - L.x0, r.defectHermitian.value * L.S);
    close(Math.max(...xs(bound.paths[0] as never)) - L.x0, r.defectBound.value * L.S);
    const br = xs((withRole(list, 'defect-bracket')[0] as Outline).paths[0] as never);
    close(Math.min(...br), xOf(L, r.defectFull.lower.value));
    close(Math.max(...br), xOf(L, r.defectFull.upper.value));
    const green = withRole(list, 'exact-field')[0] as Form;
    close(Math.min(...xs(green.paths[0] as never)), xOf(L, 1 / 3));
    // the bound 2/n ends well before the green, and the form lies inside the sheet
    assert.ok(xOf(L, r.defectBound.value) < xOf(L, 1 / 3));
    assert.ok(xOf(L, r.defectHermitian.value) + L.FW < xOf(L, 1 / 3), `form overlaps the green at k = ${r.k}`);
    // the two impressions overlap: the offset is less than the form's width
    assert.ok(r.defectHermitian.value * L.S < L.FW);
    assert.deepEqual(new Set(inksUsed(list)), new Set(['green', 'pink', 'ink']));
    assert.equal(list.height, rowHeight(L));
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
    for (const f of [ax, headFigure(L, 1 / 3, { edge: '1/3', label: 'x' })]) {
      close(Math.min(...xs((withRole(f, 'exact-field')[0] as Form).paths[0] as never)), xOf(L, 1 / 3));
    }
  }
});

test('section 7: t prints the ink first, lands the pink, then the measure and the green', () => {
  const r = rows[0];
  assert.equal(rowFigure(r, WIDE, 0).items.length, 0);
  const a = rowFigure(r, WIDE, 0.3);
  assert.equal(withRole(a, 'once').length, 1);
  assert.equal(withRole(a, 'twice').length, 0);
  const b = rowFigure(r, WIDE, 0.6);
  const off = Math.min(...xs((withRole(b, 'twice')[0] as Outline).paths[0] as never)) - WIDE.x0;
  close(off, 0.5 * r.defectHermitian.value * WIDE.S);
  assert.equal(withRole(b, 'exact-field').length, 0);
  assert.equal(withRole(rowFigure(r, WIDE, 1), 'exact-field').length, 1);
});

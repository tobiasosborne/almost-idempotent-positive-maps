import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { defectNormUnitalQubit, workedExampleT, N1_THRESHOLD, WORKED_DELTA } from '../engine/index.ts';
import { chooseStretch, press, qubitModel, thresholdDeltas } from './press.ts';
import { SYMMETRISATION_T, TRANSPOSE_T, IDENTITY_T, DEPHASING_T } from '../engine/index.ts';
import {
  BALL_BOX, DEFAULT_POINT, HOLE_STEP, MAG_BOX, STRIP_STEP, ballFigure, magnifiedFigure, sixDeltas, sixStates,
  sixStretch, stripFigure, stripX, ballRows, magBox, discRadius, SIZES_MAG,
} from './section1.ts';
import { formsWithRole, inksUsed, withRole } from './display.ts';
import type { DisplayList, Form, Outline, Ring, SubPath } from './display.ts';
import { REG_ARM, REG_RING, REG_SCALE, toSvg } from './svg.ts';

const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const ellipses = (f: Form) => f.paths.map((p) => { assert.equal(p.kind, 'ellipse'); return p as { cx: number; cy: number; rx: number; ry: number }; });
const st = (delta: number) => ({ delta, point: DEFAULT_POINT });

test('press: worked example numbers come from the engine', () => {
  const p = press(WORKED_DELTA);
  close(p.eta, defectNormUnitalQubit(workedExampleT(0.06)), 0);
  close(p.eta, 0.0564, 1e-15);
  assert.ok(p.inside);
  assert.ok(p.TP);
  close(p.TP![2][2], 0, 1e-12); // P flattens onto the disc
  close(p.TP![0][0], 1, 1e-12);
  close(p.distP!, 0.06, 1e-12);
  close(p.bound4, 0.2256, 1e-12);
  close(p.bound485, 27.354, 1e-9);
  assert.ok(p.rangeError! < 1e-12, `range error ${p.rangeError}`);
});

test('press: δ = 0.94 is inside the range, P is the identity, distance 0.06', () => {
  const p = press(0.94);
  assert.ok(p.inside);
  close(p.eta, 0.0564, 1e-12);
  for (let i = 0; i < 3; i++) close(p.TP![i][i], 1, 1e-12);
  close(p.distP!, 0.06, 1e-12);
  assert.ok(p.rangeError! < 1e-12);
});

test('press: δ = 0.7 is outside the range; P is still the identity, at distance 0.3', () => {
  const p = press(0.7);
  assert.ok(!p.inside);
  close(p.eta, 0.21, 1e-12);
  close(p.TP![2][2], 1, 1e-12);
  close(p.distP!, 0.3, 1e-12);
});

test('press: δ = 1/2 has η = 1/4 and no spectral idempotent', () => {
  const p = press(0.5);
  close(p.eta, 0.25, 1e-15);
  assert.equal(p.TP, null);
  assert.equal(p.distP, null);
  const ball = ballFigure(st(0.5));
  assert.equal(withRole(ball, 'exact').length, 0);
});

test('threshold deltas give η = 1/16 exactly, by the engine', () => {
  const [lo, hi] = thresholdDeltas();
  close(defectNormUnitalQubit(workedExampleT(lo)), N1_THRESHOLD, 1e-15);
  close(defectNormUnitalQubit(workedExampleT(hi)), N1_THRESHOLD, 1e-15);
  assert.ok(press(lo).inside && press(hi).inside, 'the threshold states are inside the range');
  assert.ok(press(lo - 1e-6).inside && !press(lo + 1e-6).inside && press(hi + 1e-6).inside);
});

/** Half-height (sheet units) of an outline of a figure, by role. */
function outlineHalfHeight(list: DisplayList, role: string): number {
  const o = list.items.find((x): x is Outline => x.kind === 'outline' && x.role === role)!;
  const ys = o.paths.flatMap((p) => (p.kind === 'ellipse' ? [p.cy - p.ry, p.cy + p.ry] : p.pts.map((q) => q[1])));
  return (Math.max(...ys) - Math.min(...ys)) / 2;
}

test('magnified view: pink height at the pole equals η × stretch, in Bloch units of the sheet', () => {
  for (const d of [0.02, 0.06, 0.1, 0.3, 0.94]) {
    const K = chooseStretch(d);
    const list = magnifiedFigure(st(d));
    const heightSheet = outlineHalfHeight(list, 'once') - outlineHalfHeight(list, 'twice');
    close(heightSheet / MAG_BOX.U, press(d).eta * K, 1e-9);
  }
});

test('discs: each pink disc sits on a front dot\'s once-position, its area proportional to how far Φ² moves that dot, the pole disc standing for the state\'s η', () => {
  for (const d of [0.02, WORKED_DELTA, 0.3, 0.5, 0.94]) {
    const K = chooseStretch(d), M = magBox(K), V = M.U * K;
    const list = magnifiedFigure({ ...st(d), rows: 'discs' });
    const form = list.items.find((x): x is Form => x.kind === 'form' && x.role === 'move-discs')!;
    assert.equal(form.fillRule, 'nonzero');
    const discs = form.paths as { cx: number; cy: number; rx: number }[];
    assert.ok(discs.length > 20, `δ = ${d}`);
    for (const e of discs) {
      const zOnce = (M.cy - e.cy) / V;                 // = δ·z_k
      const move = (d - d * d) * Math.abs(zOnce / d);  // δ(1 − δ)|z_k|
      close(e.rx, discRadius(move, SIZES_MAG.discs.pole!, press(d).eta), 1e-9);
      assert.ok(Math.abs(zOnce / d) < 1, 'on a row of the ball');
    }
    // the largest disc is on the top row, z = 0.95: its move is 0.95·η
    const rmax = Math.max(...discs.map((e) => e.rx));
    close(rmax, SIZES_MAG.discs.pole! * Math.sqrt(0.95), 1e-9);
  }
  // a disc of radius `pole` stands for the worked example's η
  close(discRadius(press(WORKED_DELTA).eta, 7), 7, 1e-12);
});

test('magnified view: ink row k at height δ·z_k and pink row k at δ²·z_k, on the stated scale; the gap at the pole is η', () => {
  for (const style of ['dots', 'chords'] as const) {
    for (const d of [WORKED_DELTA, 0.3, 0.5, 0.94]) {
      const K = chooseStretch(d), M = magBox(K), V = M.U * K;
      const list = magnifiedFigure({ ...st(d), rows: style });
      const heights = (role: string) => {
        const it = list.items.find((x) => (x.kind === 'form' || x.kind === 'outline') && x.role === role)!;
        const ys = (it as { paths: SubPath[] }).paths.map((p) => (p.kind === 'ellipse' ? p.cy : p.pts[0][1]));
        return new Set(ys.map((y) => +((M.cy - y) / V).toFixed(9)));
      };
      const once = heights('once-rows'), twice = heights('twice-rows');
      for (const { z } of ballRows()) {
        if (Math.abs(V * d * z) <= M.halfH - 2) assert.ok(once.has(+(d * z).toFixed(9)), `ink row at δz, δ=${d}`);
        if (Math.abs(V * d * d * z) <= M.halfH - 2) assert.ok(twice.has(+(d * d * z).toFixed(9)), `pink row at δ²z, δ=${d}`);
      }
      if (style === 'dots') assert.ok(once.size > 5 && twice.size > 5);
      // bracket at the pole: from height δ to δ², which is η
      const br = list.items.find((x) => x.kind === 'outline' && x.role === 'bracket') as Outline;
      const ys = br.paths.flatMap((p) => (p.kind === 'poly' ? p.pts.map((q) => q[1]) : []));
      close((Math.max(...ys) - Math.min(...ys)) / V, press(d).eta, 1e-9);
    }
  }
});

test('the rows are the 3D screen\'s rows: heights 0.1 apart, dots 0.1 apart along each', () => {
  const rows = ballRows();
  assert.equal(rows.length, 20);
  close(rows[1].z - rows[0].z, 0.1, 1e-12);
  for (const r of rows) close((2 * Math.PI * r.rho) / r.n, 0.1, 0.03);
});

test('no pink is printed where once and twice agree: δ = 0 and δ = 1', () => {
  for (const d of [0, 1]) {
    for (const list of [ballFigure(st(d)), magnifiedFigure(st(d))]) {
      assert.equal(formsWithRole(list, 'error').length, 0, `δ = ${d}`);
      assert.ok(!list.items.some((it) => it.kind === 'form' && it.ink === 'pink' && it.role !== 'twice-rows'));
      // the second impression of the rows is printed, in register with the first
      const rows = list.items.filter((it): it is Form => it.kind === 'form' && (it.role === 'once-rows' || it.role === 'twice-rows'));
      if (rows.length === 2) assert.deepEqual(rows[0].paths.map((p) => p.kind === 'ellipse' && [p.cx, p.cy]), rows[1].paths.map((p) => p.kind === 'ellipse' && [p.cx, p.cy]));
    }
  }
  // and the rings of once and twice coincide at δ = 1
  const rings = magnifiedFigure(st(1)).items.filter((i): i is Ring => i.kind === 'ring');
  const once = rings.find((r) => r.role === 'once-image')!, twice = rings.find((r) => r.role === 'twice-image')!;
  close(once.y, twice.y, 1e-12);
});

test('true scale: once and twice are the images under T and T² at the ball radius', () => {
  const list = ballFigure(st(0.06));
  close(outlineHalfHeight(list, 'once'), BALL_BOX.R * 0.06, 1e-9);
  close(outlineHalfHeight(list, 'twice'), BALL_BOX.R * 0.0036, 1e-9);
  const o = { cx: BALL_BOX.cx, cy: BALL_BOX.cy, rx: BALL_BOX.R, ry: BALL_BOX.R * 0.06 };
  assert.ok(list.items.some((x) => x.kind === 'form' && x.role === 'move-discs'), 'the same discs as the magnified view');
  // the cyan perforation is the 0.1 ruler, and keeps clear of Φ's image
  const [ball] = formsWithRole(list, 'ball');
  close(ball.holes!.measures[0], 0.1, 1e-15);
  for (const [x, y] of ball.holes!.centres) assert.ok(((x - o.cx) / o.rx) ** 2 + ((y - o.cy) / o.ry) ** 2 > 1);
});

test('the six states use one stretch, and the fourth sits exactly on the threshold', () => {
  const ds = sixDeltas();
  assert.equal(ds.length, 6);
  close(press(ds[3]).eta, N1_THRESHOLD, 1e-15);
  assert.equal(ds[2], WORKED_DELTA);
  const K = sixStretch();
  assert.equal(K, 5);
  for (const { delta, list } of sixStates()) {
    close((outlineHalfHeight(list, 'once') - outlineHalfHeight(list, 'twice')) / 64, press(delta).eta * K, 1e-9);
    assert.ok(list.items.some((it) => it.role === 'once-rows') && list.items.some((it) => it.role === 'move-discs'));
  }
});

test('strip: one hole every 0.05 of δ, yellow exactly over the range of the theorem', () => {
  const list = stripFigure(0.06);
  const [strip] = formsWithRole(list, 'strip');
  close(strip.holes!.measures[0], STRIP_STEP, 1e-15);
  assert.equal(strip.holes!.centres.length, 21);
  const [lo, hi] = thresholdDeltas();
  const ys = formsWithRole(list, 'applies');
  assert.equal(ys.length, 2);
  const xsOf = (f: Form) => (f.paths[0] as { pts: [number, number][] }).pts.map((p) => p[0]);
  close(Math.max(...xsOf(ys[0])), stripX(lo), 1e-12);
  close(Math.min(...xsOf(ys[1])), stripX(hi), 1e-12);
});

test('the build-up: at t = 0 nothing is pressed and nothing is pink; t = 1 is the still', () => {
  const s0 = magnifiedFigure(st(0.06), 0);
  assert.ok(!s0.items.some((x) => x.ink === 'pink' && x.kind !== 'label'));
  assert.deepEqual(magnifiedFigure(st(0.06), 1), magnifiedFigure(st(0.06)));
  const mid = magnifiedFigure(st(0.06), 0.75);
  const gap = outlineHalfHeight(mid, 'once') - outlineHalfHeight(mid, 'twice');
  assert.ok(gap > 0 && gap < MAG_BOX.U * 10 * 0.0564);
});

test('figures are pure: same state, same list', () => {
  assert.deepEqual(ballFigure(st(0.3)), ballFigure(st(0.3)));
});

test('renderer: inks are token references, never colour values; multiply on every mark', () => {
  const svg = toSvg(magnifiedFigure(st(0.06))) + toSvg(ballFigure(st(0.06))) + toSvg(stripFigure(0.06));
  assert.ok(!/#[0-9a-f]{3,6}\b/i.test(svg), 'no hex colours');
  assert.ok(!/rgb\(/.test(svg));
  assert.ok(svg.includes('var(--pink)') && svg.includes('var(--a-pink)') && svg.includes('var(--cyan)'));
  const marks = svg.match(/<path class="(form|outline)[^>]*>/g)!;
  for (const m of marks) assert.ok(m.includes('mix-blend-mode:multiply'), m);
});

test('the key lists only the inks a figure prints', () => {
  assert.deepEqual(inksUsed(stripFigure(0.06)).sort(), ['ink', 'yellow']);
  const used = inksUsed(magnifiedFigure(st(0)));
  assert.ok(!used.includes('pink') || withRole(magnifiedFigure(st(0)), 'twice').length > 0);
});

test('registration geometry matches the tokens', () => {
  const css = readFileSync(new URL('../design/tokens.css', import.meta.url), 'utf8');
  const px = (name: string) => Number(css.match(new RegExp(`--${name}:(\\d+(?:\\.\\d+)?)px`))![1]);
  assert.equal(px('reg-arm'), REG_ARM);
  assert.equal(px('reg-ring'), REG_RING);
  assert.equal(px('reg-scale'), REG_SCALE);
});

// keep the type import used
export type _L = DisplayList;

test('complete positivity comes from the Choi test, per map', () => {
  assert.equal(press(0.06).cp, false);
  assert.equal(press(0).cp, false);
  assert.equal(press(1).cp, true); // the identity
  assert.equal(qubitModel(IDENTITY_T).cp, true);
  assert.equal(qubitModel(DEPHASING_T).cp, true);
  const sym = qubitModel(SYMMETRISATION_T), tr = qubitModel(TRANSPOSE_T);
  assert.equal(sym.cp, false);
  assert.equal(tr.cp, false);
  close(sym.eta, 0, 0);
  close(sym.distP!, 0, 0);
  assert.ok(sym.rangeError! < 1e-12);
  close(tr.eta, 2, 1e-12);
  assert.ok(!tr.inside);
  assert.equal(tr.TP, null); // the iteration diverges on the eigenvalue −1: no P
});

test('presets in the side view (y up): symmetrisation registers, the transpose has no pink set but a gap of η = 2 at the pole', () => {
  const sym = { delta: NaN, point: DEFAULT_POINT, T: SYMMETRISATION_T, axis: 1 as const };
  const tr = { delta: NaN, point: DEFAULT_POINT, T: TRANSPOSE_T, axis: 1 as const };
  for (const s of [sym, tr]) assert.equal(formsWithRole(magnifiedFigure(s), 'error').length, 0);
  const br = withRole(magnifiedFigure(tr), 'bracket')[0] as { paths: { pts: [number, number][] }[] };
  const [[, y0], [, y1]] = br.paths[1].pts;
  close(Math.abs(y1 - y0) / MAG_BOX.U, qubitModel(TRANSPOSE_T).eta, 1e-12); // K = 1
  assert.equal(withRole(magnifiedFigure(sym), 'bracket').length, 0);
  // the transpose's image of the point is its mirror image in y = 0
  const rings = magnifiedFigure(tr).items.filter((i): i is Ring => i.kind === 'ring');
  const pt = rings.find((r) => r.role === 'point')!, once = rings.find((r) => r.role === 'once-image')!;
  close(once.y - MAG_BOX.cy, -(pt.y - MAG_BOX.cy), 1e-9);
});

test('sheet 1 norms: the full norm and the norm on hermitian inputs agree (engine blochMapNorm), so the readout need not say which', async () => {
  const { blochMapNorm, mapNormRankOneQubit, mat3Sub } = await import('../engine/index.ts');
  for (const d of [0.02, 0.06, 0.3, 0.7, 0.94]) {
    const p = press(d);
    const D = mat3Sub(p.T2, p.T);
    assert.ok(Math.abs(blochMapNorm(D) - mapNormRankOneQubit(D)) < 1e-12);
    assert.ok(Math.abs(blochMapNorm(D) - p.eta) < 1e-12);
    if (p.TP && p.distP) assert.ok(Math.abs(blochMapNorm(mat3Sub(p.T, p.TP)) - p.distP) < 1e-12);
  }
});

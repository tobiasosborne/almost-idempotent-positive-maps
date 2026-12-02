import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { REG_BOX, keyFor, regCrossFigure } from './furniture.ts';
import { DEFAULT_POINT, ballFigure, magnifiedFigure, stripFigure } from './section1.ts';
import { toSvg } from './svg.ts';

test('registration cross: exactly registered at η = 0, offset by η × reg-scale otherwise', () => {
  assert.match(toSvg(regCrossFigure(0)), /translate\(0 0\)[^>]*var\(--pink\)/);
  const s = toSvg(regCrossFigure(0.0564));
  const dx = (0.0564 * 140) / Math.SQRT2;
  assert.ok(s.includes(`translate(${Math.round(dx * 100) / 100} ${Math.round(dx * 100) / 100})`), s);
  const far = (2 * 140) / Math.SQRT2;
  assert.ok(toSvg(regCrossFigure(2)).includes(`translate(${Math.round(far * 100) / 100} ${Math.round(far * 100) / 100})`));
});

test('registration box equals --reg-size', () => {
  const css = readFileSync(new URL('../design/tokens.css', import.meta.url), 'utf8');
  assert.equal(Number(css.match(/--reg-size:(\d+)px/)![1]), REG_BOX);
});

test('the key of section 1 carries pink over cyan only where the true-scale view prints it', () => {
  const st = { delta: 0.06, point: DEFAULT_POINT };
  const k = keyFor([ballFigure(st), magnifiedFigure(st), stripFigure(0.06)]);
  assert.deepEqual([...k].sort(), ['cyan', 'green', 'ink', 'pink', 'pink-over-cyan', 'yellow']);
  const k1 = keyFor([ballFigure({ delta: 1, point: DEFAULT_POINT }), magnifiedFigure({ delta: 1, point: DEFAULT_POINT })]);
  assert.ok(!k1.has('pink-over-cyan'));
});

test('corner crosses: the whole pink plate shifts right along the margin by η × 140, stopped only at the far corner', async () => {
  const { cornerCrosses, regLabel, REG_INSET } = await import('./furniture.ts');
  const cs = cornerCrosses(0.0564, 1440);
  const d = Math.round(0.0564 * 140 * 100) / 100;
  assert.ok(toSvg(cs[0].list).includes(`translate(${d} 0)`)); // tl: to the right
  assert.ok(toSvg(cs[1].list).includes(`translate(${d} 0)`)); // tr: the same shift
  assert.ok(!cs.clamped);
  const t = cornerCrosses(2, 390);
  assert.ok(toSvg(t[0].list).includes('translate(280 0)') && !t.clamped);
  const far = cornerCrosses(3, 390);
  assert.ok(far.clamped && toSvg(far[0].list).includes(`translate(${390 - 2 * (REG_INSET + REG_BOX / 2)} 0)`));
  assert.equal(regLabel(0), 'in register: η = 0, exact');
  assert.equal(regLabel(0.0564), 'pink printed off by η = 0.0564 (1 = 140 px)');
  assert.equal(regLabel(0, ''), 'in register: exact');
  assert.equal(regLabel(0, 'η', '10⁻¹¹⁰⁸'), 'η = 10⁻¹¹⁰⁸: the pink is off by too little to see');
  assert.equal(regLabel(null), '');
  // the phone's form: one line of at most 48 characters for every sheet's quantity
  const { regLabelShort } = await import('./furniture.ts');
  assert.equal(regLabelShort(0.0622, 'hermitian defect'), 'pink off by hermitian defect = 0.0622');
  for (const [e, sym, v, c] of [[0.0622, 'hermitian defect', undefined, true], [0, 'η', '10⁻¹¹⁰⁸', false], [0, 'hermitian defect', undefined, false], [2, 'η', undefined, true]] as const) {
    const t = regLabelShort(e, sym, v, c);
    assert.ok(t.length > 0 && t.length <= 48, t);
  }
});

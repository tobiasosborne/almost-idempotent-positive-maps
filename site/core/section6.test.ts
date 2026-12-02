import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { N1_CONST, N2_THRESHOLD, N3_CONST, N3_THRESHOLD, exactLog10 } from '../engine/index.ts';
import {
  BOTTOM_LOG, FIRST_LOG, SECOND_LOG, TOP_LOG, WORKED_ETA, holeExponents, logAt, parseSci, reading, rowCount, rowOf,
  rowY, rulerFigure, rulerGeom, rulerXY, sciFormat, sciLog, sciMulExact, sciToString, spans,
} from './section6.ts';
import { formsWithRole, withRole } from './display.ts';
import type { Form, Ring } from './display.ts';
import { toSvg } from './svg.ts';
import { normaliseSource, normaliseSpaces, plateText, statementClauses } from './plate.ts';

const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);

test('the ruler runs from 485 to 10⁻¹¹⁰⁸ with one hole per decade: 1111 holes, all printed', () => {
  close(TOP_LOG, Math.log10(485));
  assert.equal(BOTTOM_LOG, -1108);
  const ex = holeExponents();
  assert.equal(ex.length, 1111);
  assert.equal(ex[0], 2);
  assert.equal(ex.at(-1), -1108);
  for (const per of [100, 50] as const) {
    const f = rulerFigure(WORKED_ETA, per);
    const tapes = formsWithRole(f, 'tape');
    assert.equal(tapes.reduce((n, t) => n + t.holes!.centres.length, 0), 1111);
    assert.equal(tapes.length, rowCount(rulerGeom(per)));
    for (const t of tapes) assert.deepEqual(t.holes!.measures, [1, 0]);
    // neighbouring holes in a row are one pitch apart
    const g = rulerGeom(per);
    const c = tapes[1].holes!.centres;
    for (let i = 1; i < c.length; i++) close(c[i][0] - c[i - 1][0], g.pitch);
  }
});

test('positions: each decade is a hole centre; rows of perRow decades; logAt inverts rulerXY', () => {
  const g = rulerGeom(100);
  assert.equal(rowOf(g, -100), 1);
  assert.equal(rowOf(g, -99.5), 0);
  assert.equal(rowOf(g, BOTTOM_LOG), 11);
  for (const L of [-0.3, -1.2487, -57.2, -250, -999.9, -1107.5]) {
    const [x, y] = rulerXY(g, L);
    close(logAt(g, x, y), L, 1e-9);
  }
  close(rulerXY(g, -3)[0] - rulerXY(g, -2)[0], g.pitch);
  assert.equal(rulerXY(g, -200)[1], rowY(g, 2));
  // spans cover a range row by row
  const sp = spans(g, -50, -250);
  assert.equal(sp.length, 3);
});

test('constants come from the engine; thresholds as the summary states them', () => {
  close(FIRST_LOG, Math.log10(1 / 16));
  close(SECOND_LOG, exactLog10(N2_THRESHOLD) - Math.log10(N1_CONST));
  assert.equal(exactLog10(N3_THRESHOLD), -1108);
  close(exactLog10(N3_CONST), Math.log10(5.9596800000015) + 82, 1e-12);
});

test('reading at the worked example: first theorem applies, 485η = 27.35 says nothing, third does not apply', () => {
  const r = reading(WORKED_ETA);
  assert.ok(r.first && !r.bites && !r.second && !r.third);
  assert.equal(sciFormat(r.bound485, 4), '27.35');
  assert.equal(sciFormat(r.fourEta, 4), '0.2256');
  assert.equal(sciFormat(r.lower, 3), '0.00705');
  close(r.decades, 1108 + Math.log10(0.0564), 1e-9);
  assert.ok(r.decades > 1000);
});

test('reading at 10⁻⁴: the bound bites; at 10⁻¹¹⁰⁸ all three apply; Cη exactly 5.96·10⁻¹⁰²⁶', () => {
  const r4 = reading({ m: 1, e: -4 });
  assert.ok(r4.first && r4.bites && !r4.third);
  const r = reading({ m: 1, e: -1108 });
  assert.ok(r.first && r.bites && r.second && r.third);
  assert.equal(r.boundC.e, -1026);
  close(r.boundC.m, 5.9596800000015, 1e-12);
  assert.equal(sciFormat(r.boundC), '5.96·10⁻¹⁰²⁶');
  assert.equal(sciFormat(r.boundC, 3, true), '5.96·10<sup>−1026</sup>');
  // just above the third threshold: it does not apply
  assert.ok(!reading({ m: 1.01, e: -1108 }).third);
  // 1/16 itself is inside, just above is not
  assert.ok(reading({ m: 6.25, e: -2 }).first);
  assert.ok(!reading({ m: 6.26, e: -2 }).first);
  // the second theorem via ε = 485η ≤ 10⁻¹¹⁰⁵
  assert.ok(reading({ m: 2, e: -1108 }).second);
  assert.ok(!reading({ m: 2.1, e: -1108 }).second);
  void sciMulExact;
});

test('parseSci keeps tiny values exact', () => {
  assert.deepEqual(parseSci('1e-1108'), { m: 1, e: -1108 });
  assert.deepEqual(parseSci('0.0564'), { m: 5.64, e: -2 });
  assert.deepEqual(parseSci('5.64e-2'), { m: 5.64, e: -2 });
  assert.equal(sciToString({ m: 5.64, e: -2 }), '5.64e-2');
  assert.equal(parseSci('x'), null);
  for (const f of ['10^-1108', '10^(-1108)', '10**-1108', '10⁻¹¹⁰⁸', '10^\u22121108', '1·10^-1108', '1×10⁻¹¹⁰⁸', '-1108']) {
    assert.deepEqual(parseSci(f), { m: 1, e: -1108 }, f);
  }
  for (const f of ['5.64·10^-2', '5.64*10^-2', '5.64x10^-2', '5.64 × 10⁻²', '56.4e-3', '0.0564']) assert.deepEqual(parseSci(f), { m: 5.64, e: -2 }, f);
  assert.deepEqual(parseSci('1e 3'), { m: 1, e: 3 });
  assert.deepEqual(parseSci('4.85·10^2'), { m: 4.85, e: 2 });
  for (const f of ['', '10^', '10^-x', '-1.5', '1e-1108.5', 'e5']) assert.equal(parseSci(f), null, f);
  close(sciLog({ m: 1, e: -1108 }), -1108);
});

test('figure: the reader ring sits at η; pink rings at the bounds that apply; Cη only where the third applies', () => {
  const g = rulerGeom(100);
  const f = rulerFigure(WORKED_ETA, 100);
  const ring = withRole(f, 'eta')[0] as Ring;
  const [x, y] = rulerXY(g, sciLog(WORKED_ETA));
  close(ring.x, x);
  close(ring.y, y);
  assert.equal(withRole(f, 'bound-485').length, 1);
  assert.equal(withRole(f, 'bound-C').length, 0);
  const end = rulerFigure({ m: 1, e: -1108 }, 100);
  const c = withRole(end, 'bound-C')[0] as Ring;
  close(c.x, rulerXY(g, -1108 + exactLog10(N3_CONST))[0]);
  // yellow: first theorem from 1/16 on, second and third tracks
  assert.ok(formsWithRole(f, 'first').length === 12);
  assert.equal(formsWithRole(f, 'third').length, 1);
  const third = formsWithRole(f, 'third')[0] as Form;
  close((third.paths[0] as { pts: [number, number][] }).pts[0][0], rulerXY(g, -1108)[0]);
  assert.ok(toSvg(f).startsWith('<svg'));
  assert.ok(toSvg(rulerFigure(WORKED_ETA, 50, 0.5)).startsWith('<svg'));
});

test('statements plate: reads back exactly as the content, character for character', () => {
  const md = readFileSync(new URL('../content/06-theorems.md', import.meta.url), 'utf8');
  const block = md.split(/^## /m).find((b) => b.startsWith('Statements\n'))!.slice('Statements\n'.length);
  const clauses = statementClauses(block);
  assert.deepEqual(clauses.map((c) => c.head), ['Setting.', 'First theorem (approximate Jordan algebra).', 'Second theorem (structure).', 'Third theorem (factorisation).', 'Lower bound.']);
  assert.equal(normaliseSpaces(plateText(clauses)), normaliseSpaces(normaliseSource(block)));
  // the formula for P is displayed, and the inequalities are one per line
  const first = clauses[1].parts.filter((p) => p.kind === 'display');
  assert.equal(first.length, 2);
  assert.equal((first[1] as { lines: string[] }).lines.length, 4);
  const second = clauses[2].parts.filter((p) => p.kind === 'display');
  assert.equal((second[0] as { lines: string[] }).lines.length, 6);
  const third = clauses[3].parts.filter((p) => p.kind === 'display');
  assert.equal((third[0] as { lines: string[] }).lines.length, 3);
  // the three points the advisor asked to be exact
  const all = plateText(clauses);
  assert.ok(all.includes('every finite-dimensional unital JB-algebra J'));
  assert.ok(all.includes('positive unital real-linear maps Δ'));
  assert.ok(all.includes('all positive unital real-linear Δ, Υ'));
  assert.ok(!/ linear (maps )?[ΔΥ]/.test(all));
  const sheet4 = readFileSync(new URL('../content/04-targets.md', import.meta.url), 'utf8').split('\n')[0].replace(/^# /, '');
  assert.ok(all.includes(`the sheet “${sheet4}”`));
});

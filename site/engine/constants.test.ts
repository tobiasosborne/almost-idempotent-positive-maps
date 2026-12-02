import { test } from 'node:test';
import assert from 'node:assert/strict';
import { N1_CONST, N1_P_DISTANCE, N1_THRESHOLD, N2_CONST, N3_CONST, N3_THRESHOLD, exactLog10, exactToString, n1PDistanceSharp } from './constants.ts';

test('N3 constant is 3·10^69·(5 + 485·4096·10^7) exactly', () => {
  const inner = 5n + 485n * 4096n * 10n ** 7n;
  assert.equal((3n * inner).toString(), N3_CONST.mantissa);
  assert.ok(Math.abs(exactLog10(N3_CONST) - Math.log10(6e82)) < 0.01);
  assert.equal(exactToString(N3_THRESHOLD), '1e-1108');
  assert.equal(N2_CONST, 40960000000);
});

test('worked example sits inside N1 with the constants of the summary', () => {
  const eta = 0.06 * 0.94;
  assert.ok(eta <= N1_THRESHOLD);
  assert.ok(0.06 <= N1_P_DISTANCE * eta && 0.06 <= n1PDistanceSharp(eta));
  assert.ok(Math.abs(N1_CONST * eta - 27.354) < 1e-12);
});

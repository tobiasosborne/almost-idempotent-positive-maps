# The exact projection nearby

## Lead

Near an almost-idempotent map lies an exact idempotent P, built by snapping each eigenvalue near 1 to 1 and each near 0 to 0.

## Body

An exact idempotent has eigenvalues only at 0 and 1; an almost-idempotent map has them nearby. Kitaev's power-series formula P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)] works whenever η < 1/4.

Whenever η ≤ 1/16, the first theorem gives ‖P − Φ‖ ≤ 4η on hermitian matrices. P is exactly idempotent, but need not be positive (see *slanted eigenvectors*).

## Caption

Each row applies x ↦ 3x² − 2x³ to the row above. Pink bars measure distance from 0 or 1; the green last row is exact P.

## Key

How to read: near-black, Φ, each step and text; pink, distance to P and errors; green, exact P; cyan, initial ball; yellow, first theorem applies; offset crosses show each row's defect.

## Readouts

- `aboveThreshold`: `η = {eta} > 1/16: P exists (η < 1/4), but the first theorem makes no distance claim.`
- `formulaFails`: `An eigenvalue is ½ (η = {eta}): midway between 0 and 1, so the formula is undefined.`
- `quarter`: `η = {eta} ≥ 1/4: outside the series's guaranteed range, though the iteration still finds exact P at distance {dist}.`
- `phiNotPositive`: `Φ is not positive here, so no theorem applies; P still exists at distance {dist}.`
- `pNotPositive`: `P is exact but not positive: it pushes part of the ball outside by {by}.`

## Readout line

- `eta`: `η = ‖Φ² − Φ‖`
- `range`: `theorem range, η ≤ 1/16`
- `inside`: `inside`
- `outside`: `outside`
- `dist`: `‖Φ − P‖ (hermitian), ≤ 4η`
- `undefined`: `no P`
- `steps`: `steps of 3x² − 2x³`
- `series`: `series vs iteration`
- `notSummed`: `not summed`
- `phiPos`: `Φ positive`
- `pPos`: `P positive`
- `yes`: `yes`
- `no`: `no`

## Labels

- `linTitle`: `eigenvalues, 0 to 1`
- `decTitle`: `farthest eigenvalue from 0 or 1, one hole per decade`
- `defectTitle`: `defect`
- `rowPhi`: `Φ`
- `rowP`: `P`
- `gap`: `… {n} more steps …`
- `noLimit`: `no limit: ½ stays at ½`
- `snapTitle`: `the snap: one step per row`
- `dragHint`: `Drag a top-row ring to move an eigenvalue of Φ.`
- `eigenName`: `eigenvalue {i} of Φ`
- `galleryCaption`: `Seven maps, side view (x across, z up); green rings mark where P leaves the ball. Press one to load; the active one tracks above.`
- `presetWorked`: `the worked example`
- `presetPlane`: `three eigenvalues off 0 and 1`
- `presetLine`: `near complete dephasing`
- `presetTilted`: `turned axes`
- `presetOblique`: `slanted eigenvectors`
- `presetPast`: `η above 1/16`
- `presetHalf`: `an eigenvalue at ½`

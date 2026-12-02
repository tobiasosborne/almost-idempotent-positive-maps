# The exact projection nearby

## Lead

Close to an almost-idempotent map lies an exactly idempotent one, P. It is built from Φ by moving each eigenvalue near 1 exactly to 1 and each eigenvalue near 0 exactly to 0.

## Body

An exactly idempotent map has no eigenvalues other than 0 and 1; an almost-idempotent map has eigenvalues close to them. The formula, taken from Kitaev's paper, is P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)], with the inverse square root expanded as a power series. It works whenever η is below 1/4.

The first theorem says that P differs from Φ by at most 4η on hermitian matrices whenever η ≤ 1/16. P is exactly idempotent but need not be positive: press *slanted eigenvectors* below.

## Caption

Each row applies x ↦ 3x² − 2x³ to the row above, starting from Φ. Black rings are the eigenvalues of that impression; on the ruler, one hole per decade, the pink ring is the eigenvalue farthest from 0 or 1. The last row, in green, is P: exactly on 0 and 1.

## Key

How to read: near-black, Φ, each impression, and all text; pink, what still separates an impression from P, and every error; green, exact: P; cyan, the ball before the map; yellow, where the first theorem applies; the crosses at the end of each row are off by the defect of that impression.

## Readouts

- `aboveThreshold`: `η = {eta} is above 1/16. P still exists, because η is below 1/4, but the first theorem makes no claim about its distance from Φ.`
- `formulaFails`: `An eigenvalue is ½, as close to 1 as to 0: η = {eta}, and the formula does not define P.`
- `quarter`: `η = {eta} is not below 1/4, where the formula is not claimed to work; the iteration still finds an exact P, at distance {dist} from Φ.`
- `phiNotPositive`: `Φ is not positive at these eigenvalues, so no theorem on this page applies to it. P exists and differs from Φ by {dist}.`
- `pNotPositive`: `P is exactly idempotent but not positive: it sends part of the ball outside itself, by {by}.`

## Readout line

- `eta`: `η = ‖Φ² − Φ‖`
- `range`: `range of the theorem, η ≤ 1/16`
- `inside`: `inside`
- `outside`: `outside`
- `dist`: `‖Φ − P‖ on hermitian inputs; at most 4η when η ≤ 1/16`
- `undefined`: `no P`
- `steps`: `steps of 3x² − 2x³ to P`
- `series`: `series and iteration differ by`
- `notSummed`: `series not summed`
- `phiPos`: `Φ positive`
- `pPos`: `P positive`
- `yes`: `yes`
- `no`: `no`

## Labels

- `linTitle`: `eigenvalues, on a line from 0 to 1`
- `decTitle`: `farthest eigenvalue from 0 or 1, one hole per decade`
- `defectTitle`: `defect`
- `rowPhi`: `Φ`
- `rowP`: `P`
- `gap`: `… {n} more steps …`
- `noLimit`: `no limit: an eigenvalue ½ stays at ½`
- `snapTitle`: `the snap: each row is one more impression`
- `dragHint`: `Drag a black ring in the first row to move an eigenvalue of Φ.`
- `eigenName`: `eigenvalue {i} of Φ`
- `galleryCaption`: `Seven maps from the side, x across and z up: the black outline is the ball's image under Φ, green its image under P, pink between the two; green rings mark where P leaves the ball. Press one to set it.`
- `presetWorked`: `the worked example`
- `presetPlane`: `three eigenvalues off 0 and 1`
- `presetLine`: `near complete dephasing`
- `presetTilted`: `turned axes`
- `presetOblique`: `slanted eigenvectors`
- `presetPast`: `η above 1/16`
- `presetHalf`: `an eigenvalue at ½`

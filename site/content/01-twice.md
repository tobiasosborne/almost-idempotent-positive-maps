# Doing it twice

## Lead

A map is idempotent when applying it twice equals applying it once; here the second step changes almost nothing.

## Body

A qubit state is a Bloch vector (x, y, z) along Pauli matrices X, Y, Z; Φ scales z by δ. Positive maps send positive matrices (hermitian, A† = A, eigenvalues ≥ 0) to positive ones — here keeping the ball inside itself; unital maps fix the identity.

For δ < 1, Φ fails positivity on half of an entangled pair: not completely positive (not a quantum channel). The defect η = ‖Φ² − Φ‖ is the largest difference between Φ² and Φ on matrices of norm (largest singular value) ≤ 1; here η = δ(1 − δ).

## Caption

The Bloch ball: cyan before Φ, near-black after Φ, pink where Φ and Φ² disagree, green for exact P.

## Key

How to read: near-black, Φ once and text; pink, Φ² and errors; green, exact P; cyan, initial ball; pink over cyan, error inside the ball; yellow, first theorem applies.

## Readouts

- `delta`: `δ = {delta}: height {delta} once, {delta2} twice.`
- `defect`: `Defect η = δ(1 − δ) = {eta}.`
- `point`: `({x}, {y}, {z}) → ({x1}, {y1}, {z1}) once, ({x2}, {y2}, {z2}) twice; step {gap}.`
- `inRange`: `η = {eta} ≤ 1/16: the first theorem applies.`
- `outOfRange`: `η > 1/16: the first theorem makes no claim.`
- `presetWorked`: `Worked example: δ = 0.06, η = 0.0564; positive, unital, not completely positive.`
- `presetSymmetrisation`: `Symmetrisation, X ↦ (X + Xᵀ)/2, projects onto y = 0: exact (η = 0), keeping real symmetric matrices.`
- `presetTranspose`: `Transpose, X ↦ Xᵀ, reflects in y = 0. Not idempotent: applied twice it is the identity, so η = 2 and nothing here applies.`
- `exactFlat`: `Nearby exact P flattens the ball to z = 0.`
- `exactIdentity`: `Nearby exact P is the identity.`
- `exactNoClaim`: `P exists (η < 1/4), but the first theorem makes no distance claim above 1/16.`
- `exactUndefined`: `At δ = {delta}, η = 1/4: the eigenvalue sits midway between 0 and 1, so P is undefined.`
- `exactItself`: `Φ is already idempotent (η = 0): both impressions register and P = Φ.`
- `jordanWeak`: `First theorem's algebra bound (sheet 3): 485η = {bound} — says nothing at this η; true error {err}.`
- `jordanBites`: `First theorem's algebra bound (sheet 3): 485η = {bound}; true error {err}.`

## Readout line

- `delta`: `Φ scales (x, y, z) by`
- `delta2`: `twice, by`
- `eta`: `η = ‖Φ² − Φ‖`
- `range`: `theorem range, η ≤ 1/16`
- `inside`: `inside`
- `outside`: `outside`
- `dist`: `‖Φ − P‖ (hermitian), ≤ 4η`
- `undefined`: `no P`
- `bound`: `bound 485η`
- `rangeError`: `error of what P keeps`
- `cp`: `completely positive`
- `yes`: `yes`
- `no`: `no`

## Labels

- `stripLabel`: `δ, how hard the ball is pressed`
- `stripKey`: `yellow: η ≤ 1/16, theorem applies`
- `presets`: `Presets`
- `presetWorkedName`: `the worked example`
- `presetPName`: `P itself, δ = 0`
- `presetIdentityName`: `the identity, δ = 1`
- `presetSymName`: `symmetrisation`
- `presetTransposeName`: `the transpose`
- `otherMaps`: `Other maps:`
- `trueTitle`: `the ball, side view, to scale`
- `ballTitle`: `the ball, to scale`
- `ballCaptionPerforation`: `Cyan holes {step} apart in x, y, punched along z. Drag ball to turn, ring to move point.`
- `ballCaptionHalftone`: `Each cyan dot covers |z| of its cell (surface height). Drag ball to turn, ring to move point.`
- `ballCaptionLattice`: `Surface dots ~0.1 apart on latitude circles, area |z|; pink dots after Φ². Drag ball or point.`
- `ballCaptionRows`: `Surface dots 0.1 apart (height and spacing); pink after Φ². Drag ball or point.`
- `ballCaptionFlat`: `Flat transparent inks; outlines computed, not traced. Drag ball to turn, ring to move point.`
- `ballCaptionSide`: `Side view, x across, {axis} up. Cyan holes {step} apart; thin cyan frame is the window at right.`
- `ballLabel`: `The ball, in three dimensions. Arrow keys turn it; Shift with arrow keys moves the point.`
- `trueCaptionNoWindow`: `Cyan holes {step} apart. Drag to move the point.`
- `trueCaption`: `Cyan holes {step} apart; thin cyan frame is the window at right. Drag to move the point.`
- `magTitle`: `side view, x across, {axis} up, heights ×{K}`
- `magTitleTrue`: `side view, x across, {axis} up, to scale`
- `magCaption`: `Heights ×{K}, widths to scale; pink holes {step} across, {pitch} high.`
- `magCaptionTrue`: `To scale. Pink holes {step} apart.`
- `sixCaption`: `Six δ, heights ×{K}; holes {step} × {pitch}. Press to set δ.`
- `figBall`: `the ball`
- `figPoint`: `a point`
- `figPDisc`: `P: the disc`
- `figPAll`: `P: all of the ball`
- `figPOther`: `P`
- `figWindow`: `window shown ×{K}`
- `figOnce`: `once: height {h}`
- `figTwice`: `twice: height {h}`
- `figExact`: `P: height {h}, exact`
- `figBracket`: `bracket: gap at the pole = η = {eta}`
- `pointName`: `the point`
- `sheetName`: `Almost idempotent positive maps`
- `sheetOf`: `proof sheet {n} of {N}`
- `slugNote`: `registration crosses: second impression offset by η`

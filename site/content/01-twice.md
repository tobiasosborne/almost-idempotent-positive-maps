# Doing it twice

## Lead

A map is idempotent when applying it twice gives the same as applying it once. The map here comes close: the second application changes almost nothing.

## Body

A qubit state is a point (x, y, z) in a ball, its Bloch vector. The map Φ keeps x and y and multiplies z by a number δ between 0 and 1: it presses the ball towards the disc z = 0.

It is positive: it sends positive matrices (hermitian, no negative eigenvalues) to positive matrices; here, it keeps the ball inside itself. It is unital: it leaves the identity matrix unchanged. It is not completely positive: applied to one half of an entangled pair, it can produce something that is not a state, so it is not a quantum channel.

Applied twice, Φ multiplies z by δ². The defect η is the largest change the second application makes to any matrix of norm at most 1, the norm being the largest singular value. Here η = δ(1 − δ); with δ = 0.06, η = 0.0564.

## Caption

The ball of qubit states, seen side on, with the z axis pointing up. Cyan is the ball before the map. The near-black outline is the ball after Φ once, pressed to height δ; the pink hairline is the ball after Φ twice, pressed to height δ². Pink is printed only where once and twice disagree. Green is the exact idempotent P nearby. Drag a point: at right, with heights stretched, its image after one application is the near-black ring, after two the pink ring, after P the green ring; the distance between the two impressions is what the second application changes. The registration marks in the corners are offset by η.

## Key

How to read: near-black, Φ applied once, and all text; pink, Φ applied twice, and every error; green, exact: P and what it keeps; cyan, the ball before the map, a hairline where only its edge is drawn; pink over cyan, an error inside the ball; yellow, where the first theorem applies; the offset between the black and pink registration marks is the defect η.

## Readouts

- `delta`: `δ = {delta}. Once, the ball is pressed to height {delta}. Twice, to {delta2}.`
- `defect`: `Defect η = δ(1 − δ) = {eta}.`
- `point`: `The point ({x}, {y}, {z}) goes to ({x}, {y}, {z1}) after one application and to ({x}, {y}, {z2}) after two. The second application moves it by {gap}.`
- `inRange`: `η = {eta} is at most 1/16: the first theorem applies.`
- `outOfRange`: `η = {eta} is above 1/16: the first theorem says nothing about this map.`
- `presetWorked`: `The worked example: δ = 0.06, η = 0.0564. Positive, unital, not completely positive.`
- `presetSymmetrisation`: `Symmetrisation, X ↦ (X + Xᵀ)/2, flattens the ball onto the plane y = 0. It is positive and unital, not completely positive, and exactly idempotent: η = 0. What it keeps are the real symmetric matrices.`
- `presetTranspose`: `The transpose, X ↦ Xᵀ, reflects the ball in the plane y = 0. It is positive and unital and not completely positive. It is not almost idempotent: applied twice it gives back the identity, so η = 2, and nothing on this page applies to it.`
- `exactFlat`: `The exact idempotent P nearby flattens the ball onto the disc z = 0. Φ and P differ by {dist}; the first theorem allows 4η = {fourEta}.`
- `exactIdentity`: `The exact idempotent P nearby is the identity: it leaves the ball as it is. Φ and P differ by {dist}; the first theorem allows 4η = {fourEta}.`
- `exactNoClaim`: `P still exists, because η is below 1/4, and differs from Φ by {dist}; but the first theorem makes no claim about that distance.`
- `exactUndefined`: `At δ = {delta}, η = 1/4: the eigenvalue δ is as close to 1 as to 0, and P is not defined.`
- `exactItself`: `Here Φ is itself idempotent: the two impressions register exactly, and P = Φ.`
- `jordanWeak`: `The theorem also says that what P keeps multiplies like a Jordan algebra up to 485η = {bound}. At this η that says nothing. The true error, computed, is {err}.`
- `jordanBites`: `The theorem also says that what P keeps multiplies like a Jordan algebra up to 485η = {bound}. The true error, computed, is {err}.`

## Readout line

- `delta`: `δ`
- `delta2`: `twice, δ²`
- `eta`: `η = ‖Φ² − Φ‖ = δ(1 − δ)`
- `range`: `range of the theorem, η ≤ 1/16`
- `inside`: `inside`
- `outside`: `outside`
- `dist`: `‖Φ − P‖, at most 4η`
- `undefined`: `no P`
- `bound`: `bound 485η`
- `rangeError`: `error of what P keeps`

## Labels

- `stripLabel`: `δ, how hard the ball is pressed`
- `stripKey`: `yellow: η ≤ 1/16, the theorem applies`
- `presets`: `Presets`
- `presetWorkedName`: `the worked example`
- `presetPName`: `P itself, δ = 0`
- `presetIdentityName`: `the identity, δ = 1`
- `trueTitle`: `the ball, from the side, to scale`
- `trueCaptionNoWindow`: `Holes in the cyan are {step} apart. Drag to move the point.`
- `trueCaption`: `Holes in the cyan are {step} apart. The thin cyan frame is the window shown at right. Drag to move the point.`
- `magTitle`: `the same, heights ×{K}`
- `magTitleTrue`: `the same, to scale, with the images of the point`
- `magCaption`: `Heights stretched {K} times, widths not. The cyan hairline is the part of the ball inside the window. Holes in the pink are {step} apart across and {pitch} apart in height.`
- `magCaptionTrue`: `Drawn to scale. Holes in the pink are {step} apart.`
- `sixCaption`: `Six values of δ, from the side, all at heights ×{K}. Holes are {step} apart across and {pitch} apart in height. Press one to set δ.`
- `figBall`: `the ball`
- `figPoint`: `a point`
- `figPDisc`: `P: the disc`
- `figPAll`: `P: all of the ball`
- `figWindow`: `window shown ×{K}`
- `figOnce`: `once: height {h}`
- `figTwice`: `twice: height {h}`
- `figExact`: `P: height {h}, exact`
- `figBracket`: `bracket: gap at the pole = η = {eta}`
- `pointName`: `the point`
- `sheetName`: `Almost idempotent positive maps`
- `sheetOf`: `proof sheet {n} of {N}`
- `slugNote`: `registration crosses: second impression offset by η`

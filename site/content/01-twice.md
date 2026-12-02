# Doing it twice

## Lead

A map is idempotent when applying it twice gives the same as applying it once. The map here comes close: the second application changes almost nothing.

## Body

A qubit state is a point (x, y, z) in a ball, its Bloch vector. The map Φ keeps x and y and multiplies z by a number δ between 0 and 1: it presses the ball towards the disc z = 0.

It is positive: it sends positive matrices (hermitian, no negative eigenvalues) to positive matrices; here, it keeps the ball inside itself. It is unital: it leaves the identity matrix unchanged. It is not completely positive: applied to one half of an entangled pair, it can produce something that is not a state, so it is not a quantum channel.

Applied twice, Φ multiplies z by δ². The defect η is the largest change the second application makes to any matrix of norm at most 1, the norm being the largest singular value. Here η = δ(1 − δ); in the worked example, δ = 0.06 and η = 0.0564.

## Caption

The ball of qubit states. Cyan is the ball before the map; the near-black outline is the ball after Φ once, pressed to height δ; the pink hairline is the ball after Φ twice, pressed to height δ². Pink fills only where once and twice disagree, green is the exact idempotent P, and the corner marks are offset by η.

## Key

How to read: near-black, Φ applied once, and all text; pink, Φ applied twice, and every error; green, exact: P and what it keeps; cyan, the ball before the map, a hairline where only its edge is drawn; pink over cyan, an error inside the ball; yellow, where the first theorem applies.

## Readouts

- `delta`: `δ = {delta}. Once, the ball is pressed to height {delta}. Twice, to {delta2}.`
- `defect`: `Defect η = δ(1 − δ) = {eta}.`
- `point`: `The point ({x}, {y}, {z}) goes to ({x1}, {y1}, {z1}) after one application and to ({x2}, {y2}, {z2}) after two. The second application moves it by {gap}.`
- `inRange`: `η = {eta} is at most 1/16: the first theorem applies.`
- `outOfRange`: `η is above 1/16: the first theorem says nothing about this map.`
- `presetWorked`: `The worked example: δ = 0.06, η = 0.0564. Positive, unital, not completely positive.`
- `presetSymmetrisation`: `Symmetrisation, X ↦ (X + Xᵀ)/2, flattens the ball onto the plane y = 0 and is exactly idempotent. What it keeps are the real symmetric matrices.`
- `presetTranspose`: `The transpose, X ↦ Xᵀ, reflects the ball in the plane y = 0. It is not almost idempotent: applied twice it gives back the identity, so η = 2, and nothing on this page applies to it.`
- `exactFlat`: `The exact idempotent P nearby flattens the ball onto the disc z = 0.`
- `exactIdentity`: `The exact idempotent P nearby is the identity: it leaves the ball as it is.`
- `exactNoClaim`: `P still exists, because η is below 1/4, but the first theorem makes no claim about its distance from Φ.`
- `exactUndefined`: `At δ = {delta}, η = 1/4: the eigenvalue δ is as close to 1 as to 0, and P is not defined.`
- `exactItself`: `Here Φ is itself idempotent: the two impressions register exactly, and P = Φ.`
- `jordanWeak`: `The theorem also says that what P keeps multiplies like a Jordan algebra up to 485η = {bound}. At this η that says nothing. The true error, computed, is {err}.`
- `jordanBites`: `The theorem also says that what P keeps multiplies like a Jordan algebra up to 485η = {bound}. The true error, computed, is {err}.`

## Readout line

- `delta`: `Φ multiplies (x, y, z) by`
- `delta2`: `twice, by`
- `eta`: `η = ‖Φ² − Φ‖`
- `range`: `range of the theorem, η ≤ 1/16`
- `inside`: `inside`
- `outside`: `outside`
- `dist`: `‖Φ − P‖, at most 4η`
- `undefined`: `no P`
- `bound`: `bound 485η`
- `rangeError`: `error of what P keeps`
- `cp`: `completely positive (Choi test)`
- `yes`: `yes`
- `no`: `no`

## Labels

- `stripLabel`: `δ, how hard the ball is pressed`
- `stripKey`: `yellow: η ≤ 1/16, the theorem applies`
- `presets`: `Presets`
- `presetWorkedName`: `the worked example`
- `presetPName`: `P itself, δ = 0`
- `presetIdentityName`: `the identity, δ = 1`
- `presetSymName`: `symmetrisation`
- `presetTransposeName`: `the transpose`
- `otherMaps`: `Other maps, not on the strip:`
- `trueTitle`: `the ball, from the side, to scale`
- `ballTitle`: `the ball, to scale`
- `ballCaptionPerforation`: `Holes in the cyan are {step} apart in x and y, punched through the ball along z, so they lie flat where the surface faces up. Drag the ball to turn it, the ring to move the point; arrow keys turn it, Shift with arrows moves the point.`
- `ballCaptionHalftone`: `Each cyan dot covers the fraction |z| of its cell: the height of the ball's surface there. Drag the ball to turn it, the ring to move the point; arrow keys turn it, Shift with arrows moves the point.`
- `ballCaptionLattice`: `The dots sit on the surface, about 0.1 apart along circles of latitude; each covers the fraction |z| of its patch, the height there. Pink dots are the same dots after Φ twice. Drag the ball to turn it, the ring to move the point; arrow keys turn it, Shift with arrows moves the point.`
- `ballCaptionRows`: `The dots sit on the surface in rows at heights 0.1 apart, 0.1 apart along each row. Pink dots are the same dots after Φ twice. Drag the ball to turn it, the ring to move the point; arrow keys turn it, Shift with arrows moves the point.`
- `ballCaptionFlat`: `Flat transparent inks; the outlines are computed, not traced. Drag the ball to turn it, the ring to move the point; arrow keys turn it, Shift with arrows moves the point.`
- `ballCaptionSide`: `Seen from the side, x across and {axis} up. Holes in the cyan are {step} apart; the thin cyan frame, where drawn, is the window shown at right.`
- `ballLabel`: `The ball, in three dimensions. Arrow keys turn it; Shift with arrow keys moves the point.`
- `trueCaptionNoWindow`: `Holes in the cyan are {step} apart. Drag to move the point.`
- `trueCaption`: `Holes in the cyan are {step} apart. The thin cyan frame is the window shown at right. Drag to move the point.`
- `magTitle`: `from the side, x across and {axis} up, heights ×{K}`
- `magTitleTrue`: `from the side, x across and {axis} up, to scale`
- `magCaption`: `Heights stretched {K} times, widths not. The cyan hairline is the part of the ball inside the window. Black dots: the ball's rows after Φ. Pink disc on each: its area is how far Φ² moves that dot, largest at the pole, where it is η.`
- `magCaptionTrue`: `Drawn to scale. Black dots: the ball's rows after Φ. Pink disc on each: its area is how far Φ² moves that dot, largest at the pole, where it is η.`
- `sixCaption`: `Six values of δ, from the side, all at heights ×{K}. Pink discs: how far Φ² moves each dot, on one scale for all six. Press one to set δ.`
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

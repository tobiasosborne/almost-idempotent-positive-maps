# Doing it twice

## Lead

A map is idempotent when applying it twice gives the same as applying it once. The map here comes close: the second application changes almost nothing.

## Body

A qubit state is a point (x, y, z) in a ball, its Bloch vector. The map Φ keeps x and y and multiplies z by a number δ between 0 and 1: it presses the ball towards the disc z = 0.

It is positive: it sends positive matrices (hermitian, no negative eigenvalues) to positive matrices; here, it keeps the ball inside itself. It is unital: it leaves the identity matrix unchanged. It is not completely positive: applied to one half of an entangled pair, it can produce something that is not a state, so it is not a quantum channel.

Applied twice, Φ multiplies z by δ². The defect η is the largest change the second application makes to any matrix of norm at most 1, the norm being the largest singular value. Here η = δ(1 − δ); with δ = 0.06, η = 0.0564.

## Caption

The ball of qubit states, seen side on, with the z axis pointing up. Cyan is the ball before the map. Near-black is the ball after Φ once, pressed to height δ. Pink is the ball after Φ twice, pressed to height δ². Drag a point: its image after one application is printed in black, after two in pink, and the distance between the two impressions is what the second application changes. The registration marks in the corners are offset by η.

## Key

How to read: cyan, before the map; near-black, Φ applied once; pink, Φ applied twice, and every error; the offset between black and pink is the defect η.

## Readouts

- `delta`: `δ = {delta}. Once, the ball is pressed to height {delta}. Twice, to {delta2}.`
- `defect`: `Defect η = δ(1 − δ) = {eta}.`
- `point`: `The point ({x}, {y}, {z}) goes to ({x}, {y}, {z1}) after one application and to ({x}, {y}, {z2}) after two. The second application moves it by {gap}.`
- `inRange`: `η = {eta} is at most 1/16: the first theorem applies.`
- `outOfRange`: `η = {eta} is above 1/16: the first theorem says nothing about this map.`
- `presetWorked`: `The worked example: δ = 0.06, η = 0.0564. Positive, unital, not completely positive.`
- `presetSymmetrisation`: `Symmetrisation, X ↦ (X + Xᵀ)/2, flattens the ball onto the plane y = 0. It is positive and unital, not completely positive, and exactly idempotent: η = 0. What it keeps are the real symmetric matrices.`
- `presetTranspose`: `The transpose, X ↦ Xᵀ, reflects the ball in the plane y = 0. It is positive and unital and not completely positive. It is not almost idempotent: applied twice it gives back the identity, so η = 2, and nothing on this page applies to it.`

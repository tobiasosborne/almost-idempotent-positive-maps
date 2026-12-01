"""Deterministic small tests. Sample maxima are lower bounds on suprema."""
import numpy as np

rng = np.random.default_rng(20261201)


def spin_norm(x):
    return abs(x[0]) + np.linalg.norm(x[1:])


def spin_product(x, y, error):
    a, v = x[0], x[1:]
    b, w = y[0], y[1:]
    pole = np.zeros_like(v)
    pole[0] = 1
    tangent = (v @ w) * pole - ((v @ pole) * w + (w @ pole) * v) / 2
    return np.r_[a * b + v @ w, a * w + b * v + error * tangent]


def spin_probe():
    vectors = rng.standard_normal((160, 2, 8))
    for x, y in vectors:
        x /= spin_norm(x)
        y /= spin_norm(y)
    p = np.zeros(8)
    p[[0, 2]] = 0.5
    for error in (0.01, 0.001, 0.0001):
        product = lambda x, y: spin_product(x, y, error)
        defects = []
        for x, y in vectors:
            square = product(x, x)
            defects.append(spin_norm(product(product(square, y), x)
                                     - product(square, product(y, x))))
        print(f"spin eps={error:g} max J/eps={max(defects)/error:.6f}"
              f" equatorial idempotence/eps={spin_norm(product(p,p)-p)/error:.6f}")


def matrix_probe(complex_case):
    def hermitian():
        a = rng.standard_normal((3, 3))
        if complex_case:
            a = a + 1j * rng.standard_normal((3, 3))
        a = (a + a.T.conj()) / 2
        return a / np.linalg.norm(a, 2)

    vectors = [(hermitian(), hermitian()) for _ in range(250)]
    p = np.diag([1., 0, 0])
    direction = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]])
    first = lambda x: (x[0, 0].real - x[1, 1].real) / 2
    second = lambda x: x[0, 1].real
    for error in (0.01, 0.001, 0.0001):
        def product(x, y):
            return ((x @ y + y @ x) / 2 + error *
                    (first(x) * second(y) + first(y) * second(x)) * direction / 2)
        defects, cubics = [], []
        for x, y in vectors:
            square = product(x, x)
            defects.append(np.linalg.norm(product(product(square, y), x)
                                          - product(square, product(y, x)), 2))
            z = product(p, x)
            zz = product(p, z)
            cubics.append(np.linalg.norm(2 * product(p, zz) - 3 * zz + z, 2))
        print(f"matrix complex={complex_case} eps={error:g} max J/eps="
              f"{max(defects)/error:.6f} max Peirce cubic/eps={max(cubics)/error:.6f}")


def clifford_probe(t, samples):
    m = 2 * t * t
    k = t * t - t
    d = 2 ** k
    x = np.array([[0, 1], [1, 0]])
    y = np.array([[0, -1j], [1j, 0]])
    z = np.diag([1, -1])
    gamma = []
    for pos in range(k):
        for factor in (x, y):
            string = np.ones((1, 1))
            for term in [z] * pos + [factor] + [np.eye(2)] * (k - pos - 1):
                string = np.kron(string, term)
            gamma.append(string)
    gamma = np.array(gamma)
    groups = np.arange(m) // (2*t)
    kept = [np.flatnonzero(groups != j) for j in range(t)]
    c = 1 - 1 / t

    def encode(a, v):
        return [a * np.eye(d) + np.einsum("i,ijk->jk", v[k], gamma) for k in kept]

    def decode(blocks):
        v = np.zeros(m)
        for k, block in zip(kept, blocks):
            v[k] += np.einsum("ij,kji->k", block, gamma).real / (t * d)
        return sum(np.trace(b).real for b in blocks) / (t * d), v

    residuals, product_residuals = [], []
    for _ in range(samples):
        a, b = rng.standard_normal(2)
        v, w = rng.standard_normal((2, m))
        dx, dy = encode(a, v), encode(b, w)
        aa, vv = decode(dx)
        cc, uu = decode([(f @ g + g @ f) / 2 for f, g in zip(dx, dy)])
        residuals.append(abs(aa-a) + np.linalg.norm(vv-c*v))
        product_residuals.append(abs(cc-a*b-c*(v@w))
                                 + np.linalg.norm(uu-c*(a*w+b*v)))
    print(f"Clifford exact identities, dense t={t}: max residuals",
          f"{max(residuals):.3g}, {max(product_residuals):.3g}")


if __name__ == "__main__":
    spin_probe()
    matrix_probe(False)
    matrix_probe(True)
    clifford_probe(2, 50)
    clifford_probe(3, 10)

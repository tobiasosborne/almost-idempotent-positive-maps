"""Finite matrix checks of the spin construction using a Clifford representation."""
import numpy as np


def generators(count):
    x = np.array([[0, 1], [1, 0]], dtype=complex)
    y = np.array([[0, -1j], [1j, 0]])
    z = np.diag([1, -1])
    sites = (count + 1) // 2
    result = []
    for m in range(count):
        vertex = np.array([[1]])
        for i in range(sites):
            pauli = z if i < m // 2 else np.eye(2)
            if i == m // 2:
                pauli = (x, y)[m % 2]
            vertex = np.kron(vertex, pauli)
        result.append(vertex)
    return np.array(result)


def check(k, rng):
    spin = generators(k - 1)
    d = spin.shape[1]
    obs = np.zeros((k, k, d, d), dtype=complex)
    for i in range(k):
        obs[i, np.arange(k) != i] = spin

    def embed(s, v):
        return s * np.eye(d) + np.einsum("j,ijab->iab", v, obs)

    def decode(a):
        s = np.trace(a, axis1=1, axis2=2).sum() / (k * d)
        v = np.einsum("ijab,iba->j", obs, a) / (k * d)
        return s, v

    residual = 0.0
    for _ in range(10):
        s, r = rng.normal(size=2)
        v, w = rng.normal(size=(2, k))
        a, b = embed(s, v), embed(r, w)
        u, y = decode((a @ b + b @ a) / 2)
        residual = max(residual, abs(u - s*r - (1-1/k)*np.dot(v, w)),
                       np.max(abs(y - (1-1/k)*(s*w+r*v))))
    x = obs[:, 0]
    target = np.broadcast_to(np.eye(d), x.shape).copy()
    target[0] = 0
    assert np.max(abs(x @ x - target)) < 1e-12
    a = rng.normal(size=(k, d, d)) + 1j*rng.normal(size=(k, d, d))
    a = a @ a.conj().transpose(0, 2, 1)
    output = embed(*decode(a))
    assert np.min(np.linalg.eigvalsh(output)) >= -1e-12
    assert residual < 1e-12
    print(f"k={k:2}, block dimension={d:2}, max product-coordinate residual={residual:.2e}")


if __name__ == "__main__":
    rng = np.random.default_rng(20261201)
    for k in (4, 6, 9):
        check(k, rng)

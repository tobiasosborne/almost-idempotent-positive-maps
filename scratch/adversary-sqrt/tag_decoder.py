"""Numerically minimize the tag population error and check its matrix witness."""
import numpy as np
from scipy.optimize import minimize_scalar


def compress_pair(x, population, coherence):
    r = len(x) // 2
    left, right = x[:r, :r], x[r:, r:]
    cross = coherence * (x[:r, r:] + x[r:, :r])
    plus = (1 - population) * left + population * right + cross
    minus = population * left + (1 - population) * right + cross
    return (plus + minus.T) / 2


def encode(y):
    zero = np.zeros_like(y)
    return np.block([[y, zero], [zero, y.T]])


for rank in (3, 4):
    y = np.zeros((rank, rank), dtype=complex)
    y[0, 1], y[1, 0] = 1j, -1j
    z = encode(y)
    for population in (0.1, 0.01, 0.001):
        coherence = np.sqrt(population * (1 - population)) / 2
        lower = 2 * coherence**2 / (1 + np.sqrt(1 - 4 * coherence**2))
        uz = compress_pair(z, population, coherence)
        phi_z = encode(uz)
        defect = np.linalg.norm(
            encode(compress_pair(phi_z, population, coherence)) - phi_z, 2
        )

        def criterion(b):
            vz = compress_pair(z, b, coherence)
            return max(np.linalg.norm(encode(vz) - phi_z, 2),
                       np.linalg.norm(vz - y, 2))

        result = minimize_scalar(criterion, bounds=(lower, population),
                                 method="bounded", options={"xatol": 1e-14})
        assert result.success and abs(result.fun - population) < 1e-8
        assert abs(defect - 2 * population * (1 - 2 * population)) < 1e-12
        print(f"H={2*rank} p={population:g} defect={defect:.6g} "
              f"b={result.x:.7g} minimax={result.fun:.7g}")

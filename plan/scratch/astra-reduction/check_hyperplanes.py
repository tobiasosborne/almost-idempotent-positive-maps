"""Matrix checks for the UCP hyperplane example. Use XOR for translation in F_2^m."""
import numpy as np


def check(k, rng):
    indices = [np.delete(np.arange(k), i) for i in range(k)]
    identity = np.eye(k)

    def encode(matrix):
        return np.array([matrix[np.ix_(ids, ids)] for ids in indices])

    def decode(blocks):
        matrix = np.zeros((k, k), dtype=blocks.dtype)
        for ids, block in zip(indices, blocks):
            matrix[np.ix_(ids, ids)] += block
        return matrix / (k - 1)

    unit = encode(identity)
    holes = np.zeros_like(unit)
    max_error = 0.0
    for g in range(1, k):
        translation = identity[np.arange(k) ^ g]
        fixed = encode(translation)
        hole = unit - fixed @ fixed
        holes += hole
        max_error = max(max_error, np.max(abs(decode(hole) - identity / (k-1))),
                        np.max(abs(encode(decode(fixed)) - (1-1/(k-1))*fixed)))
    assert np.array_equal(holes, unit)
    x = rng.normal(size=(k, k)) + 1j*rng.normal(size=(k, k))
    expected = x + (np.diag(np.diag(x)) - x)/(k-1)
    max_error = max(max_error, np.max(abs(decode(encode(x)) - expected)))
    assert max_error < 1e-12
    print(f"k={k:2}, ambient dimension={k*(k-1):4}, max identity residual={max_error:.2e}")


if __name__ == "__main__":
    rng = np.random.default_rng(20261201)
    for k in (4, 8, 16, 32):
        check(k, rng)

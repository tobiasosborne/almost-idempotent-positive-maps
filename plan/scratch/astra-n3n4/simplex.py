"""Finite-level checks for the simplex channel in the draft. No SDP required."""
import numpy as np
from scipy.linalg import null_space
from scipy.optimize import minimize

rng = np.random.default_rng(20261201)


def check_simplex(dimension):
    count = dimension + 1
    # Row i is the unit vector v_i in an orthonormal basis of 1-perp.
    vectors = np.sqrt(count / dimension) * null_space(np.ones((1, count)))
    projectors = np.einsum("ia,ib->iab", vectors, vectors)
    effects = (dimension / count) * projectors

    def delta(x):
        return np.einsum("i,iab->ab", x, effects)

    def upsilon(matrix):
        return np.einsum("ia,ab,ib->i", vectors, matrix, vectors)

    classical = np.einsum("ia,jab,ib->ij", vectors, effects, vectors)
    retract_error = np.max(np.sum(abs(classical - np.eye(count)), axis=1))
    rng_signs = rng.choice([-1.0, 1.0], size=(100, 2, count))
    max_product_error = 0.0
    for x, y in rng_signs:
        product = delta(x) @ delta(y)
        observed = upsilon((product + product.T) / 2)
        max_product_error = max(max_product_error, np.max(abs(observed - x * y)))

    def defect_witness(parameter):
        vector = parameter[:dimension] + 1j * parameter[dimension:]
        vector = vector / np.linalg.norm(vector)
        rho = np.outer(vector, vector.conj())
        phi_rho = delta(upsilon(rho))
        defect_rho = delta(upsilon(phi_rho)) - phi_rho
        return np.abs(np.linalg.eigvalsh(defect_rho)).sum()

    starts = [np.r_[vectors[0], np.zeros(dimension)]]
    starts.extend(rng.normal(size=2 * dimension) for _ in range(4))
    lower = max(-minimize(lambda v: -defect_witness(v), start, method="BFGS",
                          options={"gtol": 1e-8, "maxiter": 60}).fun
                for start in starts)
    cb_upper = 2 * (dimension**2 - dimension - 1) / dimension**3
    assert np.isclose(retract_error, 2 / count)
    assert lower <= cb_upper + 1e-9 and max_product_error <= 8 / count + 1e-9
    return retract_error, max_product_error, lower, cb_upper


for d in (2, 3, 5, 8, 12):
    print(d, *(f"{value:.8f}" for value in check_simplex(d)))

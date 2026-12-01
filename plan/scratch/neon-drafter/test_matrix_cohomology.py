import numpy as np
from scipy.stats import unitary_group, ortho_group

def jprod(a, b):
    return 0.5 * (a @ b + b @ a)

def test_matrix_splitting(n, field='C', n_haar=400, seed=0):
    rng = np.random.default_rng(seed)
    # Build basis of H_n(F)
    basis = []
    for i in range(n):
        E = np.zeros((n, n), dtype=complex); E[i, i] = 1.0
        basis.append(E)
    for i in range(n):
        for j in range(i + 1, n):
            E = np.zeros((n, n), dtype=complex); E[i, j] = E[j, i] = 1.0 / np.sqrt(2)
            basis.append(E)
            if field == 'C':
                F = np.zeros((n, n), dtype=complex); F[i, j] = 1j / np.sqrt(2); F[j, i] = -1j / np.sqrt(2)
                basis.append(F)
    dim = len(basis)
    
    # Random linear map w_true : H_n(F) -> H_n(F)
    # Represent as matrix on basis
    W_mat = rng.normal(size=(dim, dim))
    def w_true(X):
        c = np.array([np.real(np.trace(B @ X)) for B in basis])
        out_c = W_mat @ c
        res = sum(out_c[k] * basis[k] for k in range(dim))
        return 0.5 * (res + res.conj().T)
    
    def g(X, Y):
        return jprod(X, w_true(Y)) + jprod(w_true(X), Y) - w_true(jprod(X, Y))
    
    # For a given U in G, compute W2_U(X) = E_{D1, D2} [(2 - U_{S2})(S1 o g(S1, X))]
    # Notice: E_{D1}[S1 o g(S1, X)] = sum_{i=1}^n P_i o g(P_i, X) where P_i = U E_{ii} U^*!
    # Wait: check! S1 = sum_i d_i P_i, so E[S1 o g(S1, X)] = sum_i P_i o g(P_i, X)!
    # And E_{D2}[U_{S2}(Z)] = sum_i P_i Z P_i (the pinch in the U-basis)!
    # So (2 - E_{D2}[U_{S2}])(Z) = 2*Z - sum_i P_i Z P_i!
    
    # Let's evaluate the linear operator T : w_true -> W2 (averaged over U in G)
    # and check if F_{W2} == g!
    def apply_W2_for_U(U, X):
        Z = np.zeros((n, n), dtype=complex)
        for i in range(n):
            u = U[:, i:i+1]
            Pi = u @ u.conj().T
            Z += jprod(Pi, g(Pi, X))
        # Pinch in U basis
        UstarZU = U.conj().T @ Z @ U
        pinch = U @ np.diag(np.diag(UstarZU)) @ U.conj().T
        return 2 * Z - pinch

    # Sample Haar unitaries / orthogonals
    Us = [unitary_group.rvs(n, random_state=rng) if field == 'C' else ortho_group.rvs(n, random_state=rng)
          for _ in range(n_haar)]
    
    # Compute W2(B) for each basis element B
    W2_basis = []
    for B in basis:
        acc = np.zeros((n, n), dtype=complex)
        for U in Us:
            acc += apply_W2_for_U(U, B)
        W2_basis.append(acc / n_haar)
    
    def W2(X):
        c = np.array([np.real(np.trace(B @ X)) for B in basis])
        return sum(c[k] * W2_basis[k] for k in range(dim))
    
    # Check F_{W2}(X, Y) vs g(X, Y)!
    ratios = []
    errs = []
    norms = []
    for _ in range(20):
        c1 = rng.normal(size=dim); X = sum(c1[k]*basis[k] for k in range(dim)); X /= np.linalg.norm(X, 2)
        c2 = rng.normal(size=dim); Y = sum(c2[k]*basis[k] for k in range(dim)); Y /= np.linalg.norm(Y, 2)
        gXY = g(X, Y)
        FW2 = jprod(X, W2(Y)) + jprod(W2(X), Y) - W2(jprod(X, Y))
        errs.append(np.linalg.norm(FW2 - gXY, 2))
        norms.append(np.linalg.norm(gXY, 2))
    print(f"H_{n}({field}) (n_haar={n_haar}): rel err |F_W2 - g|/|g| = {np.mean(errs)/np.mean(norms):.4f}")
    
    # Also check EXACTLY for ONE fixed U=I (just commutative diagonal) what F_{W2_I} - g looks like!
    def W2_I(X):
        return apply_W2_for_U(np.eye(n), X)
    errs_I = []
    for _ in range(20):
        c1 = rng.normal(size=dim); X = sum(c1[k]*basis[k] for k in range(dim)); X /= np.linalg.norm(X, 2)
        c2 = rng.normal(size=dim); Y = sum(c2[k]*basis[k] for k in range(dim)); Y /= np.linalg.norm(Y, 2)
        gXY = g(X, Y)
        FW2 = jprod(X, W2_I(Y)) + jprod(W2_I(X), Y) - W2_I(jprod(X, Y))
        errs_I.append(np.linalg.norm(FW2 - gXY, 2))
    print(f"H_{n}({field}) (fixed U=I): rel err |F_{{W2_I}} - g|/|g| = {np.mean(errs_I)/np.mean(norms):.4f}")

test_matrix_splitting(2, 'R', n_haar=200)
test_matrix_splitting(3, 'R', n_haar=200)
test_matrix_splitting(3, 'C', n_haar=200)
test_matrix_splitting(4, 'C', n_haar=200)

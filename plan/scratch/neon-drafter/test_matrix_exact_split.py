import numpy as np
from scipy.stats import unitary_group, ortho_group

def jprod(a, b):
    return 0.5 * (a @ b + b @ a)

# Check what W2_I does on diagonal vs off-diagonal, and check exact algebraic formula for H_n(F)!
# Actually, let's test the EXACT Haar integral analytically AND numerically for H_n(R) and H_n(C)!
# Wait: for ANY n, if we have a coboundary g(X, Y) = X o w(Y) + w(X) o Y - w(X o Y) on H_n(F):
# Step A: First solve on diagonal subalgebra D = R^n!
# Once g(E_ii, E_jj) = 0, what about g(E_ii, X) for X in Peirce space (k, l)?
# Let's check!

def test_peirce_split(n, field='R', seed=0):
    rng = np.random.default_rng(seed)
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
    
    # Random w_true
    W_mat = rng.normal(size=(dim, dim))
    def w_true(X):
        c = np.array([np.real(np.trace(B @ X)) for B in basis])
        out_c = W_mat @ c
        res = sum(out_c[k] * basis[k] for k in range(dim))
        return 0.5 * (res + res.conj().T)
    def g(X, Y):
        return jprod(X, w_true(Y)) + jprod(w_true(X), Y) - w_true(jprod(X, Y))
    
    # Define W2_I(X) = (2 - pinch) sum_i E_ii o g(E_ii, X)
    def W2_I(X):
        Z = np.zeros((n, n), dtype=complex)
        for i in range(n):
            Ei = np.zeros((n, n), dtype=complex); Ei[i, i] = 1.0
            Z += jprod(Ei, g(Ei, X))
        return 2 * Z - np.diag(np.diag(Z))
    
    # Residual g1 = g - F_{W2_I}
    def g1(X, Y):
        return g(X, Y) - (jprod(X, W2_I(Y)) + jprod(W2_I(X), Y) - W2_I(jprod(X, Y)))
    
    # Check g1(E_ii, E_jj) and g1(E_ii, X) for all X!
    max_diag_diag = 0.0
    max_diag_any = 0.0
    max_any_any = 0.0
    for i in range(n):
        Ei = np.zeros((n, n), dtype=complex); Ei[i, i] = 1.0
        for j in range(n):
            Ej = np.zeros((n, n), dtype=complex); Ej[j, j] = 1.0
            max_diag_diag = max(max_diag_diag, np.linalg.norm(g1(Ei, Ej), 2))
        for B in basis:
            max_diag_any = max(max_diag_any, np.linalg.norm(g1(Ei, B), 2))
    for B1 in basis:
        for B2 in basis:
            max_any_any = max(max_any_any, np.linalg.norm(g1(B1, B2), 2))
    print(f"H_{n}({field}) after W2_I: max |g1(D,D)|={max_diag_diag:.2e}, |g1(D,any)|={max_diag_any:.2e}, |g1(any,any)|={max_any_any:.2e}")
    
    # WHOA! What if we just check what g1(E_ij, E_kl) looks like when g1(D, D) = 0?
    # Wait: if w_true vanishes on D (so w_true(E_ii) = 0), then g(E_ii, X) = E_ii o w(X) - w(E_ii o X)!
    # Let's check what W2_I(X) is when w_true(E_ii) = 0!
    # For X in H_kl (k != l): E_ii o X = 1/2 X if i in {k, l}, 0 otherwise.
    # So sum_i E_ii o (E_ii o w(X) - w(E_ii o X)) = sum_i E_ii o (E_ii o w(X)) - 1/2 (E_kk + E_ll) o w(X)
    # Wait: for w(X) in H_ab:
    # - if {a,b} = {k,l}: (1/4 + 1/4) w(X) - 1/2 w(X) = 0! (W2_I does NOT see the H_kl -> H_kl part of w!)
    # - if {a,b} disjoint from {k,l}: (1/4+1/4 or 1) w(X) - 0 = nonzero!
    # So W2_I makes w(H_kl) map INTO H_kl (Peirce-preserving!!)!
    # LET'S CHECK IF g1(D, any) == 0!

for n in [2, 3, 4]:
    test_peirce_split(n, 'R')
for n in [2, 3, 4]:
    test_peirce_split(n, 'C')

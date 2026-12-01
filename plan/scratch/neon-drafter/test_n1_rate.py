import numpy as np
from scipy.linalg import sqrtm

def jordan(a, b):
    return 0.5 * (a @ b + b @ a)

def op_norm(a):
    # a is Hermitian
    return float(np.linalg.norm(a, ord=2))

def random_hermitian(d, rng):
    x = rng.normal(size=(d, d)) + 1j * rng.normal(size=(d, d))
    h = 0.5 * (x + x.conj().T)
    return h / op_norm(h)

def choi_map_unital(X):
    # Normalized Choi map on M_3:
    # C(X) = 1/2 * diag(x11+x22, x22+x33, x33+x11) - 1/2 * (X - diag(X))
    # Actually standard Choi map:
    # Phi_C(X) = [[x11+x33, -x12, -x13], [-x21, x22+x11, -x23], [-x31, -x32, x33+x22]] / 2
    # Let's check positivity: for v = (a,b,c), <v|Phi_C(uu*)|v> ... wait standard Choi map is:
    # diag(x11 + x22, x22 + x33, x33 + x11) - (X - diag(X)) = 2*diag(X) + shift(diag(X)) - X
    # Check on u = (1,1,1): diag = (2,2,2), off-diag = -1 -> eigenvalues 0, 3, 3 >= 0!
    # Unital: on I, diag = (2,2,2), off-diag = 0 -> 2I. Divide by 2 -> unital positive, NOT decomposable!
    d = np.diag(X)
    shifted = np.array([d[1], d[2], d[0]])
    return 0.5 * (np.diag(d + shifted) - (X - np.diag(d)))

def verify_positivity_mc(Phi_fn, d, rng, n_trials=2000):
    min_eig = 1e9
    for _ in range(n_trials):
        v = rng.normal(size=d) + 1j * rng.normal(size=d)
        v /= np.linalg.norm(v)
        P = np.outer(v, v.conj())
        out = Phi_fn(P)
        eigs = np.linalg.eigvalsh(0.5 * (out + out.conj().T))
        min_eig = min(min_eig, float(eigs[0]))
    return min_eig

def make_map_matrix(Phi_fn, d):
    # Represent linear map on real space H_d (dim = d^2) using orthonormal basis
    basis = []
    for i in range(d):
        E = np.zeros((d, d), dtype=complex)
        E[i, i] = 1.0
        basis.append(E)
    for i in range(d):
        for j in range(i + 1, d):
            E = np.zeros((d, d), dtype=complex)
            E[i, j] = E[j, i] = 1.0 / np.sqrt(2)
            basis.append(E)
            F = np.zeros((d, d), dtype=complex)
            F[i, j] = 1j / np.sqrt(2)
            F[j, i] = -1j / np.sqrt(2)
            basis.append(F)
    n = len(basis)
    M = np.zeros((n, n))
    for j, B in enumerate(basis):
        out = Phi_fn(B)
        for i, A in enumerate(basis):
            M[i, j] = np.real(np.trace(A @ out))
    return M, basis

def apply_mat_map(M, basis, X):
    coords = np.array([np.real(np.trace(B @ X)) for B in basis])
    out_coords = M @ coords
    res = np.zeros_like(X)
    for c, B in zip(out_coords, basis):
        res += c * B
    return 0.5 * (res + res.conj().T)

def spectral_idempotent(M):
    S = 2 * M - np.eye(M.shape[0])
    S2 = S @ S
    # binomial series for (S^2)^{-1/2} = (I + (S^2 - I))^{-1/2}
    E = S2 - np.eye(M.shape[0])
    R = np.eye(M.shape[0])
    term = np.eye(M.shape[0])
    for k in range(1, 40):
        term = term @ E * (-(k - 0.5) / k)
        R = R + term
        if np.linalg.norm(term) < 1e-15:
            break
    P = 0.5 * (np.eye(M.shape[0]) + S @ R)
    return P

def estimate_op_norm_map(M, basis, d, rng, n_trials=400):
    best = 0.0
    for _ in range(n_trials):
        X = random_hermitian(d, rng)
        Y = apply_mat_map(M, basis, X)
        best = max(best, op_norm(Y))
    return best

def test_family(name, make_Phi, d, eps_list):
    rng = np.random.default_rng(42)
    print(f"\n=== Family: {name} (d={d}) ===")
    print(f"{'eps':>9} | {'eta':>10} | {'jord':>10} | {'jord/eta':>9} | {'jord/sq':>9} | {'P(h o u)/eta':>12} | {'Phi(bh^2b)/eta':>14}")
    for eps in eps_list:
        Phi_fn = make_Phi(eps)
        min_eig = verify_positivity_mc(Phi_fn, d, rng, 500)
        assert min_eig >= -1e-10, f"Not positive! min_eig={min_eig}"
        M, basis = make_map_matrix(Phi_fn, d)
        eta = estimate_op_norm_map(M @ M - M, basis, d, rng, 500)
        Pmat = spectral_idempotent(M)
        assert np.linalg.norm(Pmat @ Pmat - Pmat) < 1e-11
        
        def Phi(X): return apply_mat_map(M, basis, X)
        def P(X): return apply_mat_map(Pmat, basis, X)
        def prod(a, b): return P(jordan(a, b))
        
        # Sample elements in A = Im P
        max_jord = 0.0
        max_phu = 0.0
        max_bh2b = 0.0
        for _ in range(300):
            a = P(random_hermitian(d, rng))
            b = P(random_hermitian(d, rng))
            u = P(random_hermitian(d, rng))
            na, nb, nu = op_norm(a), op_norm(b), op_norm(u)
            if na < 1e-8 or nb < 1e-8 or nu < 1e-8:
                continue
            a /= na; b /= nb; u /= nu
            
            lhs = prod(prod(prod(a, a), b), a)
            rhs = prod(prod(a, a), prod(b, a))
            max_jord = max(max_jord, op_norm(lhs - rhs))
            
            h = a @ a - P(a @ a)
            max_phu = max(max_phu, op_norm(P(jordan(h, u))))
            max_bh2b = max(max_bh2b, op_norm(Phi(b @ h @ h @ b)))
            
        print(f"{eps:9.2e} | {eta:10.3e} | {max_jord:10.3e} | {max_jord/eta:9.4f} | {max_jord/np.sqrt(eta):9.4f} | {max_phu/eta:12.4f} | {max_bh2b/eta:14.4f}")

# Family 1: Perturbed positive projection onto H_3(R) (symmetric 3x3) using Choi map!
# E0(X) = 1/2 (X + X^T) is exact positive (decomposable, not CP!) idempotent onto H_3(R).
# Perturb it with non-decomposable Choi map!
# Wait: Phi_eps = (1 - eps) E0 + eps * Choi_map_unital, wait E0 is on M_3, image is symmetric matrices.
# Note Choi_map does NOT preserve H_3(R) identically? Actually Choi(X^T) = Choi(X)^T, so it commutes with E0.
# Let's break commutativity with a unitary rotation U!
U3 = np.array([
    [1, 1j, 0],
    [1j, 1, 0],
    [0, 0, np.sqrt(2)]
], dtype=complex) / np.sqrt(2)
V3 = np.array([
    [1, 0, 1],
    [0, np.sqrt(2), 0],
    [1, 0, -1]
], dtype=complex) / np.sqrt(2)
W3 = U3 @ V3

def make_fam1(eps):
    # E0(X) = 1/2(X + X^T) -> range is symmetric matrices (dim 6), NOT closed? Wait it IS a JC algebra (holes=0).
    # To get NON-TRIVIAL HOLES, use a non-faithful positive projection!
    # E.g. on M_4: block 3x3 + 1x1 transient!
    # For X in M_4, let A = X[:3,:3].
    # E0(X) = diag(1/2(A + A^T), tr(rho * choi(A)))!
    # Wait: let's make an exact positive idempotent on M_4 where range has NONZERO holes!
    # Take E0(X) = block_diag( 1/2(X0 + X0^T),  f(X0) ) where X0 = X[:3,:3],
    # and f(X0) = <v| choi(X0) |v> (non-CP functional on M_3? No, any state on M_3 is CP!
    # To get non-CP on transient block, make the transient block 3x3! So M_6 = M_3 + M_3!)
    def Phi(X):
        X0 = X[:3, :3]
        X1 = X[3:, 3:]
        # On block 0: 1/2(X0 + X0^T) + eps * (Choi(W3 X1 W3*) - 1/2(X0+X0^T))
        # On block 1: Choi(W3 X0 W3*) + eps * (X1 - Choi(W3 X0 W3*))
        # At eps = 0: E0(X0, X1) = (S(X0), Choi(W3 X0 W3*)), where S(X0)=1/2(X0+X0^T).
        # Check E0^2 = E0: S(S(X0)) = S(X0), and Choi(W3 S(X0) W3*) != Choi(W3 X0 W3*) unless we put S inside!
        # Put E0(X0, X1) = (S(X0), Choi(W3 S(X0) W3*)). Then E0^2 = E0 EXACTLY!
        # And E0 is positive unital, NON-DECOMPOSABLE (because of Choi!), AND has HUGE holes in block 1!
        # Now mix in eps * X1 into block 0 via Choi!
        S0 = 0.5 * (X0 + X0.T)
        B0 = (1 - eps) * S0 + eps * choi_map_unital(W3 @ X1 @ W3.conj().T)
        B1 = (1 - eps) * choi_map_unital(W3 @ S0 @ W3.conj().T) + eps * (0.5 * (X1 + X1.T))
        out = np.zeros((6, 6), dtype=complex)
        out[:3, :3] = B0
        out[3:, 3:] = B1
        return out
    return Phi

# Family 2: Purely M_6 with non-block-diagonal perturbation (off-diagonal coupling between carrier and transient!)
def make_fam2(eps):
    # Mix E0 with a unitary conjugation or Kraus-like coherent coupling of size sqrt(eps)!
    # Like Kitaev's example: state gamma_0 with sqrt(eps) off-diagonal!
    # Let's couple block 0 and block 1 via a Kraus operator V_eps = [sqrt(1-eps) I_3, sqrt(eps) U3]
    def Phi(X):
        V = np.hstack([np.sqrt(1 - eps) * np.eye(3), np.sqrt(eps) * W3])
        Y0 = V @ X @ V.conj().T # UCP from M_6 -> M_3
        S0 = 0.5 * (Y0 + Y0.T)  # transpose-symmetrized (merely positive)
        B0 = S0
        B1 = choi_map_unital(W3 @ S0 @ W3.conj().T)
        out = np.zeros((6, 6), dtype=complex)
        out[:3, :3] = B0
        out[3:, 3:] = B1
        return out
    return Phi

# Family 3: Spin factor V_4 in M_4 (irreversible!) + transient block in M_4 -> M_8? Or M_5!
# Let's make a spin factor V_4 in M_4 + 1x1 transient in M_5, coupled with sqrt(eps)!
s1 = np.kron(np.array([[0,1],[1,0]]), np.eye(2))
s2 = np.kron(np.array([[0,-1j],[1j,0]]), np.eye(2))
s3 = np.kron(np.array([[1,0],[0,-1]]), np.array([[0,1],[1,0]]))
s4 = np.kron(np.array([[1,0],[0,-1]]), np.array([[0,-1j],[1j,0]]))
spins = [np.eye(4), s1, s2, s3, s4]
def proj_V4(A):
    # Unique positive projection M_4 -> V_4 (Idel Cor 4.9):
    # T(A) = 1/4 sum_j tr(S_j A) S_j
    res = np.zeros((4, 4), dtype=complex)
    for S in spins:
        res += 0.25 * np.trace(S @ A) * S
    return res

def make_fam3(eps):
    # On M_5: block 0 is 4x4 (projected onto V_4, which is NOT CP!), block 1 is 1x1 transient.
    # Couple with sqrt(eps) coherent perturbation!
    u = np.array([1, 1j, -1, 1+1j], dtype=complex)
    u /= np.linalg.norm(u)
    def Phi(X):
        # V: C^4 -> C^5
        V = np.zeros((4, 5), dtype=complex)
        V[:, :4] = np.sqrt(1 - eps) * np.eye(4)
        V[:, 4] = np.sqrt(eps) * u
        Y0 = V @ X @ V.conj().T
        B0 = proj_V4(Y0)
        # transient entry = positive state on B0, e.g. <w|B0|w> with nonlinearly independent w
        w = np.array([1, 0, 1, 0], dtype=complex) / np.sqrt(2)
        b1 = np.real(w.conj() @ B0 @ w)
        out = np.zeros((5, 5), dtype=complex)
        out[:4, :4] = B0
        out[4, 4] = b1
        return out
    return Phi

eps_list = [1e-2, 3e-3, 1e-3, 3e-4, 1e-4]
test_family("M_6 Non-Decomposable Choi + Symm (linear coupling)", make_fam1, 6, eps_list)
test_family("M_6 Non-Decomposable Choi + Symm (sqrt(eps) coherent coupling)", make_fam2, 6, eps_list)
test_family("M_5 Spin Factor V_4 + transient (sqrt(eps) coherent coupling)", make_fam3, 5, eps_list)

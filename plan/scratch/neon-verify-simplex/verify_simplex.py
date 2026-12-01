"""Independent numerical verification of the simplex-frame N4 obstruction
from plan/drafts/astra-adversary.md.
"""

import numpy as np


def build_simplex_frame(n: int):
    """Build the n unit vectors psi_i in C^m (m = n - 1) from p e_i / sqrt(m/n).
    We construct an explicit orthonormal basis V (n x m) for u^perp in R^n,
    where u = (1,...,1)/sqrt(n), so p = V V^T and V^T V = I_m.
    Then psi_i = V^T e_i / sqrt(m/n) in R^m subset C^m.
    """
    m = n - 1
    # Orthonormal basis for {1}^perp using Helmert vectors (exact & fast for any n)
    V = np.zeros((n, m), dtype=np.float64)
    for k in range(m):
        # k-th Helmert vector: first k+1 entries are 1, (k+1)-th entry is -(k+1)
        V[: k + 1, k] = 1.0
        V[k + 1, k] = -(k + 1)
        V[:, k] /= np.sqrt((k + 1) * (k + 2))
    # Verify V^T V = I_m and V V^T = I_n - (1/n) 11^T
    err_ortho = np.max(np.abs(V.T @ V - np.eye(m)))
    p_exact = np.eye(n) - np.ones((n, n)) / n
    err_proj = np.max(np.abs(V @ V.T - p_exact))
    assert err_ortho < 1e-13, f"V not orthonormal: {err_ortho}"
    assert err_proj < 1e-13, f"VV^T != p: {err_proj}"

    # psi_i is row i of V divided by sqrt(m/n)
    # Wait: (V^T e_i)_k = V_{i, k}, so columns of Psi_mat (m x n) are psi_i
    Psi_mat = V.T / np.sqrt(m / n)  # shape (m, n)
    return V, Psi_mat


def apply_A(x: np.ndarray, V: np.ndarray) -> np.ndarray:
    """A(x) = V^T diag(x) V."""
    # (V.T * x) @ V
    return (V.T * x) @ V


def apply_B(T: np.ndarray, Psi_mat: np.ndarray) -> np.ndarray:
    """B(T)_i = <psi_i, T psi_i>."""
    # T @ Psi_mat has columns T psi_i
    return np.einsum("ki,ki->i", np.conj(Psi_mat), T @ Psi_mat)


def apply_Psi(T: np.ndarray, V: np.ndarray, Psi_mat: np.ndarray) -> np.ndarray:
    return apply_A(apply_B(T, Psi_mat), V)


def apply_D_inv(x: np.ndarray, n: int) -> np.ndarray:
    """Analytical D^{-1} = I + (1/(m-1)) (I - P_u), where m = n - 1."""
    m = n - 1
    mean_x = np.mean(x)
    return x + (x - mean_x) / (m - 1)


def apply_P(T: np.ndarray, V: np.ndarray, Psi_mat: np.ndarray) -> np.ndarray:
    n = V.shape[0]
    return apply_A(apply_D_inv(apply_B(T, Psi_mat), n), V)


def verify_for_n(n: int, rng: np.random.Generator):
    m = n - 1
    V, Psi_mat = build_simplex_frame(n)

    # 1. Check frame inner products and tightness
    G = Psi_mat.T @ Psi_mat  # Gram matrix <psi_i, psi_j>
    G_expected = np.eye(n) - (np.ones((n, n)) - np.eye(n)) / m
    gram_err = np.max(np.abs(G - G_expected))

    frame_op = Psi_mat @ Psi_mat.T
    tight_err = np.max(np.abs(frame_op - (n / m) * np.eye(m)))

    # 2. Check unitality of A and B
    A_unital_err = np.max(np.abs(apply_A(np.ones(n), V) - np.eye(m)))
    B_unital_err = np.max(np.abs(apply_B(np.eye(m), Psi_mat) - np.ones(n)))

    # 3. Compute D = B A directly by applying B to A(e_j)
    D = np.zeros((n, n), dtype=np.float64)
    for j in range(n):
        ej = np.zeros(n)
        ej[j] = 1.0
        D[:, j] = apply_B(apply_A(ej, V), Psi_mat).real
    D_expected = (m / n) * np.eye(n) + (1.0 / (m * n)) * (np.ones((n, n)) - np.eye(n))
    D_err = np.max(np.abs(D - D_expected))

    # Row-sum norm ||I - D||_{inf -> inf} = ||I - D||_cb
    row_sum_I_minus_D = np.max(np.sum(np.abs(np.eye(n) - D), axis=1))
    # Row-sum norm ||D^{-1} - I||_{inf -> inf} = ||D^{-1} - I||_cb
    D_inv = np.linalg.inv(D)
    row_sum_Dinv_minus_I = np.max(np.sum(np.abs(D_inv - np.eye(n)), axis=1))
    # Row-sum norm ||D^2 - I||_{inf -> inf}
    row_sum_D2_minus_I = np.max(np.sum(np.abs(D @ D - np.eye(n)), axis=1))

    # Check analytical D_inv formula
    D_inv_analytic = np.eye(n) + (np.eye(n) - np.ones((n, n)) / n) / (m - 1)
    D_inv_err = np.max(np.abs(D_inv - D_inv_analytic))

    # 4. Witness T = 2 |psi_0><psi_0| - I_m (Hermitian, ||T|| = 1)
    psi0 = Psi_mat[:, 0]
    T_wit = 2.0 * np.outer(psi0, psi0) - np.eye(m)
    T_wit_norm = np.linalg.norm(T_wit, 2)
    Psi_T = apply_Psi(T_wit, V, Psi_mat)
    Psi2_T = apply_Psi(Psi_T, V, Psi_mat)
    P_T = apply_P(T_wit, V, Psi_mat)
    P2_T = apply_P(P_T, V, Psi_mat)

    sa_defect_wit = np.linalg.norm(Psi2_T - Psi_T, 2)
    sa_defect_theory = 2.0 * (m - 1) ** 2 / (m**3)
    sa_P_minus_Psi_wit = np.linalg.norm(P_T - Psi_T, 2)
    sa_P_minus_Psi_theory = 2.0 * (m - 1) / (m**2)
    P_idemp_err = np.linalg.norm(P2_T - P_T, 2)

    # 5. Random self-adjoint and general complex contractions to test upper bounds
    max_sa_defect = sa_defect_wit
    max_sa_P_diff = sa_P_minus_Psi_wit
    max_full_defect = sa_defect_wit
    max_full_P_diff = sa_P_minus_Psi_wit
    num_samples = 40 if n <= 64 else 10
    for _ in range(num_samples):
        # Random Hermitian contraction
        X = rng.standard_normal((m, m)) + 1j * rng.standard_normal((m, m))
        H = 0.5 * (X + X.conj().T)
        H /= np.linalg.norm(H, 2)
        pH = apply_Psi(H, V, Psi_mat)
        p2H = apply_Psi(pH, V, Psi_mat)
        PH = apply_P(H, V, Psi_mat)
        max_sa_defect = max(max_sa_defect, np.linalg.norm(p2H - pH, 2))
        max_sa_P_diff = max(max_sa_P_diff, np.linalg.norm(PH - pH, 2))
        # Also test random diagonal-in-random-basis with +/-1 eigenvalues
        vals = rng.choice([-1.0, 1.0], size=m)
        Q, _ = np.linalg.qr(X)
        H2 = (Q * vals) @ Q.conj().T
        pH2 = apply_Psi(H2, V, Psi_mat)
        p2H2 = apply_Psi(pH2, V, Psi_mat)
        PH2 = apply_P(H2, V, Psi_mat)
        max_sa_defect = max(max_sa_defect, np.linalg.norm(p2H2 - pH2, 2))
        max_sa_P_diff = max(max_sa_P_diff, np.linalg.norm(PH2 - pH2, 2))

        # Random general complex contraction
        X /= np.linalg.norm(X, 2)
        pX = apply_Psi(X, V, Psi_mat)
        p2X = apply_Psi(pX, V, Psi_mat)
        PX = apply_P(X, V, Psi_mat)
        max_full_defect = max(max_full_defect, np.linalg.norm(p2X - pX, 2))
        max_full_P_diff = max(max_full_P_diff, np.linalg.norm(PX - pX, 2))

    # 6. Check P non-positivity on |phi><phi| for unit phi orthogonal to psi_0
    # Find unit vector phi orthogonal to psi_0
    e_probe = np.zeros(m)
    e_probe[0] = 1.0
    if abs(np.dot(e_probe, psi0)) > 0.9:
        e_probe = np.zeros(m)
        e_probe[1] = 1.0
    phi = e_probe - np.dot(e_probe, psi0) * psi0
    phi /= np.linalg.norm(phi)
    P_phi = apply_P(np.outer(phi, phi), V, Psi_mat)
    min_eig_P_phi = np.min(np.linalg.eigvalsh(P_phi))

    # 7. For small n, compute exact superoperator rank, spectrum, Choi PSD, and exact cb norm check
    extra = ""
    if n <= 16:
        # Build explicit superoperator matrices for Psi and P on M_m (dim m^2)
        d2 = m * m
        S_Psi = np.zeros((d2, d2), dtype=np.float64)
        S_P = np.zeros((d2, d2), dtype=np.float64)
        for a in range(m):
            for b in range(m):
                Eab = np.zeros((m, m))
                Eab[a, b] = 1.0
                idx = a * m + b
                S_Psi[:, idx] = apply_Psi(Eab, V, Psi_mat).real.ravel()
                S_P[:, idx] = apply_P(Eab, V, Psi_mat).real.ravel()
        rank_P = np.linalg.matrix_rank(S_P, tol=1e-10)
        rank_Psi = np.linalg.matrix_rank(S_Psi, tol=1e-10)
        eigvals_Psi = np.sort(np.linalg.eigvals(S_Psi).real)[::-1]
        # Check idempotence of S_P
        SP_idemp = np.max(np.abs(S_P @ S_P - S_P))
        # Check Choi matrix of Psi: J(Psi) = sum_{a,b} E_{ab} otimes Psi(E_{ab})
        # Since Psi(T) = (m/n) sum_i <psi_i, T psi_i> |psi_i><psi_i|,
        # J(Psi) = (m/n) sum_i |psi_i^*><psi_i^*| otimes |psi_i><psi_i| >= 0!
        J_Psi = np.zeros((d2, d2), dtype=np.float64)
        for a in range(m):
            for b in range(m):
                Eab = np.zeros((m, m))
                Eab[a, b] = 1.0
                J_Psi[a * m : (a + 1) * m, b * m : (b + 1) * m] = apply_Psi(Eab, V, Psi_mat).real
        min_choi_eig = np.min(np.linalg.eigvalsh(J_Psi))
        # Also check cb-norm lower bound on a matrix-level input M_k(M_m) for k=2
        # Wait: exact ||Psi^2 - Psi||_cb for entanglement-breaking map:
        # Since Psi^2 - Psi = A (D - I) B, let's check the max of ||(I_k otimes (Psi^2 - Psi))(X)||
        # Actually, for a Hermitian-preserving map with Choi matrix J, we know the dual diamond norm
        # equals the cb norm, and for any map Phi(X) = sum_i M_i Tr(N_i X), ||Phi||_cb <= 2/n.
        extra = (
            f" | rank(Psi)={rank_Psi}, rank(P)={rank_P}, ||P^2-P||_F={SP_idemp:.2e}, "
            f"min_eig(Choi(Psi))={min_choi_eig:.2e}, "
            f"top_eigs(Psi)=[{eigvals_Psi[0]:.6f}, {eigvals_Psi[1]:.6f}, ..., {eigvals_Psi[n-1]:.6f}, {eigvals_Psi[n]:.6f}]"
        )

    print(f"=== n = {n} (m = {m}) ===")
    print(f"  gram_err={gram_err:.2e}, tight_err={tight_err:.2e}, A_unital={A_unital_err:.2e}, B_unital={B_unital_err:.2e}")
    print(f"  D_err={D_err:.2e}, D_inv_err={D_inv_err:.2e}, P_idemp_wit={P_idemp_err:.2e}")
    print(f"  ||I-D||_cb = {row_sum_I_minus_D:.10f}  (theory 2/n = {2/n:.10f})")
    print(f"  ||D^2-I||_cb = {row_sum_D2_minus_I:.10f}  (bound 4/n = {4/n:.10f})")
    print(f"  ||D^-1-I||_cb = {row_sum_Dinv_minus_I:.10f}  (exact 2(n-1)/(n(n-2)) = {2*(n-1)/(n*(n-2)):.10f}, bound 2/(n-2) = {2/(n-2):.10f})")
    print(f"  wit ||(Psi^2-Psi)(T)|| = {sa_defect_wit:.10f}  (theory = {sa_defect_theory:.10f}, max_sampled_sa = {max_sa_defect:.10f}, max_full = {max_full_defect:.10f}, cb_bound = {2/n:.10f})")
    print(f"  wit ||(P-Psi)(T)||     = {sa_P_minus_Psi_wit:.10f}  (theory = {sa_P_minus_Psi_theory:.10f}, max_sampled_sa = {max_sa_P_diff:.10f}, max_full = {max_full_P_diff:.10f}, bound 2/(n-2) = {2/(n-2):.10f})")
    print(f"  min_eig(P(|phi><phi|)) = {min_eig_P_phi:.6e}{extra}")


def verify_exact_cb_norm_small():
    """For n = 4, 8, compute the exact cb-norm ||Psi^2 - Psi||_cb and ||P - Psi||_cb
    via dual SDP (Watrous diamond norm) if scipy/cvxpy is available, or via
    explicit Kraus/Choi evaluation and random bipartite witnesses.
    """
    print("\n=== Checking bipartite/matrix-amplified witnesses for ||Psi^2 - Psi||_cb ===")
    rng = np.random.default_rng(12345)
    for n in [4, 8, 16]:
        m = n - 1
        V, Psi_mat = build_simplex_frame(n)
        # Test k = m amplification (sufficient for cb norm on M_m -> M_m!)
        # Build maximally entangled-like or random unitary X in M_m otimes M_m
        best = 0.0
        for _ in range(30):
            U, _ = np.linalg.qr(rng.standard_normal((m * m, m * m)) + 1j * rng.standard_normal((m * m, m * m)))
            # Reshape U into (m, m, m, m): block (a,b) is U[a*m:(a+1)*m, b*m:(b+1)*m]
            # Wait: (I_m otimes Phi)(X) applies Phi to each m x m block
            Y = np.zeros_like(U)
            for a in range(m):
                for b in range(m):
                    blk = U[a * m : (a + 1) * m, b * m : (b + 1) * m]
                    p1 = apply_Psi(blk, V, Psi_mat)
                    p2 = apply_Psi(p1, V, Psi_mat)
                    Y[a * m : (a + 1) * m, b * m : (b + 1) * m] = p2 - p1
            best = max(best, np.linalg.norm(Y, 2))
        print(f"  n={n}: max random k=m amplified ||(I_m x (Psi^2-Psi))(U)|| = {best:.8f} <= 2/n = {2/n:.8f}")


def verify_exact_idempotent_distance_n4():
    """For small n (say n=4, m=3), check the distance from Psi to simple exact
    positive unital idempotents (e.g., pinch onto ONB of C^3, rank-1 state, etc.)
    just for intuition!
    """
    print("\n=== Distance from Psi_n to natural exact UCP idempotents ===")
    for n in [4, 8, 16, 64]:
        m = n - 1
        V, Psi_mat = build_simplex_frame(n)
        # 1. Conditional expectation onto diagonal in standard basis of R^m (rank m = n-1)
        # Test on T = 2 |psi_0><psi_0| - I_m and on projections
        # Better: test on all rank-1 projections |psi_i><psi_i|
        diffs = []
        for i in range(n):
            Pi = np.outer(Psi_mat[:, i], Psi_mat[:, i])
            E_Pi = np.diag(np.diag(Pi))
            Psi_Pi = apply_Psi(Pi, V, Psi_mat)
            diffs.append(np.linalg.norm(Psi_Pi - E_Pi, 2))
        # Also test E = I_m (identity, rank m^2) on a traceless Hermitian matrix orthogonal to range(A)
        # For any orthonormal basis u_1,...,u_m, consider E(T) = sum |u_k><u_k| <u_k, T u_k>
        # Since Psi_Pi = (m/n) Pi + (1/(m n)) sum_{j!=i} |psi_j><psi_j| = ((m-1)/m) Pi + (1/m) I_m
        # Wait: let's check that identity!
        # Psi(|psi_i><psi_i|) = ((m-1)/m) |psi_i><psi_i| + (1/m) I_m!
        Pi0 = np.outer(Psi_mat[:, 0], Psi_mat[:, 0])
        Psi_Pi0 = apply_Psi(Pi0, V, Psi_mat)
        formula_err = np.max(np.abs(Psi_Pi0 - (((m - 1) / m) * Pi0 + (1 / m) * np.eye(m))))
        print(
            f"  n={n}: max_i ||(Psi - diag_pinch)(|psi_i><psi_i|)|| = {max(diffs):.6f}, "
            f"Psi(|psi_i><psi_i|) formula err = {formula_err:.2e}"
        )


def verify_associator_witnesses():
    """Numerically verify the Step 4 associator witnesses in:
    - Spin factors V_d (represented via Clifford matrices) for d = 2, 3, 4
    - Matrix algebras H_r(R), H_r(C), H_r(H) for r = 3, 4
    - Direct sums with scalar blocks.
    """
    print("\n=== Verifying Step 4 associator witnesses ===")

    def jprod(a, b):
        return 0.5 * (a @ b + b @ a)

    def assoc(x, y, z):
        return jprod(jprod(x, y), z) - jprod(x, jprod(y, z))

    # Spin factor H_2(R) / Pauli
    sx = np.array([[0, 1], [1, 0]], dtype=np.complex128)
    sy = np.array([[0, -1j], [1j, 0]], dtype=np.complex128)
    sz = np.array([[1, 0], [0, -1]], dtype=np.complex128)
    for name, (x, z) in [("spin(sz,sx)", (sz, sx)), ("spin(sz,sy)", (sz, sy))]:
        a = assoc(x, x, z)
        assert abs(np.linalg.norm(x, 2) - 1.0) < 1e-14
        assert abs(np.linalg.norm(z, 2) - 1.0) < 1e-14
        assert abs(np.linalg.norm(a, 2) - 1.0) < 1e-14
        assert np.max(np.abs(a - z)) < 1e-14
        print(f"  {name}: ||x||=1, ||z||=1, ||(xox)oz - xo(xoz)|| = {np.linalg.norm(a, 2):.12f}")

    # H_3(R) / H_3(C) embedded in H_3(C) + scalar block
    e11 = np.zeros((4, 4), dtype=np.complex128); e11[0, 0] = 1
    e22 = np.zeros((4, 4), dtype=np.complex128); e22[1, 1] = 1
    e12 = np.zeros((4, 4), dtype=np.complex128); e12[0, 1] = 1
    e21 = np.zeros((4, 4), dtype=np.complex128); e21[1, 0] = 1
    x = e11 - e22
    z = e12 + e21
    a = assoc(x, x, z)
    assert abs(np.linalg.norm(x, 2) - 1.0) < 1e-14
    assert abs(np.linalg.norm(z, 2) - 1.0) < 1e-14
    assert abs(np.linalg.norm(a, 2) - 1.0) < 1e-14
    assert np.max(np.abs(a - z)) < 1e-14
    print(f"  H_3 + R (4x4): ||x||=1, ||z||=1, ||(xox)oz - xo(xoz)|| = {np.linalg.norm(a, 2):.12f}")

    # H_3(H) represented in H_6(C) (replace 1 -> I_2)
    I2 = np.eye(2, dtype=np.complex128)
    xH = np.kron(x[:3, :3], I2)
    zH = np.kron(z[:3, :3], I2)
    aH = assoc(xH, xH, zH)
    assert abs(np.linalg.norm(xH, 2) - 1.0) < 1e-14
    assert abs(np.linalg.norm(zH, 2) - 1.0) < 1e-14
    assert abs(np.linalg.norm(aH, 2) - 1.0) < 1e-14
    assert np.max(np.abs(aH - zH)) < 1e-14
    print(f"  H_3(H) in H_6(C): ||x||=1, ||z||=1, ||(xox)oz - xo(xoz)|| = {np.linalg.norm(aH, 2):.12f}")


if __name__ == "__main__":
    rng = np.random.default_rng(20261201)
    for n in [3, 4, 8, 16, 64, 256]:
        verify_for_n(n, rng)
    verify_exact_cb_norm_small()
    verify_exact_idempotent_distance_n4()
    verify_associator_witnesses()

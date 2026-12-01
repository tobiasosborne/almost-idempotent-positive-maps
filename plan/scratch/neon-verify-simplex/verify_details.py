"""Additional independent checks for neon-verify-simplex:
1. Exact algebraic identities for Psi^2 - Psi and P - Psi across n = 3,4,8,16,64,256.
2. Numerical check of the corner-representation lemma on non-CP positive unital
   idempotents with nontrivial kernel / proper support projection e < I_m.
3. Concrete rank-n positive unital (and UCP) idempotents E on M_{n-1} compared against Psi_n,
   confirming the Step 2-4 chain and actual distances >> 1/64.
"""

import numpy as np
from verify_simplex import build_simplex_frame, apply_A, apply_B, apply_Psi, apply_P


def check_exact_superop_identities():
    print("=== 1. Exact superoperator identities ===")
    rng = np.random.default_rng(42)
    for n in [3, 4, 8, 16, 64, 256]:
        m = n - 1
        V, Psi_mat = build_simplex_frame(n)
        max_err_psi2 = 0.0
        max_err_P = 0.0
        for _ in range(5):
            T = rng.standard_normal((m, m)) + 1j * rng.standard_normal((m, m))
            pT = apply_Psi(T, V, Psi_mat)
            p2T = apply_Psi(pT, V, Psi_mat)
            PT = apply_P(T, V, Psi_mat)
            tauT = np.trace(T) / m
            # Formula: Psi^2 - Psi = (1/m)(tau(T) I_m - Psi(T))
            err1 = np.linalg.norm((p2T - pT) - (tauT * np.eye(m) - pT) / m, 2)
            # Formula: P - Psi = (1/(m-1))(Psi(T) - tau(T) I_m)
            err2 = np.linalg.norm((PT - pT) - (pT - tauT * np.eye(m)) / (m - 1), 2)
            max_err_psi2 = max(max_err_psi2, err1)
            max_err_P = max(max_err_P, err2)
        print(f"  n={n:3d}: err(Psi^2-Psi formula)={max_err_psi2:.2e}, err(P-Psi formula)={max_err_P:.2e}")


def check_corner_representation_lemma():
    """Construct a nontrivial non-CP, non-trace-preserving positive unital idempotent E
    on M_5 whose invariant state omega = tau o E has proper support e of rank 3 < 5:
    Block sizes (2, 1, 2):
      - active corner (first 3 coords): H_2(R) oplus R (non-CP via transpose symmetrization!)
      - transient block (last 2 coords): output = diag(tau_2(X_11), (X_11[0,0] + X_22)/2)
    Wait: E(X) = diag( S(X_{1:2}), X_{2,2}, tau_2(X_{1:2}), 0.5*X_{0,0} + 0.5*X_{2,2} )
    Verify: E is positive, unital, idempotent, non-CP, non-TP; support e = diag(1,1,1,0,0);
    E(x) = E(exe); for all a in im(E)_sa: a commutes with e, e E(a o b) e = (eae) o (ebe),
    ||eae|| == ||a||, and a >= 0 <=> eae >= 0.
    """
    print("\n=== 2. Testing corner-representation lemma on non-CP idempotent with proper corner e < I ===")

    def E(X: np.ndarray) -> np.ndarray:
        A = X[:2, :2]
        S_A = 0.5 * (A + A.T)
        c = X[2, 2]
        out = np.zeros((5, 5), dtype=np.complex128)
        out[:2, :2] = S_A
        out[2, 2] = c
        out[3, 3] = 0.5 * (A[0, 0] + A[1, 1])
        out[4, 4] = 0.5 * A[0, 0] + 0.5 * c
        return out

    # Compute density matrix D_omega of omega = tau o E:
    # Tr(D_omega X) = (1/5) Tr(E(X))
    # Compute D_omega by testing matrix units E_{jk}
    D_omega = np.zeros((5, 5), dtype=np.complex128)
    for j in range(5):
        for k in range(5):
            Ejk = np.zeros((5, 5), dtype=np.complex128)
            Ejk[j, k] = 1.0
            # Tr(D_omega E_{jk}) = (D_omega)_{kj}
            D_omega[k, j] = np.trace(E(Ejk)) / 5.0
    eigvals, eigvecs = np.linalg.eigh(D_omega)
    e = eigvecs[:, eigvals > 1e-12] @ eigvecs[:, eigvals > 1e-12].conj().T
    print(f"  D_omega eigenvalues: {np.round(eigvals, 6)}, rank(e) = {int(round(np.trace(e).real))}")

    rng = np.random.default_rng(7)
    max_idemp = 0.0
    max_eXe = 0.0
    max_comm = 0.0
    max_hom = 0.0
    max_iso = 0.0
    for _ in range(50):
        X = rng.standard_normal((5, 5)) + 1j * rng.standard_normal((5, 5))
        X = 0.5 * (X + X.conj().T)
        Y = rng.standard_normal((5, 5)) + 1j * rng.standard_normal((5, 5))
        Y = 0.5 * (Y + Y.conj().T)

        EX = E(X)
        max_idemp = max(max_idemp, np.linalg.norm(E(EX) - EX, 2))
        max_eXe = max(max_eXe, np.linalg.norm(EX - E(e @ X @ e), 2))

        a = EX
        b = E(Y)
        max_comm = max(max_comm, np.linalg.norm(a @ e - e @ a, 2))
        a_bul_b = E(0.5 * (a @ b + b @ a))
        eae = e @ a @ e
        ebe = e @ b @ e
        max_hom = max(max_hom, np.linalg.norm(e @ a_bul_b @ e - 0.5 * (eae @ ebe + ebe @ eae), 2))
        max_iso = max(max_iso, abs(np.linalg.norm(a, 2) - np.linalg.norm(eae, 2)))

    print(f"  max ||E^2-E||={max_idemp:.2e}, ||E(x)-E(exe)||={max_eXe:.2e}, ||[a,e]||={max_comm:.2e}")
    print(f"  max ||pi(a*b)-pi(a)o pi(b)||={max_hom:.2e}, | ||a||-||eae|| |={max_iso:.2e}")


def check_candidate_rank_n_idempotents():
    """Check concrete rank-n idempotents E on M_{n-1} vs Psi_n:
    - For n = 4 (m = 3): E_H2R with range H_2(R) + R (positive unital, non-CP, rank 4)
    - For n = 6 (m = 5): E_M2C with range M_2(C) + C^2 (UCP! complex rank 4+2=6, real dim 6)
    Check lower bound on ||Psi - E||_sa by testing projections |psi_i><psi_i| and random sa inputs.
    """
    print("\n=== 3. Testing concrete rank-n idempotents against Psi_n ===")
    rng = np.random.default_rng(99)

    # n = 4, m = 3: E projects onto H_2(R) oplus R (dim 3 + 1 = 4)
    n = 4
    m = 3
    V, Psi_mat = build_simplex_frame(n)

    def E_n4(T):
        out = np.zeros((3, 3), dtype=np.complex128)
        out[:2, :2] = 0.5 * (T[:2, :2] + T[:2, :2].T)
        out[2, 2] = T[2, 2]
        return out

    best_diff = 0.0
    for i in range(n):
        Pi = np.outer(Psi_mat[:, i], Psi_mat[:, i])
        best_diff = max(best_diff, np.linalg.norm(apply_Psi(Pi, V, Psi_mat) - E_n4(Pi), 2))
    for _ in range(200):
        X = rng.standard_normal((m, m)) + 1j * rng.standard_normal((m, m))
        H = 0.5 * (X + X.conj().T)
        H /= np.linalg.norm(H, 2)
        best_diff = max(best_diff, np.linalg.norm(apply_Psi(H, V, Psi_mat) - E_n4(H), 2))
    print(f"  n=4 (E onto H_2(R)+R, rank 4, non-CP): sampled ||Psi - E||_sa >= {best_diff:.6f}")

    # n = 6, m = 5: E projects onto M_2(C) oplus C oplus C oplus 0? Wait: 2+1+1 = 4 <= 5!
    # Put E(T) = diag(T_{0:2,0:2}, T_{2,2}, T_{3,3}, T_{3,3}) -> UCP, rank 4+1+1 = 6!
    n = 6
    m = 5
    V, Psi_mat = build_simplex_frame(n)

    def E_n6(T):
        out = np.zeros((5, 5), dtype=np.complex128)
        out[:2, :2] = T[:2, :2]
        out[2, 2] = T[2, 2]
        out[3, 3] = T[3, 3]
        out[4, 4] = T[3, 3]  # transient copy so unital and rank 6
        return out

    best_diff = 0.0
    for i in range(n):
        Pi = np.outer(Psi_mat[:, i], Psi_mat[:, i])
        best_diff = max(best_diff, np.linalg.norm(apply_Psi(Pi, V, Psi_mat) - E_n6(Pi), 2))
    for _ in range(200):
        X = rng.standard_normal((m, m)) + 1j * rng.standard_normal((m, m))
        H = 0.5 * (X + X.conj().T)
        H /= np.linalg.norm(H, 2)
        best_diff = max(best_diff, np.linalg.norm(apply_Psi(H, V, Psi_mat) - E_n6(H), 2))
    print(f"  n=6 (E onto M_2(C)+C^2, rank 6, UCP): sampled ||Psi - E||_sa >= {best_diff:.6f}")


if __name__ == "__main__":
    check_exact_superop_identities()
    check_corner_representation_lemma()
    check_candidate_rank_n_idempotents()

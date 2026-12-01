"""Independent numerical verification of the spin-factor obstruction to N4.

Verifies every mathematical ingredient of plan/scratch/astra-jordan-toolkit/spin-obstruction.md
at t=3 (m=18, h=12, d=64, N=192 < 2^9=512) and at the smaller analogous case
t=2 (m=8, h=4, d=4, N=8 < 2^4=16) where full superoperator spectra and Choi matrices
can be computed explicitly.
"""

import numpy as np


def build_pauli_clifford(h: int) -> list[np.ndarray]:
    """Construct h = 2k anticommuting Hermitian unitaries on C^{2^k}."""
    assert h % 2 == 0 and h >= 2
    k = h // 2
    I2 = np.eye(2, dtype=np.complex128)
    X = np.array([[0, 1], [1, 0]], dtype=np.complex128)
    Y = np.array([[0, -1j], [1j, 0]], dtype=np.complex128)
    Z = np.array([[1, 0], [0, -1]], dtype=np.complex128)

    gens = []
    for l in range(k):  # 0-indexed position l corresponds to 1-indexed l+1
        for P in (X, Y):
            op = np.array([[1.0]], dtype=np.complex128)
            for pos in range(k):
                if pos < l:
                    op = np.kron(op, Z)
                elif pos == l:
                    op = np.kron(op, P)
                else:
                    op = np.kron(op, I2)
            gens.append(op)
    return gens


class SpinObstructionInstance:
    def __init__(self, t: int):
        self.t = t
        self.m = 2 * t * t
        self.h = self.m - 2 * t
        self.k = self.h // 2
        self.d = 2 ** self.k
        self.N = t * self.d
        self.c = 1.0 - 1.0 / t
        self.clifford_dim_bound = 2 ** (self.m // 2)

        # Partition {0, ..., m-1} into t blocks of size 2t
        self.deleted = [list(range(2 * t * j, 2 * t * (j + 1))) for j in range(t)]
        self.retained = [
            [i for i in range(self.m) if i not in self.deleted[j]]
            for j in range(t)
        ]
        # Build h generators on C^d; use the same list mapped to each retained set
        # (also test with a different permutation/conjugation per block to confirm independence)
        self.gammas = build_pauli_clifford(self.h)
        # Map (j, i) -> gamma matrix for i in retained[j]
        self.block_gammas = [
            {idx: self.gammas[pos] for pos, idx in enumerate(self.retained[j])}
            for j in range(t)
        ]

    def P_j(self, j: int, v: np.ndarray) -> np.ndarray:
        out = np.zeros_like(v)
        out[self.retained[j]] = v[self.retained[j]]
        return out

    def gamma_j(self, j: int, v: np.ndarray) -> np.ndarray:
        """Linear combination sum_{i in K_j} v_i gamma_{j,i} (works for real or complex v)."""
        res = np.zeros((self.d, self.d), dtype=np.complex128)
        for idx, g in self.block_gammas[j].items():
            if v[idx] != 0:
                res += v[idx] * g
        return res

    def D_blocks(self, a: complex, v: np.ndarray) -> list[np.ndarray]:
        Id = np.eye(self.d, dtype=np.complex128)
        return [a * Id + self.gamma_j(j, v) for j in range(self.t)]

    def D(self, a: complex, v: np.ndarray) -> np.ndarray:
        """Embed (a, v) in C x C^m into block-diagonal M_N."""
        out = np.zeros((self.N, self.N), dtype=np.complex128)
        for j, blk in enumerate(self.D_blocks(a, v)):
            s = j * self.d
            out[s : s + self.d, s : s + self.d] = blk
        return out

    def u_j(self, j: int, C: np.ndarray) -> np.ndarray:
        """Vector u_j(C) in C^m (real if C is Hermitian)."""
        vec = np.zeros(self.m, dtype=np.complex128)
        for idx, g in self.block_gammas[j].items():
            vec[idx] = np.sum(C * g.T) / self.d  # Tr(C g) / d
        return vec

    def U_blocks(self, blocks: list[np.ndarray]) -> tuple[complex, np.ndarray]:
        a = sum(np.trace(C) / self.d for C in blocks) / self.t
        v = sum(self.u_j(j, C) for j, C in enumerate(blocks)) / self.t
        return a, v

    def U(self, B: np.ndarray) -> tuple[complex, np.ndarray]:
        """Complex-linear extension of U on M_N -> C x C^m."""
        blocks = [
            B[j * self.d : (j + 1) * self.d, j * self.d : (j + 1) * self.d]
            for j in range(self.t)
        ]
        return self.U_blocks(blocks)

    def Phi(self, X: np.ndarray) -> np.ndarray:
        a, v = self.U(X)
        return self.D(a, v)

    def F(self, X: np.ndarray) -> np.ndarray:
        return (np.trace(X) / self.N) * np.eye(self.N, dtype=np.complex128)

    def Q(self, X: np.ndarray) -> np.ndarray:
        a, v = self.U(X)
        return self.D(a, v / self.c)


def spin_norm(a: float, v: np.ndarray) -> float:
    return float(abs(a) + np.linalg.norm(v))


def spin_prod(a: float, v: np.ndarray, b: float, w: np.ndarray):
    return float(a * b + np.dot(v, w)), a * w + b * v


def op_norm(X: np.ndarray) -> float:
    return float(np.linalg.norm(X, 2))


def verify_instance(t: int, seed: int = 42):
    rng = np.random.default_rng(seed)
    inst = SpinObstructionInstance(t)
    print("=" * 72)
    print(
        f"Verifying t={t}: m={inst.m}, h={inst.h}, d={inst.d}, "
        f"N={inst.N}, 2^(m/2)={inst.clifford_dim_bound}, c={inst.c:.6f}"
    )
    assert inst.N < inst.clifford_dim_bound

    # 1. Verify partition and sum P_j / t = c I
    P_sum = np.zeros((inst.m, inst.m))
    for j in range(inst.t):
        for i in inst.retained[j]:
            P_sum[i, i] += 1.0
    err_P = np.max(np.abs(P_sum / inst.t - inst.c * np.eye(inst.m)))
    print(f"[Step 1] max |(sum P_j)/t - c I| = {err_P:.3e}")
    assert err_P < 1e-15

    # 2. Verify Clifford generators: Hermitian, unitary, traceless, anticommuting, trace-orthonormal
    Id = np.eye(inst.d, dtype=np.complex128)
    max_herm = max(op_norm(g - g.conj().T) for g in inst.gammas)
    max_sq = max(op_norm(g @ g - Id) for g in inst.gammas)
    max_tr = max(abs(np.trace(g) / inst.d) for g in inst.gammas)
    max_anti = 0.0
    max_ortho = 0.0
    for a in range(inst.h):
        for b in range(inst.h):
            tr_ab = np.trace(inst.gammas[a] @ inst.gammas[b]) / inst.d
            max_ortho = max(max_ortho, abs(tr_ab - (1.0 if a == b else 0.0)))
            if a < b:
                max_anti = max(
                    max_anti,
                    op_norm(inst.gammas[a] @ inst.gammas[b] + inst.gammas[b] @ inst.gammas[a]),
                )
    print(
        f"[Step 2a] Clifford generators: herm={max_herm:.2e}, sq={max_sq:.2e}, "
        f"tr={max_tr:.2e}, anticomm={max_anti:.2e}, trace_ortho={max_ortho:.2e}"
    )
    assert max(max_herm, max_sq, max_tr, max_anti, max_ortho) < 1e-14

    # Check gamma_j(v)^2 = |P_j v|^2 I
    max_sq_id = 0.0
    for _ in range(30):
        v = rng.standard_normal(inst.m)
        for j in range(inst.t):
            gv = inst.gamma_j(j, v)
            pj_norm_sq = np.linalg.norm(inst.P_j(j, v)) ** 2
            max_sq_id = max(max_sq_id, op_norm(gv @ gv - pj_norm_sq * Id))
    print(f"[Step 2b] max ||gamma_j(v)^2 - |P_j v|^2 I|| = {max_sq_id:.3e}")
    assert max_sq_id < 1e-13

    # Check positivity, unitality, contractivity of D and U
    assert op_norm(inst.D(1.0, np.zeros(inst.m)) - np.eye(inst.N)) < 1e-15
    a1, v1 = inst.U(np.eye(inst.N, dtype=np.complex128))
    assert abs(a1 - 1.0) < 1e-15 and np.linalg.norm(v1) < 1e-15

    # Positivity of D on boundary of spin cone: (|v|, v)
    min_eig_D = np.inf
    max_D_ratio = 0.0
    for _ in range(40):
        v = rng.standard_normal(inst.m)
        a = np.linalg.norm(v)
        blks = inst.D_blocks(a, v)
        for blk in blks:
            eigs = np.linalg.eigvalsh(blk)
            min_eig_D = min(min_eig_D, float(eigs[0]))
        a_rand = rng.standard_normal()
        norm_D = max(op_norm(b) for b in inst.D_blocks(a_rand, v))
        max_D_ratio = max(max_D_ratio, norm_D / spin_norm(a_rand, v))
    print(f"[Step 2c] D boundary min_eig={min_eig_D:.3e} (>=0), max ||D(x)||/||x||={max_D_ratio:.6f} (<=1)")
    assert min_eig_D >= -1e-13 and max_D_ratio <= 1.0 + 1e-14

    # Positivity of U: test |u_j(C)| <= tau(C) for random PSD, rank-1 pure states, and extremal states
    max_u_margin = -np.inf  # max (|u_j(C)| - tau(C))
    for _ in range(50):
        # random rank-1 pure state
        psi = rng.standard_normal(inst.d) + 1j * rng.standard_normal(inst.d)
        psi /= np.linalg.norm(psi)
        C = np.outer(psi, psi.conj())
        for j in range(inst.t):
            u = inst.u_j(j, C)
            assert np.max(np.abs(u.imag)) < 1e-14
            tau_C = (np.trace(C) / inst.d).real
            max_u_margin = max(max_u_margin, float(np.linalg.norm(u.real) - tau_C))
        # random full-rank PSD
        A = rng.standard_normal((inst.d, inst.d)) + 1j * rng.standard_normal((inst.d, inst.d))
        C2 = A @ A.conj().T
        for j in range(inst.t):
            u = inst.u_j(j, C2)
            tau_C2 = (np.trace(C2) / inst.d).real
            max_u_margin = max(max_u_margin, float(np.linalg.norm(u.real) - tau_C2))
    # Extremal PSD state: C = (I + gamma_j(v))/2 with |P_j v| = 1 achieves |u_j(C)| = tau(C)
    v_ext = rng.standard_normal(inst.m)
    v_ext = inst.P_j(0, v_ext)
    v_ext /= np.linalg.norm(v_ext)
    C_ext = 0.5 * (Id + inst.gamma_j(0, v_ext))
    ext_eigs = np.linalg.eigvalsh(C_ext)
    u_ext = inst.u_j(0, C_ext).real
    tau_ext = (np.trace(C_ext) / inst.d).real
    ext_diff = float(np.linalg.norm(u_ext) - tau_ext)
    print(
        f"[Step 2d] U positivity: max(|u_j(C)|-tau(C))={max_u_margin:.3e} (<=0); "
        f"extremal PSD min_eig={ext_eigs[0]:.2e}, |u_0(C)|-tau(C)={ext_diff:.2e}"
    )
    assert max_u_margin <= 1e-13 and abs(ext_diff) < 1e-13

    # Full N x N PSD test (with nonzero off-diagonal blocks) + contractivity of U on Hermitians
    min_eig_Phi_PSD = np.inf
    max_U_ratio = 0.0
    n_full_tests = 20 if t == 3 else 50
    for _ in range(n_full_tests):
        A = rng.standard_normal((inst.N, inst.N)) + 1j * rng.standard_normal((inst.N, inst.N))
        B_psd = A @ A.conj().T
        Phi_B = inst.Phi(B_psd)
        # Check eigenvalues per block for speed and exactness
        for j in range(inst.t):
            s = j * inst.d
            blk = Phi_B[s : s + inst.d, s : s + inst.d]
            min_eig_Phi_PSD = min(min_eig_Phi_PSD, float(np.linalg.eigvalsh(blk)[0]))
        H = A + A.conj().T
        aH, vH = inst.U(H)
        assert abs(aH.imag) < 1e-13 and np.max(np.abs(vH.imag)) < 1e-13
        max_U_ratio = max(max_U_ratio, spin_norm(aH.real, vH.real) / op_norm(H))
    print(
        f"[Step 2e] Full M_N PSD -> Phi(B) min_eig={min_eig_Phi_PSD:.3e} (>=0); "
        f"U Herm contractivity max ratio={max_U_ratio:.6f} (<=1)"
    )
    assert min_eig_Phi_PSD >= -1e-11 and max_U_ratio <= 1.0 + 1e-13

    # Exact basis verification of UD(a,v) = (a, c v) and U(D(x) o D(y))
    basis = [(1.0, np.zeros(inst.m))] + [
        (0.0, np.eye(inst.m)[i]) for i in range(inst.m)
    ]
    max_UD_err = 0.0
    for a, v in basis:
        aa, vv = inst.U_blocks(inst.D_blocks(a, v))
        max_UD_err = max(max_UD_err, abs(aa - a) + np.linalg.norm(vv - inst.c * v))

    max_N3_prod_id_err = 0.0
    max_N3_jordan_err_ratio = 0.0
    max_Q_jordan_id_err = 0.0
    D_basis_blocks = [inst.D_blocks(a, v) for a, v in basis]
    for idx1, (a, v) in enumerate(basis):
        blks1 = D_basis_blocks[idx1]
        for idx2, (b, w) in enumerate(basis):
            blks2 = D_basis_blocks[idx2]
            jprod_blks = [0.5 * (X @ Y + Y @ X) for X, Y in zip(blks1, blks2)]
            aa, vv = inst.U_blocks(jprod_blks)
            exp_a = a * b + inst.c * np.dot(v, w)
            exp_v = inst.c * (a * w + b * v)
            max_N3_prod_id_err = max(
                max_N3_prod_id_err, abs(aa - exp_a) + np.linalg.norm(vv - exp_v)
            )
            # N3 product error ||U(D(x) o D(y)) - x o y|| / (||x|| ||y||)
            sa, sv = spin_prod(a, v, b, w)
            err_n3 = spin_norm(aa.real - sa, vv.real - sv) / (
                spin_norm(a, v) * spin_norm(b, w)
            )
            max_N3_jordan_err_ratio = max(max_N3_jordan_err_ratio, err_n3)
            # Step 8: Q(D(x) o D(y)) = D(ab + c<v,w>, aw+bv)
            # Check in U-coordinates (UD)^{-1} U
            q_a = aa.real
            q_v = vv.real / inst.c
            max_Q_jordan_id_err = max(
                max_Q_jordan_id_err,
                abs(q_a - (a * b + inst.c * np.dot(v, w)))
                + np.linalg.norm(q_v - (a * w + b * v)),
            )
    print(
        f"[Step 2f/3/8] Exhaustive basis check ({len(basis)}x{len(basis)}): "
        f"UD err={max_UD_err:.2e}, U(Dx o Dy) id err={max_N3_prod_id_err:.2e}, "
        f"N3 prod err={max_N3_jordan_err_ratio:.6f} (<=1/t={1/inst.t:.6f}), "
        f"Q(Dx o Dy) id err={max_Q_jordan_id_err:.2e}"
    )
    assert max_UD_err < 1e-14 and max_N3_prod_id_err < 1e-14 and max_Q_jordan_id_err < 1e-14
    assert max_N3_jordan_err_ratio <= 1.0 / inst.t + 1e-14

    # 3. Verify Phi^2 - Phi = -(Phi - F)/t on NON-Hermitian complex matrices + Russo-Dye dilation
    max_id_complex = 0.0
    max_phi_complex_norm = 0.0
    max_diff_complex_norm = 0.0
    max_phi_minus_F_complex = 0.0
    max_rd_dilation_err = 0.0
    max_svd_2unitary_err = 0.0
    n_cpx = 15 if t == 3 else 40
    for _ in range(n_cpx):
        X = rng.standard_normal((inst.N, inst.N)) + 1j * rng.standard_normal((inst.N, inst.N))
        X /= op_norm(X)
        # Check SVD two-unitary decomposition on a smaller check (or full N)
        U1, svals, Vh = np.linalg.svd(X)
        angles = np.arccos(np.clip(svals, 0.0, 1.0))
        U_plus = (U1 * np.exp(1j * angles)) @ Vh
        U_minus = (U1 * np.exp(-1j * angles)) @ Vh
        max_svd_2unitary_err = max(max_svd_2unitary_err, op_norm(X - 0.5 * (U_plus + U_minus)))

        PX = inst.Phi(X)
        P2X = inst.Phi(PX)
        FX = inst.F(X)
        max_id_complex = max(
            max_id_complex, op_norm((P2X - PX) + (PX - FX) / inst.t)
        )
        max_phi_complex_norm = max(max_phi_complex_norm, op_norm(PX))
        max_diff_complex_norm = max(max_diff_complex_norm, op_norm(P2X - PX))
        max_phi_minus_F_complex = max(max_phi_minus_F_complex, op_norm(PX - FX))

    # Adversarial complex inputs: try non-Hermitian combinations of gammas & unitaries
    # e.g. X_j = (gamma_{j,i1} + i gamma_{j,i2})/2 (norm 1) and X_j = exp(i theta gamma_j(v))
    for _ in range(10):
        # Non-Hermitian nilpotent of norm 1: (g1 + i g2)/2
        X_adv = np.zeros((inst.N, inst.N), dtype=np.complex128)
        i1, i2 = inst.retained[0][0], inst.retained[0][1]
        for j in range(inst.t):
            s = j * inst.d
            g1 = inst.block_gammas[j].get(i1, np.zeros((inst.d, inst.d)))
            g2 = inst.block_gammas[j].get(i2, np.zeros((inst.d, inst.d)))
            X_adv[s : s + inst.d, s : s + inst.d] = 0.5 * (g1 + 1j * g2)
        X_adv /= op_norm(X_adv)
        PX = inst.Phi(X_adv)
        P2X = inst.Phi(PX)
        FX = inst.F(X_adv)
        max_id_complex = max(max_id_complex, op_norm((P2X - PX) + (PX - FX) / inst.t))
        max_phi_complex_norm = max(max_phi_complex_norm, op_norm(PX))
        max_diff_complex_norm = max(max_diff_complex_norm, op_norm(P2X - PX))
        max_phi_minus_F_complex = max(max_phi_minus_F_complex, op_norm(PX - FX))

    # Test unitary compression identity explicitly on a random unitary V (for t=2 full N=8; for t=3 block-diagonal unitary of size N=192)
    # Build random unitary V via QR
    M_rand = rng.standard_normal((inst.N, inst.N)) + 1j * rng.standard_normal((inst.N, inst.N))
    V_unit, _ = np.linalg.qr(M_rand)
    # Spectral decomposition of V_unit using Schur (normal matrix -> diagonal)
    evals, evecs = np.linalg.eig(V_unit)
    # Check V_unit is unitary and verify ||Phi(V_unit)|| <= 1 and Russo-Dye decomposition
    PV = inst.Phi(V_unit)
    max_phi_complex_norm = max(max_phi_complex_norm, op_norm(PV))
    sum_Pei = np.zeros((inst.N, inst.N), dtype=np.complex128)
    recon_PV = np.zeros((inst.N, inst.N), dtype=np.complex128)
    min_eig_Pei = np.inf
    for idx in range(inst.N):
        vec = evecs[:, idx]
        ei = np.outer(vec, vec.conj())
        Pei = inst.Phi(ei)
        sum_Pei += Pei
        recon_PV += evals[idx] * Pei
        # Check block-wise minimum eigenvalue of Pei (fast and exact)
        for j in range(inst.t):
            s = j * inst.d
            min_eig_Pei = min(
                min_eig_Pei, float(np.linalg.eigvalsh(Pei[s : s + inst.d, s : s + inst.d])[0])
            )
    rd_sum_err = op_norm(sum_Pei - np.eye(inst.N))
    rd_recon_err = op_norm(recon_PV - PV)
    if t == 2:
        # Also explicitly form the full N^2 x N isometry W and N^2 x N^2 unitary Lambda
        W_blocks = []
        Lam_blocks = []
        for idx in range(inst.N):
            vec = evecs[:, idx]
            ei = np.outer(vec, vec.conj())
            Pei = inst.Phi(ei)
            w, u = np.linalg.eigh(Pei)
            sqrt_Pei = (u * np.sqrt(np.maximum(w, 0.0))) @ u.conj().T
            W_blocks.append(sqrt_Pei)
            Lam_blocks.append(evals[idx] * np.eye(inst.N))
        W = np.vstack(W_blocks)
        iso_err = op_norm(W.conj().T @ W - np.eye(inst.N))
        Lam = np.block(
            [
                [Lam_blocks[r] if r == c else np.zeros((inst.N, inst.N)) for c in range(inst.N)]
                for r in range(inst.N)
            ]
        )
        max_rd_dilation_err = max(iso_err, op_norm(W.conj().T @ Lam @ W - PV))

    # Coordinate unit vector test for lower bound c/t and Step 8 Q(x^2) = c I
    e0 = np.zeros(inst.m)
    e0[0] = 1.0
    x0 = inst.D(0.0, e0)
    norm_x0 = op_norm(x0)
    defect_x0 = op_norm(inst.Phi(inst.Phi(x0)) - inst.Phi(x0))
    Qx0sq = inst.Q(x0 @ x0)
    step8_err = op_norm(Qx0sq - inst.c * np.eye(inst.N))

    print(
        f"[Step 3] Complex Phi^2-Phi = -(Phi-F)/t err={max_id_complex:.2e}; "
        f"SVD 2-unitary err={max_svd_2unitary_err:.2e}; "
        f"max ||Phi(X)||={max_phi_complex_norm:.6f} (<=1)"
    )
    print(
        f"[Step 3] Russo-Dye unitary check (N={inst.N}): min_eig(Phi(e_i))={min_eig_Pei:.2e}, "
        f"||sum Phi(e_i) - I||={rd_sum_err:.2e}, ||sum lam_i Phi(e_i) - Phi(V)||={rd_recon_err:.2e}"
    )
    assert min_eig_Pei >= -1e-13 and rd_sum_err < 1e-12 and rd_recon_err < 1e-12
    if t == 2:
        print(f"[Step 3] Explicit Russo-Dye dilation W*Lam*W = Phi(V) err={max_rd_dilation_err:.2e}")
        assert max_rd_dilation_err < 1e-13
    print(
        f"[Step 3] ||(Phi^2-Phi)(D(0,e0))||={defect_x0:.6f} (expected c/t={inst.c/inst.t:.6f}), "
        f"observed max ||Phi^2-Phi||={max(max_diff_complex_norm, defect_x0):.6f} (bound 2/t={2/inst.t:.6f}), "
        f"max ||Phi-F||_cpx={max_phi_minus_F_complex:.6f}"
    )
    print(
        f"[Step 8] ||D(0,e0)||={norm_x0:.6f} (expected 1), "
        f"||Q(D(0,e0)^2) - c I||={step8_err:.2e}"
    )
    assert max_id_complex < 1e-13 and max_svd_2unitary_err < 1e-13
    assert max_phi_complex_norm <= 1.0 + 1e-13
    assert abs(norm_x0 - 1.0) < 1e-14 and abs(defect_x0 - inst.c / inst.t) < 1e-14
    assert step8_err < 1e-14

    # 4. Verify Q projection, rank = m+1, and ||Q - Phi||_sa <= 1/(t-1)
    max_Q_idem = 0.0
    max_Q_minus_Phi_sa = 0.0
    for _ in range(n_cpx):
        A = rng.standard_normal((inst.N, inst.N)) + 1j * rng.standard_normal((inst.N, inst.N))
        H = 0.5 * (A + A.conj().T)
        H /= op_norm(H)
        QH = inst.Q(H)
        max_Q_idem = max(max_Q_idem, op_norm(inst.Q(QH) - QH))
        max_Q_minus_Phi_sa = max(max_Q_minus_Phi_sa, op_norm(QH - inst.Phi(H)))
    # Also test coordinate vector and (for t=3) extremal asymmetric Hermitian matrix for Q - Phi
    max_Q_minus_Phi_sa = max(max_Q_minus_Phi_sa, op_norm(inst.Q(x0) - inst.Phi(x0)))
    if t == 3:
        # Block 0 retains B_1 (idx 6..11) and B_2 (idx 12..17); block 1 retains B_0, B_2; block 2 retains B_0, B_1
        i1, i2 = inst.deleted[1][0], inst.deleted[2][0]
        B_asym = np.zeros((inst.N, inst.N), dtype=np.complex128)
        B_asym[: inst.d, : inst.d] = (
            inst.block_gammas[0][i1] + inst.block_gammas[0][i2]
        ) / np.sqrt(2.0)
        B_asym[inst.d : 2 * inst.d, inst.d : 2 * inst.d] = inst.block_gammas[1][i2]
        B_asym[2 * inst.d :, 2 * inst.d :] = inst.block_gammas[2][i1]
        assert abs(op_norm(B_asym) - 1.0) < 1e-14
        asym_q_phi = op_norm(inst.Q(B_asym) - inst.Phi(B_asym))
        asym_phi_f = op_norm(inst.Phi(B_asym) - inst.F(B_asym))
        max_Q_minus_Phi_sa = max(max_Q_minus_Phi_sa, asym_q_phi)
        print(
            f"[Step 4 extra t=3] Asymmetric Herm B (||B||=1): "
            f"||(Phi-F)(B)||={asym_phi_f:.6f} ((1+sqrt2)/3={(1+np.sqrt(2))/3:.6f}), "
            f"||(Q-Phi)(B)||={asym_q_phi:.6f} (<= 1/(t-1)=0.500000)"
        )
    # Verify real dimension of D(S_m) = m + 1
    D_vecs = np.array([inst.D(a, v).ravel() for a, v in basis])
    # Convert to real vectors (Re, Im) to measure real rank
    D_real = np.hstack([D_vecs.real, D_vecs.imag])
    svals_D = np.linalg.svd(D_real, compute_uv=False)
    rank_D = int(np.sum(svals_D > 1e-10))
    print(
        f"[Step 4] Q^2=Q err={max_Q_idem:.2e}, dim_R D(S_m)={rank_D} (expected {inst.m+1}), "
        f"observed max ||Q-Phi||_sa={max_Q_minus_Phi_sa:.6f} (bound 1/(t-1)={1/(inst.t-1):.6f})"
    )
    assert max_Q_idem < 1e-13 and rank_D == inst.m + 1
    assert max_Q_minus_Phi_sa <= 1.0 / (inst.t - 1) + 1e-13

    # Also check exact Jordan identity for the compressed product x * y = Q(x o y) on im(Q)
    max_jordan_assoc_err = 0.0
    for _ in range(30):
        ax, ay = rng.standard_normal(2)
        vx, vy = rng.standard_normal((2, inst.m))
        x, y = inst.D(ax, vx), inst.D(ay, vy)
        x2 = inst.Q(x @ x)
        lhs = inst.Q(0.5 * (inst.Q(0.5 * (x2 @ y + y @ x2)) @ x + x @ inst.Q(0.5 * (x2 @ y + y @ x2))))
        rhs = inst.Q(0.5 * (x2 @ inst.Q(0.5 * (y @ x + x @ y)) + inst.Q(0.5 * (y @ x + x @ y)) @ x2))
        max_jordan_assoc_err = max(max_jordan_assoc_err, op_norm(lhs - rhs))
    print(f"[Step 8] Exact Jordan identity for Q(x o y) on D(S_m): err={max_jordan_assoc_err:.2e}")
    assert max_jordan_assoc_err < 1e-11

    # 5 & 6. Test Effros-Stormer Lemma 1.2 & distance >= 1/3 on concrete positive unital projections E
    # Concrete E1 = F (rank 1)
    dist_F = op_norm(inst.Phi(x0) - inst.F(x0))
    # Concrete E2: project onto block 0's spin factor S_h (non-faithful! support projection e = diag(I_d, 0, ..., 0))
    def E_nonfaithful(B: np.ndarray) -> np.ndarray:
        B00 = B[: inst.d, : inst.d]
        a0 = np.trace(B00) / inst.d
        u0 = inst.u_j(0, B00)
        # Reconstruct block 0 as a0 I + gamma_0(u0), and map other blocks to a0 I (positive, unital, idempotent!)
        out = np.zeros((inst.N, inst.N), dtype=np.complex128)
        out[: inst.d, : inst.d] = a0 * Id + inst.gamma_j(0, u0)
        for j in range(1, inst.t):
            s = j * inst.d
            out[s : s + inst.d, s : s + inst.d] = a0 * Id
        return out

    # Verify E_nonfaithful is idempotent and check Lemma 1.2(2),(3) with e = diag(I_d, 0, ..., 0)
    e_supp = np.zeros((inst.N, inst.N), dtype=np.complex128)
    e_supp[: inst.d, : inst.d] = Id
    max_es_comm = 0.0
    max_es_hom = 0.0
    max_es_supp = 0.0
    for _ in range(15):
        A = rng.standard_normal((inst.N, inst.N)) + 1j * rng.standard_normal((inst.N, inst.N))
        B = rng.standard_normal((inst.N, inst.N)) + 1j * rng.standard_normal((inst.N, inst.N))
        H1 = 0.5 * (A + A.conj().T)
        H2 = 0.5 * (B + B.conj().T)
        r = E_nonfaithful(H1)
        s = E_nonfaithful(H2)
        assert op_norm(E_nonfaithful(r) - r) < 1e-13
        max_es_comm = max(max_es_comm, op_norm(e_supp @ r - r @ e_supp))
        max_es_supp = max(max_es_supp, op_norm(E_nonfaithful(H1) - E_nonfaithful(e_supp @ H1 @ e_supp)))
        rs_J = E_nonfaithful(0.5 * (r @ s + s @ r))
        ere = e_supp @ r @ e_supp
        ese = e_supp @ s @ e_supp
        max_es_hom = max(max_es_hom, op_norm(e_supp @ rs_J @ e_supp - 0.5 * (ere @ ese + ese @ ere)))
    # Distance ||Phi - E_nonfaithful|| tested on x0 (index 0 is DELETED in block 0, so E_nonfaithful(x0) = 0!)
    dist_E2 = op_norm(inst.Phi(x0) - E_nonfaithful(x0))
    print(
        f"[Step 5/6] Non-faithful E check (support rank {inst.d}): "
        f"Lemma 1.2(2) comm={max_es_comm:.2e}, (3) hom={max_es_hom:.2e}, "
        f"E(x)=E(exe) err={max_es_supp:.2e}; "
        f"||Phi-F||_sa>={dist_F:.4f}, ||Phi-E2||_sa>={dist_E2:.4f} (both >= 1/3)"
    )
    assert max(max_es_comm, max_es_hom, max_es_supp) < 1e-13
    assert dist_F >= 1.0 / 3 and dist_E2 >= 1.0 / 3

    # 7. Verify Step 7 joint eigenspace sign-flip mechanism on the h generators in C^d
    S_ops = [1j * inst.gammas[2 * l] @ inst.gammas[2 * l + 1] for l in range(inst.k)]
    max_S_herm = max(op_norm(S - S.conj().T) for S in S_ops)
    max_S_inv = max(op_norm(S @ S - Id) for S in S_ops)
    max_S_comm = max(
        (op_norm(S_ops[a] @ S_ops[b] - S_ops[b] @ S_ops[a]) for a in range(inst.k) for b in range(a + 1, inst.k)),
        default=0.0,
    )
    max_flip_err = 0.0
    for l in range(inst.k):
        g = inst.gammas[2 * l]  # gamma_{2l-1} in 1-indexed notation
        for lp in range(inst.k):
            sign = -1.0 if lp == l else 1.0
            max_flip_err = max(max_flip_err, op_norm(g @ S_ops[lp] @ g - sign * S_ops[lp]))
    # Check dimensions of all 2^k joint eigenspaces directly via projectors
    # Projectors onto +1/-1 eigenspaces of S_l are (I +/- S_l)/2
    # Trace of product_{l} (I + eps_l S_l)/2 is dim V_eps!
    # Check all 2^k signs (2^6 = 64 for t=3, 2^2 = 4 for t=2)
    dims = []
    for mask in range(1 << inst.k):
        P_joint = Id.copy()
        for l in range(inst.k):
            eps = 1.0 if ((mask >> l) & 1) else -1.0
            P_joint = P_joint @ (0.5 * (Id + eps * S_ops[l]))
        dims.append(int(round(np.trace(P_joint).real)))
    print(
        f"[Step 7] Joint involutions i*gamma_{{2l-1}}*gamma_{{2l}} (k={inst.k}): "
        f"herm={max_S_herm:.2e}, inv={max_S_inv:.2e}, comm={max_S_comm:.2e}, "
        f"flip_err={max_flip_err:.2e}; all {len(dims)} joint eigenspace dims: min={min(dims)}, max={max(dims)}"
    )
    assert max(max_S_herm, max_S_inv, max_S_comm, max_flip_err) < 1e-13
    assert min(dims) == 1 and max(dims) == 1

    # Full superoperator spectrum and Choi matrix check for t=2 (N=8, N^2=64)
    if t == 2:
        N = inst.N
        M_Phi = np.zeros((N * N, N * N), dtype=np.complex128)
        M_Q = np.zeros((N * N, N * N), dtype=np.complex128)
        choi = np.zeros((N * N, N * N), dtype=np.complex128)
        for r in range(N):
            for col in range(N):
                E_rc = np.zeros((N, N), dtype=np.complex128)
                E_rc[r, col] = 1.0
                Phi_rc = inst.Phi(E_rc)
                Q_rc = inst.Q(E_rc)
                M_Phi[:, r * N + col] = Phi_rc.ravel()
                M_Q[:, r * N + col] = Q_rc.ravel()
                choi += np.kron(E_rc, Phi_rc)
        eigs_Phi = np.linalg.eigvals(M_Phi)
        eigs_real_sorted = np.sort(eigs_Phi.real)[::-1]
        max_imag = np.max(np.abs(eigs_Phi.imag))
        n_1 = int(np.sum(np.abs(eigs_real_sorted - 1.0) < 1e-10))
        n_c = int(np.sum(np.abs(eigs_real_sorted - inst.c) < 1e-10))
        n_0 = int(np.sum(np.abs(eigs_real_sorted) < 1e-10))
        # Check diagonalizability: (M_Phi)(M_Phi - c I)(M_Phi - I) = 0
        minpoly_err = op_norm(M_Phi @ (M_Phi - inst.c * np.eye(N * N)) @ (M_Phi - np.eye(N * N)))
        choi_eigs = np.linalg.eigvalsh(choi)
        print(
            f"[t=2 full superop] max|Im(eig)|={max_imag:.2e}; "
            f"mult(1)={n_1}, mult(c)={n_c} (expected m={inst.m}), mult(0)={n_0}; "
            f"minpoly err={minpoly_err:.2e}; Choi min_eig={choi_eigs[0]:.4f} (<0 => NOT CP!)"
        )
        assert max_imag < 1e-12 and n_1 == 1 and n_c == inst.m and n_0 == N * N - inst.m - 1
        assert minpoly_err < 1e-12
        # Also verify Q = (M_Phi - 0) spectral projector via polynomial:
        # On {0, c, 1}, p(x) = x(x - c)/(1 - c) + x(x - 1)/(c(c - 1))? Actually p(0)=0, p(c)=1, p(1)=1:
        # p(x) = x(1 + c - x) / c
        M_Q_poly = M_Phi @ ((1.0 + inst.c) * np.eye(N * N) - M_Phi) / inst.c
        poly_Q_err = op_norm(M_Q - M_Q_poly)
        print(f"[t=2 full superop] Q == spectral projection p(Phi) err={poly_Q_err:.2e}")
        assert poly_Q_err < 1e-12


def adversarial_complex_norm_search(t: int, seed: int = 123):
    """Try to maximize ||(Phi - F)(X)|| / ||X|| over general complex matrices X in M_N.

    Since Phi - F only depends on the diagonal blocks and maps X -> D(0, u(X)),
    we can optimize over block-diagonal complex matrices (d x d per block) via
    alternating maximization (power-like iteration on the unit ball of M_d^t).
    """
    rng = np.random.default_rng(seed)
    inst = SpinObstructionInstance(t)

    # Note: (Phi - F)(X) = D(0, v) where v = (1/t) sum_j u_j(X_{jj}) in C^m.
    # For a fixed complex unit vector w in C^m (or test left/right singular vectors in M_d),
    # maximize ||D(0, v)|| over ||X_{jj}|| <= 1.
    # Let's maximize Re <xi_j0, gamma_{j0}(v) eta_j0> for unit vectors xi, eta in C^d and some block j0!
    # Wait: that's linear in X_{jj}! For fixed j0 and unit vectors xi, eta in C^d:
    # f(X) = Re <xi, gamma_{j0}(v(X)) eta>
    #      = (1/t) sum_j Re Tr( X_{jj} * G_j ),
    # where G_j = (1/d) sum_{i in K_j cap K_{j0}} (<xi, gamma_{j0,i} eta>)^* gamma_{j,i} ... wait:
    # Let c_i = <xi, gamma_{j0,i} eta> in C for i in K_{j0}.
    # Then <xi, gamma_{j0}(v) eta> = sum_{i in K_{j0}} v_i c_i
    #      = (1/t) sum_j sum_{i in K_j cap K_{j0}} c_i Tr(X_{jj} gamma_{j,i}) / d
    #      = (1/t) sum_j Tr( X_{jj} M_j ), where M_j = (1/d) sum_{i in K_j cap K_{j0}} c_i gamma_{j,i}!
    # The maximum of Re Tr(X_{jj} M_j) over ||X_{jj}|| <= 1 is the trace norm ||M_j||_1!
    # Achieved by X_{jj} = V_j U_j^* from SVD M_j = U_j Sigma_j V_j^* (a unitary!).
    best_val = 0.0
    best_herm_val = 0.0
    for trial in range(40):
        j0 = trial % inst.t
        xi = rng.standard_normal(inst.d) + 1j * rng.standard_normal(inst.d)
        xi /= np.linalg.norm(xi)
        eta = rng.standard_normal(inst.d) + 1j * rng.standard_normal(inst.d)
        eta /= np.linalg.norm(eta)
        for _ in range(15):
            # Given xi, eta on block j0, find optimal unitary X_{jj} for each block j
            c_vec = {}
            for idx, g in inst.block_gammas[j0].items():
                c_vec[idx] = np.vdot(xi, g @ eta)
            X_blocks = []
            for j in range(inst.t):
                M_j = np.zeros((inst.d, inst.d), dtype=np.complex128)
                for idx, g in inst.block_gammas[j].items():
                    if idx in c_vec:
                        M_j += (c_vec[idx] / inst.d) * g
                U_svd, _, Vh_svd = np.linalg.svd(M_j)
                # Maximize Re Tr(X_j M_j) -> X_j = V_svd U_svd^* = (U_svd Vh_svd)^*
                X_j = (U_svd @ Vh_svd).conj().T
                X_blocks.append(X_j)
            _, v = inst.U_blocks(X_blocks)
            out_blk = inst.gamma_j(j0, v)
            U_o, s_o, Vh_o = np.linalg.svd(out_blk)
            val = float(s_o[0])
            best_val = max(best_val, val)
            xi = U_o[:, 0]
            eta = Vh_o[0, :].conj()
            # Also check Hermitian projection
            H_blocks = [0.5 * (X_j + X_j.conj().T) for X_j in X_blocks]
            H_norm = max(op_norm(H_j) for H_j in H_blocks)
            if H_norm > 1e-12:
                _, vh = inst.U_blocks([H_j / H_norm for H_j in H_blocks])
                best_herm_val = max(
                    best_herm_val,
                    max(op_norm(inst.gamma_j(j, vh)) for j in range(inst.t)),
                )
    print(
        f"[Adversarial norm search t={t}] "
        f"max ||(Phi-F)(X)||/||X|| (complex) = {best_val:.6f} (bound <= 2.0), "
        f"=> ||Phi^2-Phi|| >= {best_val/inst.t:.6f} (bound <= {2/inst.t:.6f}); "
        f"Hermitian max ||Phi-F||_sa = {best_herm_val:.6f} (c={inst.c:.6f})"
    )


if __name__ == "__main__":
    verify_instance(2, seed=2026)
    verify_instance(3, seed=2026)
    adversarial_complex_norm_search(2, seed=99)
    adversarial_complex_norm_search(3, seed=99)
    print("\nALL INDEPENDENT CHECKS PASSED.")

"""End-to-end numerical test of the encoder (4) and decoder (3) of t3-linear-general.

Ambient space H = direct sum over blocks of C^{2 r_i}.  A block of type 'C' realises H_r(C) as
x (x) 1_2; a block of type 'H' realises H_r(H) by the standard 2x2 complex embedding chi.  In both
cases an F-matrix entry is a 2x2 complex block, so all model computations are done directly inside
B(H) (this is a unital special realisation of J = sum of blocks).

E0 = exact positive unital projection of B(H)_sa onto J (pinch to blocks; partial trace for 'C',
(X + Jq X^T Jq^*)/2 for 'H').  Phi = (1-a) E0 + a Psi with Psi a generic positive unital map that
is not completely positive (half transpose-conjugation, half measure-and-prepare).  P = spectral
idempotent of Phi (matrix sign function), R = P(B(H)_sa), v = P o twist restricted to J, T = v^{-1}P.

Everything is represented by real matrices in an orthonormal basis of the hermitian matrices.
"""
import sys
import numpy as np
import scipy.linalg as sla

rng = np.random.default_rng(int(sys.argv[1]) if len(sys.argv) > 1 else 1)

I2 = np.eye(2, dtype=complex)
QI = np.array([[1j, 0], [0, -1j]])
QJ = np.array([[0, 1], [-1, 0]], dtype=complex)
QK = np.array([[0, 1j], [1j, 0]])
UNITS = {'C': [I2, 1j * I2], 'H': [I2, QI, QJ, QK]}


def herm_basis(n):
    B = []
    for i in range(n):
        m = np.zeros((n, n), dtype=complex); m[i, i] = 1; B.append(m)
    for i in range(n):
        for j in range(i + 1, n):
            m = np.zeros((n, n), dtype=complex); m[i, j] = m[j, i] = 1 / np.sqrt(2); B.append(m)
            m = np.zeros((n, n), dtype=complex); m[i, j] = -1j / np.sqrt(2); m[j, i] = 1j / np.sqrt(2); B.append(m)
    return np.array(B)


class Setup:
    def __init__(self, blocks, a, h=0.0):
        self.blocks = blocks
        self.off = np.cumsum([0] + [2 * r for _, r in blocks])
        self.n = n = int(self.off[-1])
        self.B = herm_basis(n)                       # (n^2, n, n)
        self.Bflat = self.B.reshape(n * n, n * n)
        self.a = a
        # --- maps as real matrices on hermitian coordinates
        E0 = self.matrix_of(self.E0_apply)
        W = sla.expm(1j * self._randherm(n))
        nk = n + 3
        G = rng.normal(size=(nk, n, n)) + 1j * rng.normal(size=(nk, n, n))
        Fk = np.einsum('kij,klj->kil', G, G.conj())
        S = Fk.sum(0); Sih = sla.fractional_matrix_power(S, -0.5)
        Fk = np.einsum('ij,kjl,lm->kim', Sih, Fk, Sih)          # POVM
        rk = []
        for _ in range(nk):
            g = rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n)); g = g @ g.conj().T
            rk.append(g / np.trace(g).real)
        rk = np.array(rk)

        def Psi(X):
            return 0.5 * W @ X.T @ W.conj().T + 0.5 * np.einsum('k,kij->ij', np.einsum('kij,ji->k', rk, X), Fk)
        self.Psi = self.matrix_of(Psi)
        self.E0 = E0
        self.Phi = (1 - a) * E0 + a * self.Psi
        Id = np.eye(n * n)
        sg = sla.signm(2 * self.Phi - Id).real
        self.P = 0.5 * (Id + sg)
        assert np.linalg.norm(self.P @ self.P - self.P) < 1e-8
        # --- model J = range(E0), orthonormal basis in hermitian coordinates
        U, s, _ = np.linalg.svd(E0)
        self.dJ = dJ = int((s > 0.5).sum())
        self.QJ = U[:, :dJ]                          # (n^2, dJ): J-coords -> herm coords
        assert np.allclose(E0 @ self.QJ, self.QJ)
        # twist: unital near-identity perturbation of J, (1+h) id - h Ad_S with S a symmetry of J
        if h > 0:
            sgn = []
            for (F, r) in blocks:
                d = np.ones(r); d[: r // 2] = -1
                sgn.append(np.kron(rng.permutation(d), np.ones(2)))
            Sg = np.diag(np.concatenate(sgn)).astype(complex)
            tw = (1 + h) * Id - h * self.matrix_of(lambda X: Sg @ X @ Sg)
        else:
            tw = Id
        self.V = self.P @ tw @ self.QJ               # v : J -> B(H)_sa   (n^2 x dJ)
        assert np.linalg.matrix_rank(self.P, tol=1e-6) == dJ
        self.Vinv = np.linalg.pinv(self.V)
        self.T = self.Vinv @ self.P                  # T = v^{-1} P      (dJ x n^2)
        assert np.allclose(self.T @ self.V, np.eye(dJ), atol=1e-8)
        assert np.allclose(self.V @ self.T, self.P, atol=1e-8)

    @staticmethod
    def _randherm(n):
        g = rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))
        return (g + g.conj().T) / 2

    # hermitian matrix <-> coordinates
    def co(self, X):
        return np.einsum('tij,ji->t', self.B, X).real

    def un(self, c):
        return np.einsum('t,tij->ij', c, self.B)

    def matrix_of(self, f):
        n = self.n
        M = np.zeros((n * n, n * n))
        for t in range(n * n):
            M[:, t] = self.co(f(self.B[t]))
        return M

    def E0_apply(self, X):
        n = self.n
        out = np.zeros((n, n), dtype=complex)
        for (F, r), o in zip(self.blocks, self.off[:-1]):
            Xb = X[o:o + 2 * r, o:o + 2 * r]
            if F == 'C':
                Y = Xb.reshape(r, 2, r, 2)
                pt = (Y[:, 0, :, 0] + Y[:, 1, :, 1]) / 2
                out[o:o + 2 * r, o:o + 2 * r] = np.kron(pt, I2)
            else:
                Jb = np.kron(np.eye(r), QJ)
                out[o:o + 2 * r, o:o + 2 * r] = (Xb + Jb @ Xb.conj() @ Jb.conj().T) / 2
        return out

    # v and T on matrices
    def v(self, x):            # x in J as n x n matrix
        return self.un(self.V @ (self.QJ.T @ self.co(x)))

    def phi(self, X):
        return self.un(self.Phi @ self.co(X))


def opnorm(X):
    return np.abs(np.linalg.eigvalsh((X + X.conj().T) / 2)).max()


def sgn_mat(X):
    w, U = np.linalg.eigh((X + X.conj().T) / 2)
    return (U * np.where(w >= 0, 1.0, -1.0)) @ U.conj().T


def norm_est(S, M, dom, cod, tries=6, iters=40):
    """Lower bound (local maxima) of the norm of M between operator norms on hermitian matrices.
    dom / cod are 'H' (ambient hermitian coords) or 'J' (J coords)."""
    def to_mat(c, sp):
        return S.un(c) if sp == 'H' else S.un(S.QJ @ c)

    def to_co(X, sp):
        return S.co(X) if sp == 'H' else S.QJ.T @ S.co(X)
    best = 0.0
    nd = M.shape[1]
    for _ in range(tries):
        x = to_co(sgn_mat(to_mat(rng.normal(size=nd), dom)), dom)
        val = 0
        for _ in range(iters):
            Y = to_mat(M @ x, cod)
            w, U = np.linalg.eigh(Y)
            k = np.argmax(np.abs(w))
            newval = abs(w[k])
            psi = U[:, k]
            g = np.sign(w[k]) * to_co(np.outer(psi, psi.conj()), cod)
            x = to_co(sgn_mat(to_mat(M.T @ g, dom)), dom)
            if newval <= val * (1 + 1e-12):
                val = max(val, newval)
                break
            val = newval
        best = max(best, val)
    return best


def delta_est(S, tries=60):
    """Sampled lower bound for the delta of v (norm distortion and product defect)."""
    worst = 0.0
    n = S.n
    for _ in range(tries):
        x = sgn_mat(S.un(S.QJ @ rng.normal(size=S.dJ)))
        y = sgn_mat(S.un(S.QJ @ rng.normal(size=S.dJ)))
        vx, vy = S.v(x), S.v(y)
        worst = max(worst, abs(opnorm(vx) - 1))
        jp = (vx @ vy + vy @ vx) / 2
        pd = S.un(S.P @ S.co(jp)) - S.v((x @ y + y @ x) / 2)
        worst = max(worst, opnorm(pd))
    return worst


def build_block_maps(S, bi, delta):
    """Encoder D_i (formula (4)) and decoder W_i (formula (3)) for block bi (rank >= 3)."""
    F, r = S.blocks[bi]
    o = int(S.off[bi]); n = S.n
    units = UNITS[F]; d = len(units)
    parts = np.array_split(np.arange(r), 3)
    assert all(len(p) >= r // 3 for p in parts)
    Id = np.eye(n, dtype=complex)

    def emb(Mb):                       # block-supported 2r x 2r' -> placed in ambient rows
        out = np.zeros((n, Mb.shape[1]), dtype=complex); out[o:o + 2 * r, :] = Mb; return out

    Pj = []
    for p in parts:
        dd = np.zeros(r); dd[p] = 1
        full = np.zeros(n); full[o:o + 2 * r] = np.kron(dd, np.ones(2))
        Pj.append(np.diag(full).astype(complex))
    b = -Pj[0] + Pj[2]
    vb = S.v(b)
    p1 = vb @ (vb - Id) / 2; p2 = Id - vb @ vb; p3 = vb @ (vb + Id) / 2
    pv = [p1, p2, p3]
    # exact model check: p_j(b) = P_j on the block
    assert np.allclose((b @ (b - Id) / 2), Pj[0]) and np.allclose((b @ (b + Id) / 2), Pj[2])

    def Vj(m):
        out = []
        for p in parts:
            M = np.zeros((r, m)); M[p[:m], np.arange(m)] = 1
            out.append(emb(np.kron(M, I2)))
        return out                      # each n x 2m

    def Lmat(C, Vs):                    # C : n x 2m (rows supported on the block)
        return np.sqrt(3) * sum(Pj[j] @ C @ Vs[(j + 1) % 3].conj().T for j in range(3))

    def Zhat(C, Vs):
        L = Lmat(C, Vs); A = L + L.conj().T
        vA = S.v(A)
        return sum(pv[j] @ vA @ pv[(j + 1) % 3] for j in range(3)), L

    # real basis of F^r : eps_a = e_k g   (as n x 2 matrices)
    eps = []
    for k in range(r):
        ek = np.zeros((r, 1)); ek[k, 0] = 1
        for g in units:
            eps.append(emb(np.kron(ek, g)))
    nr = len(eps)                       # d * r

    def inner(u, w):                    # real inner product on F^r
        return np.trace(u.conj().T @ w).real / 2

    # ---------------- decoder, m = 1
    Vs1 = Vj(1)
    e = sum(Vs1) / np.sqrt(3)           # n x 2, the anchor vector e (x) 1_2
    G = []
    for a_ in range(nr):
        Zh, L = Zhat(eps[a_], Vs1)
        assert np.allclose(L @ e, eps[a_])          # L e = u
        G.append(Zh)
    G = np.array(G)
    rho_f = e @ e.conj().T / 2          # f(y) = Tr(rho_f y) = e^* y_i e
    fJ = S.QJ.T @ S.co(rho_f)
    Y = S.un(S.T.T @ fJ)                # density of f T
    w, U = np.linalg.eigh(Y)
    Yp = (U * np.clip(w, 0, None)) @ U.conj().T
    sigma = Yp / np.trace(Yp).real
    tn_gap = np.abs(np.linalg.eigvalsh(sigma - Y)).sum()
    omega = S.un(S.Phi.T @ S.co(sigma))  # Phi^dagger(sigma)
    # S_t[a,a'] = Re Tr( B_t G_a' omega G_a^* )
    GO = np.einsum('aij,jk->aik', G, omega)                    # G_a' omega
    Bten = np.einsum('bik,ajk->abij', GO, G.conj())            # [a, a'] = G_a' omega G_a^*
    St = np.einsum('tji,abij->tab', S.B, Bten).real            # Tr(B_t Bten) = sum B_ji Bten_ij
    St = (St + St.transpose(0, 2, 1)) / 2
    # group average over right multiplication by units
    grp = units + [-g for g in units]
    Savg = np.zeros_like(St)
    for hq in grp:
        Rh = np.zeros((nr, nr))
        for a_ in range(nr):
            ua = eps[a_] @ hq
            for a2 in range(nr):
                Rh[a2, a_] = inner(eps[a2], ua)
        Savg += np.einsum('ca,tcd,db->tab', Rh, St, Rh)
    Savg /= len(grp)
    # hermitian F-matrix:  W e_k' = sum_{k,g} S[(k,g),(k',1)] e_k g
    Wm = np.zeros((S.dJ, n * n))
    for t in range(n * n):
        Wt = np.zeros((n, n), dtype=complex)
        for kp in range(r):
            col = sum(Savg[t, a_, kp * d] * eps[a_] for a_ in range(nr))     # n x 2
            Wt[:, o + 2 * kp:o + 2 * kp + 2] = col
        # consistency: Wt is hermitian and in J
        Wm[:, t] = S.QJ.T @ S.co((Wt + Wt.conj().T) / 2)
        if t % 37 == 0:
            assert np.allclose(Wt, Wt.conj().T, atol=1e-9)
            assert np.allclose(S.E0_apply(Wt), Wt, atol=1e-9)
    # ---------------- encoder, m = floor(r/3)
    m = r // 3
    alpha = m / r
    Vsm = Vj(m)
    Vfull = sum(Vsm) / np.sqrt(3)
    q = Vfull @ Vfull.conj().T
    Mid = S.v(q) + (delta / 2) * Id
    mid_min = np.linalg.eigvalsh(Mid).min()
    vq_min = np.linalg.eigvalsh(S.v(q)).min()
    Kt = np.zeros((nr, nr, n, n), dtype=complex)
    for c in range(m):
        ec = np.zeros((1, m)); ec[0, c] = 1
        Fc = []
        for a_ in range(nr):
            C = eps[a_] @ np.kron(ec, I2)            # n x 2m : (e_k g) e_c^T
            Zh, L = Zhat(C, Vsm)
            if c == 0 and a_ < 3:
                assert np.allclose(L @ Vfull, C)
            Fc.append(Zh)
        Fc = np.array(Fc)
        Kt += np.einsum('aij,jk,blk->abil', Fc, Mid, Fc.conj())
    # D(x) = (alpha d r)^{-1} Phi( sum_{a,a'} (x_R)_{aa'} K[a,a'] )
    Dm = np.zeros((n * n, S.dJ))
    epsarr = np.array(eps)
    for t in range(S.dJ):
        x = S.un(S.QJ[:, t])
        xe = np.einsum('ij,ajk->aik', x, epsarr)
        xR = np.einsum('aji,bjk->abik', epsarr.conj(), xe)
        xR = (xR[:, :, 0, 0] + xR[:, :, 1, 1]).real / 2          # <eps_a, x eps_b>
        Xs = np.einsum('ab,abij->ij', xR, Kt) / (alpha * d * r)
        Dm[:, t] = S.Phi @ S.co((Xs + Xs.conj().T) / 2)
    info = dict(tn_gap=tn_gap, mid_min=mid_min, vq_min=vq_min, alpha=alpha, m=m)
    return Dm, Wm, info


def block_proj(S, bi):
    """pi_i on J coordinates and extension-by-zero."""
    n = S.n; o = int(S.off[bi]); r = S.blocks[bi][1]
    mask = np.zeros((n, n)); mask[o:o + 2 * r, o:o + 2 * r] = 1
    Pim = S.QJ.T @ S.matrix_of(lambda X: X * mask) @ S.QJ
    return Pim


def run(blocks, a, h=0.0, verbose=True):
    S = Setup(blocks, a, h)
    n = S.n
    Id = np.eye(n * n)
    eta_lb = norm_est(S, S.Phi @ S.Phi - S.Phi, 'H', 'H')
    rho_lb = norm_est(S, S.P - S.Phi, 'H', 'H')
    dl = delta_est(S)
    delta = 3 * dl + 1e-15               # generous: sampled lower bound times three
    s = eta_lb + rho_lb + delta
    out = dict(n=n, a=a, eta=eta_lb, rho=rho_lb, delta=delta, s=s)
    Dp = np.zeros((n * n, S.dJ)); Tp = np.zeros((S.dJ, n * n))
    encs, decs, wv = [], [], []
    for bi in range(len(blocks)):
        Dm, Wm, info = build_block_maps(S, bi, delta)
        Pim = block_proj(S, bi)
        # local errors
        enc = norm_est(S, (Dm - S.V) @ Pim, 'J', 'H')          # ||D_i - v_i||
        wvp = norm_est(S, Wm @ S.V - Pim, 'J', 'J')            # ||W_i v - pi_i||
        dec = norm_est(S, Wm @ S.Phi - Pim @ S.T, 'H', 'J')    # ||T_i - pi_i T||
        encs.append(enc / s); decs.append(dec / s); wv.append(wvp / s)
        Ei = S.v(S.un(S.QJ @ (Pim @ (S.QJ.T @ S.co(np.eye(n, dtype=complex))))))
        sand = S.matrix_of(lambda X: Ei @ X @ Ei)
        Dp += S.Phi @ sand @ Dm @ Pim
        Tp += Pim @ Wm @ S.Phi
        out[f'blk{bi}'] = info
    out['enc/s'] = encs; out['dec/s'] = decs; out['Wv-pi/s'] = wv
    out['D\'-v /s'] = norm_est(S, Dp - S.V, 'J', 'H') / s
    out['T\'-T /s'] = norm_est(S, Tp - S.T, 'H', 'J') / s
    # normalisation
    one = np.eye(n, dtype=complex)
    oneJ = S.QJ.T @ S.co(one)
    g = S.un(Dp @ oneJ); gi = sla.fractional_matrix_power(g, -0.5)
    Delta = S.matrix_of(lambda X: gi @ X @ gi) @ Dp
    gJ = S.un(S.QJ @ (Tp @ S.co(one))); gJi = sla.fractional_matrix_power(gJ, -0.5)
    Ups = S.QJ.T @ S.matrix_of(lambda X: gJi @ X @ gJi) @ S.QJ @ Tp
    out['unit_err'] = (opnorm(S.un(Delta @ oneJ) - one), opnorm(S.un(S.QJ @ (Ups @ S.co(one))) - one))
    eJ = norm_est(S, Ups @ Delta - np.eye(S.dJ), 'J', 'J')
    eH = norm_est(S, Delta @ Ups - S.Phi, 'H', 'H')
    out['e_J/s'] = eJ / s; out['e_H/s'] = eH / s
    out['e_J/defect'] = eJ / eta_lb; out['e_H/defect'] = eH / eta_lb
    # product error on random symmetries
    ep = 0
    for _ in range(40):
        x = sgn_mat(S.un(S.QJ @ rng.normal(size=S.dJ))); y = sgn_mat(S.un(S.QJ @ rng.normal(size=S.dJ)))
        dx = S.un(Delta @ (S.QJ.T @ S.co(x))); dy = S.un(Delta @ (S.QJ.T @ S.co(y)))
        z = S.un(S.QJ @ (Ups @ S.co((dx @ dy + dy @ dx) / 2))) - (x @ y + y @ x) / 2
        ep = max(ep, opnorm(z))
    out['e_prod/s'] = ep / s
    # positivity on random rank-one projections (extreme rays), ambient and model
    mn_D = mn_U = np.inf
    for _ in range(300):
        psi = rng.normal(size=n) + 1j * rng.normal(size=n); psi /= np.linalg.norm(psi)
        Xp = np.outer(psi, psi.conj())
        mn_U = min(mn_U, np.linalg.eigvalsh(S.un(S.QJ @ (Ups @ S.co(Xp)))).min())
        # a positive element of J: E0 of a projection has rank > 1; use a minimal one instead:
        xJ = S.E0_apply(Xp)
        w, U = np.linalg.eigh(xJ)
        top = U[:, w > w.max() - 1e-9]
        xmin = top @ top.conj().T                    # minimal idempotent of a block (rank 2 in H)
        mn_D = min(mn_D, np.linalg.eigvalsh(S.un(Delta @ (S.QJ.T @ S.co(xmin)))).min())
    out['min_eig_Delta'] = mn_D; out['min_eig_Upsilon'] = mn_U
    if verbose:
        for k, val in out.items():
            print(f"   {k}: {val}")
    return out


if __name__ == "__main__":
    np.set_printoptions(precision=3, suppress=False)
    cases = [
        ([('C', 3)], 1e-3, 0.0), ([('C', 3)], 1e-3, 1e-3),
        ([('H', 3)], 1e-3, 0.0), ([('H', 3)], 1e-3, 1e-3),
    ]
    for blocks, a, h in cases:
        print(blocks, 'a=', a, 'h=', h)
        run(blocks, a, h)

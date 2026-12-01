"""Numerical verification of N2 error reduction primitives:
1. Two-step Commutative Error Reduction (N2.4) on genuinely non-Jordan eps-JB algebras.
2. Bijective (adjoint-module) Spin-Factor Error Reduction on V_d (d up to 25), universal in d.
3. Stage 3 Cross-Block Decoupling w_cross on direct sums of matrix/scalar blocks.
4. Universal Jordan operator identity (heartsuit) used in N2.4.
"""
import numpy as np


def verify_heartsuit():
    rng = np.random.default_rng(42)
    n = 5
    A = rng.standard_normal((n, n)); A = 0.5 * (A + A.T)
    B = rng.standard_normal((n, n)); B = 0.5 * (B + B.T)
    Z = rng.standard_normal((n, n)); Z = 0.5 * (Z + Z.T)
    j = lambda x, y: 0.5 * (x @ y + y @ x)
    U = lambda x, z: 2 * j(x, j(x, z)) - j(j(x, x), z)
    commL = lambda x, y, z: j(x, j(y, z)) - j(y, j(x, z))
    lhs = U(A, U(B, Z)) + U(B, U(A, Z)) - 2 * U(j(A, B), Z)
    elem = 2 * j(j(A, B), j(A, B)) - U(A, j(B, B)) - U(B, j(A, A))
    rhs = 4 * commL(A, B, commL(A, B, Z)) - j(elem, Z)
    print(f"[heartsuit] residual on M_5(R)_sa: {np.linalg.norm(lhs - rhs):.3e}")


def test_two_step_commutative(m, eps, init_delta=0.05, seed=7):
    rng = np.random.default_rng(seed + m)
    W1 = rng.standard_normal((m, m)); W1 = 0.5 * (W1 + W1.T); W1 /= np.linalg.norm(W1, 2)
    W2 = rng.standard_normal((m, m)); W2 = 0.5 * (W2 + W2.T); W2 /= np.linalg.norm(W2, 2)
    I = np.eye(m)

    def prod(A, B):
        A0 = A - (np.trace(A) / m) * I
        B0 = B - (np.trace(B) / m) * I
        pert = 0.5 * (W1 @ A0 @ W2 @ B0 + B0 @ W2 @ A0 @ W1)
        pert = 0.5 * (pert + pert.T)
        return 0.5 * (A @ B + B @ A) + eps * pert

    def U_op(a, z):
        return 2.0 * prod(a, prod(a, z)) - prod(prod(a, a), z)

    v_basis = np.zeros((m, m, m))
    for i in range(m):
        v_basis[i, i, i] = 1.0
    noise = rng.standard_normal((m, m, m))
    noise = 0.5 * (noise + noise.transpose(0, 2, 1))
    noise -= noise.mean(axis=0, keepdims=True)
    signs_test = rng.choice([-1.0, 1.0], size=(60, m))
    max_n = max(np.linalg.norm(np.tensordot(s, noise, axes=1), 2) for s in signs_test)
    v_basis += (init_delta / max_n) * noise

    eval_v = lambda vb, x: np.tensordot(x, vb, axes=1)
    all_s = np.array(np.meshgrid(*[[-1.0, 1.0]] * m)).T.reshape(-1, m)
    N = len(all_s)

    def defect_est(vb):
        mx = 0.0
        for _ in range(80):
            x = rng.choice([-1.0, 1.0], size=m)
            y = rng.choice([-1.0, 1.0], size=m)
            mx = max(mx, np.linalg.norm(prod(eval_v(vb, x), eval_v(vb, y)) - eval_v(vb, x * y), 2))
        return mx

    def one_round(vb):
        v1 = np.zeros_like(vb)
        for t in all_s:
            vt = eval_v(vb, t)
            vtil = vt - 0.5 * prod(vt, prod(vt, vt) - I)
            for i in range(m):
                v1[i] += U_op(vtil, vb[i])
        v1 /= N
        w2 = np.zeros_like(vb)
        u = np.zeros_like(vb)
        u1 = np.zeros((m, m))
        for s in all_s:
            vs = eval_v(v1, s)
            u1 += prod(vs, vs) - I
            for i in range(m):
                g_si = prod(vs, v1[i]) - s[i] * v1[i]
                w2[i] += prod(vs, g_si)
                u[i] += s[i] * g_si
        w2 /= N; u /= N; u1 /= N
        v2 = np.array([v1[i] - 0.5 * (w2[i] - u[i] + prod(v1[i], u1)) for i in range(m)])
        return v1, v2

    d0 = defect_est(v_basis)
    _, v2 = one_round(v_basis)
    d2 = defect_est(v2)
    _, v3 = one_round(v2)
    d3 = defect_est(v3)
    print(f"[N2.4] m={m}, eps={eps:.1e}: {d0:.3e} -> {d2:.3e} -> {d3:.3e}")


def test_spin_bijective(d, eps=0.0, init_delta=0.05, seed=123):
    rng = np.random.default_rng(seed + d)
    u = rng.standard_normal(d); u /= np.linalg.norm(u)
    v = rng.standard_normal(d); v /= np.linalg.norm(v)
    wv = rng.standard_normal(d); wv /= np.linalg.norm(wv)
    j_ex = lambda x, y: (x[0] * y[0] + float(np.dot(x[1], y[1])), x[0] * y[1] + y[0] * x[1])
    norm_V = lambda x: abs(x[0]) + float(np.linalg.norm(x[1]))

    def prod(x, y):
        s, vec = j_ex(x, y)
        if eps > 0:
            vec = vec + 0.5 * eps * (np.dot(u, x[1]) * np.dot(v, y[1]) + np.dot(u, y[1]) * np.dot(v, x[1])) * wv
        return (s, vec)

    phi = rng.standard_normal(d); phi = init_delta * phi / np.linalg.norm(phi)
    M0 = rng.standard_normal((d, d)); M0 = init_delta * M0 / np.linalg.norm(M0, 2)
    A = np.eye(d) + M0

    apply_v = lambda p, A_, x: (x[0] + float(np.dot(p, x[1])), A_ @ x[1])
    def apply_vinv(p, A_, y):
        xi = np.linalg.solve(A_, y[1])
        return (y[0] - float(np.dot(p, xi)), xi)
    def g_map(p, A_, x, y):
        res = apply_vinv(p, A_, prod(apply_v(p, A_, x), apply_v(p, A_, y)))
        ex = j_ex(x, y)
        return (res[0] - ex[0], res[1] - ex[1])

    def defect_est(p, A_):
        mx = 0.0
        for _ in range(100):
            r1 = rng.uniform(-0.5, 0.5); v1 = rng.standard_normal(d); v1 *= (1 - abs(r1)) / np.linalg.norm(v1)
            r2 = rng.uniform(-0.5, 0.5); v2 = rng.standard_normal(d); v2 *= (1 - abs(r2)) / np.linalg.norm(v2)
            mx = max(mx, norm_V(g_map(p, A_, (r1, v1), (r2, v2))))
        return mx

    def one_step(p, A_):
        e1 = np.zeros(d); e1[0] = 1.0
        e2 = np.zeros(d); e2[1] = 1.0
        phi_c = np.zeros(d)
        c_e2 = float(np.dot(g_map(p, A_, (0.0, e2), (0.0, e1))[1], e1))
        for i in range(d):
            ei = np.zeros(d); ei[i] = 1.0
            phi_c[i] = c_e2 if i == 1 else float(np.dot(g_map(p, A_, (0.0, ei), (0.0, e2))[1], e2))
        alpha = np.zeros((d, d))
        for i in range(d):
            ei = np.zeros(d); ei[i] = 1.0
            for j in range(i, d):
                ej = np.zeros(d); ej[j] = 1.0
                alpha[i, j] = alpha[j, i] = g_map(p, A_, (0.0, ei), (0.0, ej))[0]
        T_c = 0.5 * alpha
        return p @ (np.eye(d) - T_c) - phi_c, A_ @ (np.eye(d) - T_c)

    d0 = defect_est(phi, A)
    phi, A = one_step(phi, A); d1 = defect_est(phi, A)
    phi, A = one_step(phi, A); d2 = defect_est(phi, A)
    phi, A = one_step(phi, A); d3 = defect_est(phi, A)
    print(f"[V_{d:2d} bijective] eps={eps:.1e}: {d0:.3e} -> {d1:.3e} -> {d2:.3e} -> {d3:.3e}")


def test_stage3_decoupling(seed=123):
    rng = np.random.default_rng(seed)
    blocks = [2, 3, 2, 1]
    dims = [b * (b + 1) // 2 for b in blocks]
    D = sum(dims)
    offsets = np.cumsum([0] + dims)
    sym_idx = lambda b: [(i, j) for i in range(b) for j in range(i, b)]

    def vec_to_blocks(v):
        out = []
        for k, b in enumerate(blocks):
            M = np.zeros((b, b))
            seg = v[offsets[k]:offsets[k + 1]]
            for idx, (i, j) in enumerate(sym_idx(b)):
                M[i, j] = M[j, i] = seg[idx]
            out.append(M)
        return out

    def blocks_to_vec(mats):
        return np.concatenate([[M[i, j] for (i, j) in sym_idx(b)] for M, b in zip(mats, blocks)])

    j_B = lambda u, v: blocks_to_vec([0.5 * (a @ b + b @ a) for a, b in zip(vec_to_blocks(u), vec_to_blocks(v))])
    norm_B = lambda u: max(np.linalg.norm(M, 2) for M in vec_to_blocks(u))
    one_blocks = [blocks_to_vec([np.eye(b) if j == k else np.zeros((b, b)) for j, b in enumerate(blocks)]) for k in range(len(blocks))]
    one_B = sum(one_blocks)

    W_rand = rng.standard_normal((D, D))
    W_rand -= np.outer(W_rand @ one_B, one_B) / np.dot(one_B, one_B)
    W_rand *= 0.05 / np.linalg.norm(W_rand, 2)
    V = np.eye(D) + W_rand
    Vinv = np.linalg.inv(V)
    g_B = lambda u, v: Vinv @ j_B(V @ u, V @ v) - j_B(u, v)

    def cross_norm_est(V_mat):
        V_inv = np.linalg.inv(V_mat)
        mx = 0.0
        for a in range(len(blocks)):
            for b in range(len(blocks)):
                if a == b:
                    continue
                for _ in range(30):
                    ua = np.zeros(D); ua[offsets[a]:offsets[a + 1]] = rng.standard_normal(dims[a]); ua /= norm_B(ua)
                    ub = np.zeros(D); ub[offsets[b]:offsets[b + 1]] = rng.standard_normal(dims[b]); ub /= norm_B(ub)
                    mx = max(mx, norm_B(V_inv @ j_B(V_mat @ ua, V_mat @ ub) - j_B(ua, ub)))
            for _ in range(30):
                u1 = np.zeros(D); u1[offsets[a]:offsets[a + 1]] = rng.standard_normal(dims[a]); u1 /= norm_B(u1)
                u2 = np.zeros(D); u2[offsets[a]:offsets[a + 1]] = rng.standard_normal(dims[a]); u2 /= norm_B(u2)
                val = V_inv @ j_B(V_mat @ u1, V_mat @ u2) - j_B(u1, u2)
                val[offsets[a]:offsets[a + 1]] = 0.0
                mx = max(mx, norm_B(val))
        return mx

    k_blk = len(blocks)
    all_s = np.array(np.meshgrid(*[[-1.0, 1.0]] * k_blk)).T.reshape(-1, k_blk)
    W_cross = np.zeros((D, D))
    for col in range(D):
        e = np.zeros(D); e[col] = 1.0
        acc = np.zeros(D)
        for s in all_s:
            s_vec = sum(s[j] * one_blocks[j] for j in range(k_blk))
            acc += j_B(s_vec, g_B(s_vec, e)) - g_B(s_vec, j_B(s_vec, e))
        W_cross[:, col] = 0.5 * acc / len(all_s)

    V1 = V @ (np.eye(D) - W_cross)
    print(f"[Stage 3 w_cross] cross-block defect: {cross_norm_est(V):.3e} -> {cross_norm_est(V1):.3e}")


if __name__ == "__main__":
    verify_heartsuit()
    for m in [3, 5, 7]:
        for eps in [0.0, 1e-3]:
            test_two_step_commutative(m, eps)
    for d in [3, 6, 12, 25]:
        for eps in [0.0, 1e-3]:
            test_spin_bijective(d, eps)
    test_stage3_decoupling()

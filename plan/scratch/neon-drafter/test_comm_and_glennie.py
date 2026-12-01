import numpy as np

# =========================================================================
# PART 1: Verify lambda_0 = 3 for hook tensors in Cl_k (Spin Factor Obstruction)
# =========================================================================
print("=== PART 1: Hook tensor F-norm identity (exact lambda_0 = 3) ===")
rng = np.random.default_rng(123)
for k in [4, 6, 8, 12]:
    R = rng.normal(size=(k, k, k))
    M = 0.5 * (R - np.transpose(R, (1, 0, 2)))
    T = (M + np.transpose(M, (1, 2, 0)) + np.transpose(M, (2, 0, 1))) / 3.0
    N = M - T  # hook tensor in S_{(2,1)}
    # (FN)_{b, c, d} = N_{d, b, c} + N_{c, b, d}
    FN = np.transpose(N, (1, 2, 0)) + np.transpose(N, (1, 0, 2))
    ratio = np.sum(FN**2) / np.sum(N**2)
    print(f"k={k:2d}: ||FN||_F^2 / ||N||_F^2 = {ratio:.10f} (exact theoretical: 3.0)")

# =========================================================================
# PART 2: Test Commutative Error Reduction W2 on an ACTUAL eps-JB algebra!
# =========================================================================
print("\n=== PART 2: Commutative Error Reduction on eps-JB algebra ===")
def jprod(a, b):
    return 0.5 * (a @ b + b @ a)

def test_comm_newton(m, eps, delta, seed=0):
    rng = np.random.default_rng(seed)
    # Create an eps-JB algebra on H_m(C) by taking A = H_m(C) with an eps-perturbed commutative product:
    # a * b = a o b + eps * B(a, b) where B is a random symmetric bilinear map with B(I, a) = 0!
    # Wait: even better, take a REAL eps-JB algebra from an almost-idempotent positive map!
    # Let's construct an M_{m+2} positive map whose image is dim m^2 (approx H_m(C))?
    # Simpler: perturb the Jordan product on H_m(R) by a symmetric bilinear map preserving unit I
    # E.g. a * b = a o b + eps * (tr_less(a) o_bad tr_less(b)) where a o_bad b = E * (a o b) + (a o b) * E?
    # Even better: take a random invertible linear map L = I + eps * K on H_m(R) (no, that's exact JB!),
    # take a genuinely NON-JORDAN perturbation: a * b = a o b + eps * (a_0 * b_0) where a_0 = a - (tr(a)/m)I
    # and x * y = P_sym(Q x Q y) for a random symmetric matrix Q with ||Q||=1!
    Q = rng.normal(size=(m, m)); Q = 0.5 * (Q + Q.T); Q /= np.linalg.norm(Q, 2)
    def prod(a, b):
        a0 = a - (np.trace(a) / m) * np.eye(m)
        b0 = b - (np.trace(b) / m) * np.eye(m)
        pert = 0.5 * (Q @ a0 @ Q @ b0 + b0 @ Q @ a0 @ Q)
        return jprod(a, b) + eps * pert
    
    def U_approx(a, x):
        return 2 * prod(a, prod(a, x)) - prod(prod(a, a), x)
    
    # Initial delta-inclusion v : R^m -> A = H_m(R)
    # Start with diagonal embedding + delta * random perturbation (keeping v(1) = I)
    v_vecs = []
    for j in range(m):
        E = np.zeros((m, m)); E[j, j] = 1.0
        R = rng.normal(size=(m, m)); R = 0.5 * (R + R.T); R /= np.linalg.norm(R, 2)
        v_vecs.append(E + delta * R)
    # Fix exact unitality: sum v_vecs = I
    s_err = sum(v_vecs) - np.eye(m)
    for j in range(m):
        v_vecs[j] -= s_err / m
    
    def eval_v(vecs, x):
        return sum(x[j] * vecs[j] for j in range(m))
    
    def mult_defect(vecs):
        # Estimate ||v(x*y) - v(x) * v(y)|| over random unit vectors x, y in l_inf^m
        best = 0.0
        for _ in range(100):
            x = rng.choice([-1.0, 1.0], size=m)
            y = rng.choice([-1.0, 1.0], size=m)
            diff = eval_v(vecs, x * y) - prod(eval_v(vecs, x), eval_v(vecs, y))
            best = max(best, np.linalg.norm(diff, 2))
        return best
    
    def g_map(vecs, x, y):
        return eval_v(vecs, x * y) - prod(eval_v(vecs, x), eval_v(vecs, y))
    
    # Exact expectation over s, t in {+-1}^m!
    # Notice: E_s[v(s) * g(s, x)] = sum_j v(e_j) * g(e_j, x)!
    # Notice: E_t[U_{v(t)}(Z)] = sum_j U_{v(e_j)}(Z) (wait: check!
    # For t = sum_j t_j e_j, U_{v(t)}(Z) = 2 v(t) * (v(t) * Z) - (v(t) * v(t)) * Z.
    # Averaging over t_j in {+-1}: E_t[v(t) * (v(t) * Z)] = sum_j v(e_j) * (v(e_j) * Z),
    # and E_t[v(t) * v(t)] = sum_j v(e_j) * v(e_j)!
    # So E_t[U_{v(t)}(Z)] = sum_j (2 v(e_j) * (v(e_j) * Z) - (v(e_j) * v(e_j)) * Z) = sum_j U_{v(e_j)}(Z)!!
    # That takes O(m) operations instead of 2^m!!)
    def newton_step(vecs):
        new_vecs = []
        for k in range(m):
            ek = np.zeros(m); ek[k] = 1.0
            # w1(ek) = sum_j v(e_j) * g(e_j, e_k)
            w1 = np.zeros((m, m))
            for j in range(m):
                ej = np.zeros(m); ej[j] = 1.0
                w1 += prod(vecs[j], g_map(vecs, ej, ek))
            # pinch(w1) = sum_j U_{v(e_j)}(w1)
            pinch = sum(U_approx(vecs[j], w1) for j in range(m))
            w = 2 * w1 - pinch
            new_vecs.append(vecs[k] + w)
        return new_vecs
    
    d0 = mult_defect(v_vecs)
    vecs = v_vecs
    hist = [d0]
    for step in range(4):
        vecs = newton_step(vecs)
        hist.append(mult_defect(vecs))
    print(f"m={m:2d}, eps={eps:.1e}, init_delta={delta:.2e}: defect trace = " + " -> ".join(f"{x:.2e}" for x in hist))

for m in [3, 6, 10]:
    test_comm_newton(m, eps=0.0, delta=0.05)
    test_comm_newton(m, eps=1e-4, delta=0.05)
    test_comm_newton(m, eps=1e-3, delta=0.05)

import numpy as np

def jprod(a, b):
    return 0.5 * (a @ b + b @ a)

def U_op(a, b):
    return 2 * jprod(a, jprod(a, b)) - jprod(jprod(a, a), b)

# =========================================================
# TEST 1: Spin factor V_k embedded in M_{2^m}(C)_sa
# Test our ONE-VECTOR formula for w(xi) on random exact coboundaries g = F_{w_true}
# AND on arbitrary Jordan 2-cocycles (via perturbed homomorphisms v_eps = v + eps * w_true)!
# =========================================================
def make_clifford(k):
    # Generates k pairwise anticommuting Hermitian unitaries in M_{2^m}
    m = (k + 1) // 2
    I2 = np.eye(2, dtype=complex)
    X = np.array([[0, 1], [1, 0]], dtype=complex)
    Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
    Z = np.array([[1, 0], [0, -1]], dtype=complex)
    gammas = []
    for j in range(m):
        ops_x = [Z]*j + [X] + [I2]*(m - 1 - j)
        ops_y = [Z]*j + [Y] + [I2]*(m - 1 - j)
        gx = ops_x[0]
        gy = ops_y[0]
        for op in ops_x[1:]: gx = np.kron(gx, op)
        for op in ops_y[1:]: gy = np.kron(gy, op)
        gammas.append(gx)
        if len(gammas) < k:
            gammas.append(gy)
    return gammas

def test_spin_factor_splitting(k, seed=0):
    rng = np.random.default_rng(seed)
    gammas = make_clifford(k)
    d = gammas[0].shape[0]
    Id = np.eye(d, dtype=complex)
    
    # Embed V_k into A = M_{d+2}(C)_sa so A has nontrivial Peirce spaces beyond V_k!
    # Actually let's embed V_k -> block_diag(v(x), v(x)) in M_{2d} (so multiplicity 2 + off-diag!)
    D = 2 * d
    I_A = np.eye(D, dtype=complex)
    def v0(xi):
        # xi in R^k
        M = sum(xi[j] * gammas[j] for j in range(k))
        return np.block([[M, np.zeros((d, d))], [np.zeros((d, d)), M]])
    
    # Create a random linear perturbation w_true : R^k -> H_D (representing a general 2-coboundary g = F_{w_true})
    W_basis = []
    for j in range(k):
        R = rng.normal(size=(D, D)) + 1j * rng.normal(size=(D, D))
        H = 0.5 * (R + R.conj().T)
        H /= np.linalg.norm(H, ord=2)
        W_basis.append(H)
    
    def w_true(xi):
        return sum(xi[j] * W_basis[j] for j in range(k))
    
    # g(xi, eta) = v0(xi) o w_true(eta) + w_true(xi) o v0(eta)
    def g(xi, eta):
        return jprod(v0(xi), w_true(eta)) + jprod(w_true(xi), v0(eta))
    
    # TEST OUR ONE-VECTOR FORMULA!
    # Pick s1 = e_0 (first basis vector of R^k)
    e0 = np.zeros(k); e0[0] = 1.0
    vs0 = v0(e0)
    g00 = g(e0, e0)
    
    def w_cand(xi):
        c0 = xi[0]
        xi_perp = xi.copy(); xi_perp[0] = 0.0
        # For s1: 0.5 * vs0 o g(s1, s1)
        # For xi_perp: vs0 o g(s1, xi_perp) + 0.5 * v0(xi_perp) o g(s1, s1)
        term_s0 = c0 * (0.5 * jprod(vs0, g00))
        term_perp = jprod(vs0, g(e0, xi_perp)) + 0.5 * jprod(v0(xi_perp), g00)
        return term_s0 + term_perp
    
    # Check F_{w_cand}(xi, eta) - g(xi, eta) on random unit vectors!
    max_err = 0.0
    for _ in range(50):
        xi = rng.normal(size=k); xi /= np.linalg.norm(xi)
        eta = rng.normal(size=k); eta /= np.linalg.norm(eta)
        Fw = jprod(v0(xi), w_cand(eta)) + jprod(w_cand(xi), v0(eta))
        err = np.linalg.norm(Fw - g(xi, eta), ord=2)
        max_err = max(max_err, err)
    
    # Also check: what is the residual T_{vs0}^2(g(xi,xi)) - T_{v(xi)}^2(g(s0,s0))?
    xi = np.zeros(k); xi[1] = 1.0
    diff_T2 = jprod(vs0, jprod(vs0, g(xi, xi))) - jprod(v0(xi), jprod(v0(xi), g00))
    print(f"Spin factor V_{k} (ambient M_{D}): max |F_w - g| = {max_err:.3e}, |T_s0^2 g(e1,e1) - T_e1^2 g(s0,s0)| = {np.linalg.norm(diff_T2,2):.3e}")

for k in [2, 3, 4, 5, 6]:
    test_spin_factor_splitting(k)

# =========================================================
# TEST 2: Commutative B = R^m embedded in M_m(C)_sa (with off-diag Peirce spaces!)
# Test w(x) = E_{s,t} [(2 - U_t)(v(s) o g(s, x))]
# =========================================================
def test_comm_splitting(m, seed=0):
    rng = np.random.default_rng(seed)
    # Embed R^m as diagonal matrices in M_m(C)_sa
    def v0(x):
        return np.diag(x).astype(complex)
    
    # Random w_true : R^m -> H_m
    W_basis = []
    for j in range(m):
        R = rng.normal(size=(m, m)) + 1j * rng.normal(size=(m, m))
        H = 0.5 * (R + R.conj().T)
        H /= np.linalg.norm(H, ord=2)
        W_basis.append(H)
    def w_true(x):
        return sum(x[j] * W_basis[j] for j in range(m))
    def g(x, y):
        return jprod(v0(x), w_true(y)) + jprod(w_true(x), v0(y)) - w_true(x * y)
    
    # Exact average over s in {+-1}^m:
    # Note E_s[v(s) o g(s, x)] = sum_j e_j o g(e_j, x)
    # And E_t[U_{v(t)}(Z)] = diag(Z) (the Peirce diagonal projection!)
    def w_cand(x):
        w1 = np.zeros((m, m), dtype=complex)
        for j in range(m):
            ej = np.zeros(m); ej[j] = 1.0
            w1 += jprod(v0(ej), g(ej, x))
        # (2 - P_diag)(w1) = 2*w1 - diag(diag(w1))
        return 2 * w1 - np.diag(np.diag(w1))
    
    max_err = 0.0
    for _ in range(50):
        x = rng.uniform(-1, 1, size=m)
        y = rng.uniform(-1, 1, size=m)
        Fw = jprod(v0(x), w_cand(y)) + jprod(w_cand(x), v0(y)) - w_cand(x * y)
        err = np.linalg.norm(Fw - g(x, y), ord=2)
        max_err = max(max_err, err)
    print(f"Commutative R^{m} (ambient M_{m}): max |F_w - g| = {max_err:.3e}")

for m in [2, 3, 5, 8]:
    test_comm_splitting(m)

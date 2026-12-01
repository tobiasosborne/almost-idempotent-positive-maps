import numpy as np
from scipy.optimize import minimize

# Check the spin factor hook-tensor phenomenon!
# Let H = R^k. A hook tensor M_{ab, c} (antisymmetric in a,b, satisfying M_{ab,c} + M_{bc,a} + M_{ca,b} = 0)
# defines w(e_c) = star(1/2 sum_{a,b} M_{ab,c} gamma_a gamma_b) in Lambda^{k-2} H subset Cl_k.
# Wait: let's test directly in Cl_k for k = 2, 4, 6 (d = 2, 4, 8)!
# AND let's test the FULL linear coboundary operator F : Hom(R^k, H_d) -> Sym^2(R^k, H_d)!

def make_clifford(k):
    m = k // 2
    I2 = np.eye(2, dtype=complex)
    X = np.array([[0, 1], [1, 0]], dtype=complex)
    Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
    Z = np.array([[1, 0], [0, -1]], dtype=complex)
    gammas = []
    for j in range(m):
        ops_x = [Z]*j + [X] + [I2]*(m - 1 - j)
        ops_y = [Z]*j + [Y] + [I2]*(m - 1 - j)
        gx = ops_x[0]; gy = ops_y[0]
        for op in ops_x[1:]: gx = np.kron(gx, op)
        for op in ops_y[1:]: gy = np.kron(gy, op)
        gammas.append(gx)
        gammas.append(gy)
    return gammas

def jprod(a, b):
    return 0.5 * (a @ b + b @ a)

def check_hook_in_Cl(k, n_samples=100, seed=0):
    rng = np.random.default_rng(seed)
    gammas = make_clifford(k)
    d = gammas[0].shape[0]
    # Chirality operator Gamma = i^{k/2} gamma_0 ... gamma_{k-1} (Hermitian, Gamma^2 = I, anticommutes with all gamma_j)
    Gamma = (1j)**(k // 2) * np.eye(d, dtype=complex)
    for g in gammas:
        Gamma = Gamma @ g
    assert np.allclose(Gamma, Gamma.conj().T)
    assert np.allclose(Gamma @ Gamma, np.eye(d))
    
    # Build random hook tensor M[a, b, c] (antisymmetric in a,b, cyclic sum = 0)
    R = rng.normal(size=(k, k, k))
    # Antisymmetrize in (a,b)
    M = 0.5 * (R - np.transpose(R, (1, 0, 2)))
    # Project out totally antisymmetric part: T_{abc} = 1/3 (M_{ab,c} + M_{bc,a} + M_{ca,b})
    T = (M + np.transpose(M, (1, 2, 0)) + np.transpose(M, (2, 0, 1))) / 3.0
    M = M - T  # Pure hook tensor!
    
    # Build w(e_c) in Lambda^{k-2} H:
    # Note: 1/2 sum_{a,b} M[a,b,c] (i gamma_a gamma_b) * Gamma
    # Wait: check Hermiticity of (i gamma_a gamma_b) Gamma!
    # (i gamma_a gamma_b Gamma)^* = -i Gamma gamma_b gamma_a = +i Gamma gamma_a gamma_b = +i gamma_a gamma_b Gamma (since Gamma commutes with even products!)
    W = []
    for c in range(k):
        Wc = np.zeros((d, d), dtype=complex)
        for a in range(k):
            for b in range(a + 1, k):
                Wc += M[a, b, c] * (1j * gammas[a] @ gammas[b]) @ Gamma
        assert np.allclose(Wc, Wc.conj().T)
        W.append(Wc)
    
    # Compute ||w|| = sup_{||xi||=1} ||sum_c xi_c W_c||_op
    w_norm = 0.0
    for _ in range(n_samples):
        xi = rng.normal(size=k); xi /= np.linalg.norm(xi)
        mat = sum(xi[c] * W[c] for c in range(k))
        w_norm = max(w_norm, np.linalg.norm(mat, ord=2))
    
    # Compute ||F_w|| = sup_{||xi||=||eta||=1} ||gamma(xi) o w(eta) + w(xi) o gamma(eta)||_op
    Fw_norm = 0.0
    for _ in range(n_samples * 2):
        xi = rng.normal(size=k); xi /= np.linalg.norm(xi)
        eta = rng.normal(size=k); eta /= np.linalg.norm(eta)
        g_xi = sum(xi[c] * gammas[c] for c in range(k))
        g_eta = sum(eta[c] * gammas[c] for c in range(k))
        w_xi = sum(xi[c] * W[c] for c in range(k))
        w_eta = sum(eta[c] * W[c] for c in range(k))
        val = jprod(g_xi, w_eta) + jprod(w_xi, g_eta)
        Fw_norm = max(Fw_norm, np.linalg.norm(val, ord=2))
    
    # NOW check: can we LOWER ||w + D||_op by adding a derivation D(xi) = [gamma(xi), Y] + <u, xi> Gamma?
    # Wait: let's check the Frobenius lower bound and ALSO check the actual minimum over derivations for k=4, 6!
    # Wait: what is the Hilbert-Schmidt (trace) pairing?
    # Notice: for ANY derivation D(e_c) = [gamma_c, Y] + u_c Gamma:
    # Check trace( (sum_c W_c^2) ) vs trace( W_c D_c )!
    # In fact, for ANY unit xi, W(xi) is in Lambda^{k-2}.
    # Wait: WHAT IS ||w(xi)||_2 (normalized Frobenius norm sqrt(tr(W(xi)^2)/d)) vs ||w(xi)||_op?
    frob_w = np.sqrt(np.mean([np.real(np.trace(W[c] @ W[c])) / d for c in range(k)]))
    
    # Check if D(e_c) in Lambda^{k-2} is orthogonal to M in Frobenius!
    # Actually let's check BOTH:
    # (1) Purely in Lambda^{k-2} (no lower degree derivations): ratio w_norm / Fw_norm
    # (2) Allowing ALL derivations D(e_c) = [gamma_c, Y] + u_c Gamma for arbitrary skew-Hermitian Y in Cl_k!
    # For k=4 (d=4, dim skew-Herm = 16) and k=6 (d=8, dim skew-Herm = 64), we can optimize Y directly!
    
    print(f"k={k} (d={d}): ||w||_op={w_norm:.3f}, ||F_w||_op={Fw_norm:.3f}, ratio ||w||/||F_w||={w_norm/Fw_norm:.3f}, avg ||W_c||_F={frob_w:.3f}")
    return W, gammas, Gamma, Fw_norm

# First run for k = 2, 4, 6, 8, 10!
for k in [2, 4, 6, 8, 10]:
    check_hook_in_Cl(k)

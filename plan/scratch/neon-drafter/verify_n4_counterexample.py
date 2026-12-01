import numpy as np

def regular_simplex_vectors(d):
    # Returns (d+1) unit vectors in R^d with <v_s, v_t> = -1/d for s != t
    # Construction: take standard basis e_1, ..., e_{d+1} in R^{d+1}, project onto 1^perp, normalize,
    # then represent in an orthonormal basis of 1^perp (dim d).
    E = np.eye(d + 1) - np.ones((d + 1, d + 1)) / (d + 1)
    # Columns of E have norm sqrt(d/(d+1)), inner product -1/(d+1)
    # Orthonormal basis of 1^perp via QR / Helmert matrix
    Q = np.zeros((d + 1, d))
    for k in range(d):
        # k+1 ones, then -(k+1), rest zeros
        Q[:k+1, k] = 1.0
        Q[k+1, k] = -(k + 1)
        Q[:, k] /= np.linalg.norm(Q[:, k])
    # Project columns of E onto Q and normalize
    V = Q.T @ E  # shape (d, d+1)
    V /= np.linalg.norm(V, axis=0, keepdims=True)
    return V  # columns are v_1, ..., v_{d+1}

for d in [2, 3, 5, 10, 20, 50]:
    V = regular_simplex_vectors(d)
    # Check Gram matrix of vectors
    G_vec = V.T @ V
    expected_G = (1 + 1/d) * np.eye(d + 1) - (1/d) * np.ones((d + 1, d + 1))
    assert np.allclose(G_vec, expected_G, atol=1e-12)
    
    # Check sum |v_s><v_s| = (d+1)/d I_d
    S = V @ V.T
    assert np.allclose(S, ((d + 1) / d) * np.eye(d), atol=1e-12)
    
    # Check Gram matrix of rank-1 projectors |v_s><v_s|
    G_proj = G_vec**2
    eigs_G = np.linalg.eigvalsh(G_proj)
    
    # Check Phi_d(X) = d/(d+1) sum_s <v_s|X|v_s> |v_s><v_s|
    def Phi(X):
        vals = np.einsum('ij,jk,ik->i', V.T, X, V.T)  # <v_s|X|v_s>
        return (d / (d + 1)) * (V * vals) @ V.T
    
    # Test ||Phi^2 - Phi|| on random Hermitian matrices
    rng = np.random.default_rng(0)
    max_diff = 0.0
    for _ in range(200):
        A = rng.normal(size=(d, d)) + 1j * rng.normal(size=(d, d))
        H = 0.5 * (A + A.conj().T)
        H /= np.linalg.norm(H, 2)
        D = Phi(Phi(H)) - Phi(H)
        max_diff = max(max_diff, np.linalg.norm(D, 2))
    # Also test on H = |v_0><v_0| - (1/d) sum_{s>0} |v_s><v_s| (eigenvalue (d-1)/d of Phi!)
    X_eig = V[:, 0:1] @ V[:, 0:1].T - np.eye(d) / d
    X_eig /= np.linalg.norm(X_eig, 2)
    diff_eig = np.linalg.norm(Phi(Phi(X_eig)) - Phi(X_eig), 2)
    
    # Test multiplicativity error of Delta(x) = d/(d+1) sum x_s |v_s><v_s|
    def Delta(x):
        return (d / (d + 1)) * (V * x) @ V.T
    def Upsilon(X):
        return np.real(np.einsum('ij,jk,ik->i', V.T, X, V.T))
    
    max_mult_err = 0.0
    min_delta_norm_ratio = 1e9
    for _ in range(200):
        x = rng.choice([-1.0, 1.0], size=d + 1)
        y = rng.choice([-1.0, 1.0], size=d + 1)
        Dx = Delta(x); Dy = Delta(y)
        min_delta_norm_ratio = min(min_delta_norm_ratio, np.linalg.norm(Dx, 2))
        err = np.max(np.abs(Upsilon(0.5 * (Dx @ Dy + Dy @ Dx)) - x * y))
        max_mult_err = max(max_mult_err, err)
    
    print(f"d={d:2d}: min_eig(G_proj)={eigs_G[0]:.4f}, 2/(d+1)={2/(d+1):.4f}, emp ||Phi^2-Phi||={max(max_diff, diff_eig):.4f}, mult_err={max_mult_err:.4f}, min||Delta(x)||={min_delta_norm_ratio:.4f}")

import numpy as np

def jprod(a, b):
    return 0.5 * (a @ b + b @ a)

def test_gc_rigidity(n, seed=0):
    rng = np.random.default_rng(seed)
    # Random c_{ikl} = c_{lki} (0 if any two indices equal)
    C = rng.normal(size=(n, n, n))
    C = 0.5 * (C + np.transpose(C, (2, 1, 0)))
    for i in range(n):
        C[i, i, :] = 0; C[i, :, i] = 0; C[:, i, i] = 0
    
    # Also test structured C: e.g. c_{ikl} = 1 for all distinct i,k,l!
    C_ones = np.ones((n, n, n))
    for i in range(n):
        C_ones[i, i, :] = 0; C_ones[i, :, i] = 0; C_ones[:, i, i] = 0
    
    for label, carr in [("random", C), ("all-ones", C_ones)]:
        def g(X, Y):
            # g(X,Y)_{il} = 0.5 * sum_k c_{ikl} (X_{ik} Y_{kl} + Y_{ik} X_{kl})
            # Using einsum:
            res = 0.5 * (np.einsum('ikl,ik,kl->il', carr, X, Y) + np.einsum('ikl,ik,kl->il', carr, Y, X))
            np.fill_diagonal(res, 0.0)
            return res
        
        def delta_J(X, Y):
            X2 = X @ X
            gXX = g(X, X)
            return (jprod(jprod(gXX, Y), X) - jprod(gXX, jprod(Y, X))
                    + jprod(g(X2, Y), X) - jprod(X2, g(Y, X))
                    + g(jprod(X2, Y), X) - g(X2, jprod(Y, X)))
        
        max_g = 0.0
        max_dJ = 0.0
        for _ in range(300):
            A = rng.normal(size=(n, n)); A = 0.5*(A + A.T); A /= np.linalg.norm(A, 2)
            B = rng.normal(size=(n, n)); B = 0.5*(B + B.T); B /= np.linalg.norm(B, 2)
            max_g = max(max_g, np.linalg.norm(g(A, B), 2))
            max_dJ = max(max_dJ, np.linalg.norm(delta_J(A, B), 2))
        # Also test rank-1 / structured X, Y
        for _ in range(100):
            u = rng.normal(size=n); u /= np.linalg.norm(u)
            v = rng.normal(size=n); v /= np.linalg.norm(v)
            A = np.outer(u, u)
            B = np.outer(v, v)
            max_g = max(max_g, np.linalg.norm(g(A, B), 2))
            max_dJ = max(max_dJ, np.linalg.norm(delta_J(A, B), 2))
        print(f"n={n:2d} ({label:8s}): max |g|={max_g:8.3f}, max |dJ|={max_dJ:8.3f}, ratio |g|/|dJ|={max_g/max_dJ:.4f}")

for n in [3, 4, 6, 8, 12]:
    test_gc_rigidity(n)

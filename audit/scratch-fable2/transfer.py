"""Numerical sanity check of the monomial transfer (1) of t3-linear-general <1>3 and of the
b_s-seminorm steps <2>1-<2>3, on Phi with eta, rho, delta > 0 (non-CP Phi, non-positive v)."""
import sys, numpy as np, e2e
from e2e import opnorm, sgn_mat
rng = np.random.default_rng(11)

def jp(a, b): return (a @ b + b @ a) / 2

def rand_tree(k):
    if k == 1: return None
    l = rng.integers(1, k)
    return (rand_tree(l), rand_tree(k - l))

def ev(tree, leaves, it):
    if tree is None: return next(it)
    a = ev(tree[0], leaves, it); b = ev(tree[1], leaves, it)
    return jp(a, b)

for blocks, a, h in [([('C', 4)], 1e-3, 1e-3), ([('H', 3)], 1e-4, 1e-4), ([('C', 3), ('H', 3)], 1e-3, 1e-3)]:
    S = e2e.Setup(blocks, a, h)
    eta = e2e.norm_est(S, S.Phi @ S.Phi - S.Phi, 'H', 'H'); rho = e2e.norm_est(S, S.P - S.Phi, 'H', 'H')
    delta = 3 * e2e.delta_est(S); s = eta + rho + delta
    print(blocks, 'a', a, 'h', h, f'eta={eta:.3g} rho={rho:.3g} delta={delta:.3g} s={s:.3g}')
    def rJ():   # random symmetry of J (extreme contraction)
        return sgn_mat(S.un(S.QJ @ rng.normal(size=S.dJ)))
    def n_(z):
        return np.sqrt(opnorm(S.phi(z @ z)))
    def bs(z):
        return opnorm(z) + opnorm(S.phi(z)) / s + n_(z) / np.sqrt(s)
    # (1): monomials of length k with three letters (as in the node) and with k distinct letters
    for k in (2, 3, 5, 8, 11):
        worst = 0
        for _ in range(30):
            tree = rand_tree(k)
            pool = [rJ() for _ in range(3)]
            leaves = [pool[rng.integers(3)] for _ in range(k)]
            mJ = ev(tree, leaves, iter(leaves))
            mH = ev(tree, leaves, iter([S.v(x) for x in leaves]))
            worst = max(worst, opnorm(S.phi(mH) - S.v(mJ)) / s)
        print(f'   (1) length {k}: max ||Phi(m(v a)) - v(m(a))||/s = {worst:.3f}   (node bound {3*100.0**(k-1):.1e})')
    # <2>3 and <2>1: holes
    w23 = w21 = w22 = 0
    for _ in range(40):
        x, y, c = rJ(), rJ(), rJ()
        hole = jp(S.v(x), S.v(y)) - S.v(jp(x, y))
        w23 = max(w23, bs(hole))
        cz = jp(S.v(c) / opnorm(S.v(c)), hole)
        w21 = max(w21, bs(cz) / bs(hole))
        hole2 = jp(S.v(c), S.v(y)) - S.v(jp(c, y))
        w22 = max(w22, bs(jp(hole, hole2)) / (bs(hole) * bs(hole2)))
    print(f'   <2>3: max b_s(v(a)ov(b)-v(aob)) = {w23:.2f} (bound 70);  <2>1 ratio = {w21:.2f} (bound 11);  <2>2 ratio = {w22:.3f} (bound 3)')

"""Independent check of n1-sharp M4 example and N1 defects on it.
Builds superoperators in vec (column-stack) representation on M4 (dim 16).
Phi(Y) = diag(s, S(X), tau(X)), s=(1-u)Y11+u*Y44.
P via binomial series S=(I-D)^-1/2, D=4(Phi-Phi^2) as superoperators.
Verifies: Phi unital/positive on random PSD, defect functional norm,
P^2=P, P= D K^-1 U on hermitians, product formula, witness defects,
and Jordan/holes bounds on random range elements vs 485*eta.
"""
import numpy as np
rng = np.random.default_rng(7)

def Phi(Y, u):
    s = (1-u)*Y[0,0] + u*Y[3,3]
    X = Y[1:3,1:3]
    SX = (X + X.T)/2
    out = np.zeros((4,4), dtype=complex)
    out[0,0] = s
    out[1:3,1:3] = SX
    out[3,3] = np.trace(X)/2
    return out

def superop(fun):
    M = np.zeros((16,16), dtype=complex)
    for k in range(16):
        E = np.zeros((4,4), dtype=complex); E.flat[k] = 1.0  # row-major vec consistent both sides
        M[:,k] = fun(E).reshape(-1)
    return M

for eta in [0.02, 0.005]:
    u = eta/2; L = eta/(2-eta)
    print(f"\n=== eta={eta} u={u} L={L:.6f} ===")
    # positivity on random PSD
    worst = 1e9
    for _ in range(200):
        B = rng.standard_normal((4,4)) + 1j*rng.standard_normal((4,4))
        Y = B @ B.conj().T
        w = np.linalg.eigvalsh(Phi(Y,u)).min()
        worst = min(worst, w/max(1e-12,np.linalg.norm(Y,2)))
    print(f"min eig Phi(PSD)/||Y|| over 200 trials: {worst:.2e} (expect >=0)")
    Ph = superop(lambda Y: Phi(Y,u))
    I16 = np.eye(16, dtype=complex)
    # defect: (Phi^2-Phi)(Y)=diag(u*(tau-s),0,0): verify formula on random Y
    err = 0.0
    for _ in range(20):
        Y = rng.standard_normal((4,4))+1j*rng.standard_normal((4,4))
        lhs = Phi(Phi(Y,u),u)-Phi(Y,u)
        s = (1-u)*Y[0,0]+u*Y[3,3]; tau = np.trace(Y[1:3,1:3])/2
        rhs = np.zeros((4,4),complex); rhs[0,0]=u*(tau-s)
        err = max(err, np.abs(lhs-rhs).max())
    print(f"defect formula max err: {err:.2e}")
    # induced norm of defect = u * ||functional Y->tau-s||_{op->C} = u*||F||_1(trace norm)
    # f(Y)=tau-s = -(1-u)Y11 + (Y22+Y33)/2 - u Y44 = Tr(F^H Y), F=diag(-(1-u),1/2,1/2,-u)
    F = np.diag([-(1-u),0.5,0.5,-u])
    tn = np.sum(np.linalg.svd(F, compute_uv=False))
    print(f"||Phi^2-Phi|| = u*||F||_1 = {u*tn:.6f} (expect eta={eta}); ||F||_1={tn:.4f} (expect 2)")
    # P via series: Dsup = 4(Ph-Ph^2); Ssup = sum c_k D^k, c_k=4^-k binom(2k,k)
    Dsup = 4*(Ph - Ph@Ph)
    Ssup = I16.copy(); term = I16.copy(); c = 1.0
    # iterate: term_k = D^k, coeff recurrence c_{k+1}=c_k*(2k+1)/(2k+2)
    Dpow = I16.copy()
    Ssup = np.zeros_like(I16)
    ck = 1.0
    for k in range(0,120):
        Ssup += ck*Dpow
        Dpow = Dpow @ Dsup
        ck = ck*(2*k+1)/(2*k+2)
    Xsup = 2*Ph - I16
    Psup = 0.5*(I16 + Xsup@Ssup)
    def Pfun(Y): return (Psup @ Y.reshape(-1)).reshape(4,4)
    print(f"||P^2-P||_HS-super: {np.linalg.norm(Psup@Psup-Psup):.2e}")
    print(f"P(I)-I max: {np.abs(Pfun(np.eye(4))-np.eye(4)).max():.2e}")
    # hermitian range parametrization D(s,A); range elems: check P fixes them
    def Dmat(s,A):
        M=np.zeros((4,4),complex); M[0,0]=s; M[1:3,1:3]=A; M[3,3]=np.trace(A)/2; return M
    def bullet(a,b):
        return Pfun((a@b+b@a)/2)
    err=0.0
    for _ in range(20):
        s=rng.standard_normal(); A=rng.standard_normal((2,2)); A=A+A.T
        M=Dmat(s,A); err=max(err,np.abs(Pfun(M)-M).max())
    print(f"P fixes graph, max err: {err:.2e}")
    # product formula on random graph pairs
    err=0.0
    for _ in range(50):
        s,r = rng.standard_normal(2)
        A=rng.standard_normal((2,2)); A=A+A.T; B=rng.standard_normal((2,2)); B=B+B.T
        lhs = bullet(Dmat(s,A),Dmat(r,B))
        AoB=(A@B+B@A)/2
        rhs = Dmat(s*r+L*(np.trace(A)/2*np.trace(B)/2-np.trace(AoB)/2), AoB)
        err=max(err,np.abs(lhs-rhs).max())
    print(f"product formula max err: {err:.2e}")
    # witnesses
    Z=np.diag([1.,-1.]); a=Dmat(0,Z); p=bullet(a,a)
    print(f"a norm={np.linalg.norm(a,2):.4f} p eig min={np.linalg.eigvalsh(p).min():.6f} (expect -L={-L:.6f})")
    res = bullet(bullet(p,a),a)-bullet(p,bullet(a,a))
    print(f"Jordan residual norm={np.linalg.norm(res,2):.6f} (expect L+L^2={L+L**2:.6f})")
    w1=Dmat(1,Z); w2=Dmat(1,-Z); pr=bullet(w1,w2)
    print(f"product norm={np.linalg.norm(pr,2):.6f} (expect 1+L={1+L:.6f})")
    # random Jordan defect on range unit ball vs 485 eta (very loose sanity)
    def rand_range():
        s=rng.standard_normal(); A=rng.standard_normal((2,2)); A=A+A.T
        M=Dmat(s,A); n=np.linalg.norm(M,2); return M/n
    mx=0.0
    for _ in range(300):
        x=rand_range(); y=rand_range()
        lhs=bullet(bullet(bullet(x,x),y),x); rhs=bullet(bullet(x,x),bullet(y,x))
        mx=max(mx,np.linalg.norm(lhs-rhs,2))
    print(f"max random Jordan defect (300 unit pairs)={mx:.5f}; 485*eta={485*eta:.3f}; ratio defect/eta={mx/eta:.3f}")
    print(f"lower-bound ratio (L+L^2)/eta={(L+L**2)/eta:.4f} (expect ~0.5+)")

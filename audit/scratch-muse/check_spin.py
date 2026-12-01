"""Check n1-sharp spin family on M3 (m=2, c=1-eta/2) and n1-holes bounds on M4 sharp family."""
import numpy as np
rng=np.random.default_rng(11)
X0=np.array([[0,1],[1,0]],complex); Y0=np.array([[0,-1j],[1j,0]],complex)
Gs=[X0,Y0]
def make_spin(eta):
    c=1-eta/2; w=[c,1-c]
    def Dc(a,v):
        M=np.zeros((3,3),complex)
        M[:2,:2]=a*np.eye(2)+v[0]*Gs[0]+v[1]*Gs[1]
        M[2,2]=a
        return M
    def Uc(B):
        C=B[:2,:2]
        a=w[0]*np.trace(C)/2+w[1]*B[2,2]
        v=np.array([w[0]*np.trace(C@Gs[0])/2, w[0]*np.trace(C@Gs[1])/2])
        return a,v
    def Phi(B):
        a,v=Uc(B); return Dc(a,v)
    return c,Dc,Uc,Phi

def superop(fun,n):
    M=np.zeros((n*n,n*n),complex)
    for k in range(n*n):
        E=np.zeros((n,n),complex); E.flat[k]=1.0
        M[:,k]=fun(E).reshape(-1)
    return M
def spec_P(Phi,n):
    Ph=superop(Phi,n); I=np.eye(n*n,dtype=complex)
    D=4*(Ph-Ph@Ph); S=np.zeros_like(I); Dp=np.eye(n*n,dtype=complex); ck=1.0
    for k in range(150):
        S+=ck*Dp; Dp=Dp@D; ck*=(2*k+1)/(2*k+2)
    P=0.5*(I+(2*Ph-I)@S)
    return Ph,P

for eta in [0.04,0.01]:
    c,Dc,Uc,Phi=make_spin(eta)
    Ph,P=spec_P(Phi,3)
    def Pf(Y): return (P@Y.reshape(-1)).reshape(3,3)
    # defect: (Phi^2-Phi)(B) = Dc(0,(c-1)v); norm <=2(1-c) claimed. Sample op-norm lower bound via random B + exact witness x=Dc(0,e1) in domain? Check formula + witness square.
    x=Dc(0,np.array([1.,0.]))
    sq=Pf(x@x)  # x hermitian, x^2 ordinary = Jordan square; bullet square = P(x^2) since x in range?
    print(f"eta={eta} c={c}: ||x||={np.linalg.norm(x,2):.4f} (exp 1), P(x)-x err={np.abs(Pf(x)-x).max():.2e}, ||P(x^2)||={np.linalg.norm(sq,2):.6f} (exp c={c})")
    # defect formula check
    err=0
    for _ in range(10):
        B=rng.standard_normal((3,3))+1j*rng.standard_normal((3,3))
        a,v=Uc(B); lhs=Phi(Phi(B))-Phi(B); rhs=Dc(0,(c-1)*v)
        err=max(err,np.abs(lhs-rhs).max())
    print(f"  defect formula err {err:.2e}; bound 2(1-c)={2*(1-c):.4f}=eta")

# holes bounds on sharp M4 family: random range contractions, check ratios <= constants
print("\nholes on sharp M4 family:")
def Phi4(Y,u):
    s=(1-u)*Y[0,0]+u*Y[3,3]; X=Y[1:3,1:3]
    O=np.zeros((4,4),complex); O[0,0]=s; O[1:3,1:3]=(X+X.T)/2; O[3,3]=np.trace(X)/2; return O
for eta in [0.02,0.005]:
    u=eta/2
    Ph,P=spec_P(lambda Y: Phi4(Y,u),4)
    def Pf(Y): return (P@Y.reshape(-1)).reshape(4,4)
    def Dmat(s,A):
        M=np.zeros((4,4),complex); M[0,0]=s; M[1:3,1:3]=A; M[3,3]=np.trace(A)/2; return M
    def rnd():
        s=rng.standard_normal(); A=rng.standard_normal((2,2)); A=A+A.T
        M=Dmat(s,A); return M/np.linalg.norm(M,2)
    def circ(a,b): return (a@b+b@a)/2
    r1=r2=r3=0.0
    for _ in range(200):
        rr,ss,b,uu=rnd(),rnd(),rnd(),rnd()
        r_,s2=rnd(),rnd()
        h=circ(rr,ss)-Pf(circ(rr,ss)); k=circ(r_,s2)-Pf(circ(r_,s2))
        r1=max(r1,np.linalg.norm(Pf(circ(b,h)),2)/eta)
        r2=max(r2,np.linalg.norm(Pf(circ(uu,circ(b,h))),2)/eta)
        r3=max(r3,np.linalg.norm(Pf(circ(h,k)),2)/eta)
    print(f"eta={eta}: max ratios P(b.h)/eta={r1:.2f} (<=78), nested={r2:.2f} (<=140), h.k={r3:.2f} (<=165)")

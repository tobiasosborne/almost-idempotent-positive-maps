# Checks for nodes/t2-reset-bijective.tex (auditor: fable)
#  (a) step 2 identity: derivation defect of E_t=[L_a,L_b] equals H(a,c,z;b)-H(b,c,z;a) for ANY commutative product
#  (b) step 3: bounded commutator generation (complex weighted shift; quaternionic H(q) commutators)
#  (c) step 7 on l_inf^n: explicit T_1 gives ||B+dT_1|| <= 45 D(B), ratio not growing with n
import numpy as np, itertools
rng=np.random.default_rng(0)

# (a) random commutative (non-Jordan) product on R^n
n=5
Pm=rng.normal(size=(n,n,n)); Pm=Pm+Pm.transpose(0,2,1)   # P[k,i,j] symmetric in i,j
mul=lambda x,y: np.einsum('kij,i,j->k',Pm,x,y)
def H(a,b,c,z):  # sum_cyc ((ab)z)c-(ab)(zc), cycling a,b,c
    s=0
    for (p,q,r) in [(a,b,c),(b,c,a),(c,a,b)]:
        s=s+mul(mul(mul(p,q),z),r)-mul(mul(p,q),mul(z,r))
    return s
a,b,c,z=rng.normal(size=(4,n))
E=lambda x: mul(a,mul(b,x))-mul(b,mul(a,x))
lhs=H(a,c,z,b)-H(b,c,z,a)
rhs=E(mul(c,z))-mul(E(c),z)-mul(c,E(z))
print("(a) step-2 identity residual:",np.abs(lhs-rhs).max())
# diagonal of H is 3x Jordan commutator
x=rng.normal(size=n)
print("(a) H diag = 3[L_x,L_x2]z residual:",np.abs(H(x,x,x,z)-3*(mul(x,mul(mul(x,x),z))-mul(mul(x,x),mul(x,z)))).max())

# (b) complex: X=i diag(theta), sum theta=0, |theta|<=2pi  ->  X = 2[A,C], cost 2||A|| ||C|| <= 8 pi
def complex_cost(r):
    th=rng.uniform(-np.pi,np.pi,size=r); th=th-th.mean()
    # greedy reordering keeping partial sums in [-M,M]
    rem=list(th); order=[]; run=0.0
    while rem:
        cand=[t for t in rem if (t*run<=0)] or rem
        t=cand[0]; rem.remove(t); order.append(t); run+=t
    order=np.array(order); ps=np.cumsum(order)
    k=int(np.argmin(ps)); order=np.roll(order,-(k+1)); ps=np.cumsum(order)
    assert ps.min()>-1e-9
    s=np.clip(ps[:-1],0,None)
    V=np.zeros((r,r),complex)
    for j in range(r-1): V[j,j+1]=np.sqrt(s[j])
    comm=V@V.conj().T-V.conj().T@V
    assert np.abs(comm-np.diag(order)).max()<1e-9
    A=(V+V.conj().T)/2; C=(V-V.conj().T)/(2j)
    assert np.abs(1j*comm-2*(A@C-C@A)).max()<1e-9
    return 2*np.linalg.norm(A,2)*np.linalg.norm(C,2)
for r in [4,16,64,256]:
    print("(b) complex r=%d max cost over 20 trials: %.3f  (bound 8pi=%.3f)"%(r,max(complex_cost(r) for _ in range(20)),8*np.pi))

# quaternions as 2x2 complex matrices: 1,i,j,k
q1=np.eye(2); qi=np.array([[1j,0],[0,-1j]]); qj=np.array([[0,1],[-1,0]],complex); qk=qi@qj
def Hq(q):  # [[0,q],[qbar,0]] as 4x4 complex
    Z=np.zeros((2,2)); return np.block([[Z,q],[q.conj().T,Z]])
c1=Hq(q1)@Hq(qi)-Hq(qi)@Hq(q1); c2=Hq(qj)@Hq(qk)-Hq(qk)@Hq(qj)
Z=np.zeros((2,2))
print("(b) quaternionic [H(1),H(i)]=diag(-2i,2i):",np.abs(c1-np.block([[-2*qi,Z],[Z,2*qi]])).max(),
      " [H(j),H(k)]=diag(-2i,-2i):",np.abs(c2-np.block([[-2*qi,Z],[Z,-2*qi]])).max())

# (c) l_inf^n, step 7 with scalar blocks.  B[k,i,j] symmetric, normalized B(e,.)=0
def dT(T,n):
    # dT(x,y)=T(xy)-(Tx)y-x(Ty) ; coordinates: dT[k,i,j]=T[k,i]d_ij - T[k,i]d_kj - T[k,j]d_ki
    d=np.zeros((n,n,n))
    for k in range(n):
        for i in range(n):
            d[k,i,i]+=T[k,i]
            d[k,i,k]-=T[k,i]
            d[k,k,i]-=T[k,i]
    return d
def bil_norm(B):
    n=B.shape[0]; best=0
    S=np.array(list(itertools.product([-1,1],repeat=n)))
    for k in range(n):
        best=max(best,np.abs(S@B[k]).sum(axis=1).max())
    return best
def F(B,x,y):
    Bf=lambda u,v: np.einsum('kij,i,j->k',B,u,v)
    x2=x*x
    return x*(Bf(x,x)*y)+x*Bf(x2,y)+Bf(x,x2*y)-Bf(x,x)*(x*y)-Bf(x2,x*y)-x2*Bf(x,y)
def D_est(B,trials=4000):
    n=B.shape[0]; best=0
    S=np.array(list(itertools.product([-1,1],repeat=n)))
    X=np.vstack([rng.choice([-1,0,1],size=(trials,n)),rng.uniform(-1,1,size=(trials,n)),S[rng.integers(len(S),size=trials)]])
    for x in X:
        # F linear in y: column-wise matrix, sup over sign y = max row l1 norm
        M=np.stack([F(B,x,np.eye(n)[j]) for j in range(n)],axis=1)
        best=max(best,np.abs(M).sum(axis=1).max())
    return best
def T1_from(B):
    n=B.shape[0]; T=np.zeros((n,n))
    for i in range(n):
        p=np.zeros(n); p[i]=1
        Bpp=np.einsum('kij,i,j->k',B,p,p)
        h=-(2*p-1)*Bpp
        V=np.diag(h)+np.einsum('kij,i->kj',B,p)        # V=L_h+B(p,.)
        Q=np.diag(1-p)
        U=(V@Q)[i]                                      # row i of P V Q
        Ue=U.sum()
        T[i]=U; T[i,i]-=Ue                              # (T1 x)_i = U x - x_i U e
    return T
for n in [3,5,7,9]:
    worst=0
    for trial in range(6):
        T=rng.normal(size=(n,n)); T-= (T.sum(axis=1,keepdims=True))/n   # Te=0
        N=rng.normal(size=(n,n,n)); N=N+N.transpose(0,2,1)
        # normalize N: N0(x,y)=N(x-l(x)e,y-l(y)e), l = first coordinate
        l=np.zeros(n); l[0]=1; Pc=np.eye(n)-np.outer(np.ones(n),l)
        N=np.einsum('kab,ai,bj->kij',N,Pc,Pc)
        eps=10.0**(-rng.integers(0,4))
        B=dT(T,n)+eps*N
        assert np.abs(np.einsum('kij,i->kj',B,np.ones(n))).max()<1e-9
        T1=T1_from(B)
        res=bil_norm(B+dT(T1,n)); D=D_est(B,trials=600)
        worst=max(worst,res/D)
    print("(c) l_inf^%d: max ||B+dT_1||/D_est over trials = %.3f (claim <=45; D_est is a lower estimate of D)"%(n,worst))

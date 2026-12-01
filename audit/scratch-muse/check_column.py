"""Check t2-blocks whole-column doubled-product moves over quaternions.
Represent quaternions as (w,x,y,z), matrices over H as arrays shape (n,n,4).
Verify for random column vectors v in H^m (m=4):
 Z_b (rows>=2) --(*t')--> old (row,1) -- identity coeff map --(*t)--> back, coeff preserved;
 Z_p (row1) --(*s')--> (2,last) --(*t')--> old (2,1), coeff preserved.
Here a<>b = a b + b a (ordinary matrix products). t'=E1L+EL1, s'=E12+E21.
Also check ||column matrix|| = |v| via complex 2m representation norm (largest sing val / sqrt? use H->M2(C) block rep, operator norm preserved).
"""
import numpy as np
rng = np.random.default_rng(3)

def qmul(a,b):
    # a,b (...,4)
    aw,ax,ay,az = [a[...,i] for i in range(4)]
    bw,bx,by,bz = [b[...,i] for i in range(4)]
    return np.stack([aw*bw-ax*bx-ay*by-az*bz,
                     aw*bx+ax*bw+ay*bz-az*by,
                     aw*by-ax*bz+ay*bw+az*bx,
                     aw*bz+ax*by-ay*bx+az*bw],axis=-1)
def qconj(a):
    r=a.copy(); r[...,1:]*=-1; return r
def matmul(A,B):
    n=A.shape[0]; m=B.shape[1]; k=A.shape[1]
    C=np.zeros((n,m,4))
    for i in range(n):
        for j in range(m):
            s=np.zeros(4)
            for t in range(k): s=s+qmul(A[i,t],B[t,j])
            C[i,j]=s
    return C
def dia(A,B): return matmul(A,B)+matmul(B,A)
def qmat(n):
    return np.zeros((n,n,4))
def e_const(c): 
    v=np.zeros(4); v[0]=c; return v

m=4; N=m+1; L=N-1
for trial in range(30):
    v = rng.standard_normal((m,4))
    # column matrix Z: Z[j,L]=v_j, Z[L,j]=conj(v_j)
    Z=qmat(N)
    for j in range(m): Z[j,L]=v[j]; Z[L,j]=qconj(v[j])
    tp=qmat(N); tp[0,L]=e_const(1); tp[L,0]=e_const(1)
    sp=qmat(N); sp[0,1]=e_const(1); sp[1,0]=e_const(1)
    # split Zb (rows 1..m-1 idx>=1), Zp (row0)
    Zb=qmat(N); Zp=qmat(N)
    for j in range(1,m): Zb[j,L]=v[j]; Zb[L,j]=qconj(v[j])
    Zp[0,L]=v[0]; Zp[L,0]=qconj(v[0])
    assert np.abs(Zb+Zp-Z).max()<1e-12
    z = dia(Zb,tp)  # expect old matrix: z[j,0]=v_j, z[0,j]=conj, else 0 (j>=1)
    ez = qmat(N)
    for j in range(1,m): ez[j,0]=v[j]; ez[0,j]=qconj(v[j])
    assert np.abs(z-ez).max()<1e-10, (trial, np.abs(z-ez).max())
    back = dia(ez,tp)
    assert np.abs(back-Zb).max()<1e-10, (trial,'back')
    a1 = dia(Zp,sp)  # expect (1,L)=v0
    ea1=qmat(N); ea1[1,L]=v[0]; ea1[L,1]=qconj(v[0])
    assert np.abs(a1-ea1).max()<1e-10, (trial,'a1')
    a = dia(a1,tp)   # expect old (1,0)=v0
    ea=qmat(N); ea[1,0]=v[0]; ea[0,1]=qconj(v[0])
    assert np.abs(a-ea).max()<1e-10, (trial,'a')
    backp = dia(dia(ea,tp),sp)
    assert np.abs(backp-Zp).max()<1e-10, (trial,'backp')
print("quaternion column moves: all 30 trials exact (coeffs preserved, round trips identity)")

# norm check: |v| vs operator norm of column matrix via complex rep.
# H -> M2(C): w+xi+yj+zk -> [[w+ix, y+iz],[-y+iz, w-ix]] ; block matrix norm = H operator norm.
def to_complex(A):
    n=A.shape[0]; C=np.zeros((2*n,2*n),complex)
    for i in range(n):
        for j in range(n):
            w,x,y,z=A[i,j]
            C[2*i:2*i+2,2*j:2*j+2]=[[w+1j*x,y+1j*z],[-y+1j*z,w-1j*x]]
    return C
for trial in range(10):
    v=rng.standard_normal((m,4))
    Z=qmat(N)
    for j in range(m): Z[j,L]=v[j]; Z[L,j]=qconj(v[j])
    nrm=np.linalg.norm(to_complex(Z),2)
    lv=np.sqrt(np.sum(v**2))
    assert abs(nrm-lv)<1e-9, (nrm,lv)
print("column norm = |v| confirmed over H (10 trials)")

# Check for nodes/t2-reset-linf.tex step <1>2 (auditor: fable):
# one averaging step f -> f_+ = f + C - f.C(1), C(z)=E_s B(s,sz), squares the product defect,
# with a constant that does not grow with the number n of coordinates.
# Target A = H_m(R) with exact Jordan product (eta=0); f = G o diag-embedding, G = I + small, G(1)=1.
# The full sign average is closed-form:  (f+C)(z) = sum_i z_i f(e_i)^2.
import numpy as np, itertools
rng=np.random.default_rng(1)
jp=lambda a,b:(a@b+b@a)/2
opn=lambda a:np.abs(np.linalg.eigvalsh(a)).max()
def defect(F):                 # F: list of images f(e_i); sup over sign vectors x,y
    n=len(F); S=np.array(list(itertools.product([-1,1],repeat=n)))
    FS=np.einsum('si,iab->sab',S,np.array(F))
    best=0
    for a in range(len(S)):
        for b in range(a,len(S)):
            xy=S[a]*S[b]
            d=jp(FS[a],FS[b])-np.einsum('i,iab->ab',xy,np.array(F))
            best=max(best,opn(d))
    return best
def trial(n,m,scale):
    # random symmetric perturbations with sum zero  => f(1)=1
    N=rng.normal(size=(n,m,m)); N=(N+N.transpose(0,2,1))/2; N-=N.mean(axis=0)
    base=[]
    # diagonal embedding of l_inf^n into H_m(R): n cells of size m//n
    c=m//n
    for i in range(n):
        d=np.zeros(m); d[i*c:(i+1)*c]=1; base.append(np.diag(d))
    F=[base[i]+scale*N[i] for i in range(n)]
    assert opn(sum(F)-np.eye(m))<1e-12
    d0=defect(F)
    sq=[f@f for f in F]; C1=sum(sq)-np.eye(m)
    Fp=[sq[i]-jp(F[i],C1) for i in range(n)]
    assert opn(sum(Fp)-np.eye(m))<1e-12
    return d0,defect(Fp)
for n in [2,3,4,5,6,7]:
    out=[]
    for scale in [1e-2,1e-3]:
        d0,d1=trial(n,2*n,scale)
        out.append("d=%.2e d+=%.2e d+/d^2=%.2f"%(d0,d1,d1/d0**2))
    print("n=%d (target H_%d(R)):  "%(n,2*n)+"   |   ".join(out))

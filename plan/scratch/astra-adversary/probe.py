"""Reproducible tests of compressed Jordan products, NumPy only."""
import numpy as np
from itertools import product
rng = np.random.default_rng(20261201)
def circ(a,b): return (a@b+b@a)/2
def norm(a): return np.max(np.abs(np.linalg.eigvalsh(a)),axis=-1)
def samples(k,n):
    x=rng.normal(size=(n,k,k))
    x=(x+x.transpose(0,2,1))/2
    return x/norm(x)[:,None,None]
def rotation_graph(k):
    x,y=samples(k,10000),samples(k,10000)
    e=np.eye(k)[0]; ee=np.outer(e,e)
    for t in [.1,.03,.01,.003]:
        c=np.ones(k); c[0]=np.cos(t); s=np.sin(t)**2
        # D(Z)=c Z c + s tau(Z) e11. Invert D on e11.
        d=np.cos(t)**2+s/k
        def mul(x,y):
            xy=circ(x,y)
            cov=(np.trace(x,axis1=-2,axis2=-1)*np.trace(y,axis1=-2,axis2=-1)/k**2
                 -np.trace(xy,axis1=-2,axis2=-1)/k)
            return xy+(s/d)*cov[...,None,None]*ee
        sq=mul(x,x)
        jid=norm(mul(mul(sq,y),x)-mul(sq,mul(x,y)))
        negativity=np.maximum(0,-np.linalg.eigvalsh(sq)[:,0])
        hole=np.abs(np.trace(sq,axis1=1,axis2=2)/k-(np.trace(x,axis1=1,axis2=2)/k)**2)
        print(k+1,t,*(f'{z:.7g}' for z in [s,jid.max()/s,np.max(np.abs(norm(sq)-1))/s,negativity.max()/s,hole.max()]))
print("n, angle, sin^2, max J/sin^2, square-norm/sin^2, negative/sin^2, ambient hole")
for k in (2,3): rotation_graph(k)
print("qubit theta, eta, skew lower/sqrt eta")
for t in [.1,.03,.01,.003]:
    r=np.array([[1,0,0],[0,np.cos(t),np.sin(t)],[0,0,0]])
    eta=np.linalg.norm(r@r-r,2)
    print(t,eta,np.linalg.norm(r-r.T,2)/(2*np.sqrt(eta)))
print("spin m, max |cI-Gram|, defect witness, 2/m")
X=np.array([[0,1],[1,0]]); Y=np.array([[0,-1j],[1j,0]]); Z=np.diag([1,-1]); I=np.eye(2)
from functools import reduce
for k in range(2,8):
    d=2**k; m=d-1
    B=np.array([reduce(np.kron,[Z]*j+[g]+[I]*(k-1-j))[1:,1:] for j,g in product(range(k),[X,Y])])
    gram=np.einsum('iab,jba->ij',B,B).real/m
    c=(m-1)/m
    v=rng.normal(size=2*k); v/=np.linalg.norm(v)
    y=np.einsum('i,iab->ab',(gram@gram-gram)@v,B)
    print(m,np.max(np.abs(gram-c*np.eye(2*k))),norm(y),2/m)
print("simplex n, row-sum defect BA-I, frame Gram verification error")
for n in (4,8,16,32,64,128,256):
    p=np.eye(n)-np.ones((n,n))/n
    states=p/np.sqrt((n-1)/n)
    gram=(n-1)/n*(states.T@states)**2
    exact=np.full((n,n),1/(n*(n-1)))
    np.fill_diagonal(exact,(n-1)/n)
    print(n,np.linalg.norm(gram-np.eye(n),np.inf),np.max(np.abs(gram-exact)))

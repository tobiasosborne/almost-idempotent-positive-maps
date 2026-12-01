"""Exact check of the degree-eight witness, by multiplying octonionic matrices."""
from fractions import Fraction as Q
from collections import Counter

def unit(p,q,dim=8):
    if dim==1:
        return 0,1
    k=dim//2
    # (a,b)(c,d)=(ac-conj(d)b, da+b conj(c))
    if p<k and q<k:
        return unit(p,q,k)
    if p<k:
        i,s=unit(q-k,p,k)
        return k+i,s
    if q<k:
        i,s=unit(p-k,q,k)
        return k+i,s*(-1 if q else 1)
    i,s=unit(q-k,p-k,k)
    return i,s*(1 if q-k else -1)

def linear(*summands):
    out=Counter()
    for c,A in summands:
        for i,v in A.items():
            out[i]+=c*v
    return {i:v for i,v in out.items() if v}

def edge(i,j,p):
    return {(i,j,p):1,(j,i,p):-1 if p else 1}

def mul(A,B):
    C=Counter()
    for L,R in ((A,B),(B,A)):
        for (i,j,p),a in L.items():
            for (m,k,q),b in R.items():
                if j==m:
                    r,s=unit(p,q)
                    C[i,k,r]+=Q(s*a*b,2)
    return {i:v for i,v in C.items() if v}

def U(a,b):
    return linear((2,mul(a,mul(a,b))),(-1,mul(mul(a,a),b)))
def triple(a,b,c):
    return linear((2,mul(a,mul(b,c))),(2,mul(c,mul(a,b))),(-2,mul(b,mul(a,c))))
def H(x,y,z):
    d=linear((2,mul(x,y)))
    return linear((1,triple(U(x,U(y,z)),z,d)),(-1,U(x,U(y,U(z,d)))))
x={(0,0,0):1,(2,2,0):-1}
y=linear(*[(Q(1,3),edge(i,j,p)) for i,j,p in [(0,1,1),(0,2,2),(1,2,4)]])
z=linear((Q(1,2),edge(0,1,0)),(Q(1,2),edge(1,2,0)))
g=linear((1,H(x,y,z)),(-1,H(y,x,z)))
for pos,coef in sorted(g.items()):
    print(pos,coef)
assert abs(g[0,2,7])==Q(1,27)
assert len(g) == 2
assert mul(g, g) == {(0, 0, 0): Q(1, 729), (2, 2, 0): Q(1, 729)}

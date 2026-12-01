"""Generate exact Hermitian basis anticommutator tables. The last index is new."""
from collections import Counter
import sys
def basis(n,k):
    return [(i,i,0) for i in range(n+1)]+[(i,j,v) for i in range(n+1) for j in range(i+1,n+1) for v in range(k)]
def entries(x):
    i,j,v=x
    return [(i,j,v,1)] + ([(j,i,v,1 if v==0 else -1)] if i!=j else [])
def table(x,y):
    out=Counter()
    for a,b in [(x,y),(y,x)]:
        for i,j,u,s in entries(a):
            for l,h,v,t in entries(b):
                if j==l and i<=h:
                    neg=u and v and (u==v or (u,v) in [(2,1),(3,2),(1,3)])
                    out[i,h,u^v]+=s*t*(-1 if neg else 1)
    return {f:c for f,c in out.items() if c}
def seed(x,y,n):
    t=(0,n,0)
    if all(b[1]!=n or b[0]==n for b in (x,y)):return True
    if t in (x,y):
        b=y if x==t else x
        if b==t or b[0]==n or b[1]<n:return True
    return ((x[:2],y[:2])==((0,1),(1,n)) and x[2]==0 and y[2]!=0
         or (y[:2],x[:2])==((0,1),(1,n)) and y[2]==0 and x[2]!=0)
if __name__=='__main__':
    n,k=map(int,sys.argv[1:]);B=basis(n,k);index={x:i for i,x in enumerate(B)}
    print(len(B))
    for i,x in enumerate(B):
        for y in B[i:]:
            p=table(x,y)
            print(int(seed(x,y,n)),len(p),*(f'{index[b]} {c}' for b,c in p.items()))
